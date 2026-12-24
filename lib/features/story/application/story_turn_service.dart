import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/game/attributes.dart';
import '../../../core/game/class_resolver.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/hero_profile.dart';
import '../../../core/game/story.dart';
import '../../../core/game/dice_match.dart';
import '../../../core/game/world/aftermath.dart';
import '../../../core/game/world/campaign/campaign_catalog.dart';
import '../../../core/game/world/campaign/campaign_rules.dart';
import '../../../core/game/world/campaign/campaign_state.dart';
import '../../../core/game/world/fatigue.dart';
import '../../../core/game/world/scene_places.dart';
import '../../../core/game/world/setback_rules.dart';
import '../../../core/game/world/survival.dart';
import '../../../core/game/world/world_briefing.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_change.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_furnaces.dart';
import '../../../core/game/world/world_map.dart';
import '../../../core/game/world/world_proposal.dart';
import '../../../core/game/world/world_state.dart';
import '../../../core/game/world/world_travel.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/repositories/story_repository.dart';
import '../../../data/repositories/world_repository.dart';
import '../../../l10n/game_text.dart';
import '../../settings/data/settings_providers.dart';
import '../domain/story_narrator.dart';
import '../domain/story_opening.dart';
import '../domain/world_lore_prompt.dart';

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

  /// Stats for checks and fights of the story, with open wounds, fatigue and
  /// hunger applied and without the health given to the Furnaces.
  CombatStats statsIn(WorldState world) => CombatStats.fromHero(
        level: level,
        characterClass: characterClass,
        attributeScores: WorldEngine.woundedScores(world, scores),
      )
          .withHealthFactor(
            FurnaceRules.healthFactor(world) * CampaignRules.healthFactor(world),
          )
          .withVigor(SurvivalRules.strength(world).power);
}

/// What came out of a step of the story.
sealed class StoryStep {
  const StoryStep();
}

/// The AI refused the player's command: nothing happened.
final class StoryRefused extends StoryStep {
  const StoryRefused();
}

/// The AI still does not answer: the scene stays as it was.
final class StoryStillOffline extends StoryStep {
  const StoryStillOffline(this.reason);

  final String? reason;
}

/// The action needs a roll before anything is told.
final class StoryCheckNeeded extends StoryStep {
  const StoryCheckNeeded({
    required this.context,
    required this.check,
    required this.modifier,
    required this.label,
    this.lead,
    this.people = const [],
  });

  final StoryNarrationContext context;
  final StorySkillCheckSpec check;

  /// How the hero's Marks change the roll.
  final CheckModifier modifier;
  final String label;

  /// What the narrator told up to the moment of the roll.
  final String? lead;

