import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_button.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../app/ui/pixel_tag.dart';
import '../../../../core/game/world/campaign/campaign_catalog.dart';
import '../../../../core/game/world/world_catalog.dart';
import '../../../../core/game/world/world_furnaces.dart';
import '../../../../core/game/world/world_map.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../core/game/world/world_travel.dart';
import '../../../../l10n/l10n.dart';
import '../campaign/boss_tile.dart';
import '../story_scene_controller.dart';
import '../world_section_view.dart';

/// Everything the hero knows about one place, how to get there and what
/// became of its Furnaces.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.region,
    required this.world,
    required this.sceneStatus,
    required this.onTravel,
    required this.onDecide,
    required this.onOpenBoss,
  });

  final WorldRegion region;
  final WorldState world;

  /// Travelling and deciding are turns of the story: the scene must be free.
  final StorySceneStatus sceneStatus;
  final VoidCallback onTravel;
  final ValueChanged<String> onDecide;

  /// Opens the sheet of a boss of this place.
  final ValueChanged<String> onOpenBoss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final state = world.region(region);
    final isHere = region == world.currentRegion;
    final statusColor = switch (state.status) {
      RegionStatus.safe => AppTheme.emberGold,
      RegionStatus.tense => AppTheme.emberOrange,
      RegionStatus.fallen || RegionStatus.ruined => AppTheme.dangerRed,
    };
    final furnaces = WorldMap.furnaces[region] ?? const <String>[];
    return PixelFrame(
      key: Key('region_${region.name}'),
      highlight: isHere,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  game.regionName(region),
                  style: DisplayFont.from(context).style(22, height: 1.1),
                ),
              ),
              const SizedBox(width: 8),
              PixelTag(text: game.regionStatus(state.status), color: statusColor),
            ],
          ),
          if (isHere && world.trip == null)
            Text(
              l10n.realmYouAreHere,
              style: DisplayFont.from(context).style(16, color: AppTheme.emberGold),
            ),
          ..._way(context),
          const SizedBox(height: 4),
          WorldText(game.regionLore(region)),
          const SizedBox(height: 4),
          WorldText(l10n.realmPlaces(game.regionPlaces(region)), color: AppTheme.dullSilver),
          const SizedBox(height: 4),
          WorldText(
            switch (state) {
              RegionState(:final scourgeId?) =>
                l10n.realmHeldBy(game.legendaryBossName(scourgeId)),
              RegionState(:final holder?) => l10n.realmHolder(game.factionName(holder)),
              _ => l10n.realmNoHolder,
            },
            color: AppTheme.dullSilver,
          ),
          for (final f in world.facts.reversed.where((f) => f.region == region))
            WorldText('• ${f.text}'),
          if (furnaces.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(l10n.campaignTitle, style: DisplayFont.from(context).style(18, height: 1.1)),
            for (final id in furnaces)
              BossTile(
                boss: CampaignCatalog.boss(id)!,
                world: world,
                onTap: () => onOpenBoss(id),
              ),
            const SizedBox(height: 10),
            Text(l10n.mapFurnaces, style: DisplayFont.from(context).style(18, height: 1.1)),
            for (final id in furnaces) _furnace(context, id),
          ],
        ],
      ),
    );
  }

  /// How to get to this place from where the hero is.
  List<Widget> _way(BuildContext context) {
    final l10n = context.l10n;
    if (region == world.currentRegion || world.trip != null) return const [];
    final path = WorldMap.between(world.currentRegion, region);
    final String? note;
    if (path == null) {
      note = l10n.mapTravelFar;
    } else if (!TravelRules.canTravel(world, region)) {
      note = l10n.mapTravelClosed(context.game.factionName(path.keeper!));
    } else if (sceneStatus == StorySceneStatus.waiting) {
      note = l10n.mapTravelBusy;
    } else {
      note = null;
    }
    return [
      const SizedBox(height: 6),
      if (note != null) WorldText(note, color: AppTheme.emberGoldLight),
      if (path != null && TravelRules.canTravel(world, region)) ...[
        if (note != null) const SizedBox(height: 6),
        PixelButton(
          key: const Key('map_travel_btn'),
          label: l10n.mapTravel(path.scenes),
          onPressed: sceneStatus == StorySceneStatus.free ? onTravel : null,
        ),
      ],
      const SizedBox(height: 6),
    ];
  }

  Widget _furnace(BuildContext context, String id) {
    final l10n = context.l10n;
    final game = context.game;
    final furnace = world.furnace(id);
    final isWaiting = world.pendingFurnaces.contains(id);
    final (text, color) = switch (furnace) {
      FurnaceState(isWeak: true) => (l10n.mapFurnaceWeak, AppTheme.dangerRed),
      FurnaceState(isOwn: true) => (l10n.mapFurnaceOwn, AppTheme.emberGold),
      FurnaceState(fate: FurnaceFate.burnedOut) => (l10n.mapFurnaceBurned, AppTheme.dangerRed),
      FurnaceState(keeper: Faction.muteVigil) => (l10n.mapFurnaceLeft, AppTheme.dullSilver),
      FurnaceState(:final keeper?) => (
          l10n.mapFurnaceKept(game.factionName(keeper)),
          AppTheme.emberOrange,
        ),
      _ => (l10n.mapFurnaceDark, AppTheme.dullSilver),
    };
    return Padding(
      key: Key('furnace_$id'),
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          PixelIcon(PixelIcons.flame, size: 18, color: color, muted: !furnace.isLit),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WorldText(l10n.mapFurnaceOf(game.legendaryBossName(id))),
                WorldText(text, color: color),
              ],
            ),
          ),
          if (isWaiting || furnace.isOwn) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 104,
              child: PixelButton(
                key: Key('furnace_btn_$id'),
                singleLine: true,
                label: isWaiting ? l10n.mapFurnaceDecide : l10n.mapFurnaceRelease,
                variant: isWaiting ? PixelButtonVariant.primary : PixelButtonVariant.secondary,
                onPressed: sceneStatus == StorySceneStatus.free ? () => onDecide(id) : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
