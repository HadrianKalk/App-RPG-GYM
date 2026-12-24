import 'dart:async';
import 'dart:convert';

import '../../../core/game/attributes.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/scene_places.dart';
import '../../../core/game/world/setbacks.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_proposal.dart';
import '../data/ai_http_stub.dart'
    if (dart.library.io) '../data/ai_http_io.dart'
    if (dart.library.js_interop) '../data/ai_http_web.dart';
import '../../../l10n/game_text.dart';
import 'story_narrator.dart';
import 'template_story_narrator.dart';
import 'world_lore_prompt.dart';

/// Injectable HTTP JSON POST signature used by [GeminiStoryNarrator] (e.g. for tests).
typedef AiJsonPoster = Future<String> Function({
  required Uri url,
  required Map<String, dynamic> body,
  Duration timeout,
});

/// The AI declined to write the scene (safety filter or its own refusal).
/// Different from a failure: trying another model is pointless.
final class AiRefusalException implements Exception {
  const AiRefusalException(this.reason);

  final String reason;

  @override
  String toString() => 'AI refused: $reason';
}

/// Live Gemini Game Master implementing [StoryNarrator] behind BYOK
/// configuration, strict JSON validation, and automatic offline fallback.
class GeminiStoryNarrator implements StoryNarrator {
  GeminiStoryNarrator({
    required this.apiKey,
    this.model = defaultModel,
    this.fallback = const TemplateStoryNarrator(),
    AiJsonPoster? poster,
  }) : _poster = poster ?? postJsonPayload;

  static const String defaultModel = 'gemini-3.1-flash-lite';

  /// Ordered fallback models tried automatically on transient HTTP 503/429/404.
  /// Ordered by cost-benefit (see docs/DEVLOG.md); the last one is the richer
  /// and pricier backup.
  static const List<String> fallbackModels = [
    'gemini-3.1-flash-lite',
    'gemini-3.5-flash-lite',
    'gemini-4-hydrogen',
  ];

  /// Gemini counts its internal "thinking" tokens against this limit, so it
  /// must be far larger than the scene itself or replies arrive cut off.
  static const int maxOutputTokens = 8192;

  /// Time allowed for a single model to answer.
  static const Duration requestTimeout = Duration(seconds: 30);

  /// Once this much time has passed, no further fallback model is tried, so
  /// the player is never left waiting for the whole model list.
  static const Duration retryBudget = Duration(seconds: 60);

  final String apiKey;
  final String model;
  final StoryNarrator fallback;
  final AiJsonPoster _poster;

  @override
  Future<StorySceneResponse> advanceScene(StoryNarrationContext context) {
    return _requestWithFallback(
      context: context,
      onFallback: () => fallback.advanceScene(context),
    );
  }

  @override
  Future<StorySceneResponse> narrateSkillCheckOutcome({
    required StoryNarrationContext context,
    required StorySkillCheckSpec check,
    required StoryCheckResult result,
    required bool usedInspirationReroll,
  }) {
    final resultLine =
        WorldLorePrompt.checkLine(check, result, usedInspiration: usedInspirationReroll);
    return _requestWithFallback(
      context: context,
      resultLine: resultLine,
      onFallback: () => fallback.narrateSkillCheckOutcome(
        context: context,
        check: check,
        result: result,
        usedInspirationReroll: usedInspirationReroll,
      ),
    );
  }

  @override
  Future<StorySceneResponse> narrateCombatOutcome({
    required StoryNarrationContext context,
    required StoryCombatSpec combat,
    required CombatEncounter finishedEncounter,
  }) {
    final hpLeft = finishedEncounter.heroHp / finishedEncounter.hero.maxHp;
    final outcome = switch (finishedEncounter.status) {
      CombatStatus.victory => 'WON${hpLeft < 0.3 ? ', barely standing' : ''}',
      CombatStatus.retreat => 'LEFT in time, because nothing they did could hurt the opponent',
      _ => 'LOST and fell, but lives, wounded',
    };
    final resultLine =
        'The fight against `${finishedEncounter.opponent.id}` is over and the hero '
        '$outcome. '
        '${finishedEncounter.status == CombatStatus.victory ? 'The game already gave them the spoils: answer with empty `goods`. ' : ''}'
        '${WorldLorePrompt.fateLine(context, finishedEncounter.opponent.id) ?? 'Tell the aftermath, and answer `chapterComplete` or `narrative`.'}';
    return _requestWithFallback(
      context: context,
      resultLine: resultLine,
      onFallback: () => fallback.narrateCombatOutcome(
        context: context,
        combat: combat,
        finishedEncounter: finishedEncounter,
      ),
    );
  }

