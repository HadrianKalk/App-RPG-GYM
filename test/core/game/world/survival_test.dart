import 'package:app/core/game/world/fatigue.dart';
import 'package:app/core/game/world/survival.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

WorldState _with(Survival s, {SceneSetting setting = SceneSetting.market}) =>
    WorldState(setting: setting, survival: s);

WorldState _pass(WorldState w, int periods) {
  for (var i = 0; i < periods; i++) {
    w = SurvivalRules.pass(w, isLong: true);
  }
  return w;
}

void main() {
  test('short scenes add up to a period, a long one takes it whole', () {
    var world = const WorldState();
    for (var i = 1; i < XpRules.scenesPerPeriod; i++) {
      world = SurvivalRules.pass(world);
      expect(world.survival.period, DayPeriod.morning);
    }
    expect(SurvivalRules.pass(world).survival.period, DayPeriod.afternoon);
    expect(_pass(const WorldState(), 1).survival.period, DayPeriod.afternoon);
  });

  test('the day turns by itself, and a night without sleep is tiring', () {
    final dawn = _pass(const WorldState(), 3);
    expect(dawn.survival.day, 2);
    expect(dawn.survival.period, DayPeriod.morning);
    expect(FatigueLevel.of(dawn.fatigue), FatigueLevel.winded);
  });

  test('sleeping ends the day, and only at night or when worn out', () {
    const morning = WorldState(sceneCount: 9);
    expect(SurvivalRules.canSleep(morning), isFalse);
    expect(SurvivalRules.sleep(morning), same(morning));
    expect(SurvivalRules.canSleep(morning.copyWith(fatigue: 60)), isTrue);

    final night = _pass(morning, 2).copyWith(fatigue: 60);
    final next = SurvivalRules.sleep(night);
    expect((next.survival.day, next.survival.period), (2, DayPeriod.morning));
    expect(next.fatigue, 60 - XpRules.fatigueRest);
    // Supper came out of the bag.
    expect(next.survival.provisions, XpRules.provisionsAtStart - 1);
  });

  test('one meal a day keeps hunger away; none weakens the hero', () {
    var fed = const WorldState();
    var empty = _with(const Survival(provisions: 0));
    for (var day = 0; day < 3; day++) {
      fed = SurvivalRules.sleep(_pass(fed, 2));
      empty = SurvivalRules.sleep(_pass(empty, 2));
      expect(fed.survival.hungerLevel, HungerLevel.fed);
    }
    expect(fed.survival.provisions, 0);
    expect(empty.survival.hungerLevel, HungerLevel.starving);
    expect(SurvivalRules.strength(empty).health, lessThan(SurvivalRules.strength(fed).health));
    expect(SurvivalRules.strength(empty).power, lessThan(1));
  });

  test('food is bought where there are people, with money', () {
    final market = _with(const Survival(coins: XpRules.provisionPrice, provisions: 0));
    final bought = SurvivalRules.buy(market).survival;
    expect((bought.coins, bought.provisions), (0, 1));
    expect(SurvivalRules.canBuy(market.copyWith(survival: bought)), isFalse);
    expect(SurvivalRules.canBuy(market.copyWith(setting: SceneSetting.wilds)), isFalse);
  });

  test('work pays once a day, by daylight', () {
    final paid = SurvivalRules.work(_with(const Survival()));
    expect(paid.survival.coins, XpRules.coinsAtStart + XpRules.workPay);
    expect(SurvivalRules.canWork(paid), isFalse);
    expect(SurvivalRules.canWork(SurvivalRules.sleep(_pass(paid, 2))), isTrue);
    expect(SurvivalRules.canWork(_with(const Survival(period: DayPeriod.night))), isFalse);
  });

  group('what changes hands in a scene', () {
    const prize = (kind: GoodsKind.coins, size: GoodsSize.large, isGain: true);
    const price = (kind: GoodsKind.coins, size: GoodsSize.fair, isGain: false);

    int coins(GoodsMove move, {bool canGain = true, bool isRolled = true}) =>
        SurvivalRules.exchange(
          const WorldState(),
          [move],
          canGain: canGain,
          isRolled: isRolled,
        ).survival.coins;

    test('is worth what the engine says', () {
      expect(coins(prize), XpRules.coinsAtStart + XpRules.coinsLarge);
      expect(coins(price), XpRules.coinsAtStart - XpRules.coinsFair);
      expect(coins((kind: GoodsKind.coins, size: GoodsSize.large, isGain: false)), 0);
    });

    test('gives nothing after a failure and little without a roll', () {
      expect(coins(prize, canGain: false), XpRules.coinsAtStart);
      expect(coins(price, canGain: false), lessThan(XpRules.coinsAtStart));
      expect(coins(prize, isRolled: false), XpRules.coinsAtStart + XpRules.coinsSmall);
    });
  });

  test('is saved, and older campaigns start with a full bag', () {
    const s = Survival(day: 4, period: DayPeriod.night, hunger: 5, coins: 2, lastWorkDay: 3);
    expect(Survival.fromJson(s.toJson()).toJson(), s.toJson());
    expect(Survival.fromJson(null).toJson(), const Survival().toJson());
  });

  test('the player is told what changed', () {
    final before = _with(const Survival(period: DayPeriod.night, hunger: 3));
    final after = _pass(before, 1);
    final changes = WorldChange.between(before, SurvivalRules.buy(after));
    expect(changes.whereType<DayBroke>().single.day, 2);
    expect(changes.whereType<HungerChanged>().single.level, HungerLevel.hungry);
    expect(changes.whereType<GoodsChanged>(), hasLength(2));
  });
}
