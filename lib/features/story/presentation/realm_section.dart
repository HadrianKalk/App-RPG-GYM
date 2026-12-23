import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_state.dart';
import '../../../l10n/l10n.dart';
import 'world_section_view.dart';

/// State of the realm: regions, powers and what everyone knows.
class RealmSection extends StatelessWidget {
  const RealmSection({super.key});

  @override
  Widget build(BuildContext context) => WorldSectionView(
        builder: (context, view) {
          final l10n = context.l10n;
          final world = view.world;
          final facts = world.facts.reversed.where((f) => f.region == null);
          return [
            _SecretCard(clues: world.clues),
            WorldSectionTitle(l10n.realmRegions),
            // The hero's place first.
            for (final r in [
              world.currentRegion,
              ...WorldRegion.values.where((r) => r != world.currentRegion),
            ])
              _RegionCard(region: r, world: world),
            WorldSectionTitle(l10n.realmPowers),
            for (final f in Faction.values)
              _FactionCard(faction: f, standing: world.standing(f)),
            if (facts.isNotEmpty) ...[
              WorldSectionTitle(l10n.realmFacts),
              PixelFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final f in facts) WorldText('• ${f.text}')],
                ),
              ),
            ],
          ];
        },
      );
}

/// Clues of the main mystery found so far. It only says how many are left.
class _SecretCard extends StatelessWidget {
  const _SecretCard({required this.clues});

  final List<SecretClue> clues;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PixelFrame(
      key: const Key('realm_secret'),
      color: AppTheme.darkBlood,
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.secretTitle,
            style: DisplayFont.from(context).style(22, height: 1.1, color: AppTheme.emberGold),
          ),
          const SizedBox(height: 4),
          if (clues.isEmpty) WorldText(l10n.secretNone),
          for (final c in clues)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: WorldText('• ${context.game.clue(c)}'),
            ),
          Text(
            l10n.secretProgress(clues.length, SecretClue.values.length),
            style: DisplayFont.from(context).style(16, color: AppTheme.emberGoldLight),
          ),
        ],
      ),
    );
  }
}

class _RegionCard extends StatelessWidget {
  const _RegionCard({required this.region, required this.world});

  final WorldRegion region;
  final WorldState world;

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
    return PixelFrame(
      key: Key('region_${region.name}'),
      margin: const EdgeInsets.only(bottom: 8),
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
          if (isHere)
            Text(
              l10n.realmYouAreHere,
              style: DisplayFont.from(context).style(16, color: AppTheme.emberGold),
            ),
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
          if (region == world.threatenedRegion)
            WorldText(
              l10n.realmThreat(game.legendaryBossName(world.weekBossId)),
              color: AppTheme.emberOrange,
            ),
          for (final f in world.facts.reversed.where((f) => f.region == region))
            WorldText('• ${f.text}'),
        ],
      ),
    );
  }
}

class _FactionCard extends StatelessWidget {
  const _FactionCard({required this.faction, required this.standing});

  final Faction faction;
  final FactionStanding standing;

  @override
  Widget build(BuildContext context) {
    final game = context.game;
    return PixelFrame(
      key: Key('faction_${faction.name}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            game.factionName(faction),
            style: DisplayFont.from(context).style(20, height: 1.1),
          ),
          WorldText(game.factionCreed(faction), color: AppTheme.dullSilver),
          const SizedBox(height: 2),
          Text(
            game.factionStanding(standing),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: switch (standing) {
                FactionStanding.hunted || FactionStanding.resented => AppTheme.dangerRed,
                FactionStanding.unknown => AppTheme.dullSilver,
                FactionStanding.useful || FactionStanding.trusted => AppTheme.emberGold,
              },
            ),
          ),
        ],
      ),
    );
  }
}
