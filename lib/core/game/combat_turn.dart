import 'dart:math' as math;

import 'attributes.dart';
import 'combat.dart';
import 'legendary_bosses.dart';
import 'story_fight.dart';
import 'world/campaign/campaign_catalog.dart';
import 'xp_rules.dart';

/// One round of a fight being resolved.
///
/// The opponent already announced its blow, and the hero answers. Rules of the
/// answers in [CombatAnswers]; numbers in [XpRules].
final class CombatTurn {
  CombatTurn(this.state, this.random, {this.forcedD20})
      : heroHp = state.heroHp,
        heroFocus = state.heroFocus,
        enemyHp = state.enemyHp,
        heroBuff = state.heroBuffTurns,
        enemyWeaken = state.enemyWeakenTurns,
        isStunned = state.enemyStunned,
        poise = state.enemyPoise,
        barrier = state.legendaryBarrierTurns,
        plates = state.legendaryPlateStacks,
        bossPhase = state.legendaryPhase,
        phase = state.enemyPhase,
        bleed = state.heroBleedStacks,
        exposed = state.legendaryExposedTurns,
        story = state.story,
        lastRoll = state.lastRoll,
        cooldowns = {
          for (final MapEntry(:key, :value) in state.cooldowns.entries)
            if (value > 1) key: value - 1,
        },
        heroConditions = {...state.heroConditions},
        enemyConditions = {...state.enemyConditions},
        log = [...state.log];

  final CombatEncounter state;
  final math.Random random;
  final int? forcedD20;

  int heroHp;
  int heroFocus;
  int enemyHp;
  int heroBuff;
  int enemyWeaken;
  bool isStunned;
  int poise;
  int barrier;
  int plates;
  int bossPhase;
  int phase;
  int bleed;
  int exposed;
  StoryFight? story;
  D20RollResult? lastRoll;
  final Map<String, int> cooldowns;
  final Map<CombatCondition, int> heroConditions;
  final Map<CombatCondition, int> enemyConditions;
  final List<CombatLogEntry> log;

  late CombatAction action;
  int repeated = 1;

  /// An attack of the hero landed this turn.
  bool hasLanded = false;
  bool hasShaken = false;

  /// The blow of the enemy will not happen.
  bool isInterrupted = false;

  /// Lost its footing in this very turn.
  bool hasFallen = false;
  bool isCounterDue = false;
  bool hasOpening = false;

  /// What reaches the hero, from the reaction they chose.
  double damageTaken = 1;
  bool isGuarding = false;
  bool isEvaded = false;

  CombatStats get hero => state.hero;
  EnemyMove get move => state.nextMove;
  ArenaOpponent get enemy => state.opponent;

  /// Both sides hit harder as the fight drags on.
  double get _tension =>
      1 + math.max(0, state.turn - XpRules.tensionTurn) * XpRules.tensionPerTurn;

  /// Health the enemy recovers: less and less in a long fight.
  int _enemyHeal(double share, {int least = 1}) {
    final healed = math.max(least, (enemy.maxHp * share / (_tension * _tension)).round());
    enemyHp = math.min(enemy.maxHp, enemyHp + healed);
    return healed;
  }

  bool _has(LegendaryMechanicKind kind) => state.legendaryBoss?.hasMechanic(kind) ?? false;

  void _note(
    CombatLogKind kind, {
    int damage = 0,
    int heal = 0,
    D20RollResult? roll,
    String? skillId,
    String? moveId,
    CombatCondition? condition,
  }) =>
      log.add(CombatLogEntry(
        turn: state.turn,
        kind: kind,
        damage: damage,
        heal: heal,
        isCritical: roll?.isCriticalHit ?? false,
        roll: roll,
        skillId: skillId,
        moveId: moveId,
        condition: condition,
      ));

  void _heal(int amount) => heroHp = math.min(hero.maxHp, heroHp + amount);
  void _hurt(int amount) => heroHp = math.max(0, heroHp - amount);
  void _focus(int amount) => heroFocus = (heroFocus + amount).clamp(0, hero.maxFocus);

