import 'dart:math';

import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/dice_match.dart';
import 'package:app/core/game/story_fight.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/world/campaign/campaign_rules.dart';
import 'package:app/core/game/world/campaign/campaign_state.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/heroes.dart';

/// Always the same number: no ally is hit, and no blow is dodged.
class _Fixed implements Random {
  _Fixed(this.value);

  final int value;

  @override
  int nextInt(int max) => value % max;
  @override
  double nextDouble() => .99;
  @override
  bool nextBool() => false;
}

void main() {
  CombatEncounter fight(
    String boss, {
    Set<String> done = const {},
    Relic? relic,
    CharacterClass hero = CharacterClass.paladin,
    Random? random,
    int score = 14,
  }) =>
      CampaignRules.startFight(
        WorldState(campaign: CampaignState(done: done, relics: {?relic}, carried: relic)),
        boss,
        heroForTests(characterClass: hero, score: score),
        random: random ?? _Fixed(2),
      );
  CombatEncounter strike(CombatEncounter e, {int die = 15, Random? random}) =>
      CombatEngine.executeTurn(e, CombatAction.basicStrike, forcedD20: die, random: random ?? _Fixed(30));
  CombatEncounter facing(CombatEncounter e, BlowKind kind) =>
      e.copyWith(nextMove: e.repertoire.moves.firstWhere((m) => m.kind == kind));
  List<CombatLogKind> kinds(CombatEncounter e) => [for (final l in e.log) l.kind];

  group('Ferrhold', () {
    const boss = 'boss_reinor';

    test('the wall holds everything but a natural 20', () {
      final start = fight(boss);
      final hit = strike(start);
      expect(kinds(hit), contains(CombatLogKind.lockHeld));
      expect(hit.legendaryPlateStacks, start.legendaryPlateStacks);
      final open = strike(fight(boss, done: {'reinorJonas', 'reinorMirela'}));
      expect(kinds(open), isNot(contains(CombatLogKind.lockHeld)));

      int dealt(CombatEncounter e) => e.opponent.maxHp - e.enemyHp;
      expect(dealt(open), greaterThan(dealt(hit) * 3));
      final lucky = strike(start, die: 20);
      expect(kinds(lucky), isNot(contains(CombatLogKind.lockHeld)));
      expect(dealt(lucky), greaterThan(dealt(open)));
    });

    test('the hero may leave only after seeing the lock', () {
      final start = fight(boss);
      expect(start.canRetreat, isFalse);
      expect(CombatEngine.retreat(start), same(start));
      final seen = strike(start);
      expect(seen.canRetreat, isTrue);
      expect(CombatEngine.retreat(seen).status, CombatStatus.retreat);
    });

    test('the tusk breaks two plates a blow and they stay broken', () {
      final start = fight(boss, relic: Relic.siegeTusk);
      expect(start.story!.attack, AttackType.impact);
      final hit = strike(start);
      expect(hit.legendaryPlateStacks, start.legendaryPlateStacks - 2);
      // He only leans his weight on whoever faces a whole wall.
      Set<String> shown(CombatEncounter e) =>
          {for (var i = 0; i < 80; i++) strike(e, random: Random(i)).nextMove.id};
      expect(shown(start), isNot(contains('reinor_lean')));
      expect(shown(fight(boss)), contains('reinor_lean'));
    });

    test('impact hurts more once the weakness is known', () {
      final keys = {'reinorJonas', 'reinorAmparo'};
      int dealt(Set<String> done, CharacterClass c) {
        final e = strike(fight(boss, done: done, hero: c));
        return e.opponent.maxHp - e.enemyHp;
      }

      expect(dealt({...keys, 'reinorWall'}, CharacterClass.templar), greaterThan(dealt(keys, CharacterClass.templar)));
      expect(dealt({...keys, 'reinorWall'}, CharacterClass.paladin), dealt(keys, CharacterClass.paladin));
    });
  });

  test('without the blow studied, the fight says so', () {
    expect(fight('boss_gonnir').story!.seesBlow, isFalse);
    expect(fight('boss_gonnir', done: {'gonnirCanteen', 'gonnirDago'}).story!.seesBlow, isTrue);
  });

  test('knowing the way in saves the hero the guards', () {
    expect(fight('boss_gonnir').heroHp, lessThan(fight('boss_gonnir').hero.maxHp));
    expect(fight('boss_gonnir', done: {'gonnirSmugglers'}).heroHp, fight('boss_gonnir').hero.maxHp);
  });

  test('Iria strikes beside the hero and stops one heavy blow', () {
    var e = strike(facing(fight('boss_gonnir', done: {'gonnirPact'}, score: 8), BlowKind.quick));
    expect(kinds(e), contains(CombatLogKind.allyStrike));
    e = facing(e, BlowKind.heavy);
    final before = e.heroHp;
    e = strike(e, die: 2);
    expect(kinds(e), contains(CombatLogKind.allyMoment));
    expect(kinds(e), isNot(contains(CombatLogKind.enemyHeavyBlow)));
    expect(e.heroHp, before);
    expect(e.story!.isMomentUsed, isTrue);
  });

  test('an ally falls after two blows and stops fighting', () {
    var e = fight('boss_gonnir', done: {'gonnirPact'}, score: 8);
    e = strike(facing(e, BlowKind.quick), die: 2, random: _Fixed(5));
    expect(kinds(e).last, CombatLogKind.allyHurt);
    e = strike(facing(e, BlowKind.quick), die: 2, random: _Fixed(5));
    expect(kinds(e).last, CombatLogKind.allyFell);
    expect(e.story!.isAllyUp, isFalse);
  });

  test('each contract broken takes strength from Morgrave', () {
    final whole = fight('boss_vadric').opponent.maxHp;
    final weak = fight('boss_vadric', done: {'vadricMother', 'vadricSmith', 'vadricDancer'});
    expect(weak.opponent.maxHp, closeTo(whole * (1 - 3 * XpRules.contractHealth), 1));
  });

  group('Lúdrigo', () {
    const boss = 'boss_kaibaron';

    test('the die on the table changes the turn', () {
      CombatEncounter turn(int face, {CombatAction action = CombatAction.basicStrike}) {
        final start = facing(
          fight(boss, done: {'kaibaronDice', 'kaibaronOlavo'}, random: _Fixed(face - 1)),
          BlowKind.quick,
        );
        expect(start.story!.houseDie, face);
        return CombatEngine.executeTurn(start, action, forcedD20: 15, random: _Fixed(30));
      }

      expect(turn(1).enemyHp, lessThan(turn(3).enemyHp));
      expect(kinds(turn(5)), contains(CombatLogKind.houseHeal));
      expect(kinds(turn(6)), contains(CombatLogKind.houseBlow));
      int second(CombatEncounter e) => e.log.firstWhere((l) => l.kind == CombatLogKind.houseBlow).damage;
      expect(second(turn(6, action: CombatAction.defend)), lessThan(second(turn(6))));
    });

    test('the swapped dice stop helping once he is warned', () {
      const w = WorldState(campaign: CampaignState(done: {'kaibaronDice'}));
      bool loaded({required bool isWarned}) =>
          CampaignRules.startFight(w, boss, heroForTests(), isWarned: isWarned).story!.isDieLoaded;
      expect(loaded(isWarned: false), isFalse);
      expect(loaded(isWarned: true), isTrue);
    });
  });

  group('dice match', () {
    double chance({required bool loaded, required int help}) {
      final random = Random(1);
      var sum = 0.0;
      for (var i = 0; i < 1500; i++) {
        sum += DiceMatch.start(isLoaded: loaded, help: help, random: random).matchChance;
      }
      return sum / 1500;
    }

    test('loaded dice are nearly hopeless and honest ones are not a promise', () {
      expect(chance(loaded: true, help: 0), closeTo(.03, .02));
      expect(chance(loaded: false, help: 0), closeTo(.44, .04));
      expect(chance(loaded: false, help: 3), inInclusiveRange(.70, .85));
    });

    test('a tie goes to the house, and three rounds end the game', () {
      final random = Random(4);
      var m = DiceMatch.start(isLoaded: false, help: 0, random: random);
      var hero = 0;
      var house = 0;
      while (!m.isOver) {
        final isWin = m.heroTotal > m.houseTotal;
        m = m.settle();
        isWin ? hero++ : house++;
        expect((m.heroRounds, m.houseRounds), (hero, house));
        expect(m.settle(), same(m));
        if (!m.isOver) m = m.nextRound(random);
      }
      expect(max(hero, house), XpRules.diceRoundsToWin);
      expect(m.matchChance, m.status == DiceMatchStatus.won ? 1 : 0);
    });

    test('one roll again per round, and each help is worth one more', () {
      final random = Random(2);
      var m = DiceMatch.start(isLoaded: false, help: 1, random: random);
      final kept = m.hero[2];
      m = m.rollAgain({0, 1}, random);
      expect(m.hero[2], kept);
      expect(m.extraRolls, 1);
      m = m.rollAgain({0}, random);
      expect(m.extraRolls, 0);
      expect(m.canRollAgain, isFalse);
      expect(m.rollAgain({0}, random), same(m));
    });

    test('the odds shown are the real ones', () {
      expect(HouseDice.chances(loaded: true).last, .5);
      final m = DiceMatch.start(isLoaded: false, help: 0, random: Random(9));
      final all = m.roundChance({0, 1, 2});
      var wins = 0;
      final random = Random(7);
      for (var i = 0; i < 20000; i++) {
        if (m.rollAgain({0, 1, 2}, random).isWinningRound) wins++;
      }
      expect(wins / 20000, closeTo(all, .02));
    });
  });
}
