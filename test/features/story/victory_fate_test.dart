import 'package:app/core/game/combat.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/aftermath.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_proposal.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:app/features/story/application/story_turn_service.dart';
import 'package:app/features/story/domain/story_narrator.dart';
import 'package:app/features/story/domain/template_story_narrator.dart';
import 'package:app/features/story/domain/world_lore_prompt.dart';
import 'package:app/features/story/presentation/victory_fate_dialog.dart';
import 'package:app/l10n/l10n.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/scripted_story.dart';

/// What the hero does with who they beat.
void main() {
  const spec = StoryCombatSpec(
    tier: StoryCombatTier.normal,
    opponentId: 'npc_ash_recruit',
    reason: 'Emboscada',
  );
  var now = DateTime(2026, 11, 17, 10);

  CombatEncounter play(CombatEncounter fight, {int die = 20}) {
    var e = fight;
    while (e.status == CombatStatus.ongoing) {
      e = CombatEngine.executeTurn(e, CombatAction.basicStrike, forcedD20: die);
    }
    return e;
  }

  group('turn', () {
    late AppDatabase db;
    late WorldRepository world;
    late ScriptedNarrator narrator;
    late CombatEncounter won;

    StoryTurnService service(StoryNarrator by) =>
        StoryTurnService(story: StoryRepository(db), world: world, narrator: by, clock: () => now = now.add(const Duration(seconds: 1)));

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      world = WorldRepository(db, StoryRepository(db));
      narrator = ScriptedNarrator();
      won = play(await service(narrator).startFight(storyHero, spec));
    });
    tearDown(() => db.close());

    test('only a person who lost is at the mercy of the hero', () {
      CombatEncounter against(String id, {int die = 20}) => play(
            CombatEngine.start(hero: won.hero, opponent: ArenaCatalog.byId(id)!),
            die: die,
          );
      expect(AftermathRules.isAsked(won), isTrue);
      expect(AftermathRules.isAsked(against('npc_ash_recruit', die: 1)), isFalse);
      expect(AftermathRules.isAsked(against('npc_forge_colossus')), isFalse);
    });

    test('a button always does its own deed, and the AI says who saw it', () async {
      narrator.next = scriptedScene(
        world: const WorldProposal(
          npcs: [ProposedNpc(id: 'mira', name: 'Mira', temper: NpcTemper.kind)],
          deeds: [
            ProposedDeed(kind: DeedKind.sparedEnemy, witnessIds: ['mira']),
          ],
        ),
      );
      final turn = await service(narrator).decideFate(
        storyHero,
        spec,
        won,
        const FateDecision(VictoryFate.humiliate),
      ) as StoryTurn;
      final deed = turn.world.deeds.single;
      expect(deed.kind, DeedKind.humiliated);
      expect(deed.witnessIds, ['mira']);
      expect(deed.note, contains('Recruta das Cinzas'));
      expect(turn.world.npcs['mira']!.trust, isNegative);
      expect(turn.world.npcs['mira']!.fear, isPositive);
      // Shame comes back some day.
      expect(turn.world.seeds.single.deedId, deed.id);
      expect(
        WorldLorePrompt.fateLine(narrator.last!, 'npc_ash_recruit'),
        allOf(contains('`humiliated`'), contains('people around react')),
      );
    });

    test('leaving is remembered by no one', () async {
      narrator.next = scriptedScene(
        world: const WorldProposal(deeds: [ProposedDeed(kind: DeedKind.maimed)]),
      );
      final turn = await service(narrator)
          .decideFate(storyHero, spec, won, const FateDecision(VictoryFate.leave)) as StoryTurn;
      expect(turn.world.deeds, isEmpty);
    });

    test('what the player writes goes to the AI, and a refusal changes nothing', () async {
      const decision = FateDecision.written('Corto o cabelo dele e mando embora');
      narrator.next = scriptedScene().asRefused();
      expect(await service(narrator).decideFate(storyHero, spec, won, decision), isA<StoryRefused>());
      expect((await world.load(now: now)).sceneCount, 0);

      narrator.next = scriptedScene(
        world: const WorldProposal(deeds: [ProposedDeed(kind: DeedKind.threatened)]),
      );
      final turn =
          await service(narrator).decideFate(storyHero, spec, won, decision) as StoryTurn;
      expect(WorldLorePrompt.buildTurnPrompt(narrator.last!), contains('Corto o cabelo dele'));
      expect(turn.world.deeds.single.kind, DeedKind.threatened);
    });

    test('works without the AI', () async {
      for (final fate in VictoryFate.offered) {
        final turn = await service(const TemplateStoryNarrator())
            .decideFate(storyHero, spec, won, FateDecision(fate)) as StoryTurn;
        expect(turn.scene.narration, GameText('pt').fateTold(fate));
        expect(turn.scene.pendingFight, isNull);
        expect(turn.world.deeds.where((d) => d.kind == fate.deed), hasLength(fate.deed == null ? 0 : 1));
      }
    });
  });

  testWidgets('the dialog waits for an answer and takes a written one', (tester) async {
    tester.view
      ..physicalSize = const Size(330, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    FateDecision? decision;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                decision = await showVictoryFateDialog(context, opponentId: 'npc_ash_recruit'),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fate_dialog')), findsOneWidget);

    final button = find.byKey(const Key('fate_write_btn'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(decision, isNull);
    await tester.enterText(find.byKey(const Key('fate_input')), 'I take their boots');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(decision?.fate, VictoryFate.other);
    expect(decision?.text, 'I take their boots');
    expect(tester.takeException(), isNull);
  });
}
