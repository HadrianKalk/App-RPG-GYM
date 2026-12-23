import 'package:material_ui/material_ui.dart';

import '../../../../core/game/world/world_catalog.dart';
import '../../../../core/game/world/world_furnaces.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../core/game/xp_rules.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/story_narrator.dart';
import '../decision_dialog.dart';

/// Asks what becomes of the Furnace of [bossId]; `null` when the hero prefers
/// to think about it.
Future<FurnaceDecision?> showFurnaceDialog(
  BuildContext context, {
  required WorldState world,
  required String bossId,
}) {
  final l10n = context.l10n;
  final game = context.game;
  final isOwn = world.furnace(bossId).isOwn;
  final isFull = !FurnaceRules.canLightMore(world);
  return showDecisionDialog<FurnaceDecision>(
    context,
    key: const Key('furnace_dialog'),
    title: l10n.furnaceDialogTitle(game.legendaryBossName(bossId)),
    laterLabel: l10n.furnaceDialogLater,
    laterKey: const Key('furnace_later_btn'),
    options: [
      for (final (fate, keeper) in <(FurnaceFate, Faction?)>[
        // Letting go of one's own light: only the other paths.
        if (!isOwn) (FurnaceFate.ownEmber, null),
        (FurnaceFate.dark, null),
        for (final f in Faction.values) (FurnaceFate.given, f),
      ])
        (
          key: Key(furnaceTextKey('furnace_option', fate, keeper)),
          title: game.t('${furnaceTextKey('furnaceChoice', fate, keeper)}.name'),
          text: fate == FurnaceFate.ownEmber && isFull
              ? l10n.furnaceDialogFull(XpRules.furnaceMaxOwn)
              : game.t('${furnaceTextKey('furnaceChoice', fate, keeper)}.text').replaceFirst(
                    '{percent}',
                    '${(XpRules.furnaceHealthCost * 100).round()}',
                  ),
          isMain: fate == FurnaceFate.ownEmber,
          value: fate == FurnaceFate.ownEmber && isFull
              ? null
              : (bossId: bossId, fate: fate, keeper: keeper),
        ),
    ],
  );
}
