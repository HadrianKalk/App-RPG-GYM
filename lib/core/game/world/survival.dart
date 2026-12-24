import 'dart:math' as math;

import '../combat.dart';
import '../story.dart';
import '../xp_rules.dart';
import 'campaign/campaign_catalog.dart';
import 'fatigue.dart';
import 'world_events.dart';
import 'world_state.dart';

// Days, hunger, provisions and money: a few small counters that give weight to
// the hours. Names of enums are saved and used by the AI contract.

enum DayPeriod { morning, afternoon, night }

/// How long ago the hero last ate, in periods of the day. [health] and [power]
/// are what is left for the fights of the story, like `FatigueLevel`.
enum HungerLevel {
  fed(0, health: 1, power: 1),
  hungry(XpRules.hungerHungry, health: 0.90, power: 0.95),
  starving(XpRules.hungerStarving, health: 0.80, power: 0.85);

  const HungerLevel(this.from, {required this.health, required this.power});

  final int from;
  final double health;
  final double power;

  static HungerLevel of(int periods) => values.lastWhere((l) => periods >= l.from);
}

/// What the hero spends hours doing, without a roll and without danger.
enum StoryRoutine { sleep, work }

enum GoodsKind { coins, provisions }

/// How much changes hands. The narrator says the size, the engine the number.
enum GoodsSize {
  small(XpRules.coinsSmall, XpRules.provisionsSmall),
  fair(XpRules.coinsFair, XpRules.provisionsFair),
  large(XpRules.coinsLarge, XpRules.provisionsLarge);

  const GoodsSize(this.coins, this.provisions);

  final int coins;
  final int provisions;

  int of(GoodsKind kind) => kind == GoodsKind.coins ? coins : provisions;
}

/// Something the hero got or gave in a scene.
typedef GoodsMove = ({GoodsKind kind, GoodsSize size, bool isGain});

/// The counters, saved with the world.
final class Survival {
  const Survival({
    this.day = 1,
    this.period = DayPeriod.morning,
    this.scenesInPeriod = 0,
    this.hunger = 0,
    this.coins = XpRules.coinsAtStart,
    this.provisions = XpRules.provisionsAtStart,
    this.lastWorkDay = 0,
  });

  /// Campaigns older than this system start with the same bag as new ones.
  factory Survival.fromJson(Object? raw) {
    if (raw is! Map) return const Survival();
    int read(String key, int fallback) => (raw[key] as num?)?.toInt() ?? fallback;
    return Survival(
      day: math.max(1, read('day', 1)),
      period: DayPeriod.values.asNameMap()[raw['period']] ?? DayPeriod.morning,
      scenesInPeriod: read('scenesInPeriod', 0),
      hunger: read('hunger', 0),
      coins: read('coins', XpRules.coinsAtStart),
      provisions: read('provisions', XpRules.provisionsAtStart),
      lastWorkDay: read('lastWorkDay', 0),
    );
  }

  final int day;
  final DayPeriod period;

  /// Short scenes since the period began.
  final int scenesInPeriod;

  /// Periods since the last meal.
  final int hunger;
  final int coins;

  /// Meals in the bag, water included.
  final int provisions;
  final int lastWorkDay;

  HungerLevel get hungerLevel => HungerLevel.of(hunger);

  Map<String, dynamic> toJson() => {
        'day': day,
        'period': period.name,
        'scenesInPeriod': scenesInPeriod,
        'hunger': hunger,
        'coins': coins,
        'provisions': provisions,
        'lastWorkDay': lastWorkDay,
      };

  /// [coins] and [provisions] never leave what a bag can hold.
  Survival copyWith({
    int? day,
    DayPeriod? period,
    int? scenesInPeriod,
    int? hunger,
    int? coins,
    int? provisions,
    int? lastWorkDay,
  }) =>
      Survival(
        day: day ?? this.day,
        period: period ?? this.period,
        scenesInPeriod: scenesInPeriod ?? this.scenesInPeriod,
        hunger: math.min(hunger ?? this.hunger, XpRules.hungerMax),
        coins: (coins ?? this.coins).clamp(0, XpRules.coinsMax),
        provisions: (provisions ?? this.provisions).clamp(0, XpRules.provisionsMax),
        lastWorkDay: lastWorkDay ?? this.lastWorkDay,
      );
}

abstract final class SurvivalRules {
  static const _peopled = {
    SceneSetting.tavern,
    SceneSetting.street,
    SceneSetting.market,
    SceneSetting.temple,
    SceneSetting.hall,
    SceneSetting.camp,
  };

  // --- Time --------------------------------------------------------------------

  /// A scene went by. A long one, or one on the road, takes a whole period;
  /// a few short ones add up to it.
  static WorldState pass(WorldState world, {bool isLong = false}) {
    final s = world.survival;
    final scenes = s.scenesInPeriod + 1;
    return isLong || world.trip != null || scenes >= XpRules.scenesPerPeriod
        ? _nextPeriod(world)
        : world.copyWith(survival: s.copyWith(scenesInPeriod: scenes));
  }

