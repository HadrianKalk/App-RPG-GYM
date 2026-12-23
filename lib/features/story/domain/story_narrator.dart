import '../../../core/game/attributes.dart';
import '../../../core/game/class_resolver.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/hero_profile.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_furnaces.dart';
import '../../../core/game/world/world_proposal.dart';
import '../../../core/game/world/world_state.dart';

/// Read-only context handed to any [StoryNarrator] (offline or AI).
///
/// The narrator must never invent XP, attribute scores, DCs, or combat HP;
/// those are derived solely by the game engine.
final class StoryNarrationContext {
  const StoryNarrationContext({
    required this.languageCode,
    required this.heroProfile,
    required this.heroLevel,
    required this.effectiveClass,
    required this.heroStats,
    required this.arc,
    required this.habits,
    this.world = const WorldState(),
    this.twist = noTwist,
    this.decision,
    this.intensity = StoryIntensity.brutal,
    this.previousNarration,
    this.playerInput,
    this.selectedChoice,
  });

  final String languageCode;
  final HeroProfile heroProfile;
  final int heroLevel;
  final CharacterClass effectiveClass;
  final CombatStats heroStats;
  final StoryArcState arc;
  final StoryHabitDigest habits;

  /// The player's world as this turn starts.
  final WorldState world;

  /// What the engine decided should break into this turn.
  final StoryTwist twist;

  /// What the hero just did with a Furnace. [world] already reflects it.
  final FurnaceDecision? decision;
  final StoryIntensity intensity;

  /// Text of the scene the player is leaving, if any.
  final String? previousNarration;

  /// Free-text action typed by the player (e.g. "I confront the hooded figure").
  final String? playerInput;

  /// Choice button tapped by the player, if they chose a preset option.
  final StoryChoiceOption? selectedChoice;

  /// Same turn, after the narrator told [text] and asked for a roll.
  StoryNarrationContext continuedBy(String text) => StoryNarrationContext(
        languageCode: languageCode,
        heroProfile: heroProfile,
        heroLevel: heroLevel,
        effectiveClass: effectiveClass,
        heroStats: heroStats,
        arc: arc,
        habits: habits,
        world: world,
        twist: twist,
        decision: decision,
        intensity: intensity,
        previousNarration: [?previousNarration, text].join('\n\n'),
        playerInput: playerInput,
        selectedChoice: selectedChoice,
      );
}

/// The fate the hero chose for the Furnace of the Scourge [bossId].
typedef FurnaceDecision = ({String bossId, FurnaceFate fate, Faction? keeper});

/// Game content key for one of the fates the hero can choose.
String furnaceTextKey(String group, FurnaceFate fate, Faction? keeper) =>
    '$group.${keeper?.name ?? fate.name}';

/// Structured output returned by a [StoryNarrator] for a scene turn.
final class StorySceneResponse {
  const StorySceneResponse({
    required this.narration,
    required this.locationName,
    required this.triggerType,
    required this.choices,
    this.skillCheck,
    this.combatTrigger,
    this.placeVisited,
    this.world = const WorldProposal(),
    this.memorySummary,
    this.isAiGenerated = false,
    this.fallbackReason,
    this.aiRefused = false,
    this.isAuthored = false,
    this.event,
  });

  final String narration;
  final String locationName;
  final StoryTriggerType triggerType;
  final List<StoryChoiceOption> choices;
  final StorySkillCheckSpec? skillCheck;
  final StoryCombatSpec? combatTrigger;
  final String? placeVisited;

  /// What the narrator says changed. The engine decides its weight.
  final WorldProposal world;

  /// Random event that broke into this scene, if any.
  final StoryEventKind? event;
  final String? memorySummary;

  /// Fight that must be played before the story goes on.
  StoryCombatSpec? get pendingFight =>
      triggerType == StoryTriggerType.combatTrigger ? combatTrigger : null;

  /// Rebuilds a scene stored by [toSaved], so the player resumes where they
  /// stopped without asking the narrator again.
  factory StorySceneResponse.fromSaved(Map<String, dynamic> json) {
    T? pick<T extends Enum>(List<T> values, Object? name) => values.asNameMap()[name];
    final fight = json['fight'] as Map<String, dynamic>?;
    return StorySceneResponse(
      narration: json['narration'] as String? ?? '',
      locationName: json['locationName'] as String? ?? '',
      triggerType: fight == null
          ? StoryTriggerType.narrative
          : StoryTriggerType.combatTrigger,
      combatTrigger: fight == null
          ? null
          : StoryCombatSpec(
              tier: pick(StoryCombatTier.values, fight['tier']) ?? StoryCombatTier.normal,
              opponentId: fight['opponentId'] as String,
              weaknessStacks: fight['weaknessStacks'] as int,
              reason: fight['reason'] as String,
            ),
      isAiGenerated: json['isAiGenerated'] == true,
      isAuthored: json['isAuthored'] == true,
      event: StoryEventKind.tryParse(json['event'] as String?),
      choices: [
        for (final c in (json['choices'] as List? ?? const []).cast<Map<String, dynamic>>())
          StoryChoiceOption(
            id: c['id'] as String,
            label: c['label'] as String,
            actionPrompt: c['actionPrompt'] as String,
            triggerType: pick(StoryTriggerType.values, c['triggerType']) ??
                StoryTriggerType.narrative,
            attribute: pick(Attribute.values, c['attribute']),
            difficulty: pick(StoryCheckDifficulty.values, c['difficulty']),
            intent: pick(CheckIntent.values, c['intent']) ?? CheckIntent.other,
            combatTier: pick(StoryCombatTier.values, c['combatTier']),
            opponentId: c['opponentId'] as String?,
          ),
      ],
    );
  }

