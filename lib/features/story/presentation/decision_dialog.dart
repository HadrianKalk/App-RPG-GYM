import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_frame.dart';
import 'world_section_view.dart';

/// One way out of a decision. Without a [value] it is shown but closed.
typedef DecisionOption<T extends Object> = ({
  Key key,
  String title,
  String text,
  T? value,
  bool isMain,
});

/// Asks the player to decide something the story will remember; `null` when
/// they prefer to think about it.
Future<T?> showDecisionDialog<T extends Object>(
  BuildContext context, {
  required Key key,
  required String title,
  required List<DecisionOption<T>> options,
  required String laterLabel,
  Key? laterKey,
  String? note,
}) =>
    showDialog<T>(
      context: context,
      builder: (context) => AlertDialog(
        key: key,
        title: Text(title),
        contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (note != null) ...[
                  WorldText(note, color: AppTheme.emberGoldLight),
                  const SizedBox(height: 8),
                ],
                for (final o in options)
                  DecisionTile(
                    key: o.key,
                    title: o.title,
                    text: o.text,
                    isMain: o.isMain,
                    onTap: o.value == null ? null : () => Navigator.of(context).pop(o.value),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          PixelButton(
            key: laterKey,
            label: laterLabel,
            variant: PixelButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );

/// One way out, in a dialog.
class DecisionTile extends StatelessWidget {
  const DecisionTile({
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