  CombatEncounter play(CombatAction chosen, {ClassSkill? skill}) {
    action = chosen;
    final technique = skill ?? state.skill;
    // Whatever cannot be paid for becomes a plain strike.
    final isAllowed = switch (action) {
      CombatAction.classSkill => state.canUse(technique),
      CombatAction.heavyStrike => state.canUseHeavyStrike,
      CombatAction.finisher => state.isEnemyStaggered,
      CombatAction.heroicInspiration => state.canUseInspiration,
      _ => true,
    };
    if (!isAllowed) action = CombatAction.basicStrike;
    // Two different techniques are not the same move.
    repeated = state.lastHeroAction == action && action != CombatAction.classSkill
        ? state.repeatedHeroActionCount + 1
        : 1;

    switch (action) {
      case CombatAction.basicStrike:
        _focus(XpRules.strikeFocus);
        _attack(multiplier: 1, poiseDamage: XpRules.strikePoise);
      case CombatAction.heavyStrike:
        _focus(-XpRules.heavyStrikeFocus);
        damageTaken = CombatAnswers.of(move.kind, action) == Answer.poor
            ? XpRules.heavyStrikeRisk
            : XpRules.heavyStrikeExposure;
        _attack(
          multiplier: XpRules.heavyStrikeDamage,
          poiseDamage: XpRules.heavyStrikePoise,
          breaksGuard: true,
        );
      case CombatAction.classSkill:
        _technique(technique);
      case CombatAction.parry || CombatAction.dodge:
        _react(action);
      case CombatAction.defend:
        _guard();
      case CombatAction.heroicInspiration:
        _focus(6);
        _attack(
          multiplier: 1.65,
          poiseDamage: 30,
          ignoresDefense: true,
          forcedNatural: 20,
          breaksGuard: true,
          kind: CombatLogKind.heroInspirationStrike,
        );
      case CombatAction.finisher:
        _attack(
          multiplier: XpRules.finisherDamage,
          poiseDamage: 0,
          isCertain: true,
          ignoresDefense: true,
          kind: CombatLogKind.heroFinisher,
        );
    }

    _campaignAnswer();
    if (enemyHp <= 0) {
      _note(CombatLogKind.victory);
      return _snapshot(status: CombatStatus.victory);
    }

    _bossReaction();
    if (heroHp > 0) _enemyTurn();
    return _endOfRound();
  }

  // --- Hero ------------------------------------------------------------------

  int _rollHero() {
    final first = forcedD20 ?? CombatEngine.rollD20(random);
    final fight = story;
    if (fight != null &&
        fight.dropsShield &&
        fight.knowsWeakness &&
        !fight.isOpeningUsed &&
        enemyHp <= (enemy.maxHp * .35).round()) {
      // Better of two dice, once, when Brannoc drops the shield.
      story = fight.copyWith(isOpeningUsed: true);
      return math.max(first, CombatEngine.rollD20(random));
    }
    return first;
  }

