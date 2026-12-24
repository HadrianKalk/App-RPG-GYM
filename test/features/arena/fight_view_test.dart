import 'package:app/app/theme.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/hero_appearance.dart';
import 'package:app/core/game/legendary_bosses.dart';
import 'package:app/core/game/story_fight.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/features/arena/presentation/fight/active_combat_view.dart';
import 'package:app/features/arena/presentation/fight/fight_text.dart';
import 'package:app/features/settings/domain/app_settings.dart';
import 'package:app/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/heroes.dart';

void main() {
  CombatEncounter duel(String id, {int level = 8}) => CombatEngine.start(
        hero: heroForTests(characterClass: CharacterClass.warrior, level: level),
        opponent: ArenaCatalog.byId(id)!,
      );
  CombatEncounter blow(CombatEncounter e, BlowKind kind, {bool isKnown = false}) {
    final move = e.repertoire.moves.firstWhere((m) => m.kind == kind && m.looksLike == null);
    return e.copyWith(nextMove: move, seenMoves: {if (isKnown) move.id});
  }

  final played = <(CombatAction, String?)>[];
  Future<void> show(
    WidgetTester tester,
    CombatEncounter e, {
    Size size = const Size(390, 844),
    String language = 'pt',
  }) async {
    played.clear();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(AppFontStyle.values.first),
      locale: Locale(language),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ActiveCombatView(
          encounter: e,
          tournamentRun: null,
          dungeonRun: null,
          heroName: 'Kaelen',
          heroAppearance: HeroAppearance.defaultAppearance,
          equippedCosmeticId: null,
          firstUnlock: false,
          rollSeed: 0,
          busy: false,
          onAction: (action, [skill]) => played.add((action, skill?.id)),
          onNextTournamentRound: () {},
          onEquipReward: () {},
          onBackToRoster: () {},
          onRetreat: () {},
          isStory: false,
          scenery: null,
          backLabel: 'x',
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 50));
  }

  Finder key(String k) => find.byKey(Key(k), skipOffstage: false);
  Future<void> tap(WidgetTester tester, String k) async {
    await tester.ensureVisible(key(k));
    await tester.pump();
    await tester.tap(key(k));
    await tester.pump();
  }

  testWidgets('a new blow is only described; a known one has a name', (tester) async {
    final e = duel('npc_shadow_duelist');
    await show(tester, blow(e, BlowKind.quick));
    expect(find.text('Golpe novo'), findsOneWidget);
    expect(find.text('Golpe rápido'), findsNothing);
    await show(tester, blow(e, BlowKind.quick, isKnown: true));
    expect(find.text('Golpe rápido'), findsOneWidget);
    expect(find.text('Golpe novo'), findsNothing);
  });

  testWidgets('a boss of the story nobody studied gives nothing away', (tester) async {
    final e = CombatEngine.startStoryBoss(
      hero: heroForTests(),
      boss: LegendaryBossCatalog.byId('boss_gonnir')!,
      factor: .5,
      story: const StoryFight(bossId: 'boss_gonnir', attack: AttackType.impact),
    );
    await show(tester, blow(e, BlowKind.heavy));
    expect(find.textContaining('Você ainda não sabe ler'), findsOneWidget);
    expect(find.text('Golpe novo'), findsNothing);
  });

  testWidgets('each button plays its action, and a technique goes by name', (tester) async {
    await show(tester, blow(duel('npc_iron_sentinel'), BlowKind.sweep));
    for (final k in ['basic', 'heavy', 'defend', 'dodge', 'parry', 'skill_2']) {
      await tap(tester, 'combat_action_$k');
    }
    expect(played, [
      (CombatAction.basicStrike, null),
      (CombatAction.heavyStrike, null),
      (CombatAction.defend, null),
      (CombatAction.dodge, null),
      (CombatAction.parry, null),
      (CombatAction.classSkill, 'skill_guard_breaker'),
    ]);
    // The finisher waits for its moment.
    expect(key('combat_action_finisher'), findsNothing);
  });

  testWidgets('a technique still to be learned says when', (tester) async {
    await show(tester, blow(duel('npc_iron_sentinel', level: 1), BlowKind.sweep));
    await tap(tester, 'combat_action_skill_3');
    expect(played, isEmpty);
    expect(find.text('Nível 6', skipOffstage: false), findsOneWidget);
  });

  testWidgets('with the enemy down there is a finisher and nothing to react to', (tester) async {
    await show(tester, duel('npc_iron_sentinel').copyWith(isEnemyStaggered: true));
    expect(key('combat_action_parry'), findsNothing);
    await tap(tester, 'combat_action_finisher');
    expect(played.single.$1, CombatAction.finisher);
  });

  testWidgets('the help explains every kind of blow', (tester) async {
    await show(tester, blow(duel('npc_iron_sentinel'), BlowKind.sweep), size: const Size(390, 2400));
    await tester.tap(key('fight_help_btn'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final context = tester.element(key('fight_help_sheet'));
    for (final kind in BlowKind.values) {
      expect(find.text(kind.help(context), skipOffstage: false), findsOneWidget);
    }
  });

  testWidgets('every line of the report has its words, in both languages', (tester) async {
    for (final language in ['pt', 'en']) {
      final e = duel('npc_shadow_duelist');
      final move = e.repertoire.moves.first.id;
      final log = [
        for (final (i, kind) in CombatLogKind.values.indexed)
          CombatLogEntry(
            turn: i + 1,
            kind: kind,
            damage: 3,
            heal: 2,
            skillId: 'skill_warrior',
            moveId: move,
            condition: CombatCondition.burn,
          ),
      ];
      await show(tester, e.copyWith(log: log), language: language, size: const Size(330, 700));
      final context = tester.element(find.byType(ActiveCombatView));
      for (final entry in log) {
        final line = fightLine(context, e, entry);
        expect(line, isNot(contains('foe.')), reason: entry.kind.name);
        expect(line.trim(), isNotEmpty, reason: entry.kind.name);
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('fits narrow and short screens with everything on it', (tester) async {
    final e = blow(duel('npc_shadow_duelist'), BlowKind.quick, isKnown: true).copyWith(
      hasOpening: true,
      heroBleedStacks: 3,
      heroBuffTurns: 2,
      heroConditions: {for (final c in CombatCondition.values) c: 2},
      enemyConditions: {for (final c in CombatCondition.values) c: 2},
    );
    for (final size in const [Size(320, 568), Size(330, 640), Size(390, 844), Size(1200, 900)]) {
      for (final language in ['pt', 'en']) {
        await show(tester, e, size: size, language: language);
        expect(tester.takeException(), isNull, reason: '$size $language');
      }
    }
  });
}
