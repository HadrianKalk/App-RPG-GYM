import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/game/attributes.dart';
import '../../../core/game/class_resolver.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/hero_profile.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/world_briefing.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_change.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_furnaces.dart';
import '../../../core/game/world/world_state.dart';
import '../../../core/game/world/world_travel.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/repositories/story_repository.dart';
import '../../../data/repositories/world_repository.dart';
import '../../../l10n/game_text.dart';
import '../../settings/data/settings_providers.dart';
import '../domain/story_narrator.dart';
import '../domain/story_opening.dart';

/// The hero as the story sees it. [scores] are the real ones, before wounds.
final class StoryHero {
  const StoryHero({
    required this.profile,
    required this.level,
    required this.characterClass,
    required this.scores,
    required this.languageCode,
  });

  final HeroProfile profile;
  final int level;
  final CharacterClass characterClass;
  final Map<Attribute, int> scores;

  /// Language the story is told in.
  final String languageCode;

  /// Stats for checks and fights of the story, with open wounds applied and
  /// without the health given to the Furnaces.
  CombatStats statsIn(WorldState world) => CombatStats.fromHero(
        level: level,
        characterClass: characterClass,
        attributeScores: WorldEngine.woundedScores(world, scores),
      ).withHealthFactor(FurnaceRules.healthFactor(world));
}

/// What came out of a step of the story.
sealed class StoryStep {
  const StoryStep();
}

/// The AI refused the player's command: nothing happened.
final class StoryRefused extends StoryStep {
  const StoryRefused();
}

/// The action needs a roll before anything is told.
final class StoryCheckNeeded extends StoryStep {
  const StoryCheckNeeded({
    required this.context,
    required this.check,
    required this.modifier,
    required this.label,
    this.lead,
  });

  final StoryNarrationContext context;
  final StorySkillCheckSpec check;

  /// How the hero's Marks change the roll.
  final CheckModifier modifier;
  final String label;

  /// What the narrator told up to the moment of the roll.
  final String? lead;
}

/// A new scene, already saved with everything it changed.
final class StoryTurn extends StoryStep {
  const StoryTurn({required this.scene, required this.world, this.changes = const []});

  final StorySceneResponse scene;
  final WorldState world;
  final List<WorldChange> changes;
}

/// Conducts the campaign one turn at a time: gathers the facts, asks the
/// narrator, applies the result to the world and saves it.
///
/// Nothing is saved until the outcome of the turn is known.
class StoryTurnService {
  StoryTurnService({
    required this.story,
    required this.world,
    required this.narrator,
    this.intensity = StoryIntensity.brutal,
    DateTime Function()? clock,
    math.Random? random,
  })  : _clock = clock ?? DateTime.now,
        _random = random ?? math.Random();

  final StoryRepository story;
  final WorldRepository world;
  final StoryNarrator narrator;
  final StoryIntensity intensity;
  final DateTime Function() _clock;
  final math.Random _random;

  /// Returns to the saved scene, or opens a new one when there is none, the
  /// week turned, or [refresh] asks for it.
  Future<StoryTurn> resume(StoryHero hero, {bool refresh = false}) async {
    final context = await _context(hero);
    final saved = await world.loadScene();
    if (!refresh && saved != null && saved['weekKey'] == context.arc.weekKey) {
      return StoryTurn(
        scene: StorySceneResponse.fromSaved(saved),
        world: context.world,
      );
    }
    // The campaign begins with the scene written for the hero's origin.
    if (saved == null && context.world.sceneCount == 0) {
      final town = StoryOpening.townOf(hero.profile, context.world);
      WorldState start(WorldState w) =>
          TravelRules.startAt(w, town, leads: StoryOpening.leadsOf(hero.profile.origin));
      return _commit(
        context,
        StoryOpening.scene(hero.profile, hero.languageCode, town),
        // Being home is not news.
        before: start(context.world),
        prepare: start,
      );
    }
    final scene = await narrator.advanceScene(context);
    return _commit(context, scene.settled(keepFight: true), before: context.world);
  }

