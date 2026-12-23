import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_sprite.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../app/ui/segmented_bar.dart';
import '../../../core/game/story.dart';
import '../../../data/repositories/providers.dart';
import '../../../l10n/l10n.dart';
import 'story_scene_controller.dart';
import 'world_section_view.dart';

/// The Scourge of the week, how much real life weakened it, and the challenge.
class BossSection extends ConsumerWidget {
  const BossSection({super.key, required this.scene});

  /// The fight and its aftermath belong to the scene.
  final StorySceneController scene;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final game = context.game;
    final display = DisplayFont.from(context);
    final async = ref.watch(weeklyStoryArcProvider);
    final arc = async.value?.arc;
    if (arc == null) {
      return Center(
        child: async.hasError
            ? Text(l10n.loadError('${async.error}'))
            : const CircularProgressIndicator(),
      );
    }
    final boss = arc.weeklyBoss;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        PixelFrame(
          key: const Key('story_boss_card'),
          color: AppTheme.darkBlood,
          highlight: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OpponentPortrait(opponentId: boss.id),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PixelTag(
                          text: l10n.storyWeeklyBossHeader(arc.weekKey),
                          color: AppTheme.emberGold,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          game.legendaryBossName(boss.id),
                          style: display.style(22, color: AppTheme.emberGold),
                        ),
                        WorldText(game.legendaryBossClass(boss.id), color: AppTheme.dullSilver),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              WorldText(game.legendaryBossLore(boss.id)),
              const SizedBox(height: 12),
              Text(
                l10n.storyWeaknessSealsLabel(arc.weaknessStacks),
                style: display.style(16, color: AppTheme.emberGold),
              ),
              const SizedBox(height: 4),
              SegmentedBar(
                value: arc.weaknessStacks / 7.0,
                color: AppTheme.emberGold,
                segments: 7,
                height: 8,
              ),
              const SizedBox(height: 6),
              WorldText(l10n.storyWeaknessSealsHint, color: AppTheme.dullSilver),
              if (arc.bossDefeated) ...[
                const SizedBox(height: 8),
                PixelTag(text: l10n.storyBossDefeatedBadge, color: AppTheme.emberGold),
              ],
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: scene,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (scene.status == StorySceneStatus.fightPending) ...[
                      WorldText(l10n.storyBossWaitsForFight, color: AppTheme.emberGoldLight),
                      const SizedBox(height: 8),
                    ],
                    PixelButton(
                      key: const Key('story_challenge_boss_btn'),
                      label: l10n.storyChallengeWeeklyBoss,
                      onPressed: scene.status != StorySceneStatus.free
                          ? null
                          : () => scene.playFight(
                                StoryCombatSpec(
                                  tier: StoryCombatTier.legendary,
                                  opponentId: boss.id,
                                  weaknessStacks: arc.weaknessStacks,
                                  reason: l10n.storyChallengeWeeklyBoss,
                                ),
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
