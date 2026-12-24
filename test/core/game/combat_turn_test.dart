import 'dart:math';

import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/legendary_bosses.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/heroes.dart';

/// Nobody dodges by luck and no ally is hit.
class _Steady implements Random {
  @override
  int nextInt(int max) => max - 1;
  @override
  double nextDouble() => .99;
  @override
  bool nextBool() => false;
}

void main() {
  // Knows every kind of blow, and lives long enough to show the rules.
  ArenaOpponent dummy({String id = 'npc_forge_colossus', int attack = 40}) => ArenaOpponent(
        id: id,
        recommendedLevel: 4,
        maxHp: 900,
        attack: attack,
        defense: 6,
        initiative: 10,
        dodgeChance: 0,
        reward: ArenaCatalog.opponents.first.reward,
      );

  /// A fight where the enemy announced [kind], or the very [blow] given.
  CombatEncounter facing(
    BlowKind kind, {
    EnemyMove? blow,
    CharacterClass hero = CharacterClass.warrior,
    int level = 10,
  }) {
    final e = CombatEngine.start(
      hero: heroForTests(characterClass: hero, score: 14, level: level),
      opponent: dummy(),
      random: Random(1),
    );
    return e.copyWith(nextMove: blow ?? EnemyMove('any_$kind', kind));
  }

  CombatEncounter play(CombatEncounter e, CombatAction action, {int die = 15, String? skill}) =>
      CombatEngine.executeTurn(e, action, skillId: skill, forcedD20: die, random: _Steady());
  Set<CombatLogKind> kinds(CombatEncounter e) => {for (final l in e.log) l.kind};
  int lost(CombatEncounter e) => e.hero.maxHp - e.heroHp;
  int dealt(CombatEncounter e) => e.opponent.maxHp - e.enemyHp;

  group('repertoires', () {
    test('every enemy of the game has its own, with blows that exist', () {
      final enemies = {
        for (final o in ArenaCatalog.opponents) o.id,
        for (final d in DungeonCatalog.dungeons) d.scaledBoss.id,
        for (final b in LegendaryBossCatalog.bosses) b.id,
        for (final b in LegendaryBeast.values)
          if (b.isWritten) b.instantiate(5).id,
      };
      expect(EnemyRepertoires.byEnemy.keys.toSet(), enemies);

      final ids = <String>{};
      for (final r in [EnemyRepertoires.common, ...EnemyRepertoires.byEnemy.values]) {
        for (final m in r.moves) {
          expect(ids.add(m.id), isTrue, reason: m.id);
          if (m.next != null) expect(r.move(m.next), isNotNull, reason: m.id);
          if (m.looksLike != null) expect(r.move(m.looksLike), isNotNull, reason: m.id);
          // Something is always being prepared.
          if (m.kind == BlowKind.charge) expect(m.next, isNotNull, reason: m.id);
        }
        for (final id in r.drill) {
          expect(r.move(id), isNotNull, reason: id);
        }
        for (final phase in [1, 2]) {
          final attacks = r.moves.where(
            (m) =>
                m.isAttack &&
                m.weight > 0 &&
                !m.needsPlates &&
                m.fromPhase <= phase &&
                m.untilPhase >= phase,
          );
          expect(attacks.length, greaterThan(1), reason: '${r.moves.first.id} phase $phase');
        }
      }
    });

    test('no two enemies ask for the same answers', () {
      final shapes = {
        for (final MapEntry(key: id, value: r) in EnemyRepertoires.byEnemy.entries)
          id: [for (final m in r.moves) '${m.kind.name}${m.power}${m.inflicts}${m.next != null}${m.looksLike != null}'].join(),
      };
      expect(shapes.values.toSet().length, shapes.length);
    });

    test('what the hero repeats is punished', () {
      double grabs(List<CombatAction> habits) {
        final random = Random(3);
        var n = 0;
        for (var i = 0; i < 4000; i++) {
          final m = EnemyMind.choose(
            const EnemyRepertoire(
              [EnemyMove('a', BlowKind.quick), EnemyMove('b', BlowKind.grab)],
              cunning: 3,
            ),
            turn: 5,
            phase: 1,
            random: random,
            habits: habits,
          );
          if (m.kind == BlowKind.grab) n++;
        }
        return n / 4000;
      }

      expect(grabs(const []), closeTo(.5, .04));
      expect(grabs(List.filled(3, CombatAction.defend)), greaterThan(.85));
    });

    test('Brannoc follows the drill until the shield falls', () {
      final r = EnemyRepertoire.of('boss_gonnir');
      for (var turn = 1; turn <= 9; turn++) {
        final m = EnemyMind.choose(r, turn: turn, phase: 1, random: Random(turn));
        expect(m.id, r.drill[(turn - 1) % r.drill.length]);
      }
    });
  });

  group('answers', () {
    test('every kind has a right answer, and no answer is right for all', () {
      for (final kind in BlowKind.values) {
        expect(CombatAnswers.best(kind), isNotEmpty, reason: kind.name);
      }
      for (final action in CombatAction.values) {
        expect(
          BlowKind.values.every((k) => CombatAnswers.of(k, action) == Answer.perfect),
          isFalse,
        );
      }
    });

    test('the right reaction takes nothing and opens the enemy', () {
      for (final (kind, reaction) in [
        (BlowKind.quick, CombatAction.parry),
        (BlowKind.heavy, CombatAction.dodge),
        (BlowKind.grab, CombatAction.dodge),
      ]) {
        final e = play(facing(kind), reaction);
        expect(lost(e), 0, reason: kind.name);
        expect(e.hasOpening, isTrue, reason: kind.name);
      }
      final open = play(facing(BlowKind.quick), CombatAction.parry)
          .copyWith(nextMove: const EnemyMove('x', BlowKind.quick));
      expect(
        dealt(play(open, CombatAction.basicStrike)),
        greaterThan(dealt(play(facing(BlowKind.quick), CombatAction.basicStrike))),
      );
    });

    test('the wrong one hurts more than doing nothing, even with a good die', () {
      for (final (kind, reaction) in [
        (BlowKind.heavy, CombatAction.parry),
        (BlowKind.sweep, CombatAction.dodge),
        (BlowKind.grab, CombatAction.parry),
      ]) {
        final wrong = play(facing(kind), reaction, die: 19);
        expect(lost(wrong), greaterThan(lost(play(facing(kind), CombatAction.basicStrike, die: 2))),
            reason: '$kind $reaction');
        expect(wrong.hasOpening, isFalse);
      }
      // Only a natural 20 saves whoever read it wrong.
      expect(lost(play(facing(BlowKind.heavy), CombatAction.parry, die: 20)), 0);
    });

    test('the right reaction with a bad die still helps', () {
      final late = play(facing(BlowKind.heavy), CombatAction.dodge, die: 2);
      expect(kinds(late), contains(CombatLogKind.heroEvadeFailed));
      expect(lost(late), greaterThan(0));
      expect(lost(late), lessThan(lost(play(facing(BlowKind.heavy), CombatAction.basicStrike, die: 2))));
    });

    test('the guard holds a sweep, half of a heavy blow and none of a grab', () {
      double share(BlowKind kind) =>
          lost(play(facing(kind), CombatAction.defend)) /
          lost(play(facing(kind), CombatAction.basicStrike, die: 2));
      expect(share(BlowKind.sweep), lessThan(.25));
      expect(share(BlowKind.heavy), inInclusiveRange(.25, .7));
      expect(share(BlowKind.grab), greaterThan(.75));
    });

    test('a strike stops a grab, but walks into a counter', () {
      final grab = play(facing(BlowKind.grab), CombatAction.basicStrike);
      expect(kinds(grab), contains(CombatLogKind.enemyInterrupted));
      expect(lost(grab), 0);
      final counter = play(facing(BlowKind.counter), CombatAction.basicStrike);
      expect(kinds(counter), contains(CombatLogKind.enemyCounter));
      expect(lost(counter), greaterThan(0));
      final patient = play(facing(BlowKind.counter), CombatAction.defend);
      expect(kinds(patient), contains(CombatLogKind.enemyWaited));
      expect(patient.hasOpening, isTrue);
    });

    test('only a heavy blow opens a closed guard', () {
      final hit = play(facing(BlowKind.guard), CombatAction.basicStrike);
      expect(kinds(hit), contains(CombatLogKind.enemyGuard));
      final heavy = play(facing(BlowKind.guard), CombatAction.heavyStrike);
      expect(kinds(heavy), contains(CombatLogKind.guardBroken));
      expect(kinds(heavy), isNot(contains(CombatLogKind.enemyGuard)));
      expect(dealt(heavy), greaterThan(dealt(hit) * 2));
    });

    test('what is being prepared comes next, unless a strong blow stops it', () {
      final r = EnemyRepertoires.byEnemy.values.firstWhere(
        (r) => r.moves.any((m) => m.kind == BlowKind.charge),
      );
      final id = EnemyRepertoires.byEnemy.entries.firstWhere((e) => e.value == r).key;
      final charge = r.moves.firstWhere((m) => m.kind == BlowKind.charge);
      final e = CombatEngine.start(
        hero: heroForTests(score: 14, level: 10),
        opponent: dummy(id: id, attack: 20),
      ).copyWith(nextMove: charge);
      expect(play(e, CombatAction.basicStrike).nextMove.id, charge.next);
      final stopped = play(e, CombatAction.heavyStrike);
      expect(kinds(stopped), contains(CombatLogKind.enemyInterrupted));
      expect(stopped.nextMove.id, isNot(charge.next));
    });
  });

  group('footing', () {
    test('a full bar puts the enemy down for a turn that ends in a finisher', () {
      var e = facing(BlowKind.quick);
      e = e.copyWith(enemyPoise: e.poiseLimit - 1);
      final limit = e.poiseLimit;
      e = play(e, CombatAction.parry);
      expect(e.isEnemyStaggered, isTrue);
      expect(lost(e), 0);

      final strike = play(e, CombatAction.basicStrike);
      final end = play(e, CombatAction.finisher, die: 1);
      expect(kinds(end), contains(CombatLogKind.heroFinisher));
      expect(dealt(end), greaterThan(dealt(strike)));
      expect(lost(end), 0);
      // Back on its feet, and harder to bring down again.
      expect(end.isEnemyStaggered, isFalse);
      expect(end.enemyPoise, 0);
      expect(end.poiseLimit, greaterThan(limit));
    });

    test('without the enemy down, there is no finisher', () {
      final e = play(facing(BlowKind.quick), CombatAction.finisher);
      expect(kinds(e), contains(CombatLogKind.heroBasicStrike));
      expect(kinds(e), isNot(contains(CombatLogKind.heroFinisher)));
    });
  });

  group('techniques', () {
    test('each class has three, learned at different levels', () {
      final ids = <String>{};
      for (final c in CharacterClass.values) {
        final skills = ClassSkillCatalog.allFor(c);
        expect([for (final s in skills) s.unlockLevel], XpRules.skillLevels, reason: c.name);
        expect(skills.every((s) => s.characterClass == c && ids.add(s.id)), isTrue);
        // Something to hit with from the first level.
        expect(skills.first.isAttack, isTrue);
      }
    });

    test('one that was not learned becomes a plain strike', () {
      final young = facing(BlowKind.quick, level: 1);
      final third = young.skills[2];
      expect(young.canUse(third), isFalse);
      expect(
        kinds(play(young, CombatAction.classSkill, skill: third.id)),
        contains(CombatLogKind.heroBasicStrike),
      );
      expect(facing(BlowKind.quick, level: 6).canUse(third), isTrue);
    });

    test('each one waits for its own turn', () {
      final start = facing(BlowKind.quick);
      final e = play(start, CombatAction.classSkill, skill: start.skills[1].id);
      expect(e.canUse(e.skills[1]), isFalse);
      expect(e.cooldownOf(e.skills[0]), 0);
    });

    test('a pact is never paid with the last drop of blood', () {
      final e = facing(BlowKind.guard, hero: CharacterClass.warlock).copyWith(heroHp: 2);
      final pact = e.skills.firstWhere((s) => s.healthCost > 0);
      expect(play(e, CombatAction.classSkill, skill: pact.id).heroHp, greaterThan(0));
    });
  });

  group('reading the enemy', () {
    test('a blow is known only after it lands, and a feint only after it fools', () {
      final r = EnemyRepertoires.byEnemy.entries.firstWhere(
        (e) => e.value.moves.any((m) => m.looksLike != null),
      );
      final feint = r.value.moves.firstWhere((m) => m.looksLike != null);
      final start = CombatEngine.start(
        hero: heroForTests(score: 14, level: 10),
        opponent: dummy(id: r.key, attack: 10),
      ).copyWith(nextMove: feint);
      expect(start.announced.id, feint.looksLike);
      expect(start.knowsBlow, isFalse);
      expect(start.mayBeFeint, isFalse);
      final fooled = play(start, CombatAction.basicStrike).copyWith(nextMove: feint);
      expect(fooled.mayBeFeint, isTrue);
    });

    test('the second half of the fight is announced once', () {
      var e = facing(BlowKind.quick);
      e = e.copyWith(enemyHp: (e.opponent.maxHp * e.repertoire.phaseAt).round());
      e = play(e, CombatAction.basicStrike);
      expect(e.enemyPhase, 2);
      e = play(e.copyWith(nextMove: const EnemyMove('x', BlowKind.quick)), CombatAction.basicStrike);
      expect(e.log.where((l) => l.kind == CombatLogKind.enemyPhase).length, 1);
    });
  });

  group('lasting effects', () {
    EnemyMove inflicting(CombatCondition c) => EnemyMove('x', BlowKind.quick, inflicts: c, turns: 2);

    test('a blow that lands leaves them, and the guard keeps them away', () {
      for (final c in CombatCondition.values) {
        bool has(CombatEncounter e) =>
            c == CombatCondition.bleed ? e.heroBleedStacks > 0 : e.heroConditions.containsKey(c);
        final start = facing(BlowKind.quick, blow: inflicting(c));
        expect(has(play(start, CombatAction.basicStrike)), isTrue, reason: c.name);
        expect(has(play(start, CombatAction.defend)), isFalse, reason: c.name);
      }
    });

    test('fear and slowness make the dice harder', () {
      final e = facing(BlowKind.quick);
      final afraid = e.copyWith(heroConditions: {CombatCondition.fear: 2});
      final slow = e.copyWith(heroConditions: {CombatCondition.slow: 2});
      expect(
        afraid.attackTarget(CombatAction.basicStrike),
        e.attackTarget(CombatAction.basicStrike) + XpRules.fearPenalty,
      );
      expect(slow.reactionTarget, e.reactionTarget + XpRules.slowPenalty);
    });

    test('burning alone does not finish the enemy', () {
      final e = facing(BlowKind.guard)
          .copyWith(enemyHp: 3, enemyConditions: {CombatCondition.burn: 3});
      expect(play(e, CombatAction.parry).status, CombatStatus.ongoing);
    });
  });

  test('the same tired blow hurts more late in the fight, on both sides', () {
    final early = facing(BlowKind.quick);
    final late = early.copyWith(turn: XpRules.tensionTurn + 6);
    expect(lost(play(late, CombatAction.basicStrike)),
        greaterThan(lost(play(early, CombatAction.basicStrike))));
    expect(dealt(play(late, CombatAction.basicStrike)),
        greaterThan(dealt(play(early, CombatAction.basicStrike))));
  });

  // The complaint that started all of this: one button won every fight.
  test('repeating one strike loses, and reading the enemy wins', () {
    double wins(CombatAction Function(CombatEncounter e) choose) {
      var won = 0;
      const rounds = 40;
      for (final opponent in ArenaCatalog.opponents) {
        for (var seed = 0; seed < rounds; seed++) {
          final random = Random(seed);
          var e = CombatEngine.start(
            hero: heroForTests(score: 11 + opponent.recommendedLevel ~/ 3, level: opponent.recommendedLevel),
            opponent: opponent,
            random: random,
          );
          while (e.status == CombatStatus.ongoing) {
            e = CombatEngine.executeTurn(e, choose(e), random: random);
          }
          if (e.status == CombatStatus.victory) won++;
        }
      }
      return won / (rounds * ArenaCatalog.opponents.length);
    }

    final spam = wins((_) => CombatAction.basicStrike);
    final reads = wins((e) {
      if (e.isEnemyStaggered) return CombatAction.finisher;
      if (e.hasOpening && e.nextMove.kind != BlowKind.counter && e.canUseClassSkill) {
        return CombatAction.classSkill;
      }
      final best = CombatAnswers.best(e.nextMove.kind).last;
      return best == CombatAction.classSkill && !e.canUseClassSkill
          ? CombatAction.heavyStrike
          : best;
    });
    expect(spam, lessThan(.5));
    expect(reads, greaterThan(spam + .3));
  });
}
