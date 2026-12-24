import 'dart:convert';

import 'package:app/app/ui/pixel_button.dart';
import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/hero_profile.dart';
import 'package:app/core/game/legendary_bosses.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/campaign/campaign_state.dart';
import 'package:app/core/game/world/survival.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/xp_event.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/character_repository.dart';
import 'package:app/data/repositories/hero_repository.dart';
import 'package:app/data/repositories/providers.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:app/features/arena/presentation/arena_screen.dart';
import 'package:app/features/story/domain/gemini_story_narrator.dart';
import 'package:app/features/story/domain/story_narrator.dart';
import 'package:app/features/story/domain/template_story_narrator.dart';
import 'package:app/features/story/presentation/story_screen.dart';
import 'package:app/l10n/l10n.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  /// With [isAtBoss], the hero trained enough and stands at the door of one.
  Future<AppDatabase> seedHeroDb(WidgetTester tester, {bool isAtBoss = false}) async {
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await HeroRepository(db).createHero(
        name: 'Kaelen',
        form: HeroForm.masculine,
        origin: HeroOrigin.scholar,
      );
      await CharacterRepository(db).addXp(
        XpEvent(
          id: 'seed_int',
          attribute: Attribute.intelligence,
          amount: 400,
          source: XpSource.pomodoroStudy,
          timestamp: DateTime.now(),
        ),
      );
      // Give 1 real-world Inspiration via dailyQuest.
      await db.into(db.xpLedger).insert(
            XpLedgerCompanion.insert(
              id: 'seed_insp',
              attribute: Attribute.intelligence,
              amount: 50,
              source: XpSource.dailyQuest,
              timestamp: DateTime.now(),
            ),
          );
      if (isAtBoss) {
        await WorldRepository(db, StoryRepository(db)).update(
          (w) => w.copyWith(
            sceneCount: 5,
            currentRegion: WorldRegion.obsidianGate,
            campaign: const CampaignState(
              target: 'boss_gonnir',
              heard: {'boss_gonnir'},
              preparation: {'boss_gonnir': 7},
            ),
          ),
          now: DateTime.now(),
        );
      }
    });
    return db;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> disposeApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets(
    'Story Mode runs free-text D20 check with Inspiration re-roll and logs Chronicle',
    (tester) async {
      final db = await seedHeroDb(tester);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StoryScreen(),
          ),
        ),
      );
      await settle(tester);

      expect(find.byKey(const Key('story_scene_card')), findsOneWidget);

      // Force natural 2 (normal miss vs DC 13+) via TesterModeNotifier so the
      // Inspiration Re-roll flow triggers before combat escalation.
      final storyCtx = tester.element(find.byKey(const Key('story_scene_card')));
      ProviderScope.containerOf(storyCtx)
          .read(testerModeProvider.notifier)
          .setForcedD20(2);

      // Type a free-text Charisma action (CAR = 10 -> total 4 vs DC 13 = Miss).
      final input = find.byKey(const Key('story_free_input'));
      final sendBtn = find.byKey(const Key('story_send_action_btn'));
      await tester.ensureVisible(input);
      await settle(tester);
      await tester.enterText(input, 'Vou persuadir o guarda');
      await tester.ensureVisible(sendBtn);
      await settle(tester);
      await tester.tap(sendBtn);
      await settle(tester);

      // The die fails: the player may accept it or spend Inspiration.
      Future<void> throwDie(Key button) async {
        await tester.tap(find.byKey(button));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump();
      }

      expect(find.byKey(const Key('d20_interactive_dialog')), findsOneWidget);
      await throwDie(const Key('d20_dialog_tap_area'));
      expect(find.text('Falha'), findsOneWidget);
      expect(find.text('Aceitar o resultado'), findsOneWidget);

      await throwDie(const Key('story_reroll_inspiration_btn'));

      // Only one second chance per check.
      expect(find.byKey(const Key('story_reroll_inspiration_btn')), findsNothing);
      await tester.tap(find.byKey(const Key('d20_dialog_continue_hint')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await settle(tester);
      expect(
        ProviderScope.containerOf(tester.element(find.byType(StoryScreen)))
            .read(characterStreamProvider)
            .value
            ?.inspirationCount,
        0,
      );

      // Verify D20 banner rendered with the accepted roll.
      // The list is lazy, so walk it from the top until the banner is built.
      final banner = find.byKey(const Key('d20_roller_banner'));
      final list = find.byType(Scrollable).first;
      await tester.drag(list, const Offset(0, 5000));
      await settle(tester);
      await tester.scrollUntilVisible(banner, 150, scrollable: list);
      await settle(tester);
      expect(banner, findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('d20_natural_value'))).data,
        '2',
      );

      // Open Chronicle Log and confirm the beat + Inspiration crit were persisted.
      await tester.tap(find.byKey(const Key('section_chronicle')));
      await settle(tester);
      expect(find.textContaining('persuadir o guarda'), findsWidgets);

      await disposeApp(tester, db);
    },
  );

  testWidgets(
    'a story fight opens over the story, cannot be left half-way and is narrated',
    (tester) async {
      final db = await seedHeroDb(tester, isAtBoss: true);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StoryScreen(),
          ),
        ),
      );
      await settle(tester);

      // The door of a boss the hero is ready for is among the actions.
      final door = find.byKey(const Key('story_choice_confront'));
      await tester.scrollUntilVisible(door, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(door);
      await settle(tester);
      final fightBtn = find.byKey(const Key('confront_fight'));
      await tester.scrollUntilVisible(fightBtn, 200, scrollable: find.byType(Scrollable).last);
      await tester.tap(fightBtn);
      await settle(tester);
      final start = find.byKey(const Key('story_fight_btn'));
      await tester.scrollUntilVisible(start, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(start);
      await settle(tester);
      expect(find.byKey(const Key('combat_stage_widget')), findsOneWidget);

      // The system back button does not skip the consequences.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byKey(const Key('combat_stage_widget')), findsOneWidget);

      // Fight until somebody falls.
      final leave = find.byKey(const Key('combat_back_to_arena_btn'));
      final strike = find.byKey(const Key('combat_action_basic'));
      final list = find.byType(Scrollable).first;
      for (var turn = 0; turn < 40; turn++) {
        // The list is lazy: the buttons only exist once scrolled to.
        for (var i = 0;
            i < 10 && strike.evaluate().isEmpty && leave.evaluate().isEmpty;
            i++) {
          await tester.drag(list, const Offset(0, -200));
          await tester.pump(const Duration(milliseconds: 100));
        }
        if (leave.evaluate().isNotEmpty) break;
        await tester.ensureVisible(strike);
        await tester.pump();
        await tester.tap(strike);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.byKey(const Key('d20_dialog_tap_area')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump();
        await tester.tap(find.byKey(const Key('d20_dialog_continue_hint')));
        await settle(tester);
      }
      await tester.ensureVisible(leave);
      await tester.pump();
      await tester.tap(leave);
      await settle(tester);

      // Back in the story, with the aftermath in the chronicle.
      expect(find.byKey(const Key('combat_stage_widget')), findsNothing);
      expect(find.byKey(const Key('story_scene_card')), findsOneWidget);
      final chapters = await tester.runAsync(() => db.select(db.storyChapters).get());
      // The confrontation and what came of it.
      expect(chapters, hasLength(2));
      expect(tester.takeException(), isNull);

      await disposeApp(tester, db);
    },
  );

  testWidgets('the bag shows the day and lets the hero eat and buy food', (tester) async {
    final db = await seedHeroDb(tester);
    await tester.runAsync(
      () => WorldRepository(db, StoryRepository(db)).update(
        (w) => w.copyWith(
          setting: SceneSetting.market,
          survival: const Survival(hunger: 5, coins: 3, provisions: 1),
        ),
        now: DateTime.now(),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          locale: Locale('pt'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StoryScreen(),
        ),
      ),
    );
    await settle(tester);
    expect(find.text('Dia 1 · Manhã'), findsOneWidget);

    await tester.tap(find.byKey(const Key('story_survival_bar')));
    await settle(tester);
    bool isOn(String key) =>
        tester.widget<PixelButton>(find.byKey(Key(key))).onPressed != null;
    for (final key in ['survival_eat', 'survival_buy']) {
      expect(isOn(key), isTrue);
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await settle(tester);
      // Not hungry any more, then out of money.
      expect(isOn(key), isFalse);
    }
    final bag = await tester.runAsync(
      () => WorldRepository(db, StoryRepository(db)).load(now: DateTime.now()),
    );
    expect((bag!.survival.hunger, bag.survival.coins, bag.survival.provisions), (0, 0, 1));
    await disposeApp(tester, db);
  });

  testWidgets(
    'a thrown die cannot be dodged by tapping outside the dialog',
    (tester) async {
      final db = await seedHeroDb(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StoryScreen(),
          ),
        ),
      );
      await settle(tester);
      ProviderScope.containerOf(tester.element(find.byType(StoryScreen)))
          .read(testerModeProvider.notifier)
          .setForcedD20(1);
      final choice = find.byKey(const Key('story_choice_run'));
      await tester.scrollUntilVisible(choice, 200, scrollable: find.byType(Scrollable).first);
      await settle(tester);
      await tester.tap(choice);
      await settle(tester);

      // Before the throw, backing off is free.
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(find.byKey(const Key('d20_interactive_dialog')), findsNothing);
      expect(await tester.runAsync(() => db.select(db.storyChapters).get()), isEmpty);

      await tester.ensureVisible(choice);
      await tester.pump();
      await tester.tap(choice);
      await settle(tester);
      await tester.tap(find.byKey(const Key('d20_dialog_tap_area')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      expect(find.text('1 NATURAL! DESASTRE'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(await tester.runAsync(() => db.select(db.storyChapters).get()), hasLength(1));

      // A disaster is not a fight: something else goes wrong.
      expect(find.byKey(const Key('story_fight_btn')), findsNothing);
      expect(find.textContaining('Consequência: '), findsOneWidget);

      // A fight the player picks waits for them to read the scene.
      final attack = find.byKey(const Key('story_choice_choice_ambush'));
      await tester.ensureVisible(attack);
      await tester.pump();
      await tester.tap(attack);
      await settle(tester);
      final fight = find.byKey(const Key('story_fight_btn'));
      await tester.ensureVisible(fight);
      await tester.pump();
      expect(find.byKey(const Key('story_free_input')), findsNothing);

      await tester.tap(fight);
      await settle(tester);
      expect(find.byKey(const Key('combat_stage_widget')), findsOneWidget);
      await disposeApp(tester, db);
    },
  );

  testWidgets(
    'the player calls the AI back when the narrator goes offline',
    (tester) async {
      final db = await seedHeroDb(tester);
      var isUp = false;
      final asked = <String>[];
      final narrator = GeminiStoryNarrator(
        apiKey: 'key',
        poster: ({required url, required body, timeout = Duration.zero}) async {
          asked.add(jsonEncode(body['contents']));
          if (!isUp) throw Exception('AI HTTP 429: {"error":{"message":"Quota exceeded"}}');
          return jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': jsonEncode({'narration': 'A ponte range.', 'triggerType': 'narrative'})},
                  ],
                },
              },
            ],
          });
        },
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            storyNarratorProvider.overrideWithValue(narrator),
          ],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StoryScreen(),
          ),
        ),
      );
      await settle(tester);
      // The first scene is written by the game: nothing to call back.
      final notice = find.byKey(const Key('story_ai_fallback_banner'));
      expect(notice, findsNothing);

      final input = find.byKey(const Key('story_free_input'));
      await tester.scrollUntilVisible(input, 200, scrollable: find.byType(Scrollable).first);
      await tester.enterText(input, 'Olho em volta');
      await tester.ensureVisible(find.byKey(const Key('story_send_action_btn')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('story_send_action_btn')));
      await settle(tester);
      expect(notice, findsOneWidget);
      expect(find.textContaining('limite de uso do Google'), findsOneWidget);

      Future<void> retry() async {
        final button = find.byKey(const Key('story_ai_retry_btn'));
        await tester.ensureVisible(button);
        await settle(tester);
        await tester.tap(button);
        await settle(tester);
      }

      await retry();
      expect(find.textContaining('ainda não respondeu'), findsOneWidget);

      isUp = true;
      await retry();
      expect(notice, findsNothing);
      expect(asked.last, contains('Olho em volta'));
      expect(
        tester.widget<Text>(find.byKey(const Key('story_narration_text'))).data,
        startsWith('A ponte range.'),
      );
      await disposeApp(tester, db);
    },
  );

  testWidgets(
    'a refused command warns the player and changes nothing',
    (tester) async {
      final db = await seedHeroDb(tester);
      final narrator = _RefusingNarrator();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            storyNarratorProvider.overrideWithValue(narrator),
          ],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StoryScreen(),
          ),
        ),
      );
      await settle(tester);
      String narration() =>
          tester.widget<Text>(find.byKey(const Key('story_narration_text'))).data!;
      final before = narration();

      Future<void> send() async {
        final btn = find.byKey(const Key('story_send_action_btn'));
        await tester.ensureVisible(btn);
        await settle(tester);
        await tester.tap(btn);
        await settle(tester);
      }

      final input = find.byKey(const Key('story_free_input'));
      await tester.scrollUntilVisible(input, 200, scrollable: find.byType(Scrollable).first);
      narrator.refuse = true;
      await tester.enterText(input, 'algo proibido');
      await send();

      expect(find.text('A IA recusou este comando'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ai_refusal_ok_btn')));
      await settle(tester);

      // Same scene, text kept to be rewritten, nothing in the chronicle.
      expect(find.byKey(const Key('ai_refusal_dialog')), findsNothing);
      expect(narration(), before);
      expect(tester.widget<TextField>(input).controller!.text, 'algo proibido');
      expect(await tester.runAsync(() => db.select(db.storyChapters).get()), isEmpty);

      // If only the result is refused, the roll stands and is still told.
      narrator.refuse = false;
      narrator.refuseOutcome = true;
      ProviderScope.containerOf(tester.element(find.byType(StoryScreen)))
          .read(testerModeProvider.notifier)
          .setForcedD20(15);
      await tester.enterText(input, 'Vou persuadir o guarda');
      await send();
      await tester.tap(find.byKey(const Key('d20_dialog_tap_area')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      await tester.tap(find.byKey(const Key('d20_dialog_continue_hint')));
      await settle(tester);
      expect(find.text('A IA recusou esta cena'), findsOneWidget);
      await tester.tap(find.byKey(const Key('ai_refusal_ok_btn')));
      await settle(tester);
      expect(await tester.runAsync(() => db.select(db.storyChapters).get()), hasLength(1));

      await disposeApp(tester, db);
    },
  );

  testWidgets(
    'Legendary Bosses mode lets Tester challenge the first boss (18-boss catalog)',
    (tester) async {
      final db = await seedHeroDb(tester);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(
            locale: Locale('pt'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ArenaScreen(),
          ),
        ),
      );
      await settle(tester);

      // Enable Tester Mode so all 18 Legendary Bosses are unlocked.
      await tester.tap(find.byKey(const Key('open_tester_panel_btn')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('tester_preset_16')));
      await settle(tester);
      await tester.tap(find.byIcon(Icons.close));
      await settle(tester);

      final legBtn = find.byKey(const Key('combat_mode_legendary_btn'));
      await tester.scrollUntilVisible(
        legBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await settle(tester);
      await tester.tap(legBtn);
      await settle(tester);

      expect(find.textContaining('TODOS OS 18 LENDÁRIOS'), findsOneWidget);

      final bossBtn = find.byKey(
        Key('legendary_challenge_${LegendaryBossCatalog.bosses.first.id}'),
      );
      await tester.scrollUntilVisible(
        bossBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await settle(tester);
      await tester.tap(bossBtn);
      await settle(tester);

      expect(find.byKey(const Key('combat_stage_widget')), findsOneWidget);
      expect(find.textContaining("Vel'Morrow"), findsOneWidget);

      await disposeApp(tester, db);
    },
  );
}

/// Offline narrator that refuses on demand, like the AI would.
class _RefusingNarrator implements StoryNarrator {
  final _offline = const TemplateStoryNarrator();
  bool refuse = false;
  bool refuseOutcome = false;

  Future<StorySceneResponse> _maybe(Future<StorySceneResponse> scene, bool refused) async =>
      refused ? (await scene).asRefused() : scene;

  @override
  Future<StorySceneResponse> advanceScene(StoryNarrationContext context) =>
      _maybe(_offline.advanceScene(context), refuse);

  @override
  Future<StorySceneResponse> narrateSkillCheckOutcome({
    required StoryNarrationContext context,
    required StorySkillCheckSpec check,
    required StoryCheckResult result,
    required bool usedInspirationReroll,
  }) =>
      _maybe(
        _offline.narrateSkillCheckOutcome(
          context: context,
          check: check,
          result: result,
          usedInspirationReroll: usedInspirationReroll,
        ),
        refuseOutcome,
      );

  @override
  Future<StorySceneResponse> narrateCombatOutcome({
    required StoryNarrationContext context,
    required StoryCombatSpec combat,
    required CombatEncounter finishedEncounter,
  }) =>
      _maybe(
        _offline.narrateCombatOutcome(
          context: context,
          combat: combat,
          finishedEncounter: finishedEncounter,
        ),
        refuseOutcome,
      );
}
