import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/game/attributes.dart';
import '../../core/game/legendary_bosses.dart';
import '../../core/game/story.dart';
import '../../core/game/world/campaign/campaign_rules.dart';
import '../../core/game/world/fatigue.dart';
import '../../core/game/world/world_engine.dart';
import '../../core/game/world/world_furnaces.dart';
import '../../core/game/world/world_state.dart';
import '../database.dart';
import 'hero_repository.dart';
import 'history_repository.dart';
import 'story_repository.dart';

/// The world as the screens show it. [healing] counts the real activities done
/// for each open Wound, by its id.
typedef WorldView = ({WorldState world, Map<String, int> healing});

/// Loads and saves the player's world. The rules live in [WorldEngine].
class WorldRepository {
  WorldRepository(this._db, this._story);

  final AppDatabase _db;
  final StoryRepository _story;

  /// Current world, already moved to this week, with wounds healed and the
  /// finished weeks of the hero's Furnaces judged.
  Future<WorldState> load({DateTime? now}) => update((world) => world, now: now);

  /// The world, again after every scene and every real activity (which may heal
  /// a Wound), with how many activities each open Wound already has.
  Stream<WorldView> watch() => _db
      .changesOf({
        _db.worldRecords,
        _db.workoutSessions,
        _db.workoutSets,
        _db.activities,
        // The weekly goal keeps the Furnaces alight.
        _db.heroes,
      })
      .asyncMap((_) async {
        final now = DateTime.now();
        final world = await load(now: now);
        return (
          world: world,
          healing: {
            for (final w in world.activeWounds)
              w.id: (await _realActivities(w.attribute, w.takenAt, now)).length,
          },
        );
      });