  /// Rolls and lands an attack. The answer to the announced blow is applied
  /// here: what it breaks, and what it walks into.
  bool _attack({
    required double multiplier,
    required int poiseDamage,
    int hits = 1,
    Attribute? attribute,
    bool ignoresDefense = false,
    bool breaksGuard = false,
    bool isCertain = false,
    bool forceCritical = false,
    int? forcedNatural,
    ClassSkill? skill,
    CombatLogKind? kind,
  }) {
    final natural = forcedNatural ?? _rollHero();
    final roll = CombatEngine.resolveD20Check(
      hero: hero,
      attribute: attribute ?? hero.primaryAttackAttribute,
      targetNumber: state.attackTarget(action),
      naturalRoll: isCertain ? math.max(2, natural) : natural,
      forceCritical: forceCritical || isCertain,
    );
    lastRoll = roll;
    if (roll.isCriticalFumble) {
      final recoil = math.max(
        2,
        (hero.maxHp * XpRules.combatFumbleSelfDamageFraction).round(),
      );
      _hurt(recoil);
      _note(CombatLogKind.heroCriticalFumble, damage: recoil, roll: roll, skillId: skill?.id);
      return false;
    }
    if (!roll.isHit) {
      _note(CombatLogKind.enemyDodged, roll: roll, skillId: skill?.id);
      return false;
    }

    hasLanded = true;
    final isActive = !state.isEnemyStaggered && !isStunned;
    final isClosed = isActive && move.kind == BlowKind.guard;
    final isWaiting = isActive && move.kind == BlowKind.counter && !roll.isCriticalHit;
    final facing = isClosed
        ? (breaksGuard || roll.isCriticalHit
            ? XpRules.guardBrokenDamage
            : action == CombatAction.classSkill
                ? XpRules.guardSkillDamage
                : XpRules.guardStrikeDamage)
        : isWaiting
            ? XpRules.counteredDamage
            : 1.0;

    var total = 0;
    for (var i = 0; i < hits; i++) {
      total += _damage(roll, multiplier * facing, ignoresDefense: ignoresDefense);
    }
    enemyHp = math.max(0, enemyHp - total);
    var healed = 0;
    if (skill != null && skill.selfHealFraction > 0) {
      healed = math.max(hero.healBonus, (total * skill.selfHealFraction).round());
      _heal(healed);
    }
    _note(
      kind ??
          switch (action) {
            CombatAction.classSkill => CombatLogKind.heroClassSkill,
            CombatAction.heavyStrike => CombatLogKind.heroHeavyStrike,
            _ => CombatLogKind.heroBasicStrike,
          },
      damage: total,
      heal: healed,
      roll: roll,
      skillId: skill?.id,
    );
    _crack(roll);

    if (isClosed && (breaksGuard || roll.isCriticalHit)) {
      isInterrupted = true;
      _note(CombatLogKind.guardBroken, moveId: move.id);
      _shake(XpRules.interruptPoise);
    } else if (isActive && _breaks(roll)) {
      isInterrupted = true;
      _note(CombatLogKind.enemyInterrupted, moveId: move.id);
      _shake(XpRules.interruptPoise);
    }
    // Magic is thrown from where the counter does not reach.
    isCounterDue = isWaiting && !(skill?.ignoresDefense ?? false);
    _shake(roll.isCriticalHit ? poiseDamage * 2 : poiseDamage);
    return true;
  }

  /// Whether the blow that landed stops what the enemy was starting.
  bool _breaks(D20RollResult roll) => switch (move.kind) {
        BlowKind.charge => action != CombatAction.basicStrike || roll.isCriticalHit,
        BlowKind.grab => action == CombatAction.basicStrike || roll.isCriticalHit,
        _ => false,
      };

  int _damage(D20RollResult roll, double multiplier, {required bool ignoresDefense}) {
    // Higher (d20 + modifier) makes a cleaner cut.
    final precision =
        .85 + (roll.naturalRoll + math.max(0, roll.attributeModifier)) / 20 * .45;
    final isAdapted = _has(LegendaryMechanicKind.tacticalAdaptation) && repeated >= 2;
    var raw = hero.attackPowerFor(roll.attribute) *
        XpRules.heroBlowScale *
        multiplier *
        precision *
        _tension *
        (heroBuff > 0 ? 1.25 : 1) *
        (state.hasOpening ? XpRules.openingDamage : 1) *
        (state.isEnemyStaggered ? XpRules.staggeredDamage : 1) *
        (plates > 0 ? .80 : 1) *
        (isAdapted ? .65 : 1) *
        (barrier > 0 && action != CombatAction.heroicInspiration ? .75 : 1);
    if (roll.isCriticalHit) raw *= XpRules.combatCriticalMultiplier;
    final armor = ignoresDefense
        ? 0.0
        : enemy.defense *
            XpRules.heroBlowScale *
            (enemyConditions.containsKey(CombatCondition.sunder) ? .5 : 1);
    final fight = story;
    final campaign = fight == null
        ? 1.0
        : (fight.isLocked && roll.naturalRoll != 20 ? XpRules.lockedDamage : 1) *
            (fight.hitsWeakness ? XpRules.weaknessDamage : 1) *
            ((fight.houseDie ?? 3) <= 2 ? XpRules.houseLuckDamage : 1);
    return math.max(1, (math.max(raw * .3, raw - armor) * campaign).round());
  }

