import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../app/ui/pixel_tag.dart';
import '../../../../core/game/combat.dart';
import '../../../../l10n/l10n.dart';
import 'fight_text.dart';

/// What just happened and what the enemy is about to do: all the player needs
/// to choose the next action, right above the buttons.
class FightTell extends StatelessWidget {
  const FightTell({super.key, required this.encounter, required this.onHelp});

  final CombatEncounter encounter;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final display = DisplayFont.from(context);
    final isFree = encounter.isEnemyStaggered || encounter.enemyStunned;
    final shown = encounter.announced;
    final knows = encounter.knowsBlow && !isFree;
    final text = encounter.isEnemyStaggered
        ? l10n.combatStaggeredHint
        : encounter.enemyStunned
        ? l10n.combatStunnedHint
        : encounter.seesTell
        ? game.foeTell(shown.id)
        : l10n.combatTellHidden;

    return PixelFrame(
      key: const Key('fight_tell'),
      highlight: isFree || (knows && shown.isAttack),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelIcon(
            isFree
                ? PixelIcons.skull
                : knows
                ? shown.kind.icon
                : PixelIcons.blowCounter,
            size: 40,
            muted: !isFree && !knows,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (knows)
                  Text(
                    game.foeMove(shown.id),
                    style: display.style(22, color: shown.kind.color, height: 1),
                  ),
                Text(
                  text,
                  style: TextStyle(
                    color: isFree ? AppTheme.emberGoldLight : AppTheme.ashWhite,
                    fontSize: 14,
                    height: 1.35,
                    fontStyle: isFree ? FontStyle.normal : FontStyle.italic,
                  ),
                ),
                if (!isFree) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (knows)
                        PixelTag(text: shown.kind.label(context), color: shown.kind.color)
                      else if (encounter.seesTell)
                        PixelTag(text: l10n.combatTellNew, color: AppTheme.dullSilver),
                      if (encounter.mayBeFeint)
                        PixelTag(text: l10n.combatTellFeint, color: AppTheme.dangerRed),
                    ],
                  ),
                ],
                if (encounter.hasOpening) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.combatOpeningHint,
                    key: const Key('fight_opening'),
                    style: const TextStyle(
                      color: AppTheme.emberGoldLight,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            key: const Key('fight_help_btn'),
            tooltip: l10n.combatHelpTitle,
            onPressed: onHelp,
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            icon: Text('?', style: display.style(28, color: AppTheme.emberGold, height: 1)),
          ),
        ],
      ),
    );
  }
}

/// The lines of the last turn.
class FightReport extends StatelessWidget {
  const FightReport({super.key, required this.encounter});

  final CombatEncounter encounter;

  @override
  Widget build(BuildContext context) {
    final entries = [
      for (final e in encounter.lastTurn)
        if (e.kind != CombatLogKind.victory && e.kind != CombatLogKind.defeat) e,
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: const Key('fight_report'),
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                fightLine(context, encounter, entry),
                style: TextStyle(color: fightLineColor(entry.kind), fontSize: 13, height: 1.3),
              ),
            ),
        ],
      ),
    );
  }
}
