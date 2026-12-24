import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/music_zone.dart';
import '../../../../app/ui/pixel_button.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../app/ui/pixel_sprite.dart';
import '../../../../app/ui/segmented_bar.dart';
import '../../../../core/audio/music_track.dart';
import '../../../../core/game/legendary_bosses.dart';
import '../../../../core/game/world/campaign/campaign_catalog.dart';
import '../../../../core/game/world/campaign/campaign_rules.dart';
import '../../../../core/game/world/world_events.dart';
import '../../../../core/game/world/world_map.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../l10n/l10n.dart';
import '../../application/story_turn_service.dart';
import '../story_scene_controller.dart';
import '../world_section_view.dart';
import 'boss_tile.dart';

/// Opens the sheet of [bossId]. Returns the way the player chose to face them,
/// to be told by the scene.
Future<VictoryWay?> openBossSheet(
  BuildContext context, {
  required String bossId,
  required StorySceneController scene,
}) =>
    Navigator.of(context, rootNavigator: true).push<VictoryWay>(
      MaterialPageRoute(
        builder: (_) => MusicZone(
          track: MusicTrack.realm,
          child: BossSheetScreen(bossId: bossId, scene: scene),
        ),
      ),
    );

/// Everything about one boss of the campaign: who they are, how ready the hero
/// is, what was found out and the ways to face them.
class BossSheetScreen extends ConsumerWidget {
  const BossSheetScreen({super.key, required this.bossId, required this.scene});

