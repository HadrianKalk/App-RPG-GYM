import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../core/game/weekly_progress.dart';
import '../../../../core/game/world/world_furnaces.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../core/game/xp_rules.dart';
import '../../../../data/repositories/providers.dart';
import '../../../../l10n/l10n.dart';
import '../world_section_view.dart';

/// What the hero's own Furnaces cost and what keeps them alight.
class EmberCard extends ConsumerWidget {
  const EmberCard({super.key, required this.world});

  final WorldState world;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final count = FurnaceRules.ownFurnaces(world).length;
    final now = DateTime.now();
    final monday = WeekCalendar.weekStart(now);
    final days = ref.watch(trainingDaysProvider).value ?? const <DateTime>{};
    final goal = ref.watch(heroStreamProvider).value?.weeklyGoal ?? XpRules.weeklyGoalDefault;
    final isPaused = world.pausedSince != null;
    return PixelFrame(
      key: const Key('ember_card'),
      margin: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.emberTitle, style: DisplayFont.from(context).style(20, height: 1.1, color: AppTheme.emberGold)),
          const SizedBox(height: 4),
          WorldText(l10n.emberCount(count, XpRules.furnaceMaxOwn)),
          WorldText(l10n.emberCost('${((1 - FurnaceRules.healthFactor(world)) * 100).round()}')),
          WorldText(
            isPaused
                ? l10n.emberPauseHint
                : l10n.emberWeek(days.where((d) => !d.isBefore(monday)).length, goal),
            color: AppTheme.dullSilver,
          ),
          Row(
            children: [
              Expanded(child: WorldText(l10n.emberPause)),
              Switch(
                key: const Key('ember_pause_switch'),
                value: isPaused,
                onChanged: (on) {
                  final at = DateTime.now();
                  ref.read(worldRepositoryProvider).update(
                        (w) => on ? FurnaceRules.pause(w, at) : FurnaceRules.resume(w, at),
                        now: at,
                      );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
