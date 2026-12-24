import 'dart:math';

import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/hero_profile.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/campaign/campaign_state.dart';
import 'package:app/core/game/world/aftermath.dart';
import 'package:app/core/game/world/fatigue.dart';
import 'package:app/core/game/world/scene_places.dart';
import 'package:app/core/game/world/setbacks.dart';
import 'package:app/core/game/world/survival.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_furnaces.dart';
import 'package:app/core/game/world/world_proposal.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/world/world_travel.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:app/features/story/application/story_turn_service.dart';
import 'package:app/features/story/domain/story_narrator.dart';
import 'package:app/features/story/domain/story_opening.dart';
import 'package:app/features/story/domain/template_story_narrator.dart';
import 'package:app/features/story/domain/world_lore_prompt.dart';
import 'package:drift/native.dart';
import 'package:app/l10n/game_text.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/scripted_story.dart';

void main() {
  late AppDatabase db;
  late StoryRepository story;
  late WorldRepository world;
  late ScriptedNarrator narrator;
  late DateTime now;
  late StoryTurnService turns;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    story = StoryRepository(db);
    world = WorldRepository(db, story);
    narrator = ScriptedNarrator();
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
    narrator.next = scriptedScene(check: true, world: cruelty);
    final step = await turns.act(storyHero, text: 'Torturo Mira') as StoryCheckNeeded;
    expect((await world.load(now: now)).deeds, isEmpty);
    expect(await db.select(db.storyChapters).get(), isEmpty);
    expect(step.check.intent, CheckIntent.intimidate);

    narrator.next = scriptedScene(world: cruelty);
    final turn = await turns.resolveCheck(step, checkResult, usedInspiration: false);
    expect(turn.world.deeds.single.kind, DeedKind.tortured);
    expect(turn.world.npcs['mira']!.trust, isNegative);
    expect(turn.changes.whereType<NpcMoodChanged>().single.npc.id, 'mira');
    expect(await db.select(db.storyChapters).get(), hasLength(1));
    // The outcome was told knowing what led to the roll.
    expect(narrator.last!.previousNarration, contains('cena'));
  });

  test('a refused action leaves no trace', () async {
    narrator.next = scriptedScene(world: cruelty).asRefused();
    expect(await turns.act(storyHero, text: 'x'), isA<StoryRefused>());
    final after = await world.load(now: now);
    expect(after.deeds, isEmpty);
    expect(after.sceneCount, 0);
    expect(await world.loadScene(), isNull);
  });

  test('a choice with a check rolls before the narrator is asked', () async {
    final step = await turns.act(
      storyHero,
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
    narrator.next = scriptedScene(fight: true);
    await turns.act(storyHero, text: 'Ataco');
    narrator.last = null;

    final resumed = await turns.resume(storyHero);
    expect(resumed.scene.narration, 'cena');
    expect(resumed.scene.pendingFight?.opponentId, 'npc_ash_recruit');
    expect(narrator.last, isNull);

    // A new week brings a new scene that follows from the old one.
    now = now.add(const Duration(days: 7));
    narrator.next = scriptedScene();
    await turns.resume(storyHero);
    expect(narrator.last!.previousNarration, 'cena');
  });

  test('the campaign starts with the written opening, without the narrator', () async {
    final turn = await turns.resume(storyHero);
    expect(narrator.last, isNull);
    expect(turn.scene.isAuthored, isTrue);
    expect(turn.scene.narration, contains('Pena Quebrada'));
    expect(turn.scene.narration, isNot(contains('{')));
    expect(turn.world.currentRegion, WorldRegion.brokenQuill);
    expect(turn.world.npcs.keys, ['celeste']);
    expect((await turns.resume(storyHero)).scene.isAuthored, isTrue);

    // The first answer of the narrator follows from it.
    await turns.act(storyHero, text: 'Olho em volta');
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
      scores: storyHero.scores,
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
    var turn = await turns.travel(storyHero, WorldRegion.runedSanctum) as StoryTurn;
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('### ON THE ROAD'));
    expect(narrator.last!.world.setting, SceneSetting.road);
    expect((turn.world.currentRegion, turn.world.trip!.scenesLeft), (WorldRegion.slagBridge, 1));
    turn = await turns.act(storyHero, text: 'Sigo') as StoryTurn;
    expect(turn.world.trip!.arrivesNext, isTrue);
    turn = await turns.act(storyHero, text: 'Sigo') as StoryTurn;
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('### ARRIVAL'));
    expect((turn.world.currentRegion, turn.world.trip), (WorldRegion.runedSanctum, null));
    expect(turn.changes.whereType<HeroArrived>().single.region, WorldRegion.runedSanctum);
  });

  test('the scenery follows the hero and is saved with the scene', () async {
    var turn = await turns.resume(storyHero);
    expect(turn.scene.place, StoryOpening.starts[storyHero.profile.origin]!.place);

    await world.update((w) => TravelRules.place(w, WorldRegion.slagBridge), now: now);
    narrator.next = scriptedScene().at(ScenePlace.pawnHouse);
    turn = await turns.act(storyHero, text: 'Entro na loja') as StoryTurn;
    expect(turn.scene.place, ScenePlace.pawnHouse);
    expect(ScenePlace.tryParse((await world.loadScene())!['place'] as String?), ScenePlace.pawnHouse);

    // A place of somewhere else is not believed: the hero did not move.
    narrator.next = scriptedScene().at(ScenePlace.bertaInn);
    turn = await turns.act(storyHero, text: 'Olho em volta') as StoryTurn;
    expect(turn.scene.place, ScenePlace.pawnHouse);

    turn = await turns.travel(storyHero, WorldRegion.runedSanctum) as StoryTurn;
    expect(turn.scene.place!.region, isNull);
    turn = await turns.act(storyHero, text: 'Sigo') as StoryTurn;
    turn = await turns.act(storyHero, text: 'Sigo') as StoryTurn;
    expect(turn.scene.place!.region, WorldRegion.runedSanctum);
  });

  test('the prompt only offers scenery that exists there', () async {
    await world.update((w) => TravelRules.place(w, WorldRegion.slagBridge), now: now);
    await turns.act(storyHero, text: 'Olho em volta');
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('`pawnHouse`'));
    expect(prompt, contains('`cave`'));
    expect(prompt, isNot(contains('`bertaInn`')));
  });

  test('the narrator can start a journey, but never skip the road', () async {
    await world.update((w) => TravelRules.place(w, WorldRegion.slagBridge), now: now);
    narrator.next = scriptedScene(world: const WorldProposal(travelTo: WorldRegion.sunkenCrypt));
    var turn = await turns.act(storyHero, text: 'Vou para a Cripta') as StoryTurn;
    expect(turn.world.trip, isNull);
    narrator.next = scriptedScene(world: const WorldProposal(travelTo: WorldRegion.runedSanctum));
    turn = await turns.act(storyHero, text: 'Vou para o Santuário') as StoryTurn;
    expect(turn.world.currentRegion, WorldRegion.slagBridge);
    expect(turn.world.trip!.scenesLeft, 1);
  });

  test('a refused journey or decision changes nothing', () async {
    await world.update((w) => FurnaceRules.offer(w, 'boss_gonnir'), now: now);
    narrator.next = scriptedScene().asRefused();
    expect(await turns.travel(storyHero, WorldRegion.lastKindling), isA<StoryRefused>());
    const decision = (bossId: 'boss_gonnir', fate: FurnaceFate.ownEmber, keeper: null);
    expect(await turns.decideFurnace(storyHero, decision), isA<StoryRefused>());
    final after = await world.load(now: now);
    expect((after.trip, after.pendingFurnaces.length), (null, 1));
  });

  test('a Furnace lit with the own Ember costs health and is told as done', () async {
    final full = storyHero.statsIn(await world.load(now: now)).maxHp;
    await world.update((w) => FurnaceRules.offer(w, 'boss_gonnir'), now: now);
    const decision = (bossId: 'boss_gonnir', fate: FurnaceFate.ownEmber, keeper: null);
    final turn = await turns.decideFurnace(storyHero, decision) as StoryTurn;
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('### GAME RESULT (final)\nThe hero tore a piece'));
    // Whoever has no clue yet must not learn what the others burn.
    expect(prompt, isNot(contains('victim')));
    expect(turn.changes.whereType<FurnaceChanged>().single.furnace.isOwn, isTrue);
    expect(storyHero.statsIn(await world.load(now: now)).maxHp, (full * .95).round());
  });

  test('a Furnace that went out is told once', () async {
    await world.update((w) {
      w = FurnaceRules.offer(w, 'boss_gonnir');
      return FurnaceRules.decide(w, 'boss_gonnir', FurnaceFate.ownEmber, now: now);
    }, now: now);
    // The week it was lit does not count; the next two pass without training.
    now = now.add(const Duration(days: 21));
    final turn = await turns.act(storyHero, text: 'Olho em volta') as StoryTurn;
    expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('FURNACE WENT OUT'));
    expect(turn.changes.whereType<FurnaceChanged>().single.furnace.fate, FurnaceFate.burnedOut);
    await turns.act(storyHero, text: 'Olho de novo');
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
    var turn = await turns.travel(storyHero, WorldRegion.obsidianGate) as StoryTurn;
    expect(turn.scene.locationName, 'A caminho de Portão de Obsidiana');
    turn = await turns.act(storyHero, text: 'olho a paisagem') as StoryTurn;
    expect(turn.scene.narration, contains('Bento'));
    expect(turn.world.npcs.keys, containsAll(['ilva', 'bento', 'nara']));
    expect(turn.world.currentRegion, WorldRegion.obsidianGate);

    await world.update((w) => FurnaceRules.offer(w, 'boss_gonnir'), now: now);
    const decision = (bossId: 'boss_gonnir', fate: FurnaceFate.given, keeper: Faction.muteVigil);
    turn = await turns.decideFurnace(storyHero, decision) as StoryTurn;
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
      scores: storyHero.scores,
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
    await turns.act(storyHero, text: 'Peço uma cerveja');
    final offered = narrator.last!.twist.events;
    expect(offered, hasLength(3));
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    for (final e in offered) {
      expect(prompt, contains('`${e.name}`'));
    }
    expect((await world.load(now: now)).recentEvents, isEmpty);

    // With a roll in between, the offer of the turn is kept.
    narrator.next = scriptedScene(check: true);
    final step = await turns.act(storyHero, text: 'Provoco o bêbado') as StoryCheckNeeded;
    final event = step.context.twist.events.first;
    narrator.next = scriptedScene(event: event);
    final turn = await turns.resolveCheck(step, checkResult, usedInspiration: false);
    expect(narrator.last!.twist, step.context.twist);
    expect(turn.world.recentEvents, [event]);
    expect((await turns.resume(storyHero)).scene.event, event);

    // And the hero gets some rest.
    await turns.act(storyHero, text: 'Respiro');
    expect(narrator.last!.twist, noTwist);
  });

  test('a clue is recorded only when the hero finds it', () async {
    await world.update(
      // Rumours go first; this hero has just heard one.
      (w) => w.copyWith(sceneCount: 10, campaign: const CampaignState(lastRumorScene: 10)),
      now: now,
    );
    await turns.act(storyHero, text: 'Procuro o livro');
    expect(narrator.last!.twist.clue, SecretClue.secondBook);
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('A Contagem tem dois livros'));
    // The AI is never told what comes later.
    expect(prompt, isNot(contains('queimam gente')));
    expect((await world.load(now: now)).clues, isEmpty);

    narrator.next = scriptedScene(world: const WorldProposal(isClueFound: true));
    final turn = await turns.act(storyHero, text: 'Procuro o livro') as StoryTurn;
    expect(turn.changes.whereType<ClueFound>().single.clue, SecretClue.secondBook);
    await turns.act(storyHero, text: 'Fujo');
    expect(
      WorldLorePrompt.buildTurnPrompt(narrator.last!),
      contains('THE SECRET SO FAR'),
    );
  });

  test('losing a fight wounds the storyHero, and it counts in the next check', () async {
    const spec = StoryCombatSpec(
      tier: StoryCombatTier.normal,
      opponentId: 'npc_ash_recruit',
      reason: 'Emboscada',
    );
    var fight = await turns.startFight(storyHero, spec);
    for (var i = 0; i < 200 && fight.status == CombatStatus.ongoing; i++) {
      fight = CombatEngine.executeTurn(fight, CombatAction.basicStrike, forcedD20: 1);
    }
    expect(fight.status, CombatStatus.defeat);

    final hurt = fight.hero.primaryAttackAttribute;
    // Even if the narrator asks for another fight, the aftermath ends it.
    narrator.next = scriptedScene(fight: true);
    final turn = await turns.resolveFight(storyHero, spec, fight);
    expect(turn.changes.whereType<WoundTaken>().single.attribute, hurt);
    expect(turn.scene.pendingFight, isNull);
    expect(narrator.last!.world.activeWounds, hasLength(1));
    expect(storyHero.statsIn(await world.load(now: now)).scores[hurt], 10);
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

    narrator.next = scriptedScene(isAi: false);
    await turns.act(storyHero, text: 'Espero');
    expect(waiting(await world.load(now: now)), 1);

    narrator.next = scriptedScene();
    await turns.act(storyHero, text: 'Espero');
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('RETURNING CONSEQUENCES'));
    expect(prompt, contains('Quebrou os dedos dela'));
    expect(prompt, contains('Mira'));
    expect(waiting(await world.load(now: now)), 0);
  });

  test('the prompt gives the AI words, never the scores of the world', () async {
    narrator.next = scriptedScene(world: cruelty);
    await turns.act(storyHero, text: 'a');
    narrator.next = scriptedScene();
    await turns.act(storyHero, text: 'b');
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

  group('a failed roll', () {
    Future<StoryTurn> fail({bool risksFight = false}) async {
      narrator.next = scriptedScene(check: true, risksFight: risksFight);
      final step = await turns.act(storyHero, text: 'Pergunto quem fez a lista') as StoryCheckNeeded;
      // Whatever the engine asks, this narrator wants blood.
      narrator.next = scriptedScene(fight: true);
      return turns.resolveCheck(step, failedResult, usedInspiration: false);
    }

    test('is not a fight, even if the narrator says so', () async {
      final turn = await fail();
      expect(turn.scene.pendingFight, isNull);
      expect(narrator.last!.setbacks!.mayFight, isFalse);
      expect(narrator.last!.setbacks!.options, hasLength(3));
      final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!, resultLine: 'x');
      expect(prompt, contains('### SETBACK'));
      expect(prompt, contains('NO FIGHT'));
    });

    test('may be one when the act was violent', () async {
      await world.update((w) => w.copyWith(sceneCount: 30), now: now);
      var fights = 0;
      for (var i = 0; i < 25; i++) {
        final turn = await fail(risksFight: true);
        expect(turn.scene.pendingFight != null, narrator.last!.setbacks!.mayFight);
        if (turn.scene.pendingFight != null) fights++;
      }
      expect(fights, inInclusiveRange(1, 24));
    });

    test('leaves its mark on who was there', () async {
      await world.update((w) => WorldEngine.meetNpc(w, id: 'mira', name: 'Mira'), now: now);
      narrator.next = scriptedScene(check: true);
      final step = await turns.act(storyHero, text: 'Ameaço Mira') as StoryCheckNeeded;
      narrator.next = scriptedScene(setback: StorySetback.grudge, setbackNpcId: 'mira');
      final turn = await turns.resolveCheck(step, failedResult, usedInspiration: false);
      expect(turn.world.npcs['mira']!.trust, isNegative);
      expect(turn.changes.whereType<SetbackSuffered>().single.setback, StorySetback.grudge);
    });

    test('offline tells one of the setbacks', () async {
      turns = StoryTurnService(
        story: story,
        world: world,
        narrator: const TemplateStoryNarrator(),
        clock: () => now,
        random: Random(3),
      );
      final step = await turns.act(storyHero, text: 'Tento escalar o muro') as StoryCheckNeeded;
      final turn = await turns.resolveCheck(step, failedResult, usedInspiration: false);
      expect(turn.scene.pendingFight, isNull);
      expect(turn.scene.setback, isNotNull);
      expect(turn.world.recentSetbacks, [turn.scene.setback]);
    });
  });

  group('fatigue', () {
    Future<StoryTurn> brawl() async {
      const spec = StoryCombatSpec(
        tier: StoryCombatTier.normal,
        opponentId: 'npc_ash_recruit',
        reason: 'briga',
      );
      var fight = await turns.startFight(storyHero, spec);
      while (fight.status == CombatStatus.ongoing) {
        fight = CombatEngine.executeTurn(fight, CombatAction.basicStrike, forcedD20: 20);
      }
      narrator.next = scriptedScene();
      return await turns.decideFate(
        storyHero,
        spec,
        fight,
        const FateDecision(VictoryFate.leave),
      ) as StoryTurn;
    }

    test('piles up with every fight and weighs on the next one', () async {
      final first = await brawl();
      await brawl();
      final third = await brawl();
      expect(third.world.fatigue, greaterThan(first.world.fatigue));
      expect(third.world.survival.coins, XpRules.coinsAtStart + 3 * XpRules.coinsSmall);
      final fight = await turns.startFight(
        storyHero,
        const StoryCombatSpec(tier: StoryCombatTier.normal, opponentId: 'npc_ash_recruit', reason: ''),
      );
      expect(fight.heroHp, lessThan(fight.hero.maxHp));
      expect(fight.hero.vigor, lessThan(1));
    });

    test('offers a rest, which gives the breath back without a fight', () async {
      await world.update((w) => FatigueRules.strain(w.copyWith(sceneCount: 9), 80, now: now), now: now);
      narrator.next = scriptedScene();
      final turn = await turns.act(storyHero, text: 'Olho em volta') as StoryTurn;
      final rest = turn.scene.choices.singleWhere((c) => c.id == StoryTurnService.restChoiceId);
      narrator.next = scriptedScene(fight: true);
      final rested = await turns.act(storyHero, choice: rest) as StoryTurn;
      expect(narrator.last!.routine, StoryRoutine.sleep);
      expect(rested.scene.pendingFight, isNull);
      expect(rested.world.fatigue, lessThan(30));
      expect(rested.scene.choices.where((c) => c.id == StoryTurnService.restChoiceId), isEmpty);
    });

    test('a real night of sleep takes it all away', () async {
      await world.update((w) => FatigueRules.strain(w, 90, now: now), now: now);
      now = now.add(const Duration(minutes: 30));
      expect((await world.load(now: now)).fatigue, 85);
      await db.into(db.activities).insert(ActivitiesCompanion.insert(
            id: 'sleep',
            type: 'sleep:8.0h',
            attribute: Attribute.constitution,
            durationMinutes: 45,
            timestamp: now,
          ));
      expect((await world.load(now: now)).fatigue, 0);
    });
  });

  group('how people look', () {
    ProposedNpc mira(String look) => ProposedNpc(id: 'mira', name: 'Mira', look: look);
    Future<StoryTurn> meet(ProposedNpc npc) async {
      narrator.next = scriptedScene(world: WorldProposal(npcs: [npc]));
      return await turns.act(storyHero, text: 'Olho em volta') as StoryTurn;
    }

    test('somebody new is shown with their look, which never changes', () async {
      final met = (await meet(mira('Baixa, de cabelo branco.'))).changes;
      final shown = met.whereType<NpcAppeared>().single;
      expect((shown.isNew, shown.npc.look), (true, 'Baixa, de cabelo branco.'));

      final again = await meet(mira('Alta e ruiva.'));
      expect(again.changes.whereType<NpcAppeared>(), isEmpty);
      expect(again.world.npcs['mira']!.look, 'Baixa, de cabelo branco.');
    });

    test('is asked for until somebody describes them', () async {
      expect((await meet(mira(''))).changes.whereType<NpcAppeared>(), hasLength(1));
      final now = await meet(mira('Baixa, de cabelo branco.'));
      expect(now.changes.whereType<NpcAppeared>().single.isNew, isFalse);
    });

    test('is shown again when they come back after a long time', () async {
      await meet(mira('Baixa, de cabelo branco.'));
      await world.update(
        (w) => w.copyWith(sceneCount: w.sceneCount + XpRules.npcReturnScenes),
        now: now,
      );
      final back = await meet(mira(''));
      expect(back.changes.whereType<NpcAppeared>().single.isNew, isFalse);
    });

    test('is kept from the moment before a roll', () async {
      narrator.next = scriptedScene(
        check: true,
        world: WorldProposal(npcs: [mira('Baixa, de cabelo branco.')]),
      );
      final step = await turns.act(storyHero, text: 'Minto para ela') as StoryCheckNeeded;
      narrator.next = scriptedScene();
      final turn = await turns.resolveCheck(step, checkResult, usedInspiration: false);
      expect(narrator.last!.world.npcs['mira']!.look, 'Baixa, de cabelo branco.');
      expect(turn.changes.whereType<NpcAppeared>().single.npc.id, 'mira');
    });

    test('of the cast is written by the game', () async {
      final turn = await meet(
        const ProposedNpc(id: 'ilva', name: 'Ilva Corrente', look: 'Ruiva e jovem.'),
      );
      expect(turn.world.npcs['ilva']!.look, isEmpty);
      final game = GameText('pt');
      expect(game.npcLook(turn.world.npcs['ilva']!), game.look('ilva'));
    });
  });

  group('days, food and money', () {
    const gain = (kind: GoodsKind.coins, size: GoodsSize.fair, isGain: true);

    test('time goes by with what the hero does, not by opening the app', () async {
      await turns.resume(storyHero);
      expect((await world.load(now: now)).survival.scenesInPeriod, 0);
      narrator.next = scriptedScene();
      final short = await turns.act(storyHero, text: 'Olho em volta') as StoryTurn;
      expect(short.world.survival.scenesInPeriod, 1);
      narrator.next = scriptedScene(world: const WorldProposal(isLong: true));
      final long = await turns.act(storyHero, text: 'Invado o arquivo') as StoryTurn;
      expect(long.world.survival.period, DayPeriod.afternoon);
    });

    test('the narrator says what changed hands and the game says how much', () async {
      narrator.next = scriptedScene(
        world: const WorldProposal(goods: [gain], hasEaten: true),
      );
      final turn = await turns.act(storyHero, text: 'Ajudo o ferreiro') as StoryTurn;
      // Nothing was risked for it, so it is only a tip.
      expect(turn.world.survival.coins, XpRules.coinsAtStart + XpRules.coinsSmall);
      expect(turn.world.survival.hunger, 0);
      expect(turn.changes.whereType<GoodsChanged>(), hasLength(1));
    });

    test('work takes hours and pays what the game says', () async {
      await world.update((w) => w.copyWith(setting: SceneSetting.market), now: now);
      narrator.next = scriptedScene(world: const WorldProposal(goods: [gain]));
      final turn = await turns.spend(storyHero, StoryRoutine.work);
      expect(narrator.last!.routine, StoryRoutine.work);
      expect(turn.world.survival.coins, XpRules.coinsAtStart + XpRules.workPay);
      expect(turn.world.survival.period, DayPeriod.afternoon);
    });

    test('sleep is offered at night and wakes the hero in the next day', () async {
      await world.update(
        (w) => w.copyWith(survival: const Survival(period: DayPeriod.night, hunger: 3)),
        now: now,
      );
      narrator.next = scriptedScene();
      final night = await turns.act(storyHero, text: 'Olho em volta') as StoryTurn;
      final sleep = night.scene.choices.singleWhere((c) => c.id == StoryTurnService.restChoiceId);
      final dawn = await turns.act(storyHero, choice: sleep) as StoryTurn;
      expect(dawn.world.survival.toJson(), containsPair('day', 2));
      expect(dawn.world.survival.period, DayPeriod.morning);
      expect(dawn.world.survival.scenesInPeriod, 0);
      expect(dawn.world.survival.provisions, XpRules.provisionsAtStart - 1);
      expect(dawn.scene.choices.where((c) => c.id == StoryTurnService.restChoiceId), isEmpty);
    });

    test('the narrator telling the night does not make it count twice', () async {
      await world.update(
        (w) => w.copyWith(survival: const Survival(period: DayPeriod.night)),
        now: now,
      );
      narrator.next = scriptedScene(isRested: true);
      expect((await turns.spend(storyHero, StoryRoutine.sleep)).world.survival.day, 2);
      // Typed by the player, at an hour nobody sleeps: it is only a scene.
      final again = await turns.act(storyHero, text: 'Durmo de novo') as StoryTurn;
      expect(again.world.survival.day, 2);
    });

    test('hunger weighs on the next fight', () async {
      const spec = StoryCombatSpec(
        tier: StoryCombatTier.normal,
        opponentId: 'npc_ash_recruit',
        reason: 'briga',
      );
      await world.update((w) => w.copyWith(survival: const Survival(hunger: 8)), now: now);
      final fight = await turns.startFight(storyHero, spec);
      expect(fight.heroHp, lessThan(fight.hero.maxHp));
      expect(fight.hero.vigor, lessThan(1));
    });

    test('a turn told again by the AI does not take its time twice', () async {
      narrator.next = scriptedScene(isAi: false, fallbackReason: 'HTTP 503');
      await turns.act(storyHero, text: 'Olho em volta');
      narrator.next = scriptedScene();
      final turn = await turns.retryOnline(storyHero) as StoryTurn;
      expect(turn.world.survival.scenesInPeriod, 1);
    });
  });

  group('back online', () {
    StorySceneResponse offline({StorySetback? setback}) =>
        scriptedScene(isAi: false, fallbackReason: 'HTTP 429: quota', setback: setback, narration: 'molde');

    test('plays the same action again, from the scene before it', () async {
      narrator.next = scriptedScene(narration: 'a ponte range');
      await turns.act(storyHero, text: 'Atravesso');
      narrator.next = offline();
      await turns.act(storyHero, text: 'Olho para baixo');
      // The reason and the action survive reopening the app.
      final saved = (await turns.resume(storyHero)).scene;
      expect(saved.fallbackReason, 'HTTP 429: quota');
      expect(saved.retry, (before: 'a ponte range', action: 'Olho para baixo', result: null));

      final scenes = (await world.load(now: now)).sceneCount;
      final still = await turns.retryOnline(storyHero) as StoryStillOffline;
      expect(still.reason, 'HTTP 429: quota');
      expect((await world.load(now: now)).sceneCount, scenes);

      narrator.next = scriptedScene(narration: 'lá embaixo, água preta');
      final turn = await turns.retryOnline(storyHero) as StoryTurn;
      expect(narrator.last!.previousNarration, 'a ponte range');
      expect(narrator.last!.playerInput, 'Olho para baixo');
      expect((turn.scene.isAiGenerated, turn.scene.retry), (true, null));
    });

    test('keeps the roll and what it already cost', () async {
      narrator.next = scriptedScene(check: true);
      final step = await turns.act(storyHero, text: 'Ameaço o guarda') as StoryCheckNeeded;
      narrator.next = offline(setback: StorySetback.injured);
      final failed = await turns.resolveCheck(step, failedResult, usedInspiration: false);
      final fatigue = failed.world.fatigue;
      expect(fatigue, isPositive);

      narrator.next = scriptedScene(fight: true);
      final turn = await turns.retryOnline(storyHero) as StoryTurn;
      expect(turn.scene.pendingFight, isNull);
      expect(turn.world.fatigue, lessThanOrEqualTo(fatigue));
      expect(
        WorldLorePrompt.buildTurnPrompt(narrator.last!),
        allOf(contains('Outcome: failure'), contains('it already happened')),
      );
    });
  });
}