  /// Plates and barriers of the bosses.
  void _crack(D20RollResult roll) {
    final isStrong = action != CombatAction.basicStrike;
    final force = (isStrong ? 1 : 0) + (roll.isCriticalHit ? 1 : 0);
    if (force == 0) return;
    if (plates > 0) {
      plates = math.max(0, plates - force);
      _note(CombatLogKind.legendaryPlateBroken);
    }
    if (barrier > 0) {
      barrier = roll.isCriticalHit ? 0 : barrier - 1;
      if (barrier == 0) _note(CombatLogKind.legendaryBarrierPierced);
    }
  }

  void _technique(ClassSkill skill) {
    heroFocus -= skill.focusCost;
    cooldowns[skill.id] = skill.cooldownTurns;
    if (skill.focusGain > 0) _focus(skill.focusGain);
    if (skill.healthCost > 0) {
      // Never kills whoever uses it.
      heroHp = math.max(1, heroHp - (hero.maxHp * skill.healthCost).round());
    }
    var isDone = !skill.isAttack;
    if (skill.isAttack) {
      isDone = _attack(
        multiplier: skill.damageMultiplier,
        poiseDamage: skill.poise,
        hits: skill.hitsTwice ? 2 : 1,
        attribute: skill.scalesWith,
        ignoresDefense: skill.ignoresDefense,
        breaksGuard: skill.breaksGuard,
        forceCritical:
            skill.guaranteedCritWhenBuffedOrWeaken && (heroBuff > 0 || enemyWeaken > 0),
        skill: skill,
      );
    } else {
      lastRoll = null;
      final healed = skill.recovery > 0
          ? math.max(hero.healBonus, (hero.maxHp * skill.recovery).round())
          : 0;
      _heal(healed);
      _note(CombatLogKind.heroTechnique, heal: healed, skillId: skill.id);
    }
    if (skill.stance case final stance?) _takeStance(stance);
    if (!isDone) return;
    if (skill.buffTurns > 0) heroBuff = math.max(heroBuff, skill.buffTurns + 1);
    if (skill.weakenTurns > 0) enemyWeaken = math.max(enemyWeaken, skill.weakenTurns);
    if (skill.stunsTarget) isStunned = true;
    if (skill.inflicts case final condition?) {
      enemyConditions[condition] =
          math.max(enemyConditions[condition] ?? 0, skill.conditionTurns);
      _note(CombatLogKind.enemyCondition, condition: condition, damage: 0);
    }
  }

  /// A technique that also protects: certain, if it is the right one.
  void _takeStance(CombatAction stance) {
    if (stance == CombatAction.defend) return _cover();
    if (CombatAnswers.of(move.kind, stance) != Answer.poor && move.isAttack) {
      isEvaded = true;
      if (stance == CombatAction.parry) _shake(XpRules.parryPoise);
      if (CombatAnswers.of(move.kind, stance) == Answer.perfect) hasOpening = true;
    }
  }

