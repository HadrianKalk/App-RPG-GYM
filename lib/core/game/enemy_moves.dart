import 'dart:math' as math;

import 'combat.dart';

/// What a blow is, and so what answers it. The player learns to tell them apart
/// by how each enemy announces them.
enum BlowKind {
  /// Short and fast. Parry it.
  quick,

  /// Slow, with all the weight. Dodge it: no arm holds this.
  heavy,

  /// Wide, takes the whole floor. Hold behind the guard.
  sweep,

  /// Goes for the body and ignores the guard. Dodge, or strike first.
  grab,

  /// Gathers strength for the next turn. A strong blow breaks it.
  charge,

  /// Closed. Only a heavy blow opens it.
  guard,

  /// Waits for an attack to return it. Do not attack.
  counter,
}

/// How good an action of the hero is against a kind of blow.
enum Answer { perfect, fair, poor }

/// The table everything else reads: the rules of the turn, the enemy that
/// studies the hero and the help shown to the player.
abstract final class CombatAnswers {
  static Answer of(BlowKind kind, CombatAction action) => switch ((kind, action)) {
        (BlowKind.quick, CombatAction.parry) => Answer.perfect,
        (BlowKind.heavy || BlowKind.grab, CombatAction.dodge) => Answer.perfect,
        (BlowKind.sweep || BlowKind.counter, CombatAction.defend) => Answer.perfect,
        (BlowKind.grab, CombatAction.basicStrike) => Answer.perfect,
        (BlowKind.guard || BlowKind.charge, CombatAction.heavyStrike) => Answer.perfect,
        (BlowKind.charge, CombatAction.classSkill) => Answer.perfect,
        (BlowKind.heavy || BlowKind.sweep || BlowKind.grab, CombatAction.parry) => Answer.poor,
        (BlowKind.sweep, CombatAction.dodge) => Answer.poor,
        (BlowKind.grab, CombatAction.defend) => Answer.poor,
        (BlowKind.guard, CombatAction.basicStrike) => Answer.poor,
        (BlowKind.counter, CombatAction.basicStrike || CombatAction.heavyStrike) => Answer.poor,
        (BlowKind.heavy, CombatAction.heavyStrike) => Answer.poor,
        _ => Answer.fair,
      };

  /// What to do against [kind], best first.
  static List<CombatAction> best(BlowKind kind) =>
      [for (final a in CombatAction.values) if (of(kind, a) == Answer.perfect) a];
}

/// Lasting effects, on the hero or on the enemy.
enum CombatCondition {
  /// Loses health every turn; guarding eases it.
  bleed,

  /// Loses health every turn.
  burn,

  /// The hero misses more; the enemy hits weaker.
  fear,

  /// Half of the defense is gone.
  sunder,

  /// Harder to dodge; easier to be hit.
  slow,
}

/// One blow of an enemy. Its name and the way it is announced live in the game
/// content, under `foe.<id>.name` and `foe.<id>.tell`.
final class EnemyMove {
  const EnemyMove(
    this.id,
    this.kind, {
    this.power = 1,
    this.weight = 10,
    this.fromPhase = 1,
    this.untilPhase = 2,
    this.next,
    this.looksLike,
    this.inflicts,
    this.turns = 2,
    this.drain = 0,
    this.heal = 0,
    this.ignoresDefense = false,
    this.needsPlates = false,
  });

  final String id;
  final BlowKind kind;

  /// Share of the attack of the enemy.
  final double power;

  /// How often it is chosen. With zero it only comes after another move.
  final int weight;
  final int fromPhase;
  final int untilPhase;

  /// Blow that always follows this one, unless it is interrupted.
  final String? next;

  /// Announced exactly like this other blow: a feint.
  final String? looksLike;

  final CombatCondition? inflicts;

  /// Turns of [inflicts], or wounds opened by a bleeding.
  final int turns;

  /// Focus taken from a hero without guard.
  final int drain;

  /// Share of the maximum health recovered.
  final double heal;
  final bool ignoresDefense;

  /// Only used while the plates of a boss are whole.
  final bool needsPlates;

  bool get isAttack =>
      kind != BlowKind.guard && kind != BlowKind.charge && kind != BlowKind.counter;
}

/// How an enemy fights.
final class EnemyRepertoire {
  const EnemyRepertoire(
    this.moves, {
    this.drill = const [],
    this.cunning = 1,
    this.poise = 100,
    this.phaseAt = .5,
  });

  final List<EnemyMove> moves;

  /// Fixed order of the first phase: whoever learns it knows what comes.
  final List<String> drill;

  /// How much it learns from what the hero repeats, from 0 to 3.
  final int cunning;

  /// Impact it takes before losing its footing.
  final int poise;

  /// Share of health where the second phase begins.
  final double phaseAt;

  EnemyMove? move(String? id) {
    for (final m in moves) {
      if (m.id == id) return m;
    }
    return null;
  }

  static EnemyRepertoire of(String enemyId) =>
      EnemyRepertoires.byEnemy[enemyId] ?? EnemyRepertoires.common;
}

/// Chooses what an enemy does next.
abstract final class EnemyMind {
  static EnemyMove choose(
    EnemyRepertoire repertoire, {
    required int turn,
    required int phase,
    required math.Random random,
    EnemyMove? last,
    bool wasInterrupted = false,
    List<CombatAction> habits = const [],
    bool hasPlates = false,
    bool isWounded = true,
  }) {
    final follow = wasInterrupted ? null : repertoire.move(last?.next);
    if (follow != null) return follow;
    if (phase == 1 && repertoire.drill.isNotEmpty) {
      final step = repertoire.move(repertoire.drill[(turn - 1) % repertoire.drill.length])!;
      if (!step.needsPlates || hasPlates) return step;
    }

    final options = [
      for (final m in repertoire.moves)
        if (m.weight > 0 &&
            m.fromPhase <= phase &&
            m.untilPhase >= phase &&
            (!m.needsPlates || hasPlates) &&
            // Nobody closes up twice in a row, nor before being touched.
            (m.isAttack || ((last?.isAttack ?? false) && isWounded)))
          m,
    ];
    final weights = [
      for (final m in options)
        m.weight *
            (m.id == last?.id ? .25 : 1.0) *
            (m.kind == last?.kind ? .6 : 1.0) *
            _habit(m.kind, habits, repertoire.cunning),
    ];
    var pick = random.nextDouble() * weights.fold(0.0, (a, b) => a + b);
    for (var i = 0; i < options.length; i++) {
      pick -= weights[i];
      if (pick < 0) return options[i];
    }
    return options.last;
  }

  /// Blows that punish what the hero keeps doing are chosen more.
  static double _habit(BlowKind kind, List<CombatAction> habits, int cunning) {
    var factor = 1.0;
    for (final action in habits) {
      factor *= switch (CombatAnswers.of(kind, action)) {
        Answer.poor => 1 + cunning * .45,
        Answer.fair => 1,
        Answer.perfect => 1 / (1 + cunning * .2),
      };
    }
    return factor;
  }
}