  /// The player acts, by typing [text] or picking [choice].
  Future<StoryStep> act(
    StoryHero hero, {
    String? text,
    StoryChoiceOption? choice,
  }) async {
    final context = await _context(
      hero,
      text: text,
      choice: choice,
      // Nothing gets in the way of a fight the player asked for.
      hasTwist: choice?.triggerType != StoryTriggerType.combatTrigger,
    );
    final label = choice?.label ?? text ?? '';

    // A choice already says what is at stake: roll first, ask the AI once.
    if (choice case StoryChoiceOption(
      triggerType: StoryTriggerType.skillCheck,
      :final attribute?,
    )) {
      final difficulty = choice.difficulty ?? StoryCheckDifficulty.medium;
      return _needsCheck(
        context,
        StorySkillCheckSpec(
          attribute: attribute,
          difficulty: difficulty,
          difficultyClass: StoryEngine.computeDifficultyClass(hero.level, difficulty),
          intent: choice.intent,
          reason: choice.label,
        ),
        label,
      );
    }

    final scene = await narrator.advanceScene(context);
    if (scene.aiRefused) return const StoryRefused();
    if (scene.skillCheck case final check?
        when scene.triggerType == StoryTriggerType.skillCheck) {
      return _needsCheck(
        context.continuedBy(scene.narration),
        check,
        label,
        lead: scene.narration,
      );
    }
    return _commit(context, scene, before: context.world, playerAction: label);
  }

  /// The hero leaves for the neighbouring place [to]. The first scene of the
  /// journey is already on the road.
  Future<StoryStep> travel(StoryHero hero, WorldRegion to) => _decided(
        hero,
        (w) => TravelRules.setOff(w, to),
        actionKey: 'travel.action',
        place: to,
        hasTwist: true,
      );

  /// The hero decides what becomes of the Furnace of [decision].
  Future<StoryStep> decideFurnace(StoryHero hero, FurnaceDecision decision) {
    final now = _clock();
    return _decided(
      hero,
      (w) => FurnaceRules.decide(
        w,
        decision.bossId,
        decision.fate,
        keeper: decision.keeper,
        now: now,
      ),
      actionKey: furnaceTextKey('furnaceAction', decision.fate, decision.keeper),
      bossId: decision.bossId,
      decision: decision,
    );
  }

  /// A turn whose result the engine already knows: [change] is applied first
  /// and the narrator only tells it.
  Future<StoryStep> _decided(
    StoryHero hero,
    WorldState Function(WorldState) change, {
    required String actionKey,
    WorldRegion? place,
    String? bossId,
    FurnaceDecision? decision,
    bool hasTwist = false,
  }) async {
    final game = GameText(hero.languageCode);
    final action = game
        .t(actionKey)
        .replaceFirst('{place}', place == null ? '' : game.regionName(place))
        .replaceFirst('{name}', bossId == null ? '' : game.legendaryBossName(bossId));
    final before = await world.load(now: _clock());
    final context = await _context(
      hero,
      choice: StoryChoiceOption(
        id: 'decided',
        label: action,
        actionPrompt: action,
        triggerType: StoryTriggerType.narrative,
      ),
      prepare: change,
      decision: decision,
      hasTwist: hasTwist,
    );
    final scene = await narrator.advanceScene(context);
    if (scene.aiRefused) return const StoryRefused();
    return _commit(
      context,
      scene.settled(keepFight: decision == null),
      before: before,
      playerAction: action,
      prepare: change,
    );
  }

  StoryCheckNeeded _needsCheck(
    StoryNarrationContext context,
    StorySkillCheckSpec check,
    String label, {
    String? lead,
  }) =>
      StoryCheckNeeded(
        context: context,
        check: check,
        modifier: WorldEngine.modifierFor(context.world, check.intent),
        label: label,
        lead: lead,
      );

  /// Tells what came out of the roll.
  Future<StoryTurn> resolveCheck(
    StoryCheckNeeded step,
    StoryCheckResult result, {
    required bool usedInspiration,
  }) async {
    final scene = await narrator.narrateSkillCheckOutcome(
      context: step.context,
      check: step.check,
      result: result,
      usedInspirationReroll: usedInspiration,
    );
    return _commit(
      step.context,
      scene.settled(keepFight: true),
      before: step.context.world,
      playerAction: step.label,
    );
  }

  /// Hero stats for a fight started now.
  Future<CombatStats> fightStats(StoryHero hero) async =>
      hero.statsIn(await world.load(now: _clock()));

  /// Applies a finished [fight] to the world and tells its aftermath.
  Future<StoryTurn> resolveFight(
    StoryHero hero,
    StoryCombatSpec spec,
    CombatEncounter fight,
  ) async {
    final won = fight.status == CombatStatus.victory;
    final now = _clock();
    late final WorldState before;
    await world.update((w) {
      before = w;
      var next = w;
      if (fight.isLegendary) {
        next = WorldEngine.resolveScourgeFight(next, bossId: fight.opponent.id, won: won);
      }
      if (!won) {
        next = WorldEngine.wound(
          next,
          attribute: WorldEngine.woundedBy(fight),
          cause: fight.opponent.id,
          now: now,
        );
      }
      return next;
    }, now: now);

    // The narrator is told about the world the fight left behind.
    final context = await _context(hero);
    final scene = await narrator.narrateCombatOutcome(
      context: context,
      combat: spec,
      finishedEncounter: fight,
    );
    return _commit(
      context,
      scene.settled(keepFight: false),
      before: before,
      playerAction: spec.reason,
      isBossDefeated: won && fight.opponent.id == context.arc.weeklyBossId,
    );
  }

