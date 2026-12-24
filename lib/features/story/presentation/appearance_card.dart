import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_icon.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_state.dart';
import '../../../l10n/l10n.dart';
import 'world_section_view.dart';

/// Lets the player picture who just appeared in the scene: name, who they are
/// and how they look. It shows even when the narration forgets to describe.
class AppearanceCard extends StatelessWidget {
  /// Somebody the hero meets, or meets again after a long time.
  const AppearanceCard.person(WorldNpc this.npc, {super.key, required this.isNew, this.onTap})
      : opponentId = null;

  /// Who the hero is about to fight.
  const AppearanceCard.opponent(String this.opponentId, {super.key})
      : npc = null,
        isNew = false,
        onTap = null;

  final WorldNpc? npc;
  final String? opponentId;
  final bool isNew;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final npc = this.npc;
    final cast = npc == null ? null : CastMember.byId(npc.id);
    final (caption, name, look) = npc == null
        ? (l10n.appearanceOpponent, game.arenaNpcName(opponentId!), game.look(opponentId!))
        : (isNew ? l10n.appearanceNew : l10n.appearanceBack, npc.name, game.npcLook(npc));
    final color = npc == null ? AppTheme.dangerRed : AppTheme.emberGold;

    return PixelFrame(
      key: Key('appearance_${npc?.id ?? opponentId}'),
      color: AppTheme.obsidianBlack,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelIcon(npc == null ? PixelIcons.skull : PixelIcons.people, size: 24, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption,
                  style: const TextStyle(color: AppTheme.dullSilver, fontSize: 11),
                ),
                Text(
                  name,
                  style: DisplayFont.from(context).style(20, height: 1.1, color: color),
                ),
                if (cast != null) WorldText(game.castRole(cast), color: AppTheme.dullSilver),
                if (look.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  WorldText(look),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