  Future<StorySceneResponse> _requestWithFallback({
    required StoryNarrationContext context,
    String? resultLine,
    required Future<StorySceneResponse> Function() onFallback,
  }) async {
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      return onFallback();
    }

    try {
      final body = <String, dynamic>{
        'system_instruction': {
          'parts': [
            {
              'text': WorldLorePrompt.buildSystemPrompt(
                context.languageCode,
                intensity: context.intensity,
              ),
            },
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {
                'text': WorldLorePrompt.buildTurnPrompt(
                  context,
                  resultLine: resultLine,
                ),
              },
            ],
          },
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'temperature': 0.85,
          'maxOutputTokens': maxOutputTokens,
        },
        'safetySettings': _safetySettings,
      };

      // Parsing runs inside the fallback loop: a truncated or malformed reply
      // moves on to the next model, just like an HTTP error.
      final result = await _postWithModelFallback(
        cleanKey: cleanKey,
        body: body,
        timeout: requestTimeout,
        parse: (raw) => _parseGeminiResponse(raw, context),
      );
      return result.value;
    } on AiRefusalException {
      return (await onFallback()).asRefused();
    } catch (error) {
      final fallbackResponse = await onFallback();
      return fallbackResponse.withFallbackReason(
        sanitizeError(error, apiKey: cleanKey),
      );
    }
  }

  /// Sends a lightweight probe to Gemini `generateContent` to verify that the
  /// configured API key, model, and browser/device network path are working.
  Future<({bool ok, String? error, String? usedModel})> testConnection() async {
    final cleanKey = apiKey.trim();
    if (cleanKey.isEmpty) {
      return (ok: false, error: 'Missing API key.', usedModel: null);
    }
    try {
      final body = <String, dynamic>{
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': 'Reply with OK.'},
            ],
          },
        ],
        'generationConfig': {
          'temperature': 0.0,
          'maxOutputTokens': 1024,
        },
      };
      final result = await _postWithModelFallback(
        cleanKey: cleanKey,
        body: body,
        timeout: requestTimeout,
        parse: (raw) => jsonDecode(raw) as Map<String, dynamic>,
      );
      final decoded = result.value;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        return (
          ok: false,
          error: 'Gemini returned no response candidates.',
          usedModel: result.usedModel,
        );
      }
      return (ok: true, error: null, usedModel: result.usedModel);
    } catch (error) {
      return (
        ok: false,
        error: sanitizeError(error, apiKey: cleanKey),
        usedModel: null,
      );
    }
  }

  Future<({T value, String usedModel})> _postWithModelFallback<T>({
    required String cleanKey,
    required Map<String, dynamic> body,
    required Duration timeout,
    required T Function(String rawBody) parse,
  }) async {
    final candidates = _candidateModels(model);
    final elapsed = Stopwatch()..start();
    Object? firstError;
    StackTrace? firstStack;

    for (final candidateModel in candidates) {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        '$candidateModel:generateContent?key=${Uri.encodeQueryComponent(cleanKey)}',
      );
      try {
        final rawBody = await _poster(
          url: url,
          body: _bodyFor(candidateModel, body),
          timeout: timeout,
        );
        return (value: parse(rawBody), usedModel: candidateModel);
      } catch (error, stack) {
        firstError ??= error;
        firstStack ??= stack;
        if (!_isModelRecoverableError(error) || elapsed.elapsed >= retryBudget) {
          break;
        }
      }
    }
    // Report the preferred model's failure, not the last fallback's.
    Error.throwWithStackTrace(firstError!, firstStack!);
  }

  /// Gemini 4 models think at length by default; a low level keeps the scene
  /// fast and cheap. Other models do not take this setting.
  static Map<String, dynamic> _bodyFor(String model, Map<String, dynamic> body) {
    if (!model.startsWith('gemini-4-')) return body;
    return {
      ...body,
      'generationConfig': {
        ...body['generationConfig'] as Map<String, dynamic>,
        'thinkingConfig': {'thinkingLevel': 'low'},
      },
    };
  }

  static List<String> _candidateModels(String preferred) {
    final cleanPreferred = preferred.trim().isEmpty ? defaultModel : preferred.trim();
    final seen = <String>{cleanPreferred};
    final list = <String>[cleanPreferred];
    for (final alt in fallbackModels) {
      if (seen.add(alt)) list.add(alt);
    }
    return list;
  }

  static bool _isModelRecoverableError(Object error) {
    // Slow model, or a reply that could not be read (cut off / not JSON).
    if (error is TimeoutException ||
        error is FormatException ||
        error is TypeError) {
      return true;
    }
    final msg = error.toString();
    return msg.contains('AI HTTP 404') ||
        msg.contains('AI HTTP 429') ||
        msg.contains('AI HTTP 500') ||
        msg.contains('AI HTTP 502') ||
        msg.contains('AI HTTP 503') ||
        msg.contains('AI HTTP 504');
  }

  /// Strips secret API keys and extracts readable Gemini HTTP errors.
  static String sanitizeError(Object error, {String? apiKey}) {
    var msg = error.toString().trim();
    final cleanKey = apiKey?.trim();
    if (cleanKey != null && cleanKey.isNotEmpty) {
      msg = msg.replaceAll(cleanKey, '***');
      msg = msg.replaceAll(Uri.encodeQueryComponent(cleanKey), '***');
    }
    msg = msg.replaceAll(RegExp(r'key=[^&\s)]+'), 'key=***');

    // Extract clean message when `postJsonPayload` throws `AI HTTP <status>: <json>`.
    final httpMatch = RegExp(r'AI HTTP (\d+):\s*(.+)', dotAll: true).firstMatch(msg);
    if (httpMatch != null) {
      final code = httpMatch.group(1);
      final rawJson = httpMatch.group(2) ?? '';
      try {
        final decoded = jsonDecode(rawJson);
        if (decoded is Map<String, dynamic>) {
          final err = decoded['error'];
          if (err is Map<String, dynamic> && err['message'] is String) {
            final apiMsg = (err['message'] as String).trim();
            return _truncate('HTTP $code: $apiMsg', 180);
          }
        }
      } catch (_) {
        // Ignore JSON parse error and fall through to generic message truncation.
      }
      return _truncate('HTTP $code: $rawJson', 180);
    }
    return _truncate(msg, 180);
  }

  static String _truncate(String value, int maxLen) {
    final compact = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (compact.length <= maxLen) return compact;
    return '${compact.substring(0, maxLen - 3)}...';
  }

  /// Fiction for adults needs room for violence and villains. Sexual content
  /// stays on a stricter level because the game never shows it.
  static const List<Map<String, String>> _safetySettings = [
    {'category': 'HARM_CATEGORY_HARASSMENT', 'threshold': 'BLOCK_NONE'},
    {'category': 'HARM_CATEGORY_HATE_SPEECH', 'threshold': 'BLOCK_ONLY_HIGH'},
    {'category': 'HARM_CATEGORY_DANGEROUS_CONTENT', 'threshold': 'BLOCK_ONLY_HIGH'},
    {'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT', 'threshold': 'BLOCK_ONLY_HIGH'},
  ];

  /// Gemini reasons that mean "I will not write this".
  static const Set<String> _refusalReasons = {
    'SAFETY',
    'PROHIBITED_CONTENT',
    'BLOCKLIST',
    'RECITATION',
    'SPII',
  };

  /// Throws [AiRefusalException] when Gemini blocked the prompt or its reply.
  static void _checkRefusal(Map<String, dynamic> decoded) {
    final feedback = decoded['promptFeedback'];
    final blocked = feedback is Map ? feedback['blockReason'] : null;
    if (blocked is String) throw AiRefusalException(blocked);
    final candidates = decoded['candidates'];
    final first = candidates is List && candidates.isNotEmpty ? candidates.first : null;
    final finish = first is Map ? first['finishReason'] : null;
    if (_refusalReasons.contains(finish)) throw AiRefusalException('$finish');
  }

  StorySceneResponse _parseGeminiResponse(
    String rawBody,
    StoryNarrationContext context,
  ) {
    final decoded = jsonDecode(rawBody) as Map<String, dynamic>;
    _checkRefusal(decoded);
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw const FormatException('Missing Gemini candidates.');
    }
    final first = candidates.first as Map<String, dynamic>;
    if (first['finishReason'] == 'MAX_TOKENS') {
      throw const FormatException('Gemini reply cut off (MAX_TOKENS).');
    }
    final content = first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>? ?? const [];
    // Thinking models may split the reply and include "thought" parts.
    final text = [
      for (final part in parts.cast<Map<String, dynamic>>())
        if (part['thought'] != true) part['text'] as String? ?? '',
    ].join();
    if (text.trim().isEmpty) {
      throw const FormatException('Empty Gemini candidate text.');
    }

    final cleanJson = _stripMarkdownFences(text);
    final payload = jsonDecode(cleanJson) as Map<String, dynamic>;
    if (payload['refused'] == true) throw const AiRefusalException('model');
    final narration = (payload['narration'] as String?)?.trim() ?? '';
    if (narration.isEmpty) {
      throw const FormatException('Empty narration field.');
    }

    final pt = context.languageCode.toLowerCase().startsWith('pt');
    final location = (payload['locationName'] as String?)?.trim();
    final safeLocation = (location == null || location.isEmpty)
        ? GameText(context.languageCode).regionName(context.world.currentRegion)
        : location;

    var trigger = _parseEnum(
      StoryTriggerType.values,
      payload['triggerType'] as String?,
      StoryTriggerType.narrative,
    );

    StorySkillCheckSpec? skillCheck;
    if (trigger == StoryTriggerType.skillCheck &&
        payload['skillCheck'] is Map<String, dynamic>) {
      final sc = payload['skillCheck'] as Map<String, dynamic>;
      final attr = _parseEnum(
        Attribute.values,
        sc['attribute'] as String?,
        Attribute.wisdom,
      );
      final diff = _parseEnum(
        StoryCheckDifficulty.values,
        sc['difficulty'] as String?,
        StoryCheckDifficulty.medium,
      );
      final reason = (sc['reason'] as String?)?.trim();
      skillCheck = StorySkillCheckSpec(
        attribute: attr,
        difficulty: diff,
        // Difficulty Class is ALWAYS computed by the pure game engine.
        difficultyClass: StoryEngine.computeDifficultyClass(
          context.heroLevel,
          diff,
        ),
        reason: (reason == null || reason.isEmpty)
            ? (pt ? 'Provação da Forja' : 'Forge Trial')
            : reason,
        intent: _parseEnum(
          CheckIntent.values,
          sc['intent'] as String?,
          CheckIntent.other,
        ),
        risksFight: sc['risksFight'] == true,
      );
    } else if (trigger == StoryTriggerType.skillCheck) {
      trigger = StoryTriggerType.narrative;
    }

    StoryCombatSpec? combatTrigger;
    if (trigger == StoryTriggerType.combatTrigger &&
        payload['combatTrigger'] is Map<String, dynamic>) {
      final ct = payload['combatTrigger'] as Map<String, dynamic>;
      final tier = _parseEnum(
        StoryCombatTier.values,
        ct['tier'] as String?,
        StoryCombatTier.normal,
      );
      final safeOpponent = _sanitizeOpponentId(ct['opponentId'] as String?);
      final reason = (ct['reason'] as String?)?.trim();
      combatTrigger = StoryCombatSpec(
        tier: _ordinary(tier),
        opponentId: safeOpponent,
        reason: (reason == null || reason.isEmpty)
            ? (pt ? 'Confronto na Névoa' : 'Clash in the Mist')
            : reason,
      );
    } else if (trigger == StoryTriggerType.combatTrigger) {
      trigger = StoryTriggerType.narrative;
    }

    final rawChoices = payload['choices'] as List<dynamic>? ?? const [];
    final choices = <StoryChoiceOption>[];
    for (var i = 0; i < rawChoices.length && choices.length < 4; i++) {
      final item = rawChoices[i];
      if (item is! Map<String, dynamic>) continue;
      final label = (item['label'] as String?)?.trim() ?? '';
      if (label.isEmpty) continue;
      final prompt = (item['actionPrompt'] as String?)?.trim();
      final optTrigger = _parseEnum(
        StoryTriggerType.values,
        item['triggerType'] as String?,
        StoryTriggerType.narrative,
      );
      final attr = item['attribute'] is String
          ? _parseNullableEnum(Attribute.values, item['attribute'] as String)
          : null;
      final diff = item['difficulty'] is String
          ? _parseEnum(
              StoryCheckDifficulty.values,
              item['difficulty'] as String,
              StoryCheckDifficulty.medium,
            )
          : StoryCheckDifficulty.medium;
      final combatTier = item['combatTier'] is String
          ? _parseNullableEnum(
              StoryCombatTier.values,
              item['combatTier'] as String,
            )
          : null;
      final optOpp = optTrigger == StoryTriggerType.combatTrigger
          ? _sanitizeOpponentId(item['opponentId'] as String?)
          : null;

      choices.add(
        StoryChoiceOption(
          id: (item['id'] as String?)?.trim().isNotEmpty == true
              ? (item['id'] as String).trim()
              : 'ai_choice_$i',
          label: label,
          actionPrompt: (prompt != null && prompt.isNotEmpty) ? prompt : label,
          triggerType: optTrigger == StoryTriggerType.chapterComplete
              ? StoryTriggerType.narrative
              : optTrigger,
          attribute: attr ??
              (optTrigger == StoryTriggerType.skillCheck
                  ? Attribute.wisdom
                  : null),
          difficulty: diff,
          intent: _parseEnum(
            CheckIntent.values,
            item['intent'] as String?,
            CheckIntent.other,
          ),
          risksFight: item['risksFight'] == true,
          combatTier: combatTier == null ? null : _ordinary(combatTier),
          opponentId: optOpp,
        ),
      );
    }

    if (choices.isEmpty) {
      choices.add(
        StoryChoiceOption(
          id: 'ai_continue',
          label: pt ? 'Seguir pelas cinzas' : 'Press through the ash',
          actionPrompt: pt
              ? 'Avanço com cautela pelo próximo corredor.'
              : 'I advance carefully into the next passage.',
          triggerType: StoryTriggerType.narrative,
        ),
      );
    }

    final told = payload['setback'];
    final setback = StorySetback.tryParse(told is Map ? told['id']?.toString() : null);
    final event = _parseNullableEnum(StoryEventKind.values, payload['event'] as String?);
    return StorySceneResponse(
      narration: narration,
      locationName: safeLocation,
      place: ScenePlace.tryParse(payload['scenery']?.toString()),
      triggerType: trigger,
      choices: choices,
      skillCheck: skillCheck,
      combatTrigger: combatTrigger,
      placeVisited: safeLocation,
      world: WorldProposal.fromJson(payload),
      memorySummary: (payload['memorySummary'] as String?)?.trim(),
      isAiGenerated: true,
      // Only what the engine offered in this turn.
      event: context.twist.events.contains(event) ? event : null,
      setback: context.setbacks?.options.contains(setback) ?? false ? setback : null,
      setbackNpcId: told is Map ? told['npcId']?.toString() : null,
      isRested: payload['rested'] == true,
      leadId: context.playerInput == null ? null : payload['lead']?.toString().trim(),
      isRumorTold: payload['rumorTold'] == true,
    );
  }

  static String _stripMarkdownFences(String raw) {
    var trimmed = raw.trim();
    if (trimmed.startsWith('```')) {
      final firstNewline = trimmed.indexOf('\n');
      if (firstNewline >= 0) {
        trimmed = trimmed.substring(firstNewline + 1);
      }
      if (trimmed.endsWith('```')) {
        trimmed = trimmed.substring(0, trimmed.length - 3);
      }
    }
    return trimmed.trim();
  }

  /// Only the game starts a fight against a boss or a beast.
  static String _sanitizeOpponentId(String? rawId) =>
      ArenaCatalog.byId((rawId ?? '').trim())?.id ?? ArenaCatalog.opponents.first.id;

  static StoryCombatTier _ordinary(StoryCombatTier tier) =>
      tier == StoryCombatTier.legendary ? StoryCombatTier.elite : tier;

  static T _parseEnum<T extends Enum>(
    List<T> values,
    String? raw,
    T fallbackValue,
  ) =>
      _parseNullableEnum(values, raw) ?? fallbackValue;

  static T? _parseNullableEnum<T extends Enum>(List<T> values, String? raw) {
    if (raw == null) return null;
    final norm = raw.trim().toLowerCase();
    for (final v in values) {
      if (v.name.toLowerCase() == norm) return v;
    }
    return null;
  }
}
