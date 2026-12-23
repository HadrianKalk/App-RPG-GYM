import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_icon.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_change.dart';
import '../../../core/game/world/world_furnaces.dart';
import '../../../core/game/xp_rules.dart';
import '../../../l10n/l10n.dart';
import 'world_section_view.dart';

/// Tells the player, under the scene, what the turn changed in the world.
class WorldChangesList extends StatelessWidget {
  const WorldChangesList({super.key, required this.changes, required this.onTap});

  final List<WorldChange> changes;

  /// Opens the details of one change.
  final ValueChanged<WorldChange> onTap;

  @override
  Widget build(BuildContext context) => Column(
        key: const Key('story_world_changes'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final change in changes)
            InkWell(
              onTap: () => onTap(change),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: _line(context, change),
              ),
            ),
        ],
      );

  static String _furnaceText(BuildContext context, String name, FurnaceState furnace) {
    final l10n = context.l10n;
    return switch (furnace) {
      FurnaceState(isOwn: true) => l10n.storyChangeFurnaceOwn(name),
      FurnaceState(fate: FurnaceFate.burnedOut) => l10n.storyChangeFurnaceBurned(name),
      FurnaceState(:final keeper?) =>
        l10n.storyChangeFurnaceKept(name, context.game.factionName(keeper)),
      _ => l10n.storyChangeFurnaceDark(name),
    };
  }

  Widget _line(BuildContext context, WorldChange change) {
    final l10n = context.l10n;
    final game = context.game;
    const good = AppTheme.emberGold;
    const bad = AppTheme.dangerRed;
    final (icon, color, text) = switch (change) {
      ClueFound(:final clue) => (PixelIcons.flame, bad, l10n.storyChangeClue(game.clue(clue))),
      FurnaceWaiting(:final bossId) => (
          PixelIcons.flame,
          good,
          l10n.furnaceWaiting(game.legendaryBossName(bossId)),
        ),
      FurnaceChanged(:final bossId, :final furnace) => (
          PixelIcons.flame,
          furnace.isLit ? good : bad,
          _furnaceText(context, game.legendaryBossName(bossId), furnace),
        ),
      HeroArrived(:final region) => (
          PixelIcons.map,
          good,
          l10n.storyChangeArrived(game.regionName(region)),
        ),
      PlaceFound(:final region) => (
          PixelIcons.map,
          good,
          l10n.storyChangePlace(game.regionName(region)),
        ),
      MarkEarned(:final mark) => (
          PixelIcons.star,
          good,
          l10n.storyChangeMark(game.markName(mark)),
        ),
      NpcMoodChanged(:final npc) => (
          PixelIcons.heart,
          moodColor(npc.disposition),
          l10n.storyChangeMood(npc.name, game.npcMood(npc.disposition)),
        ),
      NpcDied(:final npc) => (PixelIcons.swords, bad, l10n.storyChangeDied(npc.name)),
      SecretRevealed(:final deed) => (
          PixelIcons.scroll,
          bad,
          l10n.storyChangeSecret(deed.note.isEmpty ? game.deedName(deed.kind) : deed.note),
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
        const Icon(Icons.chevron_right, color: AppTheme.dullSilver, size: 16),
      ],
    );
  }
}