  /// Parry or dodge. The die decides if the hero was quick enough, but never
  /// saves whoever chose the wrong answer.
  void _react(CombatAction reaction) {
    final isParry = reaction == CombatAction.parry;
    if (state.isEnemyStaggered || isStunned || !move.isAttack) {
      lastRoll = null;
      _focus(XpRules.waitFocus);
      _note(CombatLogKind.heroWaited);
      return;
    }
    final answer = CombatAnswers.of(move.kind, reaction);
    final roll = CombatEngine.resolveD20Check(
      hero: hero,
      attribute: hero.reactionAttribute(reaction),
      targetNumber: state.reactionTarget,
      naturalRoll: forcedD20 ?? CombatEngine.rollD20(random),
    );
    lastRoll = roll;
    if (roll.isCriticalHit || (roll.isHit && answer != Answer.poor)) {
      isEvaded = true;
      hasOpening = answer == Answer.perfect || roll.isCriticalHit;
      _focus(XpRules.reactionFocus);
      _note(isParry ? CombatLogKind.heroParry : CombatLogKind.heroEvade,
          roll: roll, moveId: move.id);
      if (hasOpening) {
        _shake((isParry ? XpRules.parryPoise : XpRules.dodgePoise) *
            (roll.isCriticalHit ? 2 : 1));
      }
      return;
    }
    damageTaken = answer == Answer.poor || roll.isCriticalFumble
        ? XpRules.wrongAnswerDamage
        : answer == Answer.perfect
            ? XpRules.lateAnswerDamage
            : 1;
    _note(isParry ? CombatLogKind.heroParryFailed : CombatLogKind.heroEvadeFailed,
        roll: roll, moveId: move.id);
  }

  void _guard() {
    lastRoll = null;
    _focus(XpRules.guardFocus);
    final healed = hero.healBonus;
    _heal(healed);
    bleed = math.max(0, bleed - 2);
    _note(CombatLogKind.heroDefend, heal: healed);
    _cover();
  }

  void _cover() {
    if (state.isEnemyStaggered || isStunned) return;
    switch (CombatAnswers.of(move.kind, CombatAction.defend)) {
      case Answer.perfect:
        isGuarding = true;
        damageTaken = XpRules.perfectGuardDamage;
        if (move.kind == BlowKind.counter) hasOpening = true;
        _shake(XpRules.guardPoise);
      case Answer.fair:
        isGuarding = true;
        damageTaken = XpRules.guardDamage;
      case Answer.poor:
        damageTaken = 1;
    }
  }

  /// Takes the footing of the enemy, a little more each time.
  void _shake(int amount) {
    if (state.isEnemyStaggered || hasFallen || enemyHp <= 0) return;
    hasShaken = true;
    poise += amount;
    if (poise < state.poiseLimit) return;
    hasFallen = true;
    isInterrupted = true;
    _note(CombatLogKind.enemyStaggered);
  }

  // --- Campaign --------------------------------------------------------------

  void _campaignAnswer() {
    final fight = story;
    if (fight == null) return;
    if (hasLanded && fight.isLocked && lastRoll?.naturalRoll != 20) {
      story = fight.copyWith(hasNoticedLock: true);
      _note(CombatLogKind.lockHeld);
    }
    // The tusk breaks stone, and stone does not grow back from it.
    if (hasLanded && fight.relic == Relic.siegeTusk && plates > 0) {
      plates = math.max(0, plates - 2);
      _note(CombatLogKind.legendaryPlateBroken);
    }
    if (hasLanded && (fight.houseDie ?? 3) <= 2) _note(CombatLogKind.houseLuck);
    if (fight.isAllyUp && enemyHp > 0 && heroHp > 0) _allyStrike(fight);
  }

  void _allyStrike(StoryFight fight) {
    final die = CombatEngine.rollD20(random);
    final isHit = die == 20 ||
        die != 1 &&
            die + XpRules.allyHitBonus + hero.proficiencyBonus >= state.effectiveArmorClass;
    if (!isHit) return _note(CombatLogKind.allyMissed);
    final damage = math.max(
      1,
      (hero.attackPowerFor(hero.primaryAttackAttribute) *
              XpRules.allyDamage *
              (die == 20 ? XpRules.combatCriticalMultiplier : 1) *
              (fight.isLocked && die != 20 ? XpRules.lockedDamage : 1))
          .round(),
    );
    enemyHp = math.max(0, enemyHp - damage);
    log.add(CombatLogEntry(
      turn: state.turn,
      kind: CombatLogKind.allyStrike,
      damage: damage,
      isCritical: die == 20,
    ));
  }

