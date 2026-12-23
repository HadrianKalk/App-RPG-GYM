import 'package:material_ui/material_ui.dart';

import '../../../../core/game/world/campaign/campaign_catalog.dart';
import '../../../../core/game/world/campaign/campaign_rules.dart';
import '../../../../core/game/world/campaign/campaign_state.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../core/game/xp_rules.dart';
import '../../../../l10n/l10n.dart';
import '../decision_dialog.dart';

/// Asks what becomes of the boss that fell.
Future<BossDestiny?> showDestinyDialog(BuildContext context, WorldState world) {
  final l10n = context.l10n;
  final bossId = world.campaign.pending!.bossId;
  return showDecisionDialog<BossDestiny>(
    context,
    key: const Key('destiny_dialog'),
    title: l10n.destinyTitle(context.game.bossShortName(bossId)),
    note: l10n.destinyForever,
    laterLabel: l10n.decisionLater,
    options: [
      for (final d in CampaignRules.openDestinies(world))
        (
          key: Key('destiny_${d.name}'),
          title: switch (d) {
            BossDestiny.allied => l10n.destinyAllied,
            BossDestiny.subdued => l10n.destinySubdued,
            BossDestiny.dead => l10n.destinyDead,
            BossDestiny.free => l10n.destinyFree,
          },
          text: switch (d) {
            BossDestiny.allied => l10n.destinyAlliedHint,
            BossDestiny.subdued => l10n.destinySubduedHint,
            BossDestiny.dead => l10n.destinyDeadHint,
            BossDestiny.free => l10n.destinyFreeHint,
          },
          value: d,
          isMain: false,
        ),
    ],
  );
}

/// Asks what the hero does with the book of contracts.
Future<BookFate?> showBookDialog(BuildContext context) {
  final l10n = context.l10n;
  return showDecisionDialog<BookFate>(
    context,
    key: const Key('book_dialog'),
    title: l10n.bookTitle,
    note: l10n.destinyForever,
    laterLabel: l10n.decisionLater,
    options: [
      (
        key: const Key('book_burned'),
        title: l10n.bookBurn,
        text: l10n.bookBurnHint,
        value: BookFate.burned,
        isMain: false,
      ),
      (
        key: const Key('book_kept'),
        title: l10n.bookKeep,
        text: l10n.bookKeepHint((XpRules.cursedBookHealth * 100).round()),
        value: BookFate.kept,
        isMain: false,
      ),
    ],
  );
}
