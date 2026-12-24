import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../core/game/combat.dart';
import '../../../../core/game/xp_rules.dart';
import '../../../../l10n/l10n.dart';
import 'fight_text.dart';

/// Explains how to read the enemy. Everything comes from [CombatAnswers], so
/// the sheet cannot disagree with the rules.
Future<void> showFightHelp(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppTheme.castIron,
  builder: (_) => const _FightHelp(),
);

class _FightHelp extends StatelessWidget {
  const _FightHelp();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = DisplayFont.from(context);
    const body = TextStyle(color: AppTheme.ashWhite, fontSize: 13, height: 1.35);
    Widget title(String text) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Text(text, style: display.style(22, color: AppTheme.emberGold)),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
      child: ListView(
        key: const Key('fight_help_sheet'),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Text(l10n.combatHelpTitle, style: display.style(28, color: AppTheme.emberGold)),
          const SizedBox(height: 4),
          Text(l10n.combatHelpIntro, style: body),
          title(l10n.combatHelpKindsTitle),
          for (final kind in BlowKind.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PixelIcon(kind.icon, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(kind.label(context), style: display.style(20, color: kind.color)),
                        Text(kind.help(context), style: body),
                        Text(
                          l10n.combatHelpAnswers(
                            CombatAnswers.best(kind).map((a) => a.label(context)).join(', '),
                          ),
                          style: body.copyWith(
                            color: AppTheme.emberGoldLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          title(l10n.combatHelpMoreTitle),
          for (final (icon, text) in [
            (PixelIcons.skull, l10n.combatHelpPoise),
            (PixelIcons.star, l10n.combatHelpOpening),
            (PixelIcons.blowCounter, l10n.combatHelpHabits),
            (PixelIcons.people, l10n.combatHelpFeints),
            (PixelIcons.hourglass, l10n.combatHelpTension(XpRules.tensionTurn)),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PixelIcon(icon, size: 24),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text, style: body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