  /// The one thing the ally does besides attacking.
  bool _allyStealsTurn() {
    final fight = story;
    if (fight == null || !fight.isAllyUp || fight.isMomentUsed || !move.isAttack) return false;
    final isNow = switch (fight.ally!.moment) {
      AllyMoment.blocksHeavyBlow => state.enemyIntent == EnemyIntent.heavyBlow,
      AllyMoment.stealsTurn => heroHp <= hero.maxHp ~/ 2,
    };
    if (isNow) {
      story = fight.copyWith(isMomentUsed: true);
      _note(CombatLogKind.allyMoment);
    }
    return isNow;
  }

  bool _allyTakesBlow() {
    final fight = story;
    if (fight == null ||
        !fight.isAllyUp ||
        !move.isAttack ||
        random.nextInt(100) >= XpRules.allyTargetChance) {
      return false;
    }
    story = fight.copyWith(allyHits: fight.allyHits + 1);
    _note(story!.isAllyUp ? CombatLogKind.allyHurt : CombatLogKind.allyFell);
    return true;
  }

  // --- Enemy -----------------------------------------------------------------

  void _bossReaction() {
    if (heroHp <= 0) return;
    if (_has(LegendaryMechanicKind.counterStance) &&
        action == CombatAction.basicStrike &&
        hasLanded &&
        !lastRoll!.isCriticalHit &&
        !isStunned &&
        !state.isEnemyStaggered &&
        !hasFallen) {
      final damage = math.max(1, (enemy.attack * .30 - hero.defense * .4).round());
      _hurt(damage);
      _note(CombatLogKind.legendaryCounter, damage: damage);
    }
    final share = enemyHp / enemy.maxHp;
    if (_has(LegendaryMechanicKind.multiPhaseAwakening)) {
      final next = share <= .30 ? 3 : (share <= .65 ? 2 : 1);
      if (next > bossPhase) {
        bossPhase = next;
        final healed = _enemyHeal(.06, least: 3);
        _note(CombatLogKind.legendaryPhaseShift, heal: healed);
      }
    }
    if (phase == 1 && share <= state.repertoire.phaseAt) {
      phase = 2;
      _note(CombatLogKind.enemyPhase);
    }
  }

  void _enemyTurn() {
    if (heroHp > 0) {
      if (state.isEnemyStaggered || hasFallen) {
        // On the floor: this turn belongs to the hero.
      } else if (isStunned) {
        isStunned = false;
        _note(CombatLogKind.enemyStunned);
      } else if (isInterrupted || _allyStealsTurn() || _allyTakesBlow()) {
        // Somebody already answered for this blow.
      } else {
        _strike();
      }
    }
    _houseDie();
    _ticks();
  }

  void _strike() {
    switch (move.kind) {
      case BlowKind.guard:
        final healed = _enemyHeal(math.max(move.heal, .03), least: 2);
        poise = math.max(0, poise - XpRules.guardPoiseRecovery);
        _note(CombatLogKind.enemyGuard, heal: healed, moveId: move.id);
      case BlowKind.charge:
        _note(CombatLogKind.enemyCharge, moveId: move.id);
      case BlowKind.counter:
        if (isCounterDue) {
          _land(CombatLogKind.enemyCounter);
        } else {
          _note(CombatLogKind.enemyWaited, moveId: move.id);
        }
      case BlowKind.quick || BlowKind.heavy || BlowKind.sweep || BlowKind.grab:
        if (isEvaded) return;
        // Trained reflexes still help whoever is busy attacking.
        final isReacting = isGuarding ||
            action == CombatAction.parry ||
            action == CombatAction.dodge ||
            action == CombatAction.defend;
        if (!isReacting && random.nextDouble() < hero.dodgeChance * XpRules.passiveDodge) {
          _note(CombatLogKind.heroDodged, moveId: move.id);
          return;
        }
        _land(state.enemyIntent == EnemyIntent.heavyBlow
            ? CombatLogKind.enemyHeavyBlow
            : CombatLogKind.enemyStrike);
    }
  }

