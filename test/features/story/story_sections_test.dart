import 'package:app/app/theme.dart';
import 'package:app/core/game/hero_profile.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_furnaces.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/hero_repository.dart';
import 'package:app/data/repositories/providers.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:app/features/character/presentation/character_screen.dart';
import 'package:app/features/story/domain/story_narrator.dart';
import 'package:app/features/story/presentation/map/realm_map.dart';
import 'package:app/features/story/presentation/story_screen.dart';
import 'package:app/features/story/presentation/story_section.dart';
import 'package:app/features/story/presentation/world_changes_list.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/lived_world.dart';
import '../../helpers/test_app.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Opens [home] over a database with a hero and, optionally, a lived world.
  /// [seed] writes the rest before the screens start watching: a write from
  /// `runAsync` under a watching screen waits forever for the fake clock.
  Future<AppDatabase> open(WidgetTester tester, Widget home, {
    bool lived = true,
    String language = 'pt',
    Future<void> Function(AppDatabase db)? seed,
  }) async {
    // Tall enough to build every card of the lazy lists.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await HeroRepository(db).createHero(name: 'Kaelen', form: HeroForm.masculine, origin: HeroOrigin.scholar);
      if (lived) {
        final now = DateTime.now();
        await WorldRepository(db, StoryRepository(db)).update((w) => livedWorld(w, now: now));
      }
      await seed?.call(db);
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: testMaterialApp(home: home, languageCode: language),
      ),
    );
    await settle(tester);
    return db;
  }

  Future<void> close(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    await tester.pump(const Duration(seconds: 1));
  }

  Finder inside(String key, String text) =>
      find.descendant(of: find.byKey(Key(key)), matching: find.textContaining(text));

  Future<void> go(WidgetTester tester, StorySection section) async {
    await tester.tap(find.byKey(Key('section_${section.name}')));
    await settle(tester);
  }

  testWidgets('each group shows what the world remembers', (tester) async {
    final db = await open(tester, const StoryScreen());

    await go(tester, StorySection.marks);
    expect(inside('mark_axis_blood', 'Intimidar: '), findsOneWidget);
    expect(inside('mark_axis_blood', 'Persuadir: '), findsOneWidget);
    // Betrayal and theft had no witness: no effect on the dice.
    expect(inside('mark_axis_word', 'SEGREDO'), findsOneWidget);
    expect(inside('mark_axis_word', 'Enganar: '), findsNothing);
    expect(inside('marks_secrets', 'Vendeu a rota da caravana.'), findsOneWidget);
    expect(find.textContaining('Ferida: −2 em Força'), findsOneWidget);
    expect(find.textContaining('0/3 atividades de Força'), findsOneWidget);

    await go(tester, StorySection.people);
    expect(find.text('Mortos'), findsOneWidget);
    expect(inside('npc_mira', 'Você prometeu: voltar antes da neve'), findsOneWidget);
    expect(inside('npc_mira', 'Quebrou os dedos'), findsNothing);
    await tester.tap(find.text('Mira'));
    await settle(tester);
    expect(inside('npc_mira', 'Quebrou os dedos'), findsOneWidget);
    expect(inside('npc_mira', 'Vendeu a rota'), findsNothing);

    await go(tester, StorySection.realm);
    expect(inside('region_sunkenCrypt', 'VOCÊ ESTÁ AQUI'), findsOneWidget);
    expect(inside('region_sunkenCrypt', 'O sino da cripta rachou.'), findsOneWidget);
    expect(find.textContaining('A Coroa dobrou o preço'), findsOneWidget);
    expect(find.byKey(const Key('faction_ironCrown')), findsOneWidget);

    await close(tester, db);
  });

  testWidgets('a scene interrupted by an event says so', (tester) async {
    final db = await open(tester, const StoryScreen(), seed: (db) async {
      final story = StoryRepository(db);
      final (:arc, habits: _) = await story.getOrSyncWeeklyArc();
      await WorldRepository(db, story).saveScene(
        const StorySceneResponse(
          narration: 'Um bêbado derruba a sua caneca.',
          locationName: 'Taverna',
          triggerType: StoryTriggerType.narrative,
          isAiGenerated: true,
          event: StoryEventKind.tavernBrawl,
          choices: [],
        ).toSaved(arc.weekKey),
      );
    });
    expect(inside('story_event_tag', 'Imprevisto'), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('a new world explains its empty groups, in English too', (tester) async {
    final db = await open(tester, const StoryScreen(), lived: false, language: 'en');
    // The opening is written by hand: neither AI nor offline narrator.
    expect(find.textContaining('Celeste has been slipping work'), findsOneWidget);
    expect(find.byKey(const Key('story_narrator_source_tag')), findsNothing);
    expect(find.byKey(const Key('story_event_tag')), findsNothing);
    await go(tester, StorySection.marks);
    expect(find.text('No Mark'), findsNWidgets(5));
    expect(find.textContaining('Your body carries nothing'), findsOneWidget);
    await go(tester, StorySection.people);
    // Whoever is in the opening scene is already known.
    expect(find.byKey(const Key('npc_celeste')), findsOneWidget);
    await go(tester, StorySection.realm);
    expect(inside('realm_secret', '0 of 7 clues'), findsOneWidget);
    await go(tester, StorySection.chronicle);
    expect(find.textContaining('No scenes logged yet'), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('the map shows what is known and starts a journey', (tester) async {
    final db = await open(tester, const StoryScreen(), lived: false);
    await go(tester, StorySection.realm);
    // The scholar begins in the copyists' village; the west is still dark.
    expect(inside('region_brokenQuill', 'VOCÊ ESTÁ AQUI'), findsOneWidget);
    expect(find.byKey(const Key('map_place_runedSanctum')), findsOneWidget);
    expect(find.byKey(const Key('map_place_highCrest')), findsNothing);
    expect(find.byKey(const Key('map_travel_btn')), findsNothing);

    await tester.tap(find.byKey(const Key('map_place_runedSanctum')));
    await settle(tester);
    expect(inside('furnace_boss_aforion', 'Coroa de Ferro'), findsOneWidget);
    await tester.tap(find.byKey(const Key('map_travel_btn')));
    await settle(tester);
    // Back at the scene, already on the road.
    expect(inside('story_trip_notice', 'você chega na próxima cena'), findsOneWidget);
    await go(tester, StorySection.realm);
    expect(find.byKey(const Key('map_trip')), findsOneWidget);
    expect(find.byKey(const Key('map_travel_btn')), findsNothing);
    await close(tester, db);
  });

  testWidgets('the hero decides the fate of a Furnace', (tester) async {
    const id = 'boss_gonnir';
    final db = await open(tester, const StoryScreen(), seed: (db) async {
      final now = DateTime.now();
      await WorldRepository(db, StoryRepository(db)).update(
        (w) => FurnaceRules.offer(w.copyWith(known: WorldRegion.values.toSet()), id),
        now: now,
      );
    });
    await tester.tap(find.byKey(const Key('story_furnace_notice_$id')));
    await settle(tester);
    // The map opens on the hero's place: look for the Furnace's.
    final state = tester.widget<RealmMap>(find.byType(RealmMap));
    state.onSelected(WorldRegion.obsidianGate);
    await settle(tester);
    await tester.tap(find.byKey(const Key('furnace_btn_$id')));
    await settle(tester);
    expect(inside('furnace_option.ownEmber', '5%'), findsOneWidget);
    await tester.tap(find.byKey(const Key('furnace_option.ownEmber')));
    await settle(tester);
    expect(find.textContaining('um lugar frio'), findsOneWidget);
    expect(find.byKey(const Key('story_furnace_notice_$id')), findsNothing);

    await go(tester, StorySection.realm);
    expect(inside('ember_card', '1 de 3'), findsOneWidget);
    expect(inside('ember_card', '−5%'), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('a half typed action survives a look at another group', (tester) async {
    final db = await open(tester, const StoryScreen());
    await tester.enterText(find.byType(TextField).first, 'abro o portão');
    await go(tester, StorySection.realm);
    await go(tester, StorySection.scene);
    expect(find.text('abro o portão'), findsOneWidget);
    await close(tester, db);
  });

  testWidgets('the chronicle loads older scenes on demand', (tester) async {
    final db = await open(tester, const StoryScreen(), seed: (db) async {
      final story = StoryRepository(db);
      final now = DateTime.now();
      for (var i = 0; i < ChronicleLimit.pageSize + 1; i++) {
        final at = now.subtract(Duration(minutes: i));
        final (:arc, habits: _) = await story.getOrSyncWeeklyArc(now: now);
        await story.recordChapterBeat(
          currentArc: arc,
          locationName: 'Forja',
          playerAction: 'ação $i.',
          narration: 'n',
          triggerType: StoryTriggerType.narrative,
          now: at,
        );
      }
    });
    await go(tester, StorySection.chronicle);
    final list = find.descendant(
      of: find.byKey(const Key('chronicle_list')),
      matching: find.byType(Scrollable),
    );
    final oldest = find.textContaining('ação ${ChronicleLimit.pageSize}.');
    final more = find.byKey(const Key('chronicle_more_btn'));
    await tester.scrollUntilVisible(more, 800, scrollable: list);
    expect(oldest, findsNothing);
    await tester.tap(more);
    await settle(tester);
    await tester.scrollUntilVisible(oldest, 300, scrollable: list);
    expect(more, findsNothing);
    await close(tester, db);
  });

  testWidgets('tapping a change reports it', (tester) async {
    const npc = WorldNpc(id: 'mira', name: 'Mira');
    WorldChange? tapped;
    await tester.pumpWidget(
      testMaterialApp(
        home: Scaffold(
          body: WorldChangesList(changes: const [NpcDied(npc)], onTap: (c) => tapped = c),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.textContaining('Mira'));
    expect(StorySection.forChange(tapped!), StorySection.people);
  });

  testWidgets('the hero sheet shows the wounded score', (tester) async {
    final db = await open(tester, const CharacterScreen());
    final wounded = find.textContaining(' ferido');
    expect(wounded, findsOneWidget);
    expect(tester.widget<Text>(wounded).style!.color, AppTheme.dangerRed);
    await close(tester, db);
  });
}
