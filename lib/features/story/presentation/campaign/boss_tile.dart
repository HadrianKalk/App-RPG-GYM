import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../app/ui/pixel_sprite.dart';
import '../../../../app/ui/segmented_bar.dart';
import '../../../../core/game/world/campaign/campaign_catalog.dart';
import '../../../../core/game/world/campaign/campaign_rules.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../l10n/l10n.dart';
import '../world_section_view.dart';

/// Difficulty of a boss of the campaign, from 1 to 5.
class BossStars extends StatelessWidget {
  const BossStars(this.count, {super.key, this.size = 12});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.l10n.campaignStars(count),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 5; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: PixelIcon(
                    PixelIcons.star,
                    size: size,
                    color: i < count ? AppTheme.emberGold : AppTheme.ironBorder,
                    muted: i >= count,
                  ),
                ),
            ],
          ),
        ),
      );
}

/// Where the story with [bossId] stands, in a few words.
(String, Color) bossStatus(BuildContext context, WorldState world, String bossId) {
  final l10n = context.l10n;
  final c = world.campaign;
  if (c.pending?.bossId == bossId) return (l10n.campaignStatusPending, AppTheme.emberGoldLight);
  return switch (CampaignRules.destinyOf(world, bossId)) {
    BossDestiny.free => (l10n.campaignStatusFree, AppTheme.dullSilver),
    BossDestiny.allied => (l10n.campaignStatusAllied, AppTheme.emberGold),
    BossDestiny.subdued => (l10n.campaignStatusSubdued, AppTheme.emberOrange),
    BossDestiny.dead => (l10n.campaignStatusDead, AppTheme.dangerRed),
    null => c.target == bossId
        ? (
            l10n.campaignStatusTarget(
              CampaignRules.preparationOf(world, bossId),
              CampaignRules.needed(world),
            ),
            AppTheme.emberGold,
          )
        : (l10n.campaignStatusLoose, AppTheme.dullSilver),
  };
}

/// Boss of the campaign in a list; opens the sheet.
class BossTile extends StatelessWidget {
  const BossTile({super.key, required this.boss, required this.world, required this.onTap});

  final StoryBoss boss;
  final WorldState world;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final game = context.game;
    final (status, color) = bossStatus(context, world, boss.id);
    return PixelFrame(
      key: Key('boss_tile_${boss.id}'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(8),
      color: AppTheme.obsidianBlack,
      highlight: world.campaign.target == boss.id,
      onTap: onTap,
      child: Row(
        children: [
          Opacity(
            opacity: CampaignRules.destinyOf(world, boss.id) == BossDestiny.dead ? .4 : 1,
            child: OpponentPortrait(opponentId: boss.id),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.legendaryBossName(boss.id),
                  style: DisplayFont.from(context).style(18, height: 1.1),
                ),
                const SizedBox(height: 3),
                BossStars(boss.stars),
                const SizedBox(height: 2),
                WorldText(status, color: color),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.dullSilver, size: 18),
        ],
      ),
    );
  }
}

/// The boss the hero prepares for and what to do next; opens the sheet.
class TargetCard extends StatelessWidget {
  const TargetCard({super.key, required this.world, required this.onOpen});

  final WorldState world;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final target = world.campaign.target;
    if (target == null) {
      return PixelFrame(
        key: const Key('campaign_no_target'),
        margin: const EdgeInsets.only(bottom: 8),
        child: WorldText(l10n.campaignNoTarget, color: AppTheme.emberGoldLight),
      );
    }
    final points = CampaignRules.preparationOf(world, target);
    final needed = CampaignRules.needed(world);
    final goals = CampaignRules.goals(world, target);
    return PixelFrame(
      key: const Key('campaign_target'),
      margin: const EdgeInsets.only(bottom: 8),
      color: AppTheme.darkBlood,
      onTap: () => onOpen(target),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WorldText(l10n.campaignTargetTitle, color: AppTheme.dullSilver),
          Row(
            children: [
              Expanded(
                child: Text(
                  game.legendaryBossName(target),
                  style: DisplayFont.from(context).style(20, height: 1.1, color: AppTheme.emberGold),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.dullSilver, size: 18),
            ],
          ),
          const SizedBox(height: 6),
          SegmentedBar(
            value: points / needed,
            segments: needed,
            color: AppTheme.emberGold,
            height: 8,
          ),
          const SizedBox(height: 4),
          WorldText(l10n.campaignStatusTarget(points, needed)),
          if (goals.isNotEmpty)
            WorldText(l10n.changeGoal(game.leadGoal(goals.last)), color: AppTheme.emberGoldLight),
        ],
      ),
    );
  }
}
