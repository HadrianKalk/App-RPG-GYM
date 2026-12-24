import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_sprite.dart';
import '../../../core/game/world/aftermath.dart';
import '../../../l10n/l10n.dart';
import 'decision_dialog.dart';
import 'world_section_view.dart';

/// Asks what the hero does with [opponentId], who just lost. It has to be
/// answered: leaving is one of the answers. [written] is a text the player
/// already tried.
Future<FateDecision> showVictoryFateDialog(
  BuildContext context, {
  required String opponentId,
  String written = '',
}) async =>
    await showDialog<FateDecision>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: _VictoryFateDialog(opponentId: opponentId, written: written),
      ),
    ) ??
    const FateDecision(VictoryFate.leave);

class _VictoryFateDialog extends StatefulWidget {
  const _VictoryFateDialog({required this.opponentId, required this.written});

  final String opponentId;
  final String written;

  @override
  State<_VictoryFateDialog> createState() => _VictoryFateDialogState();
}

class _VictoryFateDialogState extends State<_VictoryFateDialog> {
  late final _text = TextEditingController(text: widget.written);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _decide(FateDecision decision) => Navigator.of(context).pop(decision);

  void _write() {
    final text = _text.text.trim();
    if (text.isNotEmpty) _decide(FateDecision.written(text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      key: const Key('fate_dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      title: Text(l10n.fateTitle(context.game.arenaNpcName(widget.opponentId))),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  OpponentPortrait(opponentId: widget.opponentId),
                  const SizedBox(width: 12),
                  Expanded(child: WorldText(l10n.fateNote, color: AppTheme.emberGoldLight)),
                ],
              ),
              const SizedBox(height: 10),
              for (final fate in VictoryFate.offered)
                DecisionTile(
                  key: Key('fate_${fate.name}'),
                  title: _title(l10n, fate),
                  text: _hint(l10n, fate),
                  isMain: false,
                  onTap: () => _decide(FateDecision(fate)),
                ),
              TextField(
                key: const Key('fate_input'),
                controller: _text,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                style: const TextStyle(color: AppTheme.ashWhite, fontSize: 14),
                decoration: InputDecoration(
                  hintText: l10n.fateWriteHint,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _write(),
              ),
              const SizedBox(height: 8),
              PixelButton(
                key: const Key('fate_write_btn'),
                label: l10n.fateWriteButton,
                onPressed: _write,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _title(AppLocalizations l10n, VictoryFate fate) => switch (fate) {
        VictoryFate.spare => l10n.fateSpare,
        VictoryFate.execute => l10n.fateExecute,
        VictoryFate.humiliate => l10n.fateHumiliate,
        VictoryFate.leave || VictoryFate.other => l10n.fateLeave,
      };

  static String _hint(AppLocalizations l10n, VictoryFate fate) => switch (fate) {
        VictoryFate.spare => l10n.fateSpareHint,
        VictoryFate.execute => l10n.fateExecuteHint,
        VictoryFate.humiliate => l10n.fateHumiliateHint,
        VictoryFate.leave || VictoryFate.other => l10n.fateLeaveHint,
      };
}
