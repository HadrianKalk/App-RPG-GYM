import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_button.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../core/game/world/world_catalog.dart';
import '../../../../core/game/world/world_furnaces.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../core/game/xp_rules.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/story_narrator.dart';
import '../world_section_view.dart';

/// Asks what becomes of the Furnace of [bossId]; `null` when the hero prefers
/// to think about it.
Future<FurnaceDecision?> showFurnaceDialog(
  BuildContext context, {
  required WorldState world,
  required String bossId,
}) =>
    showDialog<FurnaceDecision>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        final game = context.game;
        final isOwn = world.furnace(bossId).isOwn;
        final isFull = !FurnaceRules.canLightMore(world);
        return AlertDialog(
          key: const Key('furnace_dialog'),
          title: Text(l10n.furnaceDialogTitle(game.legendaryBossName(bossId))),
          contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (fate, keeper) in <(FurnaceFate, Faction?)>[
                    // Letting go of one's own light: only the other paths.
                    if (!isOwn) (FurnaceFate.ownEmber, null),
                    (FurnaceFate.dark, null),
                    for (final f in Faction.values) (FurnaceFate.given, f),
                  ])
                    _Option(
                      key: Key(furnaceTextKey('furnace_option', fate, keeper)),
                      title: game.t('${furnaceTextKey('furnaceChoice', fate, keeper)}.name'),
                      text: fate == FurnaceFate.ownEmber && isFull
                          ? l10n.furnaceDialogFull(XpRules.furnaceMaxOwn)
                          : game.t('${furnaceTextKey('furnaceChoice', fate, keeper)}.text').replaceFirst(
                                '{percent}',
                                '${(XpRules.furnaceHealthCost * 100).round()}',
                              ),
                      isMain: fate == FurnaceFate.ownEmber,
                      onTap: fate == FurnaceFate.ownEmber && isFull
                          ? null
                          : () => Navigator.of(context)
                              .pop((bossId: bossId, fate: fate, keeper: keeper)),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            PixelButton(
              key: const Key('furnace_later_btn'),
              label: l10n.furnaceDialogLater,
              variant: PixelButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );

class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.title,
    required this.text,
    required this.isMain,
    required this.onTap,
  });

  final String title;
  final String text;
  final bool isMain;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PixelFrame(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        color: AppTheme.obsidianBlack,
        highlight: isMain && onTap != null,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: DisplayFont.from(context).style(
                18,
                height: 1.1,
                color: onTap == null ? AppTheme.darkAsh : AppTheme.emberGold,
              ),
            ),
            const SizedBox(height: 2),
            WorldText(text, color: AppTheme.dullSilver),
          ],
        ),
      );
}
