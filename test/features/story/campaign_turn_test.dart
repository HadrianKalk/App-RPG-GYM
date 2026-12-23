import 'dart:math';

import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/dice_match.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/world/campaign/campaign_rules.dart';
import 'package:app/core/game/world/campaign/campaign_state.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:app/features/story/application/story_turn_service.dart';
import 'package:app/features/story/domain/template_story_narrator.dart';
import 'package:app/features/story/domain/world_lore_prompt.dart';
import 'package:app/l10n/game_text.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/scripted_story.dart';

/// Bosses of the campaign played through the turns of the story.
void main() {
  late AppDatabase db;
  late WorldRepository world;
  late ScriptedNarrator narrator;
  late StoryTurnService turns;
  final now = DateTime(2026, 11, 17, 10);
  final game = GameText('pt');

  StoryTurnService service({bool isOffline = false}) => StoryTurnService(
        story: StoryRepository(db),
        world: world,
        narrator: isOffline ? const TemplateStoryNarrator() : narrator,
        clock: () => now,
        random: Random(1),
      );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    world = WorldRepository(db, StoryRepository(db));
    narrator = ScriptedNarrator();
    turns = service();
  });
  tearDown(() => db.close());

  Future<WorldState> load() => world.load(now: now);

  /// A hero at the door of [bossId], prepared, who already followed [done].
  Future<void> readyFor(String bossId, WorldRegion place, {Set<String> done = const {}, int points = 7}) =>
      world.update(
        (w) => w.copyWith(
          sceneCount: 5,
          currentRegion: place,
          known: {...w.known, place},
          campaign: CampaignState(
            target: bossId,
            heard: {bossId},
            done: done,
            preparation: {bossId: points},
          ),
        ),
        now: now,
      );

  CombatEncounter finish(CombatEncounter fight, {required bool won}) {
    var e = fight;
    for (var i = 0; i < 300 && e.status == CombatStatus.ongoing; i++) {
      e = CombatEngine.executeTurn(e, CombatAction.basicStrike, forcedD20: won ? 20 : 1);
    }
    return e;
  }

  test('a lead is offered, asks for a roll, and gives what the game wrote', () async {
    await readyFor('boss_gonnir', WorldRegion.crookedWatch, points: 0);
    final scene = (await turns.act(storyHero, text: 'Olho') as StoryTurn).scene;
    final choice = scene.choices.firstWhere((c) => c.leadId != null);
    final lead = CampaignCatalog.lead(choice.leadId)!;
    expect(choice.label, game.leadLabel(lead.id));

    final step = await turns.act(storyHero, choice: choice) as StoryCheckNeeded;
    expect(step.check.attribute, lead.attribute);
    expect(CampaignRules.study((await load()), 'boss_gonnir', Discovery.blow), StudyStatus.unknown);

    final turn = await turns.resolveCheck(step, checkResult, usedInspiration: false);
    expect(turn.world.campaign.done, contains(lead.id));
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('WHAT HAPPENS (written by the game)'));
    expect(prompt, contains(game.leadTruth(lead.id)));
  });

  test('a lead that fails teaches nothing and closes for a while', () async {
    await readyFor('boss_gonnir', WorldRegion.crookedWatch, points: 0);
    final scene = (await turns.act(storyHero, text: 'Olho') as StoryTurn).scene;
    final choice = scene.choices.firstWhere((c) => c.leadId != null);
    final step = await turns.act(storyHero, choice: choice) as StoryCheckNeeded;
    final failed = WorldEngine.resolveCheck(
      hero: step.context.heroStats,
      attribute: step.check.attribute,
      target: 30,
      rolls: const [5],
    );
    final turn = await turns.resolveCheck(step, failed, usedInspiration: false);
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    expect(prompt, contains('It does not work now'));
    expect(prompt, isNot(contains(game.leadTruth(choice.leadId!))));
    expect(turn.world.campaign.done, isEmpty);
    expect(turn.scene.choices.map((c) => c.leadId), isNot(contains(choice.leadId)));
  });

  test('the AI recognizes a lead in what the player typed', () async {
    await readyFor('boss_gonnir', WorldRegion.crookedWatch, points: 0);
    final lead = CampaignRules.openLeads(await load()).first;
    narrator.next = scriptedScene(check: true, leadId: lead.id);
    final step = await turns.act(storyHero, text: 'Pergunto por aí') as StoryCheckNeeded;
    expect(step.context.lead?.id, lead.id);
    expect(step.check.attribute, lead.attribute);
  });

  test('the prompt lists the leads but never what they lead to', () async {
    await readyFor('boss_vadric', WorldRegion.ashenCamp, points: 0);
    await turns.act(storyHero, text: 'Olho');
    final prompt = WorldLorePrompt.buildTurnPrompt(narrator.last!);
    final open = CampaignRules.openLeads(narrator.last!.world);
    for (final l in open) {
      expect(prompt, isNot(contains(game.leadTruth(l.id))));
    }
    for (final d in Discovery.values) {
      expect(prompt, isNot(contains(game.studyKnown('boss_vadric', d))));
    }
    expect(prompt, isNot(contains('SCOURGE OF THE WEEK')));
  });

  test('offline, whoever knows gives a sign and people tell rumours', () async {
    turns = service(isOffline: true);
    await world.update((w) => w.copyWith(sceneCount: 20), now: now);
    var heard = false;
    for (var i = 0; i < 6 && !heard; i++) {
      final turn = await turns.act(storyHero, text: 'Olho em volta');
      if (turn is! StoryTurn) continue;
      heard = turn.changes.whereType<RumorHeard>().isNotEmpty;
      if (heard) expect(turn.scene.narration, contains(game.rumor('boss_gonnir')));
    }
    expect(heard, isTrue);
  });

  test('choosing a target keeps the scene and changes its actions', () async {
    await readyFor('boss_gonnir', WorldRegion.obsidianGate);
    final first = await turns.act(storyHero, text: 'Olho') as StoryTurn;
    expect(first.scene.choices.where((c) => c.bossId == 'boss_gonnir'), hasLength(1));
    final turn = await turns.chooseTarget(storyHero, 'boss_vadric') as StoryTurn;
    expect(turn.world.campaign.target, 'boss_vadric');
    expect(turn.scene.narration, first.scene.narration);
    expect(turn.scene.choices.where((c) => c.bossId != null), isEmpty);
    // The points of the other one are kept.
    expect(turn.world.campaign.preparation['boss_gonnir'], greaterThan(0));
    // And the story remembers it.
    expect((await turns.resume(storyHero)).scene.choices.where((c) => c.bossId != null), isEmpty);
  });

  test('beating a boss asks for their destiny, which is told and permanent', () async {
    await readyFor('boss_gonnir', WorldRegion.obsidianGate);
    final before = await turns.confront(storyHero, 'boss_gonnir', VictoryWay.fight) as StoryTurn;
    expect(before.scene.narration, game.t('confront.boss_gonnir'));
    final spec = before.scene.pendingFight!;
    final fight = await turns.startFight(storyHero, spec);
    expect(fight.story?.bossId, 'boss_gonnir');

    final won = await turns.resolveFight(storyHero, spec, finish(fight, won: true));
    expect(won.world.campaign.pending?.bossId, 'boss_gonnir');
    expect(won.scene.choices.where((c) => c.bossId != null || c.leadId != null), isEmpty);

    final turn = await turns.decideDestiny(storyHero, BossDestiny.dead) as StoryTurn;
    expect(turn.changes.whereType<BossSettled>().single.destiny, BossDestiny.dead);
    expect(narrator.last!.truth, game.t('destiny.boss_gonnir.dead'));
    expect(turn.world.pendingFurnaces, contains('boss_gonnir'));
    expect(CampaignRules.canBeFaced(turn.world, 'boss_gonnir'), isFalse);
  });

  test('losing costs half the preparation and a wound', () async {
    await readyFor('boss_gonnir', WorldRegion.obsidianGate);
    final before = await turns.confront(storyHero, 'boss_gonnir', VictoryWay.fight) as StoryTurn;
    final spec = before.scene.pendingFight!;
    final needed = CampaignRules.needed(before.world);
    final fight = finish(await turns.startFight(storyHero, spec), won: false);
    final turn = await turns.resolveFight(storyHero, spec, fight);
    expect(turn.changes.whereType<PreparationLost>().single.points, needed ~/ 2);
    expect(turn.changes.whereType<WoundTaken>(), hasLength(1));
    expect(turn.scene.choices.where((c) => c.bossId != null), isEmpty);
  });

  test('retreating from a closed lock leaves no wound', () async {
    await readyFor('boss_reinor', WorldRegion.obsidianGate);
    final before = await turns.confront(storyHero, 'boss_reinor', VictoryWay.fight) as StoryTurn;
    final spec = before.scene.pendingFight!;
    var fight = await turns.startFight(storyHero, spec);
    for (var i = 0; i < 20 && !fight.canRetreat && fight.status == CombatStatus.ongoing; i++) {
      fight = CombatEngine.executeTurn(fight, CombatAction.basicStrike, forcedD20: 19);
    }
    expect(fight.canRetreat, isTrue);
    final turn = await turns.resolveFight(storyHero, spec, CombatEngine.retreat(fight));
    expect(turn.world.activeWounds, isEmpty);
    expect(turn.changes.whereType<PreparationLost>(), hasLength(1));
    expect(narrator.last!.truth, contains('Ferrhold'));
  });

  test('talking wins over whoever is understood, and failing starts the fight', () async {
    final motive = {
      for (final id in CampaignCatalog.boss('boss_gonnir')!.chapter!.study[Discovery.motive]!) id,
    };
    await readyFor('boss_gonnir', WorldRegion.obsidianGate, done: motive);
    Future<StoryCheckNeeded> talk() async =>
        await turns.confront(storyHero, 'boss_gonnir', VictoryWay.parley) as StoryCheckNeeded;

    final step = await talk();
    expect(step.check.attribute, Attribute.charisma);
    final failed = WorldEngine.resolveCheck(
      hero: step.context.heroStats,
      attribute: Attribute.charisma,
      target: 30,
      rolls: const [4],
    );
    final angry = await turns.resolveCheck(step, failed, usedInspiration: false);
    expect(angry.scene.pendingFight?.opponentId, 'boss_gonnir');

    final turn = await turns.resolveCheck(await talk(), checkResult, usedInspiration: false);
    expect(turn.world.campaign.destinies['boss_gonnir'], BossDestiny.allied);
    expect(turn.world.campaign.pending, isNull);
    expect(narrator.last!.truth, game.t('confront.boss_gonnir.parley'));
  });

  test('the game of dice is saved, and the table can be flipped', () async {
    final place = WorldRegion.values.firstWhere(
      (r) => CampaignRules.isAtDoor(WorldState(currentRegion: r), 'boss_kaibaron'),
    );
    await readyFor('boss_kaibaron', place);
    final sat = await turns.confront(storyHero, 'boss_kaibaron', VictoryWay.dice) as StoryTurn;
    final table = sat.world.campaign.table!;
    expect(table.match.status, DiceMatchStatus.rolling);

    final settled = table.match.settle();
    await turns.keepTable('boss_kaibaron', settled);
    expect((await load()).campaign.table!.match.toJson(), settled.toJson());

    final flipped = await turns.flipTable(storyHero, 'boss_kaibaron') as StoryTurn;
    expect(flipped.world.campaign.table, isNull);
    expect(flipped.scene.pendingFight?.isWarned, isTrue);
    // Warned, he plays with his own dice.
    final fight = await turns.startFight(storyHero, flipped.scene.pendingFight!);
    expect(fight.story?.isDieLoaded, isTrue);
  });

  test('losing at dice leaves a debt and no wound', () async {
    final place = WorldRegion.values.firstWhere(
      (r) => CampaignRules.isAtDoor(WorldState(currentRegion: r), 'boss_kaibaron'),
    );
    await readyFor('boss_kaibaron', place);
    final sat = await turns.confront(storyHero, 'boss_kaibaron', VictoryWay.dice) as StoryTurn;
    var match = sat.world.campaign.table!.match;
    for (var i = 0; i < 40 && match.status != DiceMatchStatus.lost; i++) {
      match = match.settle();
      if (match.status == DiceMatchStatus.won) match = sat.world.campaign.table!.match;
      match = match.nextRound(Random(i));
    }
    final turn = await turns.resolveTable(storyHero, (bossId: 'boss_kaibaron', match: match)) as StoryTurn;
    expect(turn.world.campaign.owesHouse, isTrue);
    expect(turn.world.campaign.table, isNull);
    expect(turn.world.activeWounds, isEmpty);
  });

  test('a boss fight of an old save is dropped, and its region freed', () async {
    await readyFor('boss_gonnir', WorldRegion.obsidianGate, points: 0);
    await turns.act(storyHero, text: 'Olho');
    final saved = (await world.loadScene())!;
    final scene = Map<String, Object?>.of(saved)
      ..['fight'] = {'tier': StoryCombatTier.legendary.name, 'opponentId': 'boss_gonnir', 'reason': 'x'};
    await world.saveScene(scene, now: now);
    expect((await turns.resume(storyHero)).scene.pendingFight, isNull);
  });
}