  void _land(CombatLogKind kind) {
    final isSurging =
        _has(LegendaryMechanicKind.powerStealOrSurge) && state.turn % 3 == 0;
    final isFurious = _has(LegendaryMechanicKind.telegraphedTriad) &&
        enemyHp <= (enemy.maxHp * .35).round();
    final raw = enemy.attack *
        XpRules.enemyBlowScale *
        move.power *
        _tension *
        (enemyWeaken > 0 ? .75 : 1) *
        (enemyConditions.containsKey(CombatCondition.fear) ? .85 : 1) *
        (1 + (bossPhase - 1) * .10) *
        (isFurious ? 1.25 : 1) *
        (isSurging ? 1.25 : 1);
    final armor = hero.defense *
        (move.ignoresDefense ? .4 : 1) *
        (heroConditions.containsKey(CombatCondition.sunder) ? .5 : 1);
    final damage = math.max(
      1,
      (math.max(raw * .3, raw - armor) * (heroBuff > 0 ? .75 : 1) * damageTaken).round(),
    );
    _hurt(damage);
    _note(isSurging ? CombatLogKind.legendarySurge : kind, damage: damage, moveId: move.id);
    if (isSurging) exposed = 2;
    if (heroHp <= 0) return;

    if (_has(LegendaryMechanicKind.bleedSanctuary) && !isGuarding) {
      bleed = math.min(4, bleed + 1);
    }
    if (!isGuarding) {
      switch (move.inflicts) {
        case null:
          break;
        case CombatCondition.bleed:
          bleed = math.min(4, bleed + move.turns);
          _note(CombatLogKind.heroCondition, condition: CombatCondition.bleed);
        case final condition:
          // One more, because this very turn is about to pass.
          heroConditions[condition] =
              math.max(heroConditions[condition] ?? 0, move.turns + 1);
          _note(CombatLogKind.heroCondition, condition: condition);
      }
    }
    final wanted = move.drain +
        (_has(LegendaryMechanicKind.focusDrainAndBurn) ? XpRules.bossDrain : 0);
    final drained = math.min(heroFocus, isGuarding ? wanted ~/ 4 : wanted);
    if (drained > 0) {
      _focus(-drained);
      _note(CombatLogKind.legendaryFocusDrain, damage: drained);
    }
    if (move.heal > 0) {
      final healed = _enemyHeal(move.heal);
      _note(CombatLogKind.enemyFeeds, heal: healed, moveId: move.id);
    }
  }

  /// The die Lúdrigo showed this turn.
  void _houseDie() {
    if (heroHp <= 0) return;
    if (story?.houseDie == 5) {
      final healed = _enemyHeal(XpRules.houseHeal);
      _note(CombatLogKind.houseHeal, heal: healed);
    } else if (story?.houseDie == 6) {
      final damage = math.max(
        1,
        (enemy.attack * XpRules.houseSecondBlow * (isGuarding || action == CombatAction.defend ? .5 : 1))
            .round(),
      );
      _hurt(damage);
      _note(CombatLogKind.houseBlow, damage: damage);
    }
  }

  void _ticks() {
    if (heroHp <= 0) return;
    if (bleed > 0) {
      final isSanctuary = _has(LegendaryMechanicKind.bleedSanctuary) &&
          enemyHp <= (enemy.maxHp * .5).round();
      final damage = (bleed * (1 + hero.level ~/ 5) + (isSanctuary ? 3 : 0)) ~/
          (action == CombatAction.defend ? 2 : 1);
      if (damage > 0) {
        _hurt(damage);
        _note(CombatLogKind.legendaryBleedTick, damage: damage);
      }
    }
    if (heroHp > 0 && heroConditions.containsKey(CombatCondition.burn)) {
      final damage = math.max(1, (hero.maxHp * XpRules.heroBurn).round());
      _hurt(damage);
      _note(CombatLogKind.heroConditionTick, damage: damage, condition: CombatCondition.burn);
    }
    for (final condition in const [CombatCondition.bleed, CombatCondition.burn]) {
      if (!enemyConditions.containsKey(condition) || enemyHp <= 1) continue;
      // The last point of health is always for a blow of somebody.
      final damage = math.min(
        enemyHp - 1,
        math.max(1, (hero.attackPowerFor(hero.primaryAttackAttribute) * XpRules.enemyTick).round()),
      );
      enemyHp -= damage;
      _note(CombatLogKind.enemyConditionTick, damage: damage, condition: condition);
    }
  }

