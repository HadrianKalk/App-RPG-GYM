import 'dart:math';

import 'package:app/core/game/dice_match.dart';
import 'package:app/core/game/hero_profile.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/world/campaign/campaign_state.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_map.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/hero_repository.dart';
import 'package:app/data/repositories/providers.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:app/features/story/presentation/campaign/dice_table_screen.dart';
import 'package:app/features/story/presentation/story_screen.dart';
import 'package:app/features/story/presentation/story_section.dart';
import 'package:app/l10n/game_text.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Screens of the bosses of the campaign.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Opens the Story tab over a hero who stands at [place] with [campaign].
  Future<AppDatabase> open(
    WidgetTester tester,
    CampaignState campaign, {
    WorldRegion place = WorldRegion.obsidianGate,
    StorySection section = StorySection.realm,
    String language = 'pt',
    double width = 800,
  }) async {
    tester.view.physicalSize = Size(width, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await HeroRepository(db).createHero(name: 'Kaelen', form: HeroForm.masculine, origin: HeroOrigin.scholar);
      await WorldRepository(db, StoryRepository(db)).update(
        (w) => w.copyWith(
          sceneCount: 5,
          currentRegion: place,
          known: {...w.known, place, WorldRegion.crookedWatch},
          campaign: campaign,
        ),
        now: DateTime.now(),
      );
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: testMaterialApp(home: StoryScreen(section: section), languageCode: language),
      ),
    );
    await settle(tester);
    return db;
  }

  Future<WorldState> worldOf(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => WorldRepository(db, StoryRepository(db)).load(now: DateTime.now())))!;

  Future<void> close(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('the map lists the bosses, and the sheet chooses the target', (tester) async {
    final db = await open(tester, const CampaignState());
    expect(find.byKey(const Key('campaign_no_target')), findsOneWidget);
    await tester.tap(find.byKey(const Key('boss_tile_boss_reinor')));
    await settle(tester);

    // What is not known only says where to look.
    final game = GameText('pt');
    expect(find.text(game.lockWarning(BossLock.risingWall)), findsOneWidget);
    expect(find.text(game.studyWhere('boss_reinor', Discovery.weakness)), findsOneWidget);
    expect(find.text(game.studyKnown('boss_reinor', Discovery.weakness)), findsNothing);
    expect(find.byKey(const Key('confront_fight')), findsNothing);

    await tester.tap(find.byKey(const Key('boss_choose_btn')));
    await settle(tester);
    expect(find.byKey(const Key('boss_choose_btn')), findsNothing);
    expect((await worldOf(tester, db)).campaign.target, 'boss_reinor');

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    expect(find.byKey(const Key('campaign_target')), findsOneWidget);
    expect(find.byKey(const Key('map_target')), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('a boss without a chapter cannot be chosen', (tester) async {
    final unwritten = CampaignCatalog.bosses.firstWhere((b) => b.chapter == null);
    final place = WorldRegion.values.firstWhere(
      (r) => r != WorldRegion.obsidianGate && _bossesAt(r).contains(unwritten.id),
    );
    final db = await open(tester, const CampaignState(), place: place);
    await tester.tap(find.byKey(Key('boss_tile_${unwritten.id}')));
    await settle(tester);
    expect(find.byKey(const Key('boss_choose_btn')), findsNothing);
    expect(find.textContaining('Ninguém sabe ainda'), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('the study, the relic and the ways show up on the sheet', (tester) async {
    final chapter = CampaignCatalog.boss('boss_reinor')!.chapter!;
    final db = await open(
      tester,
      CampaignState(
        target: 'boss_reinor',
        heard: const {'boss_reinor', 'siegeBoar'},
        done: {for (final leads in chapter.study.values) ...leads},
        relics: const {Relic.siegeTusk},
        carried: Relic.siegeTusk,
        preparation: const {'boss_reinor': 7},
      ),
    );
    await tester.tap(find.byKey(const Key('campaign_target')));
    await settle(tester);
    final game = GameText('pt');
    for (final d in Discovery.values) {
      expect(find.text(game.studyKnown('boss_reinor', d)), findsOneWidget);
    }
    expect(find.byKey(const Key('confront_fight')), findsOneWidget);
    expect(find.byKey(const Key('confront_parley')), findsOneWidget);
    await tester.tap(find.byKey(const Key('relic_none')));
    await settle(tester);
    expect((await worldOf(tester, db)).campaign.carried, isNull);
    await close(tester, db);
  });

  testWidgets('a beaten boss waits for a decision before the story goes on', (tester) async {
    final db = await open(
      tester,
      const CampaignState(
        heard: {'boss_gonnir'},
        pending: (bossId: 'boss_gonnir', way: VictoryWay.fight),
      ),
      section: StorySection.scene,
    );
    expect(find.byKey(const Key('story_free_input')), findsNothing);
    await tester.tap(find.byKey(const Key('story_destiny_btn')));
    await settle(tester);
    // Nobody offers an alliance to somebody they do not understand.
    expect(find.byKey(const Key('destiny_allied')), findsNothing);
    await tester.tap(find.byKey(const Key('destiny_free')));
    await settle(tester);
    expect((await worldOf(tester, db)).campaign.destinies['boss_gonnir'], BossDestiny.free);
    expect(find.text(GameText('pt').t('destiny.boss_gonnir.free')), findsOneWidget);
    expect(find.byKey(const Key('story_free_input')), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('the book of contracts waits for a decision too', (tester) async {
    final db = await open(
      tester,
      const CampaignState(destinies: {'boss_vadric': BossDestiny.free}, isBookPending: true),
      section: StorySection.scene,
    );
    await tester.tap(find.byKey(const Key('story_book_btn')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('book_burned')));
    await settle(tester);
    expect((await worldOf(tester, db)).campaign.book, BookFate.burned);
    await close(tester, db);
  });

  testWidgets('an open table is the only way forward, and it can be flipped', (tester) async {
    final db = await open(
      tester,
      CampaignState(
        target: 'boss_kaibaron',
        table: (
          bossId: 'boss_kaibaron',
          match: DiceMatch.start(isLoaded: true, help: 1, random: Random(3)),
        ),
      ),
      section: StorySection.scene,
    );
    await tester.tap(find.byKey(const Key('story_table_btn')));
    await settle(tester);
    expect(find.textContaining('caem no 6'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dice_pick_0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('dice_roll_btn')));
    await settle(tester);
    expect((await worldOf(tester, db)).campaign.table!.match.hasRolledAgain, isTrue);
    await tester.tap(find.byKey(const Key('dice_flip_btn')));
    await settle(tester);
    expect((await worldOf(tester, db)).campaign.table, isNull);
    expect(find.byKey(const Key('story_fight_btn')), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('a whole game of dice can be played', (tester) async {
    tester.view.physicalSize = const Size(330, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var match = DiceMatch.start(isLoaded: false, help: 3, random: Random(5));
    await tester.pumpWidget(
      testMaterialApp(
        languageCode: 'en',
        home: DiceTableScreen(
          table: (bossId: 'boss_kaibaron', match: match),
          onChanged: (next) async => match = next,
          random: Random(5),
        ),
      ),
    );
    for (var i = 0; i < 20 && !match.isOver; i++) {
      final next = find.byKey(const Key('dice_next_btn'));
      await tester.tap(next.evaluate().isEmpty ? find.byKey(const Key('dice_settle_btn')) : next);
      await tester.pump();
    }
    expect(match.isOver, isTrue);
    await tester.pump();
    expect(find.byKey(const Key('dice_result')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sheet fits a narrow screen in English', (tester) async {
    final db = await open(
      tester,
      const CampaignState(target: 'boss_kaibaron', heard: {'boss_kaibaron'}, preparation: {'boss_kaibaron': 1}),
      language: 'en',
      width: 330,
    );
    await tester.tap(find.byKey(const Key('campaign_target')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('boss_sheet')), findsOneWidget);
    await close(tester, db);
  });
}

List<String> _bossesAt(WorldRegion region) => [
      for (final b in CampaignCatalog.bosses)
        if (WorldMap.regionOf(b.id) == region) b.id,
    ];