  /// Applies [change] and saves only the records it touched.
  Future<WorldState> update(
    WorldState Function(WorldState world) change, {
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    final (:arc, habits: _) = await _story.getOrSyncWeeklyArc(now: current);
    return _db.transaction(() async {
      final saved = await _read();
      var world = saved == null
          ? _fromCampaignMemory(arc.memory)
          : WorldState.fromRecords(saved.values);
      world = WorldEngine.syncWeek(world, arc.weekKey);
      world = CampaignRules.releaseUnwritten(world);
      world = await _healWounds(world, current);
      world = await _settleFurnaces(world, current);
      world = await _easeFatigue(world, current);
      world = await _earnPreparation(world, current);
      world = change(world);
      await _write(saved ?? const {}, world, current);
      return world;
    });
  }

  /// Scene the player was in, as saved by [saveScene].
  Future<Map<String, dynamic>?> loadScene() async {
    final row = await (_db.select(_db.worldRecords)
          ..where((t) => t.kind.equalsValue(WorldRecordKind.scene)))
        .getSingleOrNull();
    return row == null ? null : jsonDecode(row.dataJson) as Map<String, dynamic>;
  }

  Future<void> saveScene(Map<String, dynamic> scene, {DateTime? now}) =>
      _db.into(_db.worldRecords).insertOnConflictUpdate(
            WorldRecordsCompanion.insert(
              kind: WorldRecordKind.scene,
              id: 'current',
              dataJson: jsonEncode(scene),
              updatedAt: now ?? DateTime.now(),
            ),
          );

  /// Saved records in creation order, or `null` before the first save.
  Future<Map<WorldRecordKey, (WorldRecordKind, Map<String, dynamic>)>?> _read() async {
    final rows = await (_db.select(_db.worldRecords)
          ..orderBy([(t) => OrderingTerm.asc(t.rowId)]))
        .get();
    if (rows.isEmpty) return null;
    return {
      for (final r in rows)
        (kind: r.kind, id: r.id): (r.kind, jsonDecode(r.dataJson) as Map<String, dynamic>),
    };
  }

  Future<void> _write(
    Map<WorldRecordKey, (WorldRecordKind, Map<String, dynamic>)> saved,
    WorldState world,
    DateTime now,
  ) async {
    final changed = [
      for (final MapEntry(:key, :value) in world.toRecords().entries)
        if (jsonEncode(value) case final json when json != jsonEncode(saved[key]?.$2))
          WorldRecordsCompanion.insert(
            kind: key.kind,
            id: key.id,
            dataJson: json,
            updatedAt: now,
          ),
    ];
    if (changed.isEmpty) return;
    // Updates in place: replacing the row would lose the creation order.
    await _db.batch((b) => b.insertAllOnConflictUpdate(_db.worldRecords, changed));
  }

  /// First run: people met before the world existed keep their attitude.
  static WorldState _fromCampaignMemory(CampaignMemory memory) => WorldState(
        npcs: {
          for (final n in memory.npcs)
            if (n.id.isNotEmpty)
              n.id: WorldNpc(
                id: n.id,
                name: n.name,
                trust: switch (n.attitude) { 'ally' => 40, 'hostile' => -50, _ => 0 },
                lastNote: n.lastNote,
              ),
        },
      );

  Future<WorldState> _healWounds(WorldState world, DateTime now) async {
    if (world.activeWounds.isEmpty) return world;
    final done = {
      for (final w in world.activeWounds)
        w.id: await _realActivities(w.attribute, w.takenAt, now),
    };
    return WorldEngine.healWounds(
      world,
      now: now,
      activitiesSince: (w) => done[w.id]!,
    );
  }

  Future<WorldState> _settleFurnaces(WorldState world, DateTime now) async {
    if (FurnaceRules.ownFurnaces(world).isEmpty) return world;
    return FurnaceRules.settleWeeks(
      world,
      now: now,
      goal: await HeroRepository(_db).weeklyGoal(),
      trainingDaysByWeek:
          HistoryRepository.daysByWeek(await HistoryRepository(_db).trainingDays()),
    );
  }

  /// Time gives the breath back, and a real night of sleep all of it.
  Future<WorldState> _easeFatigue(WorldState world, DateTime now) async {
    final since = world.fatigueSince;
    if (since == null) return FatigueRules.recover(world, now: now);
    final slept = await (_db.select(_db.activities)
          ..where((t) => t.timestamp.isBetweenValues(since, now) & t.type.like('sleep:%'))
          ..limit(1))
        .get();
    return FatigueRules.recover(world, now: now, hasSlept: slept.isNotEmpty);
  }

  /// Every training day prepares the hero for the boss they chose.
  Future<WorldState> _earnPreparation(WorldState world, DateTime now) async {
    final goal = await HeroRepository(_db).weeklyGoal();
    final target = LegendaryBossCatalog.byId(world.campaign.target ?? '');
    final since = world.campaign.countedDay;
    if (target == null || since == null) {
      return CampaignRules.earnPreparation(world, goal: goal, trainingDays: const [], now: now);
    }
    final main = target.primaryAttribute;
    final hasTrainedMain = !world.campaign.trained.contains(target.id) &&
        (await _realActivities(main, since, now)).isNotEmpty;
    return CampaignRules.earnPreparation(
      world,
      goal: goal,
      trainingDays: await HistoryRepository(_db).trainingDays(),
      now: now,
      trained: {if (hasTrainedMain) main},
    );
  }

  /// When each finished workout and logged activity of [attribute] happened.
  /// A whole workout counts once, however many sets it has.
  Future<List<DateTime>> _realActivities(
    Attribute attribute,
    DateTime from,
    DateTime to,
  ) async {
    final sessions = _db.workoutSessions;
    final workouts = await (_db.selectOnly(sessions, distinct: true)
          ..addColumns([sessions.id, sessions.completedAt])
          ..join([
            innerJoin(
              _db.workoutSets,
              _db.workoutSets.sessionId.equalsExp(sessions.id),
              useColumns: false,
            ),
            innerJoin(
              _db.exercises,
              _db.exercises.id.equalsExp(_db.workoutSets.exerciseId),
              useColumns: false,
            ),
          ])
          ..where(sessions.completedAt.isBetweenValues(from, to) &
              _db.workoutSets.isCompleted.equals(true) &
              _db.exercises.attribute.equalsValue(attribute)))
        .get();
    final activities = await (_db.select(_db.activities)
          ..where((t) =>
              t.timestamp.isBetweenValues(from, to) &
              t.attribute.equalsValue(attribute)))
        .get();
    return [
      for (final r in workouts) r.read(sessions.completedAt)!,
      for (final a in activities) a.timestamp,
    ]..sort();
  }
}