  // --- End -------------------------------------------------------------------

  static void _pass(Map<CombatCondition, int> conditions) => conditions
    ..updateAll((_, turns) => turns - 1)
    ..removeWhere((_, turns) => turns <= 0);

  CombatEncounter _endOfRound() {
    if (heroBuff > 0) heroBuff--;
    if (enemyWeaken > 0) enemyWeaken--;
    if (barrier > 0) barrier--;
    if (exposed > 0) exposed--;
    _pass(heroConditions);
    _pass(enemyConditions);
    if (state.isEnemyStaggered) {
      poise = 0;
    } else if (!hasShaken) {
      poise = math.max(0, poise - XpRules.poiseRecovery);
    }

    if (story case final fight?) {
      if (fight.lock == BossLock.risingWall && fight.isLocked) plates = fight.fullPlates;
      if (fight.houseDie != null) {
        story = story!.copyWith(houseDie: HouseDice.roll(random, loaded: fight.isDieLoaded));
      }
    }

    final next = state.turn + 1;
    final isOver = heroHp <= 0 || next > XpRules.combatMaxTurns;
    if (isOver) _note(CombatLogKind.defeat);
    return _snapshot(
      status: isOver ? CombatStatus.defeat : CombatStatus.ongoing,
      turn: isOver ? state.turn : next,
    );
  }

  CombatEncounter _snapshot({required CombatStatus status, int? turn}) {
    final habits = [
      ...state.habits.skip(math.max(0, state.habits.length - XpRules.enemyMemory + 1)),
      action,
    ];
    final fight = story;
    final hasPlates = fight?.lock == BossLock.risingWall
        ? plates >= fight!.fullPlates
        : plates > 0;
    final usesInspiration = action == CombatAction.heroicInspiration;
    return state.copyWith(
      turn: turn,
      heroHp: heroHp,
      heroFocus: heroFocus,
      enemyHp: enemyHp,
      cooldowns: cooldowns,
      heroBuffTurns: heroBuff,
      heroDefending: status == CombatStatus.victory && action == CombatAction.defend,
      enemyWeakenTurns: enemyWeaken,
      enemyStunned: isStunned,
      nextMove: status != CombatStatus.ongoing
          ? null
          : EnemyMind.choose(
              state.repertoire,
              turn: turn ?? state.turn,
              phase: phase,
              random: random,
              last: move,
              wasInterrupted: isInterrupted || state.isEnemyStaggered,
              habits: habits,
              hasPlates: hasPlates,
              isWounded: enemyHp < enemy.maxHp,
            ),
      availableInspiration:
          usesInspiration ? state.availableInspiration - 1 : state.availableInspiration,
      inspirationUsed: usesInspiration || state.inspirationUsed,
      status: status,
      log: log,
      lastRoll: () => lastRoll,
      legendaryBarrierTurns: barrier,
      legendaryPlateStacks: plates,
      legendaryPhase: bossPhase,
      heroBleedStacks: bleed,
      lastHeroAction: action,
      repeatedHeroActionCount: repeated,
      legendaryExposedTurns: exposed,
      story: story,
      enemyPhase: phase,
      enemyPoise: hasFallen ? state.poiseLimit : poise,
      staggers: state.staggers + (state.isEnemyStaggered ? 1 : 0),
      isEnemyStaggered: hasFallen,
      hasOpening: hasOpening,
      heroConditions: heroConditions,
      enemyConditions: enemyConditions,
      seenMoves: {...state.seenMoves, if (!isInterrupted && !state.isEnemyStaggered) move.id},
      habits: habits,
    );
  }
}
