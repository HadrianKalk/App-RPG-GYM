import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_icon.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_change.dart';
import '../../../core/game/world/world_state.dart';
import '../../../core/game/xp_rules.dart';
import '../../../l10n/l10n.dart';

/// Tells the player, under the scene, what the turn changed in the world.
class WorldChangesList extends StatelessWidget {
  const WorldChangesList({super.key, required this.changes});

  final List<WorldChange> changes;

  @override
  Widget build(BuildContext context) => Column(
        key: const Key('story_world_changes'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final change in changes)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _line(context, change),
            ),
        ],
      );

  Widget _line(BuildContext context, WorldChange change) {
    final l10n = context.l10n;
    final game = context.game;
    const good = AppTheme.emberGold;
    const bad = AppTheme.bloodCrimson;
    final (icon, color, text) = switch (change) {
      MarkEarned(:final mark) => (
          PixelIcons.star,
          good,
          l10n.storyChangeMark(game.markName(mark)),
        ),
      NpcMoodChanged(:final npc) => (
          PixelIcons.heart,
          switch (npc.disposition) {
            NpcDisposition.devoted || NpcDisposition.friendly => good,
            NpcDisposition.neutral => AppTheme.dullSilver,
            _ => bad,
          },
          l10n.storyChangeMood(npc.name, game.npcMood(npc.disposition)),
        ),
      NpcDied(:final npc) => (PixelIcons.swords, bad, l10n.storyChangeDied(npc.name)),
      SecretRevealed(:final deed) => (
          PixelIcons.scroll,
          bad,
          l10n.storyChangeSecret(deed.note.isEmpty ? '…' : deed.note),
        ),
      RegionChanged(:final region, :final status) => (
          PixelIcons.shield,
          status == RegionStatus.safe ? good : bad,
          l10n.storyChangeRegion(game.regionName(region), game.regionStatus(status)),
        ),
      WoundTaken(:final attribute) => (
          PixelIcons.flame,
          bad,
          l10n.storyChangeWound(XpRules.woundAttributePenalty, game.attributeName(attribute)),
        ),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: PixelIcon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppTheme.ashWhite,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
