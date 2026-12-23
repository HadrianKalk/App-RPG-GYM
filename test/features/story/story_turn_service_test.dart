import 'dart:math';

import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/hero_profile.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_furnaces.dart';
import 'package:app/core/game/world/world_proposal.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/world/world_travel.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:app/features/story/application/story_turn_service.dart';
import 'package:app/features/story/domain/story_narrator.dart';
import 'package:app/features/story/domain/story_opening.dart';
import 'package:app/features/story/domain/template_story_narrator.dart';
import 'package:app/features/story/domain/world_lore_prompt.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late StoryRepository story;
  late WorldRepository world;
  late _ScriptedNarrator narrator;
  late DateTime now;
  late StoryTurnService turns;

  final hero = StoryHero(
    profile: HeroProfile(
      name: 'Kaelen',
      form: HeroForm.masculine,
      origin: HeroOrigin.scholar,
      createdAt: DateTime(2026),
    ),
    level: 5,
    characterClass: CharacterClass.paladin,
    scores: {for (final a in Attribute.values) a: 12},
    languageCode: 'pt',
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    story = StoryRepository(db);
    world = WorldRepository(db, story);
    narrator = _ScriptedNarrator();
    now = DateTime(2026, 11, 17, 10);
    turns = StoryTurnService(
      story: story,
      world: world,
      narrator: narrator,
      clock: () => now,
      random: Random(1),
    );
  });
  tearDown(() => db.close());

  const cruelty = WorldProposal(
    npcs: [ProposedNpc(id: 'mira', name: 'Mira', temper: NpcTemper.stern)],
    deeds: [ProposedDeed(kind: DeedKind.tortured, targetId: 'mira', note: 'Quebrou os dedos dela')],
  );

  test('a free action changes the world only after the roll', () async {
    narrator.next = _scene(check: true, world: cruelty);
    final step = await turns.act(hero, text: 'Torturo Mira') as StoryCheckNeeded;
    expect((await world.load(now: now)).deeds, isEmpty);
    expect(await db.select(db.storyChapters).get(), isEmpty);
    expect(step.check.intent, CheckIntent.intimidate);

    narrator.next = _scene(world: cruelty);
    final turn = await turns.resolveCheck(step, _result, usedInspiration: false);
    expect(turn.world.deeds.single.kind, DeedKind.tortured);
    expect(turn.world.npcs['mira']!.trust, isNegative);
    expect(turn.changes.whereType<NpcMoodChanged>().single.npc.id, 'mira');
    expect(await db.select(db.storyChapters).get(), hasLength(1));
    // The outcome was told knowing what led to the roll.
    expect(narrator.last!.previousNarration, contains('cena'));
  });

  test('a refused action leaves no trace', () async {
    narrator.next = _scene(world: cruelty).asRefused();
    expect(await turns.act(hero, text: 'x'), isA<StoryRefused>());
    final after = await world.load(now: now);
    expect(after.deeds, isEmpty);
    expect(after.sceneCount, 0);
    expect(await world.loadScene(), isNull);
  });

  test('a choice with a check rolls before the narrator is asked', () async {
    final step = await turns.act(
      hero,
      choice: const StoryChoiceOption(
        id: 'c',
        label: 'Ameaçar',
        actionPrompt: 'Ameaço',
        triggerType: StoryTriggerType.skillCheck,
        attribute: Attribute.charisma,
        intent: CheckIntent.intimidate,
      ),
    );
    expect(step, isA<StoryCheckNeeded>());
    expect(narrator.last, isNull);
  });

  test('the player resumes the same scene, with its pending fight', () async {
    narrator.next = _scene(fight: true);
    await turns.act(hero, text: 'Ataco');
    narrator.last = null;

    final resumed = await turns.resume(hero);
    expect(resumed.scene.narration, 'cena');
    expect(resumed.scene.pendingFight?.opponentId, 'npc_ash_recruit');
    expect(narrator.last, isNull);

    // A new week brings a new scene that follows from the old one.
    now = now.add(const Duration(days: 7));
    narrator.next = _scene();
    await turns.resume(hero);
    expect(narrator.last!.previousNarration, 'cena');
  });

  test('the campaign starts with the written opening, without the narrator', () async {
    final turn = await turns.resume(hero);
    expect(narrator.last, isNull);
    expect(turn.scene.isAuthored, isTrue);
    expect(turn.scene.narration, contains('Pena Quebrada'));
    expect(turn.scene.narration, isNot(contains('{')));
    expect(turn.world.currentRegion, WorldRegion.brokenQuill);
    expect(turn.world.npcs.keys, ['celeste']);
    expect((await turns.resume(hero)).scene.isAuthored, isTrue);

    // The first answer of the narrator follows from it.
    await turns.act(hero, text: 'Olho em volta');
    expect(narrator.last!.previousNarration, contains('Celeste'));
  });

  test('every origin begins in its own town, with the oath in it', () async {
    final towns = <WorldRegion>{};
    for (final origin in HeroOrigin.values) {
      for (final language in ['pt', 'en']) {
        final profile = HeroProfile(
          name: 'Kaelen',
          form: HeroForm.neutral,
          origin: origin,
          createdAt: DateTime(2026),
          oath: 'Pela minha irmã',
          customOriginName: 'Mercenário',
        );
        final town = StoryOpening.townOf(profile, const WorldState());
        final scene = StoryOpening.scene(profile, language, town);
        expect(town.isTown, isTrue);
        expect(scene.narration, contains('“Pela minha irmã”'));
        expect(scene.narration, isNot(contains('{')));
        expect(scene.choices, hasLength(4));
        if (origin != HeroOrigin.custom) towns.add(town);
      }
    }
    expect(towns, hasLength(6));
  });

  test('a custom origin begins in the town chosen at creation', () async {
    await world.update((w) => TravelRules.startAt(w, WorldRegion.highCrest), now: now);
    final custom = StoryHero(
      profile: HeroProfile(
        name: 'Kaelen',
        form: HeroForm.masculine,
        origin: HeroOrigin.custom,
        customOriginName: 'Mercenário Negro',
        createdAt: DateTime(2026),
      ),
      level: 1,
      characterClass: CharacterClass.paladin,
      scores: hero.scores,
      languageCode: 'pt',
    );
    final turn = await turns.resume(custom);
    expect(turn.world.currentRegion, WorldRegion.highCrest);
    expect(turn.scene.narration, contains('Em Alto Brasão'));
    expect(turn.scene.narration, contains('“Mercenário Negro”'));
  });

  test('a journey spends its scenes on the road before arriving', () async {
    await world.update((w) => TravelRules.place(w, WorldRegion.slagBridge), now: now);
    // Two scenes of road between the Bridge and the Sanctum.
    var turn = await turns.travel(hero, WorldRegion.runedSanctum) as StoryTurn;
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('### ON THE ROAD'));
    expect(narrator.last!.world.setting, SceneSetting.road);
    expect((turn.world.currentRegion, turn.world.trip!.scenesLeft), (WorldRegion.slagBridge, 1));
    turn = await turns.act(hero, text: 'Sigo') as StoryTurn;
    expect(turn.world.trip!.arrivesNext, isTrue);
    turn = await turns.act(hero, text: 'Sigo') as StoryTurn;
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('### ARRIVAL'));
    expect((turn.world.currentRegion, turn.world.trip), (WorldRegion.runedSanctum, null));
    expect(turn.changes.whereType<HeroArrived>().single.region, WorldRegion.runedSanctum);
  });

  test('the narrator can start a journey, but never skip the road', () async {
    await world.update((w) => TravelRules.place(w, WorldRegion.slagBridge), now: now);
    narrator.next = _scene(world: const WorldProposal(travelTo: WorldRegion.sunkenCrypt));
    var turn = await turns.act(hero, text: 'Vou para a Cripta') as StoryTurn;
    expect(turn.world.trip, isNull);
    narrator.next = _scene(world: const WorldProposal(travelTo: WorldRegion.runedSanctum));
    turn = await turns.act(hero, text: 'Vou para o Santuário') as StoryTurn;
    expect(turn.world.currentRegion, WorldRegion.slagBridge);
    expect(turn.world.trip!.scenesLeft, 1);
  });

  test('a refused journey or decision changes nothing', () async {
    await world.update((w) => FurnaceRules.offer(w, 'boss_gonnir'), now: now);
    narrator.next = _scene().asRefused();
    expect(await turns.travel(hero, WorldRegion.lastKindling), isA<StoryRefused>());
    const decision = (bossId: 'boss_gonnir', fate: FurnaceFate.ownEmber, keeper: null);
    expect(await turns.decideFurnace(hero, decision), isA<StoryRefused>());
    final after = await world.load(now: now);
    expect((after.trip, after.pendingFurnaces.length), (null, 1));
  });

  test('a Furnace lit with the own Ember costs health and is told as done', () async {
    final full = (await turns.fightStats(hero)).maxHp;
    await world.update((w) => FurnaceRules.offer(w, 'boss_gonnir'), now: now);
    const decision = (bossId: 'boss_gonnir', fate: FurnaceFate.ownEmber, keeper: null);
    final turn = await turns.decideFurnace(hero, decision) as StoryTurn;
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('### GAME RESULT (final)\nThe hero tore a piece'));
    // Whoever has no clue yet must not learn what the others burn.
    expect(prompt, isNot(contains('victim')));
    expect(turn.changes.whereType<FurnaceChanged>().single.furnace.isOwn, isTrue);
    expect((await turns.fightStats(hero)).maxHp, (full * .95).round());
  });

  test('a Furnace that went out is told once', () async {
    await world.update((w) {
      w = FurnaceRules.offer(w, 'boss_gonnir');
      return FurnaceRules.decide(w, 'boss_gonnir', FurnaceFate.ownEmber, now: now);
    }, now: now);
    // The week it was lit does not count; the next two pass without training.
    now = now.add(const Duration(days: 21));
    final turn = await turns.act(hero, text: 'Olho em volta') as StoryTurn;
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('FURNACE WENT OUT'));
    expect(turn.changes.whereType<FurnaceChanged>().single.furnace.fate, FurnaceFate.burnedOut);
    await turns.act(hero, text: 'Olho de novo');
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), isNot(contains('FURNACE WENT OUT')));
  });

  test('without AI the journey, the Gate and the decision are told too', () async {
    turns = StoryTurnService(
      story: story,
      world: world,
      narrator: const TemplateStoryNarrator(),
      clock: () => now,
    );
    await world.update((w) => TravelRules.place(w, WorldRegion.lastKindling), now: now);
    var turn = await turns.travel(hero, WorldRegion.obsidianGate) as StoryTurn;
    expect(turn.scene.locationName, 'A caminho de Portão de Obsidiana');
    turn = await turns.act(hero, text: 'olho a paisagem') as StoryTurn;
    expect(turn.scene.narration, contains('Bento'));
    expect(turn.world.npcs.keys, containsAll(['ilva', 'bento', 'nara']));
    expect(turn.world.currentRegion, WorldRegion.obsidianGate);

    await world.update((w) => FurnaceRules.offer(w, 'boss_gonnir'), now: now);
    const decision = (bossId: 'boss_gonnir', fate: FurnaceFate.given, keeper: Faction.muteVigil);
    turn = await turns.decideFurnace(hero, decision) as StoryTurn;
    expect(turn.scene.narration, contains('Vigília'));
    expect(turn.world.furnace('boss_gonnir').isLit, isFalse);
  });

  test('the oath reaches the narrator', () async {
    final sworn = StoryHero(
      profile: HeroProfile(
        name: 'Kaelen',
        form: HeroForm.masculine,
        origin: HeroOrigin.scholar,
        createdAt: DateTime(2026),
        oath: 'Pela minha irmã',
      ),
      level: 1,
      characterClass: CharacterClass.paladin,
      scores: hero.scores,
      languageCode: 'pt',
    );
    await turns.act(sworn, text: 'Sigo');
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('Pela minha irmã'));
  });

  test('an event is offered until used, then shown and remembered', () async {
    await world.update(
      (w) => w.copyWith(sceneCount: 7, setting: SceneSetting.tavern, lastClueScene: 7),
      now: now,
    );
    await turns.act(hero, text: 'Peço uma cerveja');
    final offered = narrator.last!.twist.events;
    expect(offered, hasLength(3));
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    for (final e in offered) {
      expect(prompt, contains('`${e.name}`'));
    }
    expect((await world.load(now: now)).recentEvents, isEmpty);

    // With a roll in between, the offer of the turn is kept.
    narrator.next = _scene(check: true);
    final step = await turns.act(hero, text: 'Provoco o bêbado') as StoryCheckNeeded;
    final event = step.context.twist.events.first;
    narrator.next = _scene(event: event);
    final turn = await turns.resolveCheck(step, _result, usedInspiration: false);
    expect(narrator.last!.twist, step.context.twist);
    expect(turn.world.recentEvents, [event]);
    expect((await turns.resume(hero)).scene.event, event);

    // And the hero gets some rest.
    await turns.act(hero, text: 'Respiro');
    expect(narrator.last!.twist, noTwist);
  });

  test('a clue is recorded only when the hero finds it', () async {
    await world.update((w) => w.copyWith(sceneCount: 10), now: now);
    await turns.act(hero, text: 'Procuro o livro');
    expect(narrator.last!.twist.clue, SecretClue.secondBook);
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('A Contagem tem dois livros'));
    // The AI is never told what comes later.
    expect(prompt, isNot(contains('queimam gente')));
    expect((await world.load(now: now)).clues, isEmpty);

    narrator.next = _scene(world: const WorldProposal(isClueFound: true));
    final turn = await turns.act(hero, text: 'Procuro o livro') as StoryTurn;
    expect(turn.changes.whereType<ClueFound>().single.clue, SecretClue.secondBook);
    await turns.act(hero, text: 'Fujo');
    expect(
      WorldLorePrompt.buildTurnPrompt(narrator.last!),
      contains('THE SECRET SO FAR'),
    );
  });

  test('losing a fight wounds the hero, and it counts in the next check', () async {
    const spec = StoryCombatSpec(
      tier: StoryCombatTier.normal,
      opponentId: 'npc_ash_recruit',
      weaknessStacks: 0,
      reason: 'Emboscada',
    );
    var fight = StoryEngine.startStoryCombat(
      hero: await turns.fightStats(hero),
      spec: spec,
      availableInspiration: 0,
    );
    for (var i = 0; i < 200 && fight.status == CombatStatus.ongoing; i++) {
      fight = CombatEngine.executeTurn(fight, CombatAction.basicStrike, forcedD20: 1);
    }
    expect(fight.status, CombatStatus.defeat);

    final hurt = fight.hero.primaryAttackAttribute;
    // Even if the narrator asks for another fight, the aftermath ends it.
    narrator.next = _scene(fight: true);
    final turn = await turns.resolveFight(hero, spec, fight);
    expect(turn.changes.whereType<WoundTaken>().single.attribute, hurt);
    expect(turn.scene.pendingFight, isNull);
    expect(narrator.last!.world.activeWounds, hasLength(1));
    expect((await turns.fightStats(hero)).scores[hurt], 10);
  });

  test('due consequences wait for the AI and return once', () async {
    await world.update(
      (w) => WorldEngine.recordDeed(
        WorldEngine.meetNpc(w, id: 'mira', name: 'Mira', temper: NpcTemper.stern),
        kind: DeedKind.tortured,
        now: now,
        targetId: 'mira',
        note: 'Quebrou os dedos dela',
      ),
      now: now,
    );
    now = now.add(const Duration(days: 7));
    int waiting(WorldState w) => WorldEngine.dueSeeds(w).length;
    for (var i = 0; i < 12 && waiting(await world.load(now: now)) == 0; i++) {
      await world.update(WorldEngine.beginScene, now: now);
    }
    expect(waiting(await world.load(now: now)), 1);

    narrator.next = _scene(isAi: false);
    await turns.act(hero, text: 'Espero');
    expect(waiting(await world.load(now: now)), 1);

    narrator.next = _scene();
    await turns.act(hero, text: 'Espero');
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('RETURNING CONSEQUENCES'));
    expect(prompt, contains('Quebrou os dedos dela'));
    expect(prompt, contains('Mira'));
    expect(waiting(await world.load(now: now)), 0);
  });

  test('the prompt gives the AI words, never the scores of the world', () async {
    narrator.next = _scene(world: cruelty);
    await turns.act(hero, text: 'a');
    narrator.next = _scene();
    await turns.act(hero, text: 'b');
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    final npc = narrator.last!.world.npcs['mira']!;
    expect(prompt, contains('${npc.disposition.name} toward the hero'));
    expect(prompt, isNot(contains('${npc.trust}')));
  });

  test('the bible follows the chosen intensity and lists every catalog', () {
    final grim = WorldLorePrompt.buildSystemPrompt('pt', intensity: StoryIntensity.grim);
    expect(grim, contains('Grim:'));
    expect(grim, isNot(contains('Brutal:')));
    for (final name in [
      for (final v in DeedKind.values) v.name,
      for (final v in WorldRegion.values) v.name,
      for (final v in Faction.values) v.name,
    ]) {
      expect(grim, contains(name));
    }
  });
}