  /// Who showed up in it.
  final List<ProposedNpc> people;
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
      final scene = StorySceneResponse.fromSaved(saved);
      // A boss fight saved before the campaign existed is not one any more.
      final isOutdated = switch (scene.pendingFight?.opponentId) {
        final id? when CampaignCatalog.boss(id) != null =>
          !CampaignRules.openWays(context.world, id).contains(VictoryWay.fight),
        _ => false,
      };
      return StoryTurn(
        scene: isOutdated ? scene.settled(keepFight: false) : scene,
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

  /// Id of the choice that ends the day.
  static const String restChoiceId = 'game_rest';

  /// Eats from the bag. It takes no turn, like [buyFood].
  Future<WorldState> eat() => world.update(SurvivalRules.eat, now: _clock());

  Future<WorldState> buyFood() => world.update(SurvivalRules.buy, now: _clock());

  /// Asks the AI for the turn it failed to tell. What was already settled in it
  /// stays, and nothing changes while the AI does not answer.
  Future<StoryStep> retryOnline(StoryHero hero) async {
    final saved = await world.loadScene();
    final scene = saved == null ? null : StorySceneResponse.fromSaved(saved);
    if (scene == null || scene.pendingFight != null) return resume(hero);
    final retry = scene.retry;
    if (retry != null && retry.result == null) {
      return act(hero, text: retry.action, retry: retry);
    }
    final context = (await _context(hero, text: retry?.action)).copyWith(
      previousNarration: retry?.before,
      settledResult: retry?.result,
    );
    final next = await narrator.advanceScene(context);
    if (!next.isAiGenerated) return StoryStillOffline(next.fallbackReason);
    return _commit(
      context,
      next.settled(keepFight: false),
      before: context.world,
      playerAction: retry?.action,
      isRetry: true,
    );
  }

  /// The player acts, by typing [text] or picking [choice]. With [retry], the
  /// same action is played again and only an answer of the AI counts.
  Future<StoryStep> act(
    StoryHero hero, {
    String? text,
    StoryChoiceOption? choice,
    StoryRetry? retry,
  }) async {
    if (choice?.id == restChoiceId) return spend(hero, StoryRoutine.sleep);
    var context = await _context(
      hero,
      text: text,
      choice: choice,
      // Nothing gets in the way of a fight the player asked for.
      hasTwist: choice?.triggerType != StoryTriggerType.combatTrigger,
    );
    if (retry != null) context = context.copyWith(previousNarration: retry.before);
    final label = choice?.label ?? text ?? '';

    if (CampaignCatalog.lead(choice?.leadId) case final lead?
        when _isOpen(context.world, lead)) {
      return _followLead(hero, context, lead, label);
    }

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
          risksFight: choice.risksFight,
          reason: choice.label,
        ),
        label,
      );
    }

    final scene = await narrator.advanceScene(context);
    if (scene.aiRefused) return const StoryRefused();
    if (retry != null && !scene.isAiGenerated) return StoryStillOffline(scene.fallbackReason);
    // What the player typed is one of the leads: the game decides the roll.
    if (CampaignCatalog.lead(scene.leadId) case final lead?
        when _isOpen(context.world, lead)) {
      return _followLead(hero, context, lead, label);
    }
    if (scene.skillCheck case final check?
        when scene.triggerType == StoryTriggerType.skillCheck) {
      return _needsCheck(
        context.continuedBy(scene.narration),
        check,
        label,
        lead: scene.narration,
        people: scene.world.npcs,
      );
    }
    return _commit(
      context,
      scene,
      before: context.world,
      playerAction: label,
      isRetry: retry != null,
    );
  }

  /// The hero spends hours on [routine]. Nothing gets in the way.
  Future<StoryTurn> spend(StoryHero hero, StoryRoutine routine) async {
    final game = GameText(hero.languageCode);
    final context = await _context(hero, text: game.t('${routine.name}.action'), routine: routine);
    final scene = await narrator.advanceScene(context);
    return _commit(
      context,
      scene.settled(keepFight: false),
      before: context.world,
      playerAction: game.t('${routine.name}.label'),
      prepare: (w) => SurvivalRules.spend(w, routine),
    );
  }

  /// The hero leaves for the neighbouring place [to]. The first scene of the
  /// journey is already on the road.
  Future<StoryStep> travel(StoryHero hero, WorldRegion to) => _decided(
        hero,
        (w) => TravelRules.setOff(w, to),
        action: GameText(hero.languageCode)
            .t('travel.action')
            .replaceFirst('{place}', GameText(hero.languageCode).regionName(to)),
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
      action: GameText(hero.languageCode)
          .t(furnaceTextKey('furnaceAction', decision.fate, decision.keeper))
          .replaceFirst('{name}', GameText(hero.languageCode).legendaryBossName(decision.bossId)),
      decision: decision,
    );
  }

  // --- Bosses of the campaign ------------------------------------------------

  static bool _isOpen(WorldState world, StoryLead lead) =>
      CampaignRules.openLeads(world).any((l) => l.id == lead.id);

  /// A hunt starts at once; anything else is decided by a roll.
  Future<StoryStep> _followLead(
    StoryHero hero,
    StoryNarrationContext context,
    StoryLead lead,
    String label,
  ) async {
    final game = GameText(hero.languageCode);
    final action = game.leadAction(lead.id);
    if (lead.isHunt) {
      return _fightScene(
        hero,
        lead.beast!.opponentId,
        told: game.leadTruth(lead.id),
        action: action,
      );
    }
    final difficulty = CampaignRules.difficultyOf(context.world, lead);
    return _needsCheck(
      // Nothing gets in the way of what the hero is after.
      context.copyWith(lead: lead, twist: noTwist),
      StorySkillCheckSpec(
        attribute: lead.attribute,
        difficulty: difficulty,
        difficultyClass: StoryEngine.computeDifficultyClass(hero.level, difficulty),
        intent: lead.intent,
        reason: game.leadLabel(lead.id),
      ),
      label,
    );
  }

  /// A scene written by the game that ends in a fight against [opponentId].
  Future<StoryTurn> _fightScene(
    StoryHero hero,
    String opponentId, {
    required String told,
    required String action,
    bool isWarned = false,
    WorldState Function(WorldState)? prepare,
  }) async {
    final context = await _context(hero, prepare: prepare);
    return _commit(
      context,
      StorySceneResponse(
        narration: told,
        locationName: GameText(hero.languageCode).regionName(context.world.currentRegion),
        triggerType: StoryTriggerType.combatTrigger,
        combatTrigger: StoryCombatSpec(
          tier: StoryCombatTier.legendary,
          opponentId: opponentId,
          reason: action,
          isWarned: isWarned,
        ),
        choices: const [],
        isAuthored: true,
      ),
      before: context.world,
      playerAction: action,
      prepare: prepare,
    );
  }

  /// Prepares for [bossId]. The scene stays, with other actions to follow.
  Future<StoryStep> chooseTarget(StoryHero hero, String bossId) async {
    final now = _clock();
    final saved = await world.loadScene();
    var scene = saved == null ? null : StorySceneResponse.fromSaved(saved);
    final next = await world.update((w) {
      final chosen = CampaignRules.chooseTarget(w, bossId, now: now);
      if (scene == null || identical(chosen, w)) return chosen;
      final offered = _withCampaign(scene!, chosen, hero.languageCode);
      scene = offered.scene;
      return offered.world;
    }, now: now);
    if (scene == null) return resume(hero);
    await world.saveScene(scene!.toSaved(saved!['weekKey'] as String), now: now);
    return StoryTurn(scene: scene!, world: next);
  }

  /// Takes [relic] to the next boss fight, or none.
  Future<void> carry(Relic? relic) =>
      world.update((w) => CampaignRules.carry(w, relic), now: _clock());

  /// Faces [bossId] in one of the ways open now.
  Future<StoryStep> confront(StoryHero hero, String bossId, VictoryWay way) async {
    final state = await world.load(now: _clock());
    if (!CampaignRules.openWays(state, bossId).contains(way)) return resume(hero);
    final game = GameText(hero.languageCode);
    final action = _named(game, 'confront.${way.name}.action', bossId);
    switch (way) {
      case VictoryWay.fight:
        return _fightScene(hero, bossId, told: game.t('confront.$bossId'), action: action);
      case VictoryWay.parley:
        final difficulty = CampaignRules.parleyDifficulty(state, bossId);
        final context = await _context(hero, text: action);
        return _needsCheck(
          context.copyWith(parleyWith: bossId),
          StorySkillCheckSpec(
            attribute: Attribute.charisma,
            difficulty: difficulty,
            difficultyClass: StoryEngine.computeDifficultyClass(hero.level, difficulty),
            intent: CheckIntent.persuade,
            reason: action,
          ),
          action,
        );
      case VictoryWay.reunion:
        return _decided(
          hero,
          (w) => CampaignRules.win(w, bossId, VictoryWay.reunion),
          action: action,
          truth: game.t('confront.$bossId.reunion'),
        );
      case VictoryWay.dice:
        final context = await _context(hero);
        return _commit(
          context,
          StorySceneResponse(
            narration: game.t('confront.dice.told'),
            locationName: game.regionName(state.currentRegion),
            place: ScenePlaces.lairs[bossId],
            triggerType: StoryTriggerType.narrative,
            choices: const [],
            isAuthored: true,
          ),
          before: context.world,
          playerAction: action,
          prepare: (w) => CampaignRules.sitAtTable(w, bossId, _random),
        );
    }
  }

  /// Saves the game of dice as it stands.
  Future<void> keepTable(String bossId, DiceMatch match) =>
      world.update((w) => CampaignRules.keepTable(w, bossId, match), now: _clock());

  /// Tells how a finished game of dice ended.
  Future<StoryStep> resolveTable(StoryHero hero, OpenTable table) {
    final game = GameText(hero.languageCode);
    final isWon = table.match.status == DiceMatchStatus.won;
    return _decided(
      hero,
      (w) => isWon
          ? CampaignRules.win(w, table.bossId, VictoryWay.dice)
          : CampaignRules.loseDice(w, table.bossId),
      action: _named(game, 'confront.dice.action', table.bossId),
      truth: game.t(isWon ? 'confront.dice.won' : 'confront.dice.lost'),
    );
  }

  /// Leaves the dice and fights. He was waiting for it.
  Future<StoryStep> flipTable(StoryHero hero, String bossId) {
    final game = GameText(hero.languageCode);
    return _fightScene(
      hero,
      bossId,
      told: game.t('confront.dice.flip'),
      action: _named(game, 'confront.fight.action', bossId),
      isWarned: true,
      prepare: CampaignRules.leaveTable,
    );
  }

  /// Decides for good what becomes of the boss that fell.
  Future<StoryStep> decideDestiny(StoryHero hero, BossDestiny destiny) async {
    final pending = (await world.load(now: _clock())).campaign.pending;
    if (pending == null) return resume(hero);
    final game = GameText(hero.languageCode);
    final action = _named(game, 'destiny.${destiny.name}.action', pending.bossId);
    return _decided(
      hero,
      (w) => CampaignRules.decideDestiny(w, destiny, now: _clock(), note: action),
      action: action,
      truth: game.t('destiny.${pending.bossId}.${destiny.name}'),
    );
  }

  Future<StoryStep> decideBook(StoryHero hero, BookFate fate) {
    final game = GameText(hero.languageCode);
    final action = game.t('book.${fate.name}.action');
    return _decided(
      hero,
      (w) => CampaignRules.decideBook(w, fate, now: _clock(), note: action),
      action: action,
      truth: game.t('book.${fate.name}.told'),
    );
  }

  static String _named(GameText game, String key, String bossId) =>
      game.t(key).replaceAll('{name}', game.bossShortName(bossId));

  /// Puts the leads of the campaign, and the door of a boss the hero is ready
  /// for, among the actions of [scene]. Also counts what was offered.
  ({StorySceneResponse scene, WorldState world}) _withCampaign(
    StorySceneResponse scene,
    WorldState world,
    String languageCode,
  ) {
    final others = [
      for (final c in scene.choices)
        if (c.leadId == null && c.bossId == null && c.id != restChoiceId) c,
    ];
    final c = world.campaign;
    // An event, a fight or a decision comes first.
    if (scene.event != null ||
        scene.pendingFight != null ||
        c.table != null ||
        c.pending != null ||
        c.isBookPending) {
      return (scene: scene.withChoices(others), world: world);
    }
    final game = GameText(languageCode);
    final leads = CampaignRules.offeredLeads(world);
    final target = c.target;
    final isReady = target != null && CampaignRules.openWays(world, target).isNotEmpty;
    final campaign = [
      if (isReady)
        StoryChoiceOption(
          id: 'confront',
          label: _named(game, 'confront.open', target),
          actionPrompt: '',
          triggerType: StoryTriggerType.narrative,
          bossId: target,
        ),
      for (final l in leads)
        StoryChoiceOption(
          id: 'lead_${l.id}',
          label: game.leadLabel(l.id),
          actionPrompt: game.leadAction(l.id),
          triggerType: l.isHunt ? StoryTriggerType.combatTrigger : StoryTriggerType.skillCheck,
          attribute: l.isHunt ? null : l.attribute,
          difficulty: l.isHunt ? null : CampaignRules.difficultyOf(world, l),
          intent: l.intent,
          leadId: l.id,
        ),
    ];
    // Room for what the narrator offers, without a wall of buttons.
    final room = math.max(2, 5 - campaign.length);
    return (
      scene: scene.withChoices([
        ...campaign,
        ...others.take(room),
        if (SurvivalRules.canSleep(world))
          StoryChoiceOption(
            id: restChoiceId,
            label: game.t('sleep.label'),
            actionPrompt: game.t('sleep.action'),
            triggerType: StoryTriggerType.narrative,
          ),
      ]),
      world: CampaignRules.recordOffers(world, leads),
    );
  }

  /// A turn whose result the engine already knows: [change] is applied first
  /// and the narrator only tells it.
  Future<StoryStep> _decided(
    StoryHero hero,
    WorldState Function(WorldState) change, {
    required String action,
    FurnaceDecision? decision,
    String? truth,
    bool hasTwist = false,
  }) async {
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
      truth: truth,
      hasTwist: hasTwist,
    );
    final scene = await narrator.advanceScene(context);
    if (scene.aiRefused) return const StoryRefused();
    return _commit(
      context,
      scene.settled(keepFight: decision == null && truth == null),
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
    List<ProposedNpc> people = const [],
  }) =>
      StoryCheckNeeded(
        context: context,
        check: check,
        modifier: WorldEngine.modifierFor(context.world, check.intent),
        label: label,
        lead: lead,
        people: people,
      );

  /// Tells what came out of the roll.
  Future<StoryTurn> resolveCheck(
    StoryCheckNeeded step,
    StoryCheckResult result, {
    required bool usedInspiration,
  }) async {
    final game = GameText(step.context.languageCode);
    final lead = step.context.lead;
    final bossId = step.context.parleyWith;
    final isSuccess = result.grade.isSuccess;
    if (bossId != null && !isSuccess) return _parleyFailed(step, bossId);

    // A lead has its own way of failing. For anything else the engine draws
    // what it may cost, and nothing else gets in the way.
    final setbacks = isSuccess || lead != null
        ? null
        : SetbackRules.plan(
            step.context.world,
            intent: step.check.intent,
            grade: result.grade,
            risksFight: step.check.risksFight,
            random: _random,
          );

    // What a lead or a boss reveals was written by the game.
    final context = step.context.copyWith(
      // Whoever was seen before the roll is already somebody.
      world: WorldEngine.applyProposal(
        step.context.world,
        WorldProposal(npcs: step.people),
        now: _clock(),
      ),
      setbacks: setbacks,
      twist: setbacks == null ? null : noTwist,
      truth: !isSuccess
          ? null
          : lead != null
              ? game.leadTruth(lead.id)
              : bossId != null
                  ? game.t('confront.$bossId.parley')
                  : null,
    );
    final scene = await narrator.narrateSkillCheckOutcome(
      context: context,
      check: step.check,
      result: result,
      usedInspirationReroll: usedInspiration,
    );
    final cast = lead?.person == null ? null : CastMember.byId(CastMember.idOf(lead!.person!));
    return _commit(
      context,
      // A roll only leads to a fight if the act was violent, or if somebody
      // was already coming for the hero.
      scene.settled(
        keepFight: lead == null &&
            bossId == null &&
            (setbacks?.mayFight ?? context.twist.events.isNotEmpty),
      ).withWorld(scene.world.withPeople(step.people)),
      before: step.context.world,
      playerAction: step.label,
      grade: result.grade,
      result: lead != null || bossId != null
          ? null
          : WorldLorePrompt.checkLine(step.check, result, usedInspiration: usedInspiration),
      prepare: lead != null
          ? (w) => CampaignRules.resolveLead(
                w,
                lead,
                result.grade,
                now: _clock(),
                personName: cast == null ? '' : game.castName(cast),
              )
          : bossId != null
              ? (w) => CampaignRules.win(w, bossId, VictoryWay.parley)
              : null,
    );
  }

  /// Words were not enough: he attacks.
  Future<StoryTurn> _parleyFailed(StoryCheckNeeded step, String bossId) async {
    final game = GameText(step.context.languageCode);
    return _commit(
      step.context,
      StorySceneResponse(
        narration: _named(game, 'confront.parley.failed', bossId),
        locationName: game.regionName(step.context.world.currentRegion),
        triggerType: StoryTriggerType.combatTrigger,
        combatTrigger: StoryCombatSpec(
          tier: StoryCombatTier.legendary,
          opponentId: bossId,
          reason: step.label,
        ),
        choices: const [],
        isAuthored: true,
      ),
      before: step.context.world,
      playerAction: step.label,
    );
  }

  /// Starts the fight of [spec] with the hero as the story sees them.
  Future<CombatEncounter> startFight(
    StoryHero hero,
    StoryCombatSpec spec, {
    int availableInspiration = 0,
  }) async {
    final state = await world.load(now: _clock());
    final fighter = hero.statsIn(state);
    final health = SurvivalRules.strength(state).health;
    return CampaignCatalog.boss(spec.opponentId) == null
        ? StoryEngine.startStoryCombat(
            hero: fighter,
            spec: spec,
            heroHealth: health,
            availableInspiration: availableInspiration,
          )
        : CampaignRules.startFight(
            state,
            spec.opponentId,
            fighter,
            heroHealth: health,
            availableInspiration: availableInspiration,
            isWarned: spec.isWarned,
            random: _random,
          );
  }

  /// Applies a finished [fight] to the world and tells its aftermath.
  Future<StoryTurn> resolveFight(
    StoryHero hero,
    StoryCombatSpec spec,
    CombatEncounter fight,
  ) async {
    final id = fight.opponent.id;
    final isBoss = CampaignCatalog.boss(id) != null;
    final now = _clock();
    late final WorldState before;
    await world.update((w) {
      before = w;
      var next = switch (fight.status) {
        CombatStatus.victory when isBoss => CampaignRules.win(w, id, VictoryWay.fight),
        CombatStatus.retreat when isBoss => CampaignRules.retreat(w, id),
        CombatStatus.defeat when isBoss => CampaignRules.lose(w, id),
        CombatStatus.victory => switch (LegendaryBeast.byOpponentId(id)) {
            final beast? => CampaignRules.beastFell(w, beast),
            null => w,
          },
        _ => w,
      };
      if (fight.status == CombatStatus.defeat) {
        next = WorldEngine.wound(
          next,
          attribute: WorldEngine.woundedBy(fight),
          cause: id,
          now: now,
        );
      }
      return SurvivalRules.loot(
        FatigueRules.afterFight(next, fight, now: now),
        fight,
        spec.tier,
      );
    }, now: now);

    // The narrator is told about the world the fight left behind.
    final game = GameText(hero.languageCode);
    final context = await _context(
      hero,
      truth: isBoss
          ? _named(
              game,
              switch (fight.status) {
                CombatStatus.victory => 'confront.won',
                CombatStatus.retreat => 'confront.retreat',
                _ => 'confront.lost',
              },
              id,
            )
          : null,
    );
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
      isAfterFight: true,
    );
  }

  /// The hero beat [fight] and decides what becomes of who lost. The narrator
  /// tells the act and how the people around take it.
  Future<StoryStep> decideFate(
    StoryHero hero,
    StoryCombatSpec spec,
    CombatEncounter fight,
    FateDecision decision,
  ) async {
    final game = GameText(hero.languageCode);
    final isWritten = decision.fate == VictoryFate.other;
    final action = isWritten
        ? decision.text
        : game.fateAction(decision.fate, game.arenaNpcName(fight.opponent.id));
    final now = _clock();
    WorldState settle(WorldState w) =>
        SurvivalRules.loot(FatigueRules.afterFight(w, fight, now: now), fight, spec.tier);
    final before = await world.load(now: now);
    final context = await _context(
      hero,
      text: isWritten ? action : null,
      fate: decision,
      prepare: settle,
    );
    final scene = await narrator.narrateCombatOutcome(
      context: context,
      combat: spec,
      finishedEncounter: fight,
    );
    // Nothing happened: the player may write something else.
    if (scene.aiRefused && isWritten) return const StoryRefused();
    final settled = scene.settled(keepFight: false);
    return _commit(
      context,
      // What a button does is a rule of the game, whatever the narrator reports.
      isWritten
          ? settled
          : settled.withWorld(
              decision.fate.deed == null
                  ? settled.world.withoutDeeds()
                  : settled.world.withDeed(decision.fate.deed!, note: action),
            ),
      before: before,
      playerAction: action,
      prepare: settle,
      isAfterFight: true,
    );
  }

  Future<StoryNarrationContext> _context(
    StoryHero hero, {
    String? text,
    FateDecision? fate,
    StoryChoiceOption? choice,
    WorldState Function(WorldState)? prepare,
    FurnaceDecision? decision,
    String? truth,
    bool hasTwist = false,
    StoryRoutine? routine,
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
    final planned = hasTwist ? WorldEngine.planTwist(state, _random) : noTwist;
    // One surprise per scene, and none while the hero follows a lead. A rumour
    // goes before a clue: the clue waits, and rumours come far apart.
    final rumor = hasTwist && choice?.leadId == null && planned.events.isEmpty
        ? CampaignRules.dueRumor(state)
        : null;
    return StoryNarrationContext(
      languageCode: hero.languageCode,
      heroProfile: hero.profile,
      heroLevel: hero.level,
      effectiveClass: hero.characterClass,
      heroStats: hero.statsIn(state),
      arc: arc,
      habits: habits,
      world: state,
      twist: rumor == null ? planned : noTwist,
      decision: decision,
      truth: truth,
      fate: fate,
      routine: routine,
      rumor: rumor,
      offered: CampaignRules.offeredLeads(state),
      intensity: intensity,
      previousNarration: saved?['narration'] as String?,
      playerInput: text,
      selectedChoice: choice,
    );
  }

  /// What gives away the leads offered in [scene], unless the AI was already
  /// asked to show it.
  List<String> _signs(
    StoryNarrationContext context,
    StorySceneResponse scene,
    WorldState world,
  ) {
    final c = world.campaign;
    if (scene.event != null ||
        scene.pendingFight != null ||
        scene.isAuthored ||
        c.table != null ||
        c.pending != null ||
        c.isBookPending) {
      return const [];
    }
    final asked = scene.isAiGenerated
        ? {
            for (final l in context.offered)
              if (CampaignRules.showsSign(context.world, l)) l.id,
          }
        : const <String>{};
    final game = GameText(context.languageCode);
    return [
      for (final l in CampaignRules.offeredLeads(world))
        if (CampaignRules.showsSign(world, l) && !asked.contains(l.id)) game.leadSign(l.id),
    ].take(1).toList();
  }

  /// Scenery of [scene], now that the [world] already moved.
  ScenePlace _placeOf(
    StoryNarrationContext context,
    StorySceneResponse scene,
    WorldState world,
    ScenePlace? previous,
  ) {
    final region = world.currentRegion;
    final trip = world.trip;
    final lead = CampaignCatalog.lead(context.selectedChoice?.leadId ?? scene.leadId);
    // Only the boss they are at the door of, or already in front of.
    final lair = ScenePlaces.lairs[scene.combatTrigger?.opponentId];
    return ScenePlaces.resolve(
      region: region,
      exact: (scene.isAuthored ? scene.place : null) ??
          lair ??
          (trip == null && lead?.region == region ? lead?.place : null),
      told: scene.place,
      named: GameText(context.languageCode).placeNamed(scene.locationName, region),
      before: previous,
      setting: scene.world.setting,
      isTravelling: trip != null,
      road: trip == null ? null : WorldMap.between(region, trip.to)?.kind,
    );
  }

  /// What the hours of [scene] do to the hero: a meal, a night of sleep or
  /// just time going by. A turn told again already took its time.
  static WorldState _passTime(
    WorldState world,
    StorySceneResponse scene, {
    required bool isLong,
    required bool isCounted,
  }) {
    final next = scene.world.hasEaten ? SurvivalRules.dine(world) : world;
    if (scene.isRested && SurvivalRules.canSleep(next)) return SurvivalRules.sleep(next);
    return isLong || isCounted ? SurvivalRules.pass(next, isLong: isLong) : next;
  }

  /// Saves the scene and applies what it changed. Without a [playerAction]
  /// (opening scenes) it stays out of the Chronicle. [grade] and [result] are
  /// those of the roll that led here, if any. [isRetry] tells again a turn
  /// that was already played offline.
  Future<StoryTurn> _commit(
    StoryNarrationContext context,
    StorySceneResponse scene, {
    required WorldState before,
    String? playerAction,
    WorldState Function(WorldState)? prepare,
    CheckGrade? grade,
    String? result,
    bool isRetry = false,
    bool isAfterFight = false,
  }) async {
    final now = _clock();
    // Only the AI was told about them; offline they keep waiting.
    final told = scene.isAiGenerated
        ? [for (final d in WorldBriefing.of(context.world).due) d.seed.id]
        : const <String>[];
    final burned = context.world.burnedNews;
    // The deeds of a written scene are written too.
    final proposal = context.truth == null ? scene.world : scene.world.withoutDeeds();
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
      next = WorldEngine.applyProposal(next, proposal, now: now);
      if (scene.setback case final setback? when grade != null && scene.pendingFight == null) {
        next = SetbackRules.apply(
          next,
          setback,
          grade: grade,
          now: now,
          npcId: scene.setbackNpcId,
        );
      }
      // The hours of a routine, and what it gave, were settled before.
      if (context.routine != StoryRoutine.sleep) {
        next = _passTime(
          next,
          scene,
          isLong: context.routine != null || scene.world.isLong,
          isCounted: playerAction != null && !isRetry,
        );
      }
      if (context.routine == null) {
        next = SurvivalRules.exchange(
          next,
          scene.world.goods,
          canGain: !isAfterFight && (grade?.isSuccess ?? true),
          isRolled: grade != null,
        );
      }
      if (context.rumor case final rumor? when scene.isRumorTold) {
        next = CampaignRules.hear(next, rumor);
      }
      final signs = _signs(context, scene, next);
      final offered = _withCampaign(scene, next, context.languageCode);
      scene = signs.isEmpty
          ? offered.scene
          : offered.scene.withNarration([offered.scene.narration, ...signs].join('\n\n'));
      return offered.world;
    }, now: now);
    final previous = await world.loadScene();
    // The AI failed: keep what is needed to ask for this turn again.
    final asked = context.playerInput ?? context.selectedChoice?.actionPrompt;
    if (scene.fallbackReason != null &&
        asked != null &&
        context.truth == null &&
        context.lead == null &&
        context.fate == null &&
        context.decision == null &&
        context.routine == null) {
      final last = previous == null ? null : StorySceneResponse.fromSaved(previous);
      scene = scene.withRetry((
        // Never from an offline scene, which has little to do with the story.
        before: last?.retry?.before ?? last?.narration ?? '',
        action: asked,
        result: switch (scene.setback) {
          final setback? when result != null => result + WorldLorePrompt.settledSetback(setback),
          _ => result,
        },
      ));
    }
    scene = scene.at(_placeOf(context, scene, after, ScenePlace.tryParse(previous?['place'] as String?)));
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
