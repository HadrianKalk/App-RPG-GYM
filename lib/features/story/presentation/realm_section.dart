import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_furnaces.dart';
import '../../../core/game/world/world_map.dart';
import '../../../core/game/world/world_state.dart';
import '../../../l10n/l10n.dart';
import 'campaign/boss_sheet.dart';
import 'campaign/boss_tile.dart';
import 'map/ember_card.dart';
import 'map/furnace_dialog.dart';
import 'map/place_card.dart';
import 'map/realm_map.dart';
import 'story_scene_controller.dart';
import 'world_section_view.dart';

/// The map of the realm and what the campaign has done to it.
class RealmSection extends StatefulWidget {
  const RealmSection({super.key, required this.scene, required this.onOpenScene});

  /// Travelling and deciding are told by the scene.
  final StorySceneController scene;

  /// Goes to the scene, before a turn that starts here.
  final VoidCallback onOpenScene;

  @override
  State<RealmSection> createState() => _RealmSectionState();
}

class _RealmSectionState extends State<RealmSection> {
  /// Place the player tapped; the hero's own until then.
  WorldRegion? _selected;

  void _play(StorySceneTurn turn) {
    widget.onOpenScene();
    widget.scene.playTurn(turn);
  }

  Future<void> _decide(WorldState world, String bossId) async {
    final decision = await showFurnaceDialog(context, world: world, bossId: bossId);
    if (decision == null || !mounted) return;
    _play((turns, hero) => turns.decideFurnace(hero, decision));
  }

  Future<void> _openBoss(String bossId) async {
    final way = await openBossSheet(context, bossId: bossId, scene: widget.scene);
    if (way == null || !mounted) return;
    _play((turns, hero) => turns.confront(hero, bossId, way));
  }

  @override
  Widget build(BuildContext context) => WorldLoader(
        builder: (context, view) {
          final world = view.world;
          final selected = _selected ?? world.currentRegion;
          return LayoutBuilder(
            builder: (context, constraints) => Column(
              children: [
                // Outside the list, so dragging the map never scrolls the page.
                Container(
                  height: (constraints.maxHeight * .5).clamp(160.0, 420.0),
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.ironBorder, width: 2),
                  ),
                  child: RealmMap(
                    key: const Key('realm_map'),
                    world: world,
                    selected: selected,
                    onSelected: (r) => setState(() => _selected = r),
                  ),
                ),
                Expanded(
                  child: ListView(
                    key: const Key('realm_list'),
                    padding: const EdgeInsets.all(12),
                    children: _details(context, world, selected),
                  ),
                ),
              ],
            ),
          );
        },
      );

  List<Widget> _details(BuildContext context, WorldState world, WorldRegion selected) {
    final l10n = context.l10n;
    final facts = world.facts.reversed.where((f) => f.region == null);
    final hasEmberAtStake =
        world.pausedSince != null || FurnaceRules.ownFurnaces(world).isNotEmpty;
    return [
      if (world.trip case final trip?) ...[
        WorldText(
          l10n.mapOnRoad(context.game.regionName(trip.to), trip.scenesLeft),
          key: const Key('map_trip'),
          color: AppTheme.emberGold,
        ),
        const SizedBox(height: 6),
      ],
      TargetCard(world: world, onOpen: _openBoss),
      ListenableBuilder(
        listenable: widget.scene,
        builder: (context, _) => PlaceCard(
          region: selected,
          world: world,
          sceneStatus: widget.scene.status,
          onTravel: () => _play((turns, hero) => turns.travel(hero, selected)),
          onDecide: (id) => _decide(world, id),
          onOpenBoss: _openBoss,
        ),
      ),
      const SizedBox(height: 8),
      WorldText(l10n.mapHint, color: AppTheme.dullSilver),
      WorldText(l10n.mapProgressPlaces(world.known.length, WorldRegion.values.length)),
      WorldText(
        l10n.mapProgressFurnaces(FurnaceRules.litCount(world), WorldMap.allFurnaces.length),
      ),
      if (hasEmberAtStake) EmberCard(world: world),
      const SizedBox(height: 8),
      _SecretCard(clues: world.clues),
      WorldSectionTitle(l10n.realmPowers),
      for (final f in Faction.values) _FactionCard(faction: f, standing: world.standing(f)),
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
  }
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
