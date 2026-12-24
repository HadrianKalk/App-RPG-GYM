import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../core/game/combat.dart';
import '../../../../core/game/world/campaign/campaign_catalog.dart';
import '../../../../core/game/world/world_events.dart';
import '../../../../l10n/l10n.dart';

/// How each kind of blow is shown to the player.
extension BlowKindLook on BlowKind {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      BlowKind.quick => l10n.combatKindQuick,
      BlowKind.heavy => l10n.combatKindHeavy,
      BlowKind.sweep => l10n.combatKindSweep,
      BlowKind.grab => l10n.combatKindGrab,
      BlowKind.charge => l10n.combatKindCharge,
      BlowKind.guard => l10n.combatKindGuard,
      BlowKind.counter => l10n.combatKindCounter,
    };
  }

  /// How to recognise it.
  String help(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      BlowKind.quick => l10n.combatHelpQuick,
      BlowKind.heavy => l10n.combatHelpHeavy,
      BlowKind.sweep => l10n.combatHelpSweep,
      BlowKind.grab => l10n.combatHelpGrab,
      BlowKind.charge => l10n.combatHelpCharge,
      BlowKind.guard => l10n.combatHelpGuard,
      BlowKind.counter => l10n.combatHelpCounter,
    };
  }

  PixelIconData get icon => switch (this) {
    BlowKind.quick => PixelIcons.blowQuick,
    BlowKind.heavy => PixelIcons.blowHeavy,
    BlowKind.sweep => PixelIcons.blowSweep,
    BlowKind.grab => PixelIcons.blowGrab,
    BlowKind.charge => PixelIcons.blowCharge,
    BlowKind.guard => PixelIcons.shield,
    BlowKind.counter => PixelIcons.blowCounter,
  };

  Color get color => switch (this) {
    BlowKind.quick => const Color(0xFF98A5B3),
    BlowKind.heavy || BlowKind.grab => const Color(0xFFD1493F),
    BlowKind.sweep => const Color(0xFFF4C766),
    BlowKind.charge => const Color(0xFFF08A3C),
    BlowKind.guard => const Color(0xFF6FA8C9),
    BlowKind.counter => const Color(0xFFB08AE0),
  };
}

extension CombatActionLook on CombatAction {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      CombatAction.basicStrike => l10n.combatActionBasic,
      CombatAction.heavyStrike => l10n.combatActionHeavy,
      CombatAction.classSkill => l10n.combatSectionTechniques,
      CombatAction.parry => l10n.combatActionParry,
      CombatAction.dodge => l10n.combatActionDodge,
      CombatAction.defend => l10n.combatActionDefend,
      CombatAction.heroicInspiration => l10n.combatActionInspiration(1),
      CombatAction.finisher => l10n.combatActionFinisher,
    };
  }

  PixelIconData get icon => switch (this) {
    CombatAction.basicStrike => PixelIcons.swords,
    CombatAction.heavyStrike => PixelIcons.blowHeavy,
    CombatAction.classSkill => PixelIcons.grimoire,
    CombatAction.parry => PixelIcons.parry,
    CombatAction.dodge => PixelIcons.dodge,
    CombatAction.defend => PixelIcons.shield,
    CombatAction.heroicInspiration => PixelIcons.flame,
    CombatAction.finisher => PixelIcons.skull,
  };
}

extension CombatConditionLook on CombatCondition {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      CombatCondition.bleed => l10n.combatConditionBleed,
      CombatCondition.burn => l10n.combatConditionBurn,
      CombatCondition.fear => l10n.combatConditionFear,
      CombatCondition.sunder => l10n.combatConditionSunder,
      CombatCondition.slow => l10n.combatConditionSlow,
    };
  }

  Color get color => switch (this) {
    CombatCondition.bleed => AppTheme.dangerRed,
    CombatCondition.burn => const Color(0xFFF08A3C),
    CombatCondition.fear => const Color(0xFFB08AE0),
    CombatCondition.sunder => const Color(0xFF98A5B3),
    CombatCondition.slow => const Color(0xFF6FA8C9),
  };
}

