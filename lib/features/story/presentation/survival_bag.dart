import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_icon.dart';
import '../../../core/game/world/survival.dart';
import '../../../core/game/world/world_state.dart';
import '../../../core/game/xp_rules.dart';
import '../../../l10n/l10n.dart';
import 'world_section_view.dart';

/// What hunger costs in the fights of the story.
String hungerNotice(BuildContext context, HungerLevel level) =>
    context.l10n.survivalHungerNotice(
      context.game.hungerName(level),
      ((1 - level.health) * 100).round(),
      ((1 - level.power) * 100).round(),
    );

/// The day and the counters, in one line under the stage.
class SurvivalBar extends StatelessWidget {
  const SurvivalBar({super.key, required this.survival, required this.onTap});

  final Survival survival;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppTheme.ashWhite,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );
    final isHungry = survival.hungerLevel != HungerLevel.fed;
    return PixelFrame(
      key: const Key('story_survival_bar'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      onTap: onTap,
      child: Row(
        children: [
          const PixelIcon(PixelIcons.hourglass, size: 16, color: AppTheme.emberGold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.survivalDay(survival.day, context.game.periodName(survival.period)),
              style: style,
            ),
          ),
          for (final (icon, count, isLow, label) in [
            (PixelIcons.coins, survival.coins, false, context.l10n.survivalCoins),
            (PixelIcons.provisions, survival.provisions, isHungry, context.l10n.survivalProvisions),
          ]) ...[
            const SizedBox(width: 12),
            PixelIcon(icon, size: 16, color: isLow ? AppTheme.dangerRed : AppTheme.emberGold),
            const SizedBox(width: 5),
            Text('$count', semanticsLabel: '$label: $count', style: style),
          ],
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: AppTheme.dullSilver, size: 16),
        ],
      ),
    );
  }
}

/// Explains the counters and lets the hero eat, buy food and work. While
/// [isBusy] the story waits for something else, so no work.
Future<void> showSurvivalSheet(
  BuildContext context, {
  required WorldState world,
  required bool isBusy,
  required Future<WorldState> Function() onEat,
  required Future<WorldState> Function() onBuy,
  required VoidCallback onWork,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.castIron,
      builder: (_) => _SurvivalSheet(
        world: world,
        isBusy: isBusy,
        onEat: onEat,
        onBuy: onBuy,
        onWork: onWork,
      ),
    );

class _SurvivalSheet extends StatefulWidget {
  const _SurvivalSheet({
    required this.world,
    required this.isBusy,
    required this.onEat,
    required this.onBuy,
    required this.onWork,
  });

  final WorldState world;
  final bool isBusy;
  final Future<WorldState> Function() onEat;
  final Future<WorldState> Function() onBuy;
  final VoidCallback onWork;

  @override
  State<_SurvivalSheet> createState() => _SurvivalSheetState();
}

class _SurvivalSheetState extends State<_SurvivalSheet> {
  late WorldState _world = widget.world;

  Future<void> _use(Future<WorldState> Function() use) async {
    final next = await use();
    if (mounted) setState(() => _world = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final display = DisplayFont.from(context);
    final s = _world.survival;
    final hunger = s.hungerLevel;

    Widget row(PixelIconData icon, String title, String value, String help, {bool isBad = false}) {
      final color = isBad ? AppTheme.dangerRed : AppTheme.emberGold;
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PixelIcon(icon, size: 28, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value.isEmpty ? title : '$title: $value',
                    style: display.style(20, color: color),
                  ),
                  WorldText(help, color: AppTheme.dullSilver),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final canWork = !widget.isBusy && SurvivalRules.canWork(_world);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
      child: ListView(
        key: const Key('survival_sheet'),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Text(l10n.survivalTitle, style: display.style(28, color: AppTheme.emberGold)),
          const SizedBox(height: 12),
          row(
            PixelIcons.hourglass,
            l10n.survivalDay(s.day, game.periodName(s.period)),
            '',
            l10n.survivalDayHelp,
          ),
          row(
            PixelIcons.heart,
            l10n.survivalHunger,
            game.hungerName(hunger),
            hunger == HungerLevel.fed
                ? l10n.survivalHungerHelp
                : '${hungerNotice(context, hunger)}.',
            isBad: hunger != HungerLevel.fed,
          ),
          row(
            PixelIcons.provisions,
            l10n.survivalProvisions,
            '${s.provisions}/${XpRules.provisionsMax}',
            l10n.survivalProvisionsHelp,
            isBad: s.provisions == 0,
          ),
          row(PixelIcons.coins, l10n.survivalCoins, '${s.coins}', l10n.survivalCoinsHelp),
          PixelButton(
            key: const Key('survival_eat'),
            label: l10n.survivalEat,
            onPressed: SurvivalRules.canEat(_world) ? () => _use(widget.onEat) : null,
          ),
          const SizedBox(height: 10),
          if (!SurvivalRules.isShopNear(_world))
            WorldText(l10n.survivalNoShop, color: AppTheme.dullSilver)
          else ...[
            PixelButton(
              key: const Key('survival_buy'),
              label: l10n.survivalBuy(XpRules.provisionPrice),
              onPressed: SurvivalRules.canBuy(_world) ? () => _use(widget.onBuy) : null,
            ),
            const SizedBox(height: 10),
            PixelButton(
              key: const Key('survival_work'),
              label: l10n.survivalWork(XpRules.workPay),
              onPressed: canWork
                  ? () {
                      Navigator.of(context).pop();
                      widget.onWork();
                    }
                  : null,
            ),
            const SizedBox(height: 6),
            WorldText(l10n.survivalWorkHelp, color: AppTheme.dullSilver),
          ],
        ],
      ),
    );
  }
}
