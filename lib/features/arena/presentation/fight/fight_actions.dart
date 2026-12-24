import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_button.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../app/ui/tap_sound.dart';
import '../../../../core/game/combat.dart';
import '../../../../core/game/xp_rules.dart';
import '../../../../l10n/l10n.dart';
import 'fight_text.dart';

/// Called with the technique when the action is one.
typedef FightCommand = void Function(CombatAction action, [ClassSkill? skill]);

/// Everything the hero can do in a turn, by purpose: attack, techniques and
/// reactions.
class FightActions extends StatelessWidget {
  const FightActions({
    super.key,
    required this.encounter,
    required this.busy,
    required this.onAction,
  });

  final CombatEncounter encounter;
  final bool busy;
  final FightCommand onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = DisplayFont.from(context);

    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(text, style: display.style(18, color: AppTheme.dullSilver, height: 1)),
    );
    Widget button(
      String key,
      CombatAction action, {
      String? label,
      String? caption,
      bool isEnabled = true,
      PixelButtonVariant variant = PixelButtonVariant.secondary,
    }) => PixelButton(
      key: Key(key),
      label: label ?? action.label(context),
      caption: caption,
      singleLine: true,
      icon: PixelIcon(action.icon, size: 22, muted: !isEnabled || busy),
      variant: variant,
      onPressed: busy || !isEnabled ? null : () => onAction(action),
    );
    Widget row(List<Widget> children) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: child),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (encounter.isEnemyStaggered)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: button(
              'combat_action_finisher',
              CombatAction.finisher,
              caption: l10n.combatCaptionFinisher,
              variant: PixelButtonVariant.danger,
            ),
          ),
        title(l10n.combatSectionAttack),
        row([
          button(
            'combat_action_basic',
            CombatAction.basicStrike,
            caption: l10n.combatCaptionGain(XpRules.strikeFocus),
            variant: PixelButtonVariant.primary,
          ),
          button(
            'combat_action_heavy',
            CombatAction.heavyStrike,
            caption: l10n.combatCaptionHeavy(XpRules.heavyStrikeFocus),
            isEnabled: encounter.canUseHeavyStrike,
          ),
        ]),
        if (!encounter.isEnemyStaggered && !encounter.enemyStunned) ...[
          title(l10n.combatSectionReact),
          row([
            button(
              'combat_action_defend',
              CombatAction.defend,
              caption: l10n.combatCaptionGain(XpRules.guardFocus),
            ),
            button(
              'combat_action_dodge',
              CombatAction.dodge,
              caption: l10n.combatCaptionGain(XpRules.reactionFocus),
            ),
            button(
              'combat_action_parry',
              CombatAction.parry,
              caption: l10n.combatCaptionGain(XpRules.reactionFocus),
            ),
          ]),
        ],
        title(l10n.combatSectionTechniques),
        for (final (i, skill) in encounter.skills.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _TechniqueButton(
              key: Key(i == 0 ? 'combat_action_skill' : 'combat_action_skill_${i + 1}'),
              encounter: encounter,
              skill: skill,
              onPressed: busy || !encounter.canUse(skill)
                  ? null
                  : () => onAction(CombatAction.classSkill, skill),
            ),
          ),
        if (encounter.availableInspiration > 0)
          button(
            'combat_action_inspiration',
            CombatAction.heroicInspiration,
            label: l10n.combatActionInspiration(encounter.availableInspiration),
            caption: l10n.combatCaptionInspiration,
            isEnabled: encounter.canUseInspiration,
          ),
      ],
    );
  }
}

/// A technique, with what it does written on it.
class _TechniqueButton extends StatelessWidget {
  const _TechniqueButton({
    super.key,
    required this.encounter,
    required this.skill,
    required this.onPressed,
  });

  final CombatEncounter encounter;
  final ClassSkill skill;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final display = DisplayFont.from(context);
    final isLocked = encounter.hero.level < skill.unlockLevel;
    final wait = encounter.cooldownOf(skill);
    final isEnabled = onPressed != null;
    final ink = isEnabled ? AppTheme.ashWhite : AppTheme.dullSilver;
    final cost = isLocked
        ? l10n.combatCaptionLevel(skill.unlockLevel)
        : wait > 0
        ? l10n.combatCaptionCooldown(wait)
        : l10n.combatCaptionCost(skill.focusCost);

    return Semantics(
      button: true,
      enabled: isEnabled,
      child: Material(
        color: isEnabled ? AppTheme.forgedSteel : AppTheme.castIron,
        shape: Border.all(
          color: isEnabled ? AppTheme.emberGoldDark : AppTheme.ironBorder,
          width: 2,
        ),
        child: InkWell(
          onTap: TapSound.wrap(context, onPressed),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.skillName(skill.id),
                        style: display.style(20, color: ink, height: 1.1),
                      ),
                      Text(
                        game.skillDescription(skill.id),
                        style: const TextStyle(
                          color: AppTheme.dullSilver,
                          fontSize: 12,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  cost,
                  style: display.style(
                    16,
                    color: isEnabled ? AppTheme.emberGold : AppTheme.dullSilver,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