final _result = WorldEngine.resolveCheck(
  hero: CombatStats.fromHero(
    level: 5,
    characterClass: CharacterClass.paladin,
    attributeScores: {for (final a in Attribute.values) a: 12},
  ),
  attribute: Attribute.charisma,
  target: 10,
  rolls: const [15],
);

StorySceneResponse _scene({
  WorldProposal world = const WorldProposal(),
  bool check = false,
  bool fight = false,
  bool isAi = true,
  StoryEventKind? event,
}) =>
    StorySceneResponse(
      narration: 'cena',
      locationName: 'lugar',
      triggerType: check
          ? StoryTriggerType.skillCheck
          : fight
              ? StoryTriggerType.combatTrigger
              : StoryTriggerType.narrative,
      choices: const [],
      world: world,
      isAiGenerated: isAi,
      event: event,
      skillCheck: check
          ? const StorySkillCheckSpec(
              attribute: Attribute.charisma,
              difficulty: StoryCheckDifficulty.medium,
              difficultyClass: 13,
              intent: CheckIntent.intimidate,
              reason: 'risco',
            )
          : null,
      combatTrigger: fight
          ? const StoryCombatSpec(
              tier: StoryCombatTier.normal,
              opponentId: 'npc_ash_recruit',
              weaknessStacks: 0,
              reason: 'briga',
            )
          : null,
    );

/// Answers with [next] and remembers the last context it was given.
class _ScriptedNarrator implements StoryNarrator {
  StorySceneResponse next = _scene();
  StoryNarrationContext? last;

  Future<StorySceneResponse> _answer(StoryNarrationContext context) async {
    last = context;
    return next;
  }

  @override
  Future<StorySceneResponse> advanceScene(StoryNarrationContext context) => _answer(context);

  @override
  Future<StorySceneResponse> narrateSkillCheckOutcome({
    required StoryNarrationContext context,
    required StorySkillCheckSpec check,
    required StoryCheckResult result,
    required bool usedInspirationReroll,
  }) =>
      _answer(context);

  @override
  Future<StorySceneResponse> narrateCombatOutcome({
    required StoryNarrationContext context,
    required StoryCombatSpec combat,
    required CombatEncounter finishedEncounter,
  }) =>
      _answer(context);
}