  final String bossId;
  final StorySceneController scene;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(title: Text(context.game.bossShortName(bossId))),
        body: WorldLoader(
          builder: (context, view) => ListenableBuilder(
            listenable: scene,
            builder: (context, _) => ListView(
              key: const Key('boss_sheet'),
              padding: const EdgeInsets.all(12),
              children: _content(context, ref, view.world),
            ),
          ),
        ),
      );

  List<Widget> _content(BuildContext context, WidgetRef ref, WorldState world) {
    final boss = CampaignCatalog.boss(bossId)!;
    final canBeFaced = CampaignRules.canBeFaced(world, bossId);
    return [
      _header(context, world, boss),
      if (canBeFaced) ...[
        _preparation(context, world),
        _study(context, world),
        ..._goals(context, world),
        ..._help(context, ref, world, boss),
        _confrontation(context, world, boss),
      ] else if (boss.chapter == null)
        _Card(child: WorldText(context.l10n.campaignUnwritten, color: AppTheme.dullSilver)),
    ];
  }

  Widget _header(BuildContext context, WorldState world, StoryBoss boss) {
    final game = context.game;
    final (status, color) = bossStatus(context, world, bossId);
    final isLoose = CampaignRules.destinyOf(world, bossId) == null;
    return _Card(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OpponentPortrait(opponentId: bossId),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.legendaryBossName(bossId),
                      style: DisplayFont.from(context).style(22, height: 1.1, color: AppTheme.emberGold),
                    ),
                    const SizedBox(height: 4),
                    BossStars(boss.stars, size: 14),
                    const SizedBox(height: 4),
                    WorldText(
                      '${game.legendaryBossClass(bossId)} · ${game.regionName(WorldMap.regionOf(bossId))}',
                      color: AppTheme.dullSilver,
                    ),
                    WorldText(status, color: color),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          WorldText(boss.chapter == null ? game.legendaryBossLore(bossId) : game.bossAbout(bossId)),
          if (boss.lock case final lock? when isLoose) ...[
            const SizedBox(height: 8),
            _IconLine(PixelIcons.shield, game.lockWarning(lock), color: AppTheme.emberGoldLight),
          ],
        ],
      ),
    );
  }

  Widget _preparation(BuildContext context, WorldState world) {
    final l10n = context.l10n;
    final game = context.game;
    final target = world.campaign.target;
    final isTarget = target == bossId;
    final points = CampaignRules.preparationOf(world, bossId);
    final needed = CampaignRules.needed(world);
    final attribute = game.attributeName(LegendaryBossCatalog.byId(bossId)!.primaryAttribute);
    return _Card(
      title: l10n.bossSheetPrepare,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedBar(value: points / needed, segments: needed, color: AppTheme.emberGold),
          const SizedBox(height: 4),
          WorldText(l10n.campaignStatusTarget(points, needed), color: AppTheme.emberGold),
          WorldText(l10n.bossSheetPrepareHint, color: AppTheme.dullSilver),
          const SizedBox(height: 4),
          WorldText(
            world.campaign.trained.contains(bossId)
                ? l10n.bossSheetTrained(attribute)
                : l10n.bossSheetTrain(attribute),
          ),
          const SizedBox(height: 8),
          if (isTarget)
            _IconLine(PixelIcons.check, l10n.bossSheetChosen, color: AppTheme.emberGold)
          else ...[
            if (target != null) ...[
              WorldText(l10n.bossSheetSwitch(game.bossShortName(target)), color: AppTheme.dullSilver),
              const SizedBox(height: 6),
            ],
            PixelButton(
              key: const Key('boss_choose_btn'),
              label: l10n.bossSheetChoose,
              onPressed: scene.status == StorySceneStatus.free
                  ? () => scene.playTurn((turns, hero) => turns.chooseTarget(hero, bossId))
                  : null,
            ),
            if (scene.status == StorySceneStatus.waiting) ...[
              const SizedBox(height: 6),
              WorldText(l10n.mapTravelBusy, color: AppTheme.emberGoldLight),
            ],
          ],
        ],
      ),
    );
  }

  Widget _study(BuildContext context, WorldState world) {
    final l10n = context.l10n;
    final game = context.game;
    return _Card(
      title: l10n.bossSheetStudy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WorldText(l10n.bossSheetStudyHint, color: AppTheme.dullSilver),
          for (final d in Discovery.values)
            _discovery(context, d, CampaignRules.study(world, bossId, d), game),
        ],
      ),
    );
  }

  Widget _discovery(BuildContext context, Discovery d, StudyStatus status, GameText game) {
    final l10n = context.l10n;
    final isKnown = status == StudyStatus.known;
    return Padding(
      key: Key('study_${d.name}'),
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelIcon(
            switch (d) {
              Discovery.blow => PixelIcons.swords,
              Discovery.weakness => PixelIcons.shield,
              Discovery.territory => PixelIcons.map,
              Discovery.motive => PixelIcons.heart,
            },
            size: 18,
            color: isKnown ? AppTheme.emberGold : AppTheme.darkAsh,
            muted: !isKnown,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  discoveryName(l10n, d),
                  style: DisplayFont.from(context).style(
                    17,
                    height: 1.1,
                    color: isKnown ? AppTheme.emberGold : AppTheme.dullSilver,
                  ),
                ),
                if (status == StudyStatus.rumor)
                  WorldText(l10n.discoveryRumor, color: AppTheme.emberGoldLight),
                WorldText(
                  isKnown ? game.studyKnown(bossId, d) : game.studyWhere(bossId, d),
                  color: isKnown ? AppTheme.ashWhite : AppTheme.dullSilver,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _goals(BuildContext context, WorldState world) {
    final goals = CampaignRules.goals(world, bossId);
    return [
      if (goals.isNotEmpty)
        _Card(
          key: const Key('boss_goals'),
          title: context.l10n.bossSheetGoals,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final id in goals)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: _IconLine(PixelIcons.scroll, context.game.leadGoal(id)),
                ),
            ],
          ),
        ),
    ];
  }

  /// Allies, keys and relics the study brought.
  List<Widget> _help(BuildContext context, WidgetRef ref, WorldState world, StoryBoss boss) {
    final l10n = context.l10n;
    final game = context.game;
    final ally = CampaignRules.allyAgainst(world, bossId);
    final contracts = CampaignRules.contractsBroken(world, bossId);
    final isKeyKnown = boss.lock != null && CampaignRules.knows(world, bossId, Discovery.weakness);
    final hasKey = boss.lock != null && CampaignRules.hasKey(world, bossId);
    final hasHonestDice =
        boss.chapter?.diceLead != null && !CampaignRules.diceTable(world, bossId).isLoaded;
    final relics = world.campaign.relics;
    final lines = [
      if (ally != null)
        _IconLine(
          PixelIcons.people,
          l10n.bossSheetAlly(game.castName(CastMember.values.byName(ally.name))),
          color: AppTheme.emberGold,
        ),
      if (contracts > 0) _IconLine(PixelIcons.scroll, l10n.bossSheetContracts(contracts)),
      if (hasHonestDice) _IconLine(PixelIcons.star, l10n.bossSheetHonestDice),
      if (hasKey)
        _IconLine(PixelIcons.shield, game.t('lock.$bossId.open'), color: AppTheme.emberGold)
      else if (isKeyKnown)
        _IconLine(PixelIcons.shield, game.t('lock.$bossId.closed'), color: AppTheme.emberGoldLight),
    ];
    return [
      if (lines.isNotEmpty || relics.isNotEmpty)
        _Card(
          key: const Key('boss_help'),
          title: l10n.bossSheetHelp,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final l in lines) Padding(padding: const EdgeInsets.only(top: 4), child: l),
              if (relics.isNotEmpty) ...[
                const SizedBox(height: 8),
                WorldText(l10n.bossSheetRelic, color: AppTheme.dullSilver),
                for (final relic in [null, ...relics])
                  _RelicOption(
                    relic: relic,
                    isCarried: world.campaign.carried == relic,
                    onTap: () => ref.read(storyTurnServiceProvider).carry(relic),
                  ),
              ],
            ],
          ),
        ),
    ];
  }

  Widget _confrontation(BuildContext context, WorldState world, StoryBoss boss) {
    final l10n = context.l10n;
    final ways = CampaignRules.openWays(world, bossId);
    final missing = CampaignRules.needed(world) - CampaignRules.preparationOf(world, bossId);
    final known = Discovery.values.where((d) => CampaignRules.knows(world, bossId, d)).length;
    return _Card(
      title: l10n.bossSheetFace,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (missing > 0)
            WorldText(l10n.bossSheetNotReady(missing))
          else if (!CampaignRules.isAtDoor(world, bossId))
            WorldText(l10n.bossSheetFar(context.game.regionName(WorldMap.regionOf(bossId)))),
          if (ways.isNotEmpty) ...[
            if (boss.lock != null && !CampaignRules.hasKey(world, bossId))
              WorldText(l10n.bossSheetWarnLock, color: AppTheme.dangerRed)
            else if (known < 2)
              WorldText(l10n.bossSheetWarnBlind, color: AppTheme.emberOrange),
            WorldText(l10n.bossSheetLoss, color: AppTheme.dullSilver),
            for (final way in ways) ...[
              const SizedBox(height: 8),
              PixelButton(
                key: Key('confront_${way.name}'),
                label: switch (way) {
                  VictoryWay.fight => l10n.wayFight,
                  VictoryWay.parley => l10n.wayParley,
                  VictoryWay.dice => l10n.wayDice,
                  VictoryWay.reunion => l10n.wayReunion,
                },
                variant: way == VictoryWay.fight
                    ? PixelButtonVariant.primary
                    : PixelButtonVariant.secondary,
                onPressed: scene.status == StorySceneStatus.free
                    ? () => Navigator.of(context).pop(way)
                    : null,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Name of what can be found out about a boss.
String discoveryName(AppLocalizations l10n, Discovery d) => switch (d) {
      Discovery.blow => l10n.discoveryBlow,
      Discovery.weakness => l10n.discoveryWeakness,
      Discovery.territory => l10n.discoveryTerritory,
      Discovery.motive => l10n.discoveryMotive,
    };

class _Card extends StatelessWidget {
  const _Card({super.key, required this.child, this.title, this.highlight = false});

  final Widget child;
  final String? title;
  final bool highlight;

  @override
  Widget build(BuildContext context) => PixelFrame(
        margin: const EdgeInsets.only(bottom: 10),
        color: highlight ? AppTheme.darkBlood : AppTheme.castIron,
        highlight: highlight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Text(title!, style: DisplayFont.from(context).style(20, height: 1.1)),
              const SizedBox(height: 6),
            ],
            child,
          ],
        ),
      );
}

class _IconLine extends StatelessWidget {
  const _IconLine(this.icon, this.text, {this.color = AppTheme.ashWhite});

  final PixelIconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: PixelIcon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(child: WorldText(text, color: color)),
        ],
      );
}

/// One relic of the slot, or taking none.
class _RelicOption extends StatelessWidget {
  const _RelicOption({required this.relic, required this.isCarried, required this.onTap});

  final Relic? relic;
  final bool isCarried;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final game = context.game;
    return Semantics(
      selected: isCarried,
      button: true,
      child: PixelFrame(
        key: Key('relic_${relic?.name ?? 'none'}'),
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(8),
        color: AppTheme.obsidianBlack,
        highlight: isCarried,
        onTap: isCarried ? null : onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              relic == null ? context.l10n.bossSheetRelicNone : game.relicName(relic!),
              style: DisplayFont.from(context).style(
                17,
                height: 1.1,
                color: isCarried ? AppTheme.emberGold : AppTheme.ashWhite,
              ),
            ),
            if (relic != null) WorldText(game.relicText(relic!), color: AppTheme.dullSilver),
          ],
        ),
      ),
    );
  }
}
