import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../l10n/l10n.dart';

/// Game rule: whenever the AI refuses something, the player is told.
///
/// [isCommand] is true when the player's action itself was refused, so nothing
/// happened in the story. Otherwise only the telling of a result was refused
/// and the offline narrator took over.
Future<void> showAiRefusalDialog(BuildContext context, {required bool isCommand}) {
  final l10n = context.l10n;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('ai_refusal_dialog'),
      title: Text(isCommand ? l10n.aiRefusedCommandTitle : l10n.aiRefusedSceneTitle),
      content: Text(
        isCommand ? l10n.aiRefusedCommandBody : l10n.aiRefusedSceneBody,
        style: const TextStyle(color: AppTheme.ashWhite, height: 1.4),
      ),
      actions: [
        PixelButton(
          key: const Key('ai_refusal_ok_btn'),
          label: l10n.aiRefusedConfirm,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );
}
