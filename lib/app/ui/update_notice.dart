import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/update/update_providers.dart';
import '../../l10n/l10n.dart';
import '../theme.dart';
import 'pixel_button.dart';

/// Strip shown while a newer build is waiting. The player decides when to
/// take it: updating restarts the app.
class UpdateNotice extends ConsumerWidget {
  const UpdateNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(isOutdatedProvider).value != true) return const SizedBox.shrink();
    final l10n = context.l10n;
    return ColoredBox(
      key: const Key('update_notice'),
      color: AppTheme.castIron,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(l10n.updateReady, style: Theme.of(context).textTheme.bodyMedium),
            ),
            const SizedBox(width: 12),
            PixelButton(
              key: const Key('update_btn'),
              label: l10n.updateAction,
              expand: false,
              onPressed: () => ref.read(appUpdaterProvider).update(),
            ),
          ],
        ),
      ),
    );
  }
}
