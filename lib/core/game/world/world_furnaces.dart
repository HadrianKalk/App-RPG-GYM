import '../weekly_progress.dart';
import '../xp_rules.dart';
import 'world_catalog.dart';
import 'world_map.dart';
import 'world_state.dart';

/// What became of a Furnace.
///
/// Names are saved in the database: never rename or remove one.
enum FurnaceFate {
  dark,

  /// Burns with a piece of the hero's own Ember.
  ownEmber,

  /// In the hands of a power (`FurnaceState.keeper`).
  given,

  /// The hero kept it alight, stopped training, and it died.
  burnedOut,
}

final class FurnaceState {
  const FurnaceState({
    this.fate = FurnaceFate.dark,
    this.keeper,
    this.missedWeeks = 0,
    this.nextWeek,
  });

  factory FurnaceState.fromJson(Map<String, dynamic> json) => FurnaceState(
        fate: FurnaceFate.values.asNameMap()[json['fate']] ?? FurnaceFate.dark,
        keeper: Faction.tryParse(json['keeper'] as String?),
        missedWeeks: (json['missedWeeks'] as num?)?.toInt() ?? 0,
        nextWeek: DateTime.tryParse(json['nextWeek'] as String? ?? ''),
      );

  final FurnaceFate fate;
  final Faction? keeper;

  /// Weeks in a row below the player's goal.
  final int missedWeeks;

  /// Monday of the first week not judged yet, only for [FurnaceFate.ownEmber].
  final DateTime? nextWeek;

  bool get isOwn => fate == FurnaceFate.ownEmber;

  /// The Vigil promises to look after a Furnace, and lets it die.
  bool get isLit => isOwn || (fate == FurnaceFate.given && keeper != Faction.muteVigil);

  bool get isWeak => isOwn && missedWeeks > 0;

  Map<String, dynamic> toJson() => {
        'fate': fate.name,
        'keeper': keeper?.name,
        'missedWeeks': missedWeeks,
        // A calendar day, not an instant: kept without time zone.
        'nextWeek': nextWeek?.toIso8601String(),
      };
}

/// Rules of the Furnaces: who keeps them, and what it costs the hero to keep
/// one alight.
///
/// XP and attributes are never touched here: only the health of the story
/// fights and the world.
abstract final class FurnaceRules {
  static List<String> ownFurnaces(WorldState world) =>
      [for (final id in WorldMap.allFurnaces) if (world.furnace(id).isOwn) id];

  static int litCount(WorldState world) =>
      WorldMap.allFurnaces.where((id) => world.furnace(id).isLit).length;

  static bool canLightMore(WorldState world) =>
      ownFurnaces(world).length < XpRules.furnaceMaxOwn;

  /// The hero decides when its Scourge falls, or when letting go of one they
  /// keep.
  static bool canDecide(WorldState world, String bossId) =>
      world.pendingFurnaces.contains(bossId) || world.furnace(bossId).isOwn;

  /// Part of the maximum health left to the hero in story fights.
  static double healthFactor(WorldState world) =>
      1 - ownFurnaces(world).length * XpRules.furnaceHealthCost;

  /// The Scourge [bossId] fell: its Furnace waits for the hero.
  static WorldState offer(WorldState world, String bossId) =>
      canDecide(world, bossId) || !WorldMap.allFurnaces.contains(bossId)
          ? world
          : world.copyWith(pendingFurnaces: [...world.pendingFurnaces, bossId]);

  /// Applies the hero's choice. A choice that is not allowed changes nothing.
  static WorldState decide(
    WorldState world,
    String bossId,
    FurnaceFate fate, {
    Faction? keeper,
    required DateTime now,
  }) {
    final isAllowed = canDecide(world, bossId) &&
        switch (fate) {
          FurnaceFate.dark => true,
          FurnaceFate.given => keeper != null,
          FurnaceFate.ownEmber => !world.furnace(bossId).isOwn && canLightMore(world),
          FurnaceFate.burnedOut => false,
        };
    if (!isAllowed) return world;
    final region = WorldMap.regionOf(bossId);
    final furnace = switch (fate) {
      FurnaceFate.ownEmber => FurnaceState(
          fate: fate,
          // The week it was lit is not judged: part of it is already gone.
          nextWeek: WeekCalendar.addWeeks(WeekCalendar.weekStart(now), 1),
        ),
      FurnaceFate.given => FurnaceState(fate: fate, keeper: keeper),
      _ => const FurnaceState(),
    };
    var next = world.copyWith(
      furnaces: {...world.furnaces, bossId: furnace},
      pendingFurnaces: [...world.pendingFurnaces.where((id) => id != bossId)],
    );
    next = _moveTrust(
      next,
      region,
      furnace.isOwn
          ? XpRules.furnaceLitTrust
          : furnace.isLit
              ? 0
              : -XpRules.furnaceDarkTrust,
    );
    next = _addReputation(next, switch (furnace) {
      FurnaceState(fate: FurnaceFate.dark) => {Faction.muteVigil: XpRules.furnaceDarkFavor},
      FurnaceState(keeper: Faction.ashen) => {
          Faction.ashen: XpRules.furnaceGiftFavor,
          Faction.ironCrown: -XpRules.furnaceDarkFavor,
        },
      FurnaceState(:final keeper?) => {keeper: XpRules.furnaceGiftFavor},
      _ => const {},
    });
    return furnace.isLit
        ? _setMood(next, region, from: RegionStatus.tense, to: RegionStatus.safe)
        : _setMood(next, region, from: RegionStatus.safe, to: RegionStatus.tense);
  }

