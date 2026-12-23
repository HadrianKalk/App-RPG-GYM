import 'dart:async';
import 'dart:io';

import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/exercise_taxonomy.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/data/backup/backup_service.dart';
import 'package:app/data/database.dart';
import 'package:app/data/repositories/activity_repository.dart';
import 'package:app/data/repositories/character_repository.dart';
import 'package:app/data/repositories/quest_repository.dart';
import 'package:app/data/repositories/story_repository.dart';
import 'package:app/data/repositories/world_repository.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = DateTime(2026, 12, 23, 12);

  late AppDatabase db;
  late WorldRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = WorldRepository(db, StoryRepository(db));
  });
  tearDown(() => db.close());

  /// A world using every kind of record.
  WorldState eventful(WorldState w) {
    w = WorldEngine.beginScene(w, region: WorldRegion.slagBridge);
    w = WorldEngine.meetNpc(w, id: 'mira', name: 'Mira', temper: NpcTemper.outcast, faction: Faction.ashen);
    w = WorldEngine.addBond(w, npcId: 'mira', kind: BondKind.heroPromised, note: 'come back');
    // More than nine, so "deed_10" must not sort before "deed_2".
    for (var i = 0; i < 12; i++) {
      w = WorldEngine.recordDeed(
        w,
        kind: DeedKind.values[i],
        now: now,
        witnessIds: ['mira'],
        note: 'n$i',
      );
    }
    w = WorldEngine.addFact(w, 'The bridge fell', region: WorldRegion.slagBridge);
    w = WorldEngine.wound(w, attribute: Attribute.strength, cause: 'npc_ash_recruit', now: now);
    return WorldEngine.resolveScourgeFight(w, bossId: 'boss_gonnir', won: false);
  }

  void expectSame(WorldState a, WorldState b) => expect(b.toRecords(), a.toRecords());

  test('saves and reloads the whole world', () async {
    final saved = await repo.update(eventful, now: now);
    final loaded = await repo.load(now: now);
    expectSame(saved, loaded);
    expect(loaded.deeds.map((d) => d.note), [for (var i = 0; i < 12; i++) 'n$i']);
  });

  test('only rewrites what changed', () async {
    await repo.update(eventful, now: now);
    final later = now.add(const Duration(hours: 1));
    await repo.update((w) => WorldEngine.addFact(w, 'Orsk burned'), now: later);
    final touched = await (db.select(db.worldRecords)
          ..where((t) => t.updatedAt.equals(later)))
        .get();
    expect(touched.map((r) => r.kind), [WorldRecordKind.fact]);
  });

  test('a failed change saves nothing', () async {
    final before = await repo.update(eventful, now: now);
    await expectLater(
      repo.update((w) => throw StateError('boom'), now: now),
      throwsStateError,
    );
    expectSame(before, await repo.load(now: now));
  });

  test('people met before the world existed keep their attitude', () async {
    final story = StoryRepository(db);
    await story.getOrSyncWeeklyArc(now: now);
    const memory = CampaignMemory(
      npcs: [
        StoryNpcMemory(id: 'eldon', name: 'Eldon', attitude: 'ally', lastNote: 'smith'),
      ],
    );
    await db.update(db.storyRuns).write(StoryRunsCompanion(memoryJson: Value(memory.encode())));
    final world = await repo.load(now: now);
    expect(world.npcs['eldon']!.disposition, NpcDisposition.friendly);
  });

  test('backup restores the world', () async {
    final saved = await repo.update(eventful, now: now);
    final json = await BackupService(db).exportJson();
    await db.delete(db.worldRecords).go();
    await BackupService(db).restoreJson(json);
    expectSame(saved, await repo.load(now: now));
  });

  group('wounds heal with real activities', () {
    Future<void> train(String id, DateTime at, {int sets = 5, bool done = true}) async {
      await db.into(db.workoutSessions).insert(
            WorkoutSessionsCompanion.insert(id: id, title: id, startedAt: at, completedAt: Value(at)),
          );
      for (var i = 0; i < sets; i++) {
        await db.into(db.workoutSets).insert(
              WorkoutSetsCompanion.insert(
                id: '$id-$i',
                sessionId: id,
                exerciseId: 'press',
                setOrder: i,
                weightKg: 50,
                reps: 8,
                isCompleted: Value(done),
              ),
            );
      }
    }

    Future<void> log(String id, Attribute attribute, DateTime at) =>
        db.into(db.activities).insert(
              ActivitiesCompanion.insert(
                id: id,
                type: 'x',
                attribute: attribute,
                durationMinutes: 20,
                timestamp: at,
              ),
            );

    setUp(() async {
      await db.into(db.exercises).insert(
            ExercisesCompanion.insert(
              id: 'press',
              name: 'Press',
              muscleGroup: MuscleGroup.chest,
              equipment: Equipment.barbell,
              attribute: Attribute.strength,
            ),
          );
      await repo.update(
        (w) => WorldEngine.wound(w, attribute: Attribute.strength, cause: 'x', now: now),
        now: now,
      );
    });

    DateTime day(int d) => now.add(Duration(days: d));

    test('a workout counts once, and only the right attribute counts', () async {
      await train('before', day(-1));
      await train('w1', day(1));
      await train('skipped', day(1), done: false);
      await log('study', Attribute.intelligence, day(1));
      await train('w2', day(2));
      expect((await repo.load(now: day(2))).activeWounds, hasLength(1));

      await log('climb', Attribute.strength, day(3));
      final healed = await repo.load(now: day(3));
      expect(healed.activeWounds, isEmpty);
      expect(healed.scars.single.healedAt, day(3));
    });

    test('resting for a week also heals', () async {
      expect((await repo.load(now: day(6))).activeWounds, hasLength(1));
      expect((await repo.load(now: day(7))).scars, hasLength(1));
    });
  });

  test('a database from version 10 gains the world without losing data', () async {
    final dir = await Directory.systemTemp.createTemp('world_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.db');

    final old = AppDatabase(NativeDatabase(file));
    final (:arc, habits: _) = await StoryRepository(old).getOrSyncWeeklyArc(now: now);
    await old.customStatement('DROP TABLE world_records');
    await old.customStatement('PRAGMA user_version = 10');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    final story = StoryRepository(upgraded);
    expect((await upgraded.select(upgraded.storyRuns).getSingle()).weekKey, arc.weekKey);
    final world = await WorldRepository(upgraded, story).load(now: now);
    expect(world.weekKey, arc.weekKey);
    await upgraded.close();
  });

  test('watch follows scenes and counts activities that heal a Wound', () async {
    final views = StreamIterator(repo.watch());
    addTearDown(views.cancel);
    Future<WorldView> next() async {
      await views.moveNext();
      return views.current;
    }

    expect((await next()).world.activeWounds, isEmpty);

    final takenAt = DateTime.now().subtract(const Duration(hours: 2));
    await repo.update(
      (w) => WorldEngine.wound(w, attribute: Attribute.constitution, cause: 'npc_ash_recruit', now: takenAt),
    );
    var view = await next();
    expect(view.healing.values, [0]);

    await ActivityRepository(db, CharacterRepository(db), QuestRepository(db, CharacterRepository(db)))
        .completeSleep(hoursSlept: 8);
    while (view.healing.values.single == 0) {
      view = await next();
    }
    expect(view.healing.values, [1]);
  });

  test('the chronicle crosses weeks, newest first, and stops at the limit', () async {
    final story = StoryRepository(db);
    for (final (i, day) in [1, 2, 9, 16].indexed) {
      final at = DateTime(2026, 12, day, 12);
      final (:arc, habits: _) = await story.getOrSyncWeeklyArc(now: at);
      await story.recordChapterBeat(
        currentArc: arc,
        locationName: 'Forja',
        playerAction: 'a$i',
        narration: 'n$i',
        triggerType: StoryTriggerType.narrative,
        now: at,
      );
    }
    final all = await story.watchChronicle(limit: 10).first;
    expect(all.map((e) => e.chapter.playerAction), ['a3', 'a2', 'a1', 'a0']);
    expect(all.map((e) => e.chapter.weekKey).toSet(), hasLength(3));
    expect(all.every((e) => e.bossId != null), isTrue);
    expect(await story.watchChronicle(limit: 2).first, hasLength(2));
  });

  test('screens that watch different tables do not share the same trigger', () async {
    var heroes = 0;
    var worlds = 0;
    // The first listener used to decide the tables of everyone after it.
    final hero = CharacterRepository(db).watchCharacter().listen((_) => heroes++);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final world = repo.watch().listen((_) => worlds++);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final before = (heroes, worlds);
    await repo.update((w) => WorldEngine.meetNpc(w, id: 'mira', name: 'Mira'), now: now);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(heroes, before.$1);
    expect(worlds, greaterThan(before.$2));
    await hero.cancel();
    await world.cancel();
  });
}