  /// The day turns by itself after the night, and staying up is tiring.
  static WorldState _nextPeriod(WorldState world) {
    final s = world.survival;
    final isDawn = s.period == DayPeriod.night;
    final next = world.copyWith(
      survival: s.copyWith(
        day: isDawn ? s.day + 1 : null,
        period: isDawn ? DayPeriod.morning : DayPeriod.values[s.period.index + 1],
        scenesInPeriod: 0,
        hunger: s.hunger + 1,
      ),
    );
    return isDawn
        ? next.copyWith(
            fatigue: math.min(XpRules.fatigueMax, next.fatigue + XpRules.fatigueSleepless),
          )
        : next;
  }

  /// At night anyone can sleep; before that, only whoever is worn out.
  static bool canSleep(WorldState world) =>
      world.survival.period == DayPeriod.night || FatigueRules.canRest(world);

  static WorldState spend(WorldState world, StoryRoutine routine) => switch (routine) {
        StoryRoutine.sleep => sleep(world),
        StoryRoutine.work => work(world),
      };

  /// Sleeps until the next morning, after supper if there is any.
  static WorldState sleep(WorldState world) {
    if (!canSleep(world)) return world;
    final fed = world.survival.hunger >= XpRules.hungerSupper ? eat(world) : world;
    final s = fed.survival;
    return FatigueRules.rest(fed).copyWith(
      survival: s.copyWith(
        day: s.day + 1,
        period: DayPeriod.morning,
        scenesInPeriod: 0,
        hunger: s.hunger + DayPeriod.values.length - s.period.index,
      ),
    );
  }

  // --- Food and money ------------------------------------------------------------

  static bool canEat(WorldState world) =>
      world.survival.provisions > 0 && world.survival.hunger > 0;

  /// Eats from the bag.
  static WorldState eat(WorldState world) => canEat(world)
      ? world.copyWith(
          survival: world.survival.copyWith(
            hunger: 0,
            provisions: world.survival.provisions - 1,
          ),
        )
      : world;

  /// Somebody around sells food.
  static bool isShopNear(WorldState world) =>
      world.trip == null && _peopled.contains(world.setting);

  static bool canBuy(WorldState world) =>
      isShopNear(world) &&
      world.survival.coins >= XpRules.provisionPrice &&
      world.survival.provisions < XpRules.provisionsMax;

  static WorldState buy(WorldState world) => canBuy(world)
      ? world.copyWith(
          survival: world.survival.copyWith(
            coins: world.survival.coins - XpRules.provisionPrice,
            provisions: world.survival.provisions + 1,
          ),
        )
      : world;

  /// The biggest price the hero can pay now, if any.
  static GoodsSize? canPay(WorldState world) =>
      GoodsSize.values.where((s) => world.survival.coins >= s.coins).lastOrNull;

  /// Honest work, once a day, where there are people and light.
  static bool canWork(WorldState world) =>
      isShopNear(world) &&
      world.survival.period != DayPeriod.night &&
      world.survival.lastWorkDay != world.survival.day;

  /// Gets the pay. The hours go by with the scene, which is a long one.
  static WorldState work(WorldState world) => canWork(world)
      ? world.copyWith(
          survival: world.survival.copyWith(
            coins: world.survival.coins + XpRules.workPay,
            lastWorkDay: world.survival.day,
          ),
        )
      : world;

  /// What a beaten opponent leaves behind.
  static WorldState loot(WorldState world, CombatEncounter fight, StoryCombatTier tier) {
    if (fight.status != CombatStatus.victory) return world;
    final s = world.survival;
    final id = fight.opponent.id;
    return world.copyWith(
      survival: LegendaryBeast.byOpponentId(id) != null
          ? s.copyWith(provisions: s.provisions + GoodsSize.large.provisions)
          : s.copyWith(
              coins: s.coins +
                  (CampaignCatalog.boss(id) != null
                          ? GoodsSize.large
                          : tier == StoryCombatTier.elite
                              ? GoodsSize.fair
                              : GoodsSize.small)
                      .coins,
            ),
    );
  }

  /// Applies what changed hands in a scene. Nothing is won with a failed roll
  /// or after a fight, whose [loot] is already in the bag, and without a roll
  /// ([isRolled]) it only comes in small amounts.
  static WorldState exchange(
    WorldState world,
    Iterable<GoodsMove> moves, {
    required bool canGain,
    required bool isRolled,
  }) {
    var s = world.survival;
    for (final m in moves) {
      if (m.isGain && !canGain) continue;
      final size = m.isGain && !isRolled ? GoodsSize.small : m.size;
      final amount = m.isGain ? size.of(m.kind) : -size.of(m.kind);
      s = m.kind == GoodsKind.coins
          ? s.copyWith(coins: s.coins + amount)
          : s.copyWith(provisions: s.provisions + amount);
    }
    return world.copyWith(survival: s);
  }

  /// A meal eaten in the story, whoever paid for it.
  static WorldState dine(WorldState world) =>
      world.copyWith(survival: world.survival.copyWith(hunger: 0));

  // --- Fights ----------------------------------------------------------------------

  /// What fatigue and hunger leave of the hero's starting health and damage.
  static ({double health, double power}) strength(WorldState world) {
    final tired = FatigueLevel.of(world.fatigue);
    final hunger = world.survival.hungerLevel;
    return (health: tired.health * hunger.health, power: tired.power * hunger.power);
  }
}