  /// Judges the finished weeks of every Furnace the hero keeps alight.
  ///
  /// One week below [goal] weakens it, two in a row put it out. It is the same
  /// goal for one Furnace or three. Weeks inside a pause are not judged.
  static WorldState settleWeeks(
    WorldState world, {
    required DateTime now,
    required int goal,
    required Map<DateTime, int> trainingDaysByWeek,
  }) {
    final current = WeekCalendar.weekStart(now);
    final limit = switch (world.pausedSince) {
      final since? when since.isBefore(current) => since,
      _ => current,
    };
    var next = world;
    for (final id in ownFurnaces(world)) {
      final before = world.furnace(id);
      var week = before.nextWeek ?? current;
      var missed = before.missedWeeks;
      while (week.isBefore(limit) && missed < XpRules.furnaceMissedWeeks) {
        missed = (trainingDaysByWeek[week] ?? 0) >= goal ? 0 : missed + 1;
        week = WeekCalendar.addWeeks(week, 1);
      }
      if (week == before.nextWeek) continue;
      final isOut = missed >= XpRules.furnaceMissedWeeks;
      next = next.copyWith(
        furnaces: {
          ...next.furnaces,
          id: isOut
              ? const FurnaceState(fate: FurnaceFate.burnedOut)
              : FurnaceState(fate: FurnaceFate.ownEmber, missedWeeks: missed, nextWeek: week),
        },
        burnedNews: isOut ? [...next.burnedNews, id] : null,
      );
      if (isOut) {
        final region = WorldMap.regionOf(id);
        next = _setMood(
          _moveTrust(next, region, -XpRules.furnaceBurnedTrust),
          region,
          from: RegionStatus.safe,
          to: RegionStatus.tense,
        );
      }
    }
    return next;
  }

  /// Freezes the Furnaces while the player is hurt, ill or away. Call
  /// [settleWeeks] first: weeks already lived are not forgiven.
  static WorldState pause(WorldState world, DateTime now) => world.pausedSince != null
      ? world
      : world.copyWith(pausedSince: () => WeekCalendar.weekStart(now));

  /// Judging starts again next week: nobody has to make up for this one.
  static WorldState resume(WorldState world, DateTime now) {
    if (world.pausedSince == null) return world;
    final next = WeekCalendar.addWeeks(WeekCalendar.weekStart(now), 1);
    return world.copyWith(
      pausedSince: () => null,
      furnaces: {
        for (final MapEntry(:key, :value) in world.furnaces.entries)
          key: value.isOwn
              ? FurnaceState(fate: value.fate, missedWeeks: value.missedWeeks, nextWeek: next)
              : value,
      },
    );
  }

  static WorldState _moveTrust(WorldState world, WorldRegion region, int amount) =>
      world.copyWith(
        npcs: {
          for (final n in world.npcs.values)
            n.id: n.isAlive && n.region == region ? n.copyWith(trust: n.trust + amount) : n,
        },
      );

  static WorldState _addReputation(WorldState world, Map<Faction, int> amounts) =>
      world.copyWith(
        reputation: {
          ...world.reputation,
          for (final MapEntry(:key, :value) in amounts.entries)
            key: ((world.reputation[key] ?? 0) + value)
                .clamp(-XpRules.worldScaleMax, XpRules.worldScaleMax),
        },
      );

  static WorldState _setMood(
    WorldState world,
    WorldRegion region, {
    required RegionStatus from,
    required RegionStatus to,
  }) {
    final state = world.region(region);
    // A Scourge or ruins weigh more than any light.
    if (state.status != from) return world;
    return world.copyWith(
      regions: {
        ...world.regions,
        region: RegionState(status: to, holder: state.holder, scourgeId: state.scourgeId),
      },
    );
  }
}