/// Name of whoever fights beside the hero.
String allyName(BuildContext context, CombatEncounter encounter) => switch (encounter.story?.ally) {
  final ally? => context.game.castName(CastMember.values.byName(ally.name)),
  null => '',
};

/// One line of the report of a turn.
String fightLine(BuildContext context, CombatEncounter encounter, CombatLogEntry entry) {
  final l10n = context.l10n;
  final game = context.game;
  final crit = entry.isCritical ? ' (CRIT 20!)' : '';
  final skill = entry.skillId == null ? '' : game.skillName(entry.skillId!);
  final move = entry.moveId == null ? '' : game.foeMove(entry.moveId);
  final condition = entry.condition?.label(context) ?? '';
  // Late with the right answer, or an answer that never works on that blow?
  bool isWrong(CombatAction action) {
    final kind = encounter.repertoire.move(entry.moveId)?.kind;
    return kind != null && CombatAnswers.of(kind, action) == Answer.poor;
  }

  bool isSoftened() => encounter.log.any(
    (e) =>
        e.turn == entry.turn &&
        (e.kind == CombatLogKind.heroDefend || e.kind == CombatLogKind.heroTechnique),
  );

  return switch (entry.kind) {
    CombatLogKind.heroBasicStrike => l10n.combatLogHeroBasic(entry.damage, crit),
    CombatLogKind.heroHeavyStrike => l10n.combatLogHeroHeavy(entry.damage, crit),
    CombatLogKind.heroFinisher => l10n.combatLogHeroFinisher(entry.damage),
    CombatLogKind.heroClassSkill =>
      entry.heal > 0
          ? l10n.combatLogHeroSkillHeal(skill, entry.damage, entry.heal)
          : l10n.combatLogHeroSkill(skill, entry.damage, crit),
    CombatLogKind.heroTechnique =>
      entry.heal > 0
          ? l10n.combatLogHeroTechniqueHeal(skill, entry.heal)
          : l10n.combatLogHeroTechnique(skill),
    CombatLogKind.heroDefend => l10n.combatLogHeroDefend(entry.heal),
    CombatLogKind.heroParry => l10n.combatLogHeroParry(move),
    CombatLogKind.heroParryFailed =>
      isWrong(CombatAction.parry)
          ? l10n.combatLogHeroParryWrong(move)
          : l10n.combatLogHeroParryLate(move),
    CombatLogKind.heroEvade => l10n.combatLogHeroEvade(move),
    CombatLogKind.heroEvadeFailed =>
      isWrong(CombatAction.dodge)
          ? l10n.combatLogHeroEvadeWrong(move)
          : l10n.combatLogHeroEvadeLate(move),
    CombatLogKind.heroWaited => l10n.combatLogHeroWaited,
    CombatLogKind.heroCondition => l10n.combatLogHeroCondition(condition),
    CombatLogKind.heroConditionTick => l10n.combatLogHeroTick(condition, entry.damage),
    CombatLogKind.heroInspirationStrike => l10n.combatLogHeroInspiration(entry.damage),
    CombatLogKind.heroCriticalFumble => l10n.combatLogHeroFumble(entry.damage),
    CombatLogKind.enemyStrike => l10n.combatLogEnemyMove(move, entry.damage),
    // "In full" only when nothing softened it.
    CombatLogKind.enemyHeavyBlow =>
      isSoftened()
          ? l10n.combatLogEnemyMove(move, entry.damage)
          : l10n.combatLogEnemyMoveHeavy(move, entry.damage),
    CombatLogKind.enemyGuard => l10n.combatLogEnemyGuard(entry.heal),
    CombatLogKind.enemyCharge => l10n.combatLogEnemyCharge(move),
    CombatLogKind.enemyCounter => l10n.combatLogEnemyCounter(move, entry.damage),
    CombatLogKind.enemyWaited => l10n.combatLogEnemyWaited(move),
    CombatLogKind.enemyFeeds => l10n.combatLogEnemyFeeds(entry.heal),
    CombatLogKind.enemyInterrupted => l10n.combatLogEnemyInterrupted(move),
    CombatLogKind.guardBroken => l10n.combatLogGuardBroken,
    CombatLogKind.enemyStaggered => l10n.combatLogEnemyStaggered,
    CombatLogKind.enemyPhase => game.foePhase(
      EnemyRepertoires.byEnemy.containsKey(encounter.opponent.id)
          ? encounter.opponent.id
          : 'common',
    ),
    CombatLogKind.enemyCondition => l10n.combatLogEnemyCondition(condition),
    CombatLogKind.enemyConditionTick => l10n.combatLogEnemyTick(condition, entry.damage),
    CombatLogKind.enemyStunned => l10n.combatLogEnemyStunned,
    CombatLogKind.enemyDodged => l10n.combatLogEnemyDodged,
    CombatLogKind.heroDodged => l10n.combatLogHeroDodged,
    CombatLogKind.legendaryCounter => l10n.combatLogLegendaryCounter(entry.damage),
    CombatLogKind.legendaryBleedTick => l10n.combatLogLegendaryBleedTick(entry.damage),
    CombatLogKind.legendaryPhaseShift => l10n.combatLogLegendaryPhaseShift(entry.heal),
    CombatLogKind.legendaryPlateBroken => l10n.combatLogLegendaryPlateBroken,
    CombatLogKind.legendaryBarrierPierced => l10n.combatLogLegendaryBarrierPierced,
    CombatLogKind.legendaryFocusDrain => l10n.combatLogLegendaryFocusDrain(entry.damage),
    CombatLogKind.legendarySurge => l10n.combatLogLegendarySurge(entry.damage),
    CombatLogKind.allyStrike => l10n.combatLogAllyStrike(
      allyName(context, encounter),
      entry.damage,
    ),
    CombatLogKind.allyMissed => l10n.combatLogAllyMissed(allyName(context, encounter)),
    CombatLogKind.allyMoment => switch (encounter.story?.ally?.moment) {
      AllyMoment.blocksHeavyBlow => l10n.combatLogAllyBlocks(allyName(context, encounter)),
      _ => l10n.combatLogAllySteals(allyName(context, encounter)),
    },
    CombatLogKind.allyHurt => l10n.combatLogAllyHurt(allyName(context, encounter)),
    CombatLogKind.allyFell => l10n.combatLogAllyFell(allyName(context, encounter)),
    CombatLogKind.lockHeld => l10n.combatLogLockHeld,
    CombatLogKind.houseLuck => l10n.combatLogHouseLuck,
    CombatLogKind.houseHeal => l10n.combatLogHouseHeal(entry.heal),
    CombatLogKind.houseBlow => l10n.combatLogHouseBlow(entry.damage),
    CombatLogKind.retreat => l10n.combatLogRetreat,
    CombatLogKind.victory => l10n.combatVictoryTitle,
    CombatLogKind.defeat => l10n.combatDefeatTitle,
  };
}

/// Whether a line of the report is good news for the hero, bad news, or neither.
Color fightLineColor(CombatLogKind kind) => switch (kind) {
  CombatLogKind.heroParry ||
  CombatLogKind.heroEvade ||
  CombatLogKind.heroFinisher ||
  CombatLogKind.enemyStaggered ||
  CombatLogKind.enemyInterrupted ||
  CombatLogKind.guardBroken ||
  CombatLogKind.enemyWaited => AppTheme.emberGoldLight,
  CombatLogKind.enemyStrike ||
  CombatLogKind.enemyHeavyBlow ||
  CombatLogKind.enemyCounter ||
  CombatLogKind.enemyCharge ||
  CombatLogKind.enemyPhase ||
  CombatLogKind.heroCondition ||
  CombatLogKind.heroConditionTick ||
  CombatLogKind.heroCriticalFumble ||
  CombatLogKind.legendaryCounter ||
  CombatLogKind.legendaryBleedTick ||
  CombatLogKind.legendarySurge ||
  CombatLogKind.houseBlow => AppTheme.dangerRed,
  _ => AppTheme.dullSilver,
};