  /// What is needed to show this scene again. Its effects are already saved.
  Map<String, dynamic> toSaved(String weekKey) => {
        'weekKey': weekKey,
        'narration': narration,
        'locationName': locationName,
        'isAiGenerated': isAiGenerated,
        'isAuthored': isAuthored,
        'event': event?.name,
        if (pendingFight case final fight?)
          'fight': {
            'tier': fight.tier.name,
            'opponentId': fight.opponentId,
            'weaknessStacks': fight.weaknessStacks,
            'reason': fight.reason,
          },
        'choices': [
          for (final c in choices)
            {
              'id': c.id,
              'label': c.label,
              'actionPrompt': c.actionPrompt,
              'triggerType': c.triggerType.name,
              'attribute': c.attribute?.name,
              'difficulty': c.difficulty?.name,
              'intent': c.intent.name,
              'combatTier': c.combatTier?.name,
              'opponentId': c.opponentId,
            },
        ],
      };

  /// True when authored by the live AI Game Master; false for offline templates.
  final bool isAiGenerated;

  /// True for the scenes written by hand, which no narrator should replace.
  final bool isAuthored;

  /// Sanitized diagnostic note when AI narration failed and fell back to offline.
  final String? fallbackReason;

  /// True when the AI refused this turn and the scene is the offline one. The
  /// UI must tell the player (`showAiRefusalDialog`).
  final bool aiRefused;

  /// Returns a copy carrying [reason] (used when annotating offline fallbacks).
  StorySceneResponse withFallbackReason(String reason) =>
      _copy(fallbackReason: reason);

  /// Returns a copy marked as refused by the AI.
  StorySceneResponse asRefused() => _copy(aiRefused: true);

  /// Returns a copy that asks for no roll, nor for a fight unless [keepFight].
  /// Used once the outcome of the turn is already decided.
  StorySceneResponse settled({required bool keepFight}) =>
      switch (triggerType) {
        StoryTriggerType.skillCheck => _copy(triggerType: StoryTriggerType.narrative),
        StoryTriggerType.combatTrigger when !keepFight =>
          _copy(triggerType: StoryTriggerType.narrative),
        _ => this,
      };

  /// Returns a copy telling something else.
  StorySceneResponse withNarration(String narration, {String? locationName}) =>
      _copy(narration: narration, locationName: locationName);

  StorySceneResponse _copy({
    String? narration,
    String? locationName,
    StoryTriggerType? triggerType,
    String? fallbackReason,
    bool? aiRefused,
  }) =>
      StorySceneResponse(
        narration: narration ?? this.narration,
        locationName: locationName ?? this.locationName,
        triggerType: triggerType ?? this.triggerType,
        choices: choices,
        skillCheck: triggerType == null ? skillCheck : null,
        combatTrigger: triggerType == null ? combatTrigger : null,
        placeVisited: placeVisited,
        world: world,
        memorySummary: memorySummary,
        isAiGenerated: isAiGenerated,
        fallbackReason: fallbackReason ?? this.fallbackReason,
        aiRefused: aiRefused ?? this.aiRefused,
        isAuthored: isAuthored,
        event: event,
      );
}

/// Swappable narrator contract (Offline Template or Remote AI Game Master).
abstract interface class StoryNarrator {
  /// Generates the opening scene or responds to the player's action/choice.
  Future<StorySceneResponse> advanceScene(StoryNarrationContext context);

  /// Narrates the aftermath of an interactive D20 skill check result.
  Future<StorySceneResponse> narrateSkillCheckOutcome({
    required StoryNarrationContext context,
    required StorySkillCheckSpec check,
    required StoryCheckResult result,
    required bool usedInspirationReroll,
  });

  /// Narrates the aftermath of a live 16-bit combat encounter triggered in Story.
  Future<StorySceneResponse> narrateCombatOutcome({
    required StoryNarrationContext context,
    required StoryCombatSpec combat,
    required CombatEncounter finishedEncounter,
  });
}