  Future<StoryNarrationContext> _context(
    StoryHero hero, {
    String? text,
    StoryChoiceOption? choice,
    WorldState Function(WorldState)? prepare,
    FurnaceDecision? decision,
    bool hasTwist = false,
  }) async {
    final now = _clock();
    var state = await world.load(now: now);
    if (prepare != null) state = prepare(state);
    // The next scene happens on the road, so that is where events come from.
    if (state.trip case final trip? when !trip.arrivesNext) {
      state = state.copyWith(setting: SceneSetting.road);
    }
    final (:arc, :habits) = await story.getOrSyncWeeklyArc(now: now);
    final saved = await world.loadScene();
    return StoryNarrationContext(
      languageCode: hero.languageCode,
      heroProfile: hero.profile,
      heroLevel: hero.level,
      effectiveClass: hero.characterClass,
      heroStats: hero.statsIn(state),
      arc: arc,
      habits: habits,
      world: state,
      twist: hasTwist ? WorldEngine.planTwist(state, _random) : noTwist,
      decision: decision,
      intensity: intensity,
      previousNarration: saved?['narration'] as String?,
      playerInput: text,
      selectedChoice: choice,
    );
  }

  /// Saves the scene and applies what it changed. Without a [playerAction]
  /// (opening scenes) it stays out of the Chronicle.
  Future<StoryTurn> _commit(
    StoryNarrationContext context,
    StorySceneResponse scene, {
    required WorldState before,
    String? playerAction,
    bool isBossDefeated = false,
    WorldState Function(WorldState)? prepare,
  }) async {
    final now = _clock();
    // Only the AI was told about them; offline they keep waiting.
    final told = scene.isAiGenerated
        ? [for (final d in WorldBriefing.of(context.world).due) d.seed.id]
        : const <String>[];
    final burned = context.world.burnedNews;
    final after = await world.update((w) {
      var next = WorldEngine.beginScene(
        prepare == null ? w : prepare(w),
        setting: scene.world.setting,
      );
      // The narrator told the departure: this scene already is on the road.
      if (scene.world.travelTo case final to? when TravelRules.canTravel(next, to)) {
        next = TravelRules.advance(TravelRules.setOff(next, to));
      }
      next = TravelRules.discover(next, scene.world.placesTold);
      if (burned.isNotEmpty) {
        next = next.copyWith(
          burnedNews: [...next.burnedNews.where((id) => !burned.contains(id))],
        );
      }
      for (final id in told) {
        next = WorldEngine.fireSeed(next, id);
      }
      // An offer the narrator did not use is made again in another turn.
      if (scene.event case final event?) next = WorldEngine.recordEvent(next, event);
      if (context.twist.clue case final clue? when scene.world.isClueFound) {
        next = WorldEngine.recordClue(next, clue);
      }
      return WorldEngine.applyProposal(next, scene.world, now: now);
    }, now: now);
    await world.saveScene(scene.toSaved(context.arc.weekKey), now: now);
    if (playerAction != null) {
      await story.recordChapterBeat(
        currentArc: context.arc,
        locationName: scene.locationName,
        playerAction: playerAction,
        narration: scene.narration,
        triggerType: scene.triggerType,
        placeVisited: scene.placeVisited,
        outcomeSummary: scene.memorySummary,
        memorySummary: scene.memorySummary,
        markBossDefeated: isBossDefeated,
        now: now,
      );
    }
    return StoryTurn(
      scene: scene,
      world: after,
      changes: WorldChange.between(before, after),
    );
  }
}

final storyTurnServiceProvider = Provider<StoryTurnService>((ref) {
  var intensity = StoryIntensity.brutal;
  try {
    intensity = ref.watch(settingsProvider).storyIntensity;
  } catch (_) {
    // Widget tests that omit sharedPreferencesProvider use the default.
  }
  return StoryTurnService(
    story: ref.watch(storyRepositoryProvider),
    world: ref.watch(worldRepositoryProvider),
    narrator: ref.watch(storyNarratorProvider),
    intensity: intensity,
  );
});
