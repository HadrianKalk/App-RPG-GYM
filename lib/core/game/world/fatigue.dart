import 'dart:math' as math;

import '../combat.dart';
import '../xp_rules.dart';
import 'world_state.dart';

/// How tired the hero is of fighting. [health] and [power] are what is left of
/// the starting health and of the damage in the fights of the story.
enum FatigueLevel {
  rested(0, health: 1, power: 1),
  winded(XpRules.fatigueWinded, health: 0.85, power: 0.90),
  tired(XpRules.fatigueTired, health: 0.65, power: 0.80),
  exhausted(XpRules.fatigueExhausted, health: 0.45, power: 0.70);

  const FatigueLevel(this.from, {required this.health, required this.power});

  /// Points of fatigue from which it applies.
  final int from;
  final double health;
  final double power;

  int get healthLoss => ((1 - health) * 100).round();
  int get powerLoss => ((1 - power) * 100).round();

  static FatigueLevel of(int points) => values.lastWhere((l) => points >= l.from);
}

/// Fights in a row wear the hero out. Time, sleep and rest bring them back.
abstract final class FatigueRules {
  static WorldState strain(WorldState world, int points, {required DateTime now}) =>
      world.copyWith(
        fatigue: (world.fatigue + points).clamp(0, XpRules.fatigueMax),
        fatigueSince: () => now,
      );

  /// The hero comes out of [fight]: every fight tires, a hard one tires more.
  static WorldState afterFight(WorldState world, CombatEncounter fight, {required DateTime now}) {
    final start = FatigueLevel.of(world.fatigue).health;
    final lost = (start - fight.heroHp / fight.hero.maxHp).clamp(0.0, 1.0);
    return strain(
      world.copyWith(lastFightScene: world.sceneCount),
      XpRules.fatiguePerFight + (lost * XpRules.fatigueHealthLost).round(),
      now: now,
    );
  }

  /// What the time since the last effort gave back. A night of real sleep
  /// logged in the app after it ([hasSlept]) takes everything away.
  static WorldState recover(WorldState world, {required DateTime now, bool hasSlept = false}) {
    final since = world.fatigueSince;
    if (world.fatigue == 0) return world;
    // Tired without a fight, by staying up: it starts to heal now.
    if (since == null) return world.copyWith(fatigueSince: () => now);
    const minutesPerPoint = 60 ~/ XpRules.fatiguePerHour;
    final points = hasSlept ? world.fatigue : now.difference(since).inMinutes ~/ minutesPerPoint;
    if (points <= 0) return world;
    final left = math.max(0, world.fatigue - points);
    return world.copyWith(
      fatigue: left,
      fatigueSince: () =>
          left == 0 ? null : since.add(Duration(minutes: points * minutesPerPoint)),
    );
  }

  /// A scene goes by.
  static WorldState breathe(WorldState world) => world.fatigue == 0
      ? world
      : world.copyWith(fatigue: math.max(0, world.fatigue - XpRules.fatiguePerScene));

  /// Whoever is worn out may rest at any hour, not twice in a row.
  static bool canRest(WorldState world) =>
      FatigueLevel.of(world.fatigue) != FatigueLevel.rested &&
      (world.lastRestScene == 0 ||
          world.sceneCount - world.lastRestScene >= XpRules.storyRestScenes);

  static WorldState rest(WorldState world) => world.copyWith(
        fatigue: math.max(0, world.fatigue - XpRules.fatigueRest),
        lastRestScene: math.max(1, world.sceneCount),
      );
}
