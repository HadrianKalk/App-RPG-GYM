import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'pixel_icon.dart';
import 'tap_sound.dart';

/// One entry of [PixelSectionBar].
class PixelSectionItem {
  const PixelSectionItem({required this.id, required this.icon, required this.label});

  /// Used in the widget key: `section_<id>`.
  final String id;
  final PixelIconData icon;
  final String label;
}

/// Row of icon tabs that switches between the groups of a single screen.
class PixelSectionBar extends StatelessWidget {
  const PixelSectionBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<PixelSectionItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final display = DisplayFont.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      // Same height for all, even when a label had to shrink.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Semantics(
                  selected: i == selectedIndex,
                  button: true,
                  label: item.label,
                  child: InkWell(
                    key: Key('section_${item.id}'),
                    onTap: TapSound.wrap(context, () => onSelected(i)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: i == selectedIndex ? AppTheme.darkBlood : AppTheme.castIron,
                        border: Border.all(
                          color: i == selectedIndex ? AppTheme.emberGold : AppTheme.ironBorder,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          PixelIcon(item.icon, size: 24, muted: i != selectedIndex),
                          const SizedBox(height: 2),
                          ExcludeSemantics(
                            // Many groups on a narrow phone: shrink, never cut.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: display.style(
                                  16,
                                  color: i == selectedIndex ? AppTheme.emberGold : AppTheme.dullSilver,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
