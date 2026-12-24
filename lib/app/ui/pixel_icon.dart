import 'package:material_ui/material_ui.dart';

import 'paper_doll/icon_sprites.g.dart';
import 'pixel_sprite.dart';

/// One icon of the [PixelIcons] catalog, in two levels of detail.
class PixelIconData {
  const PixelIconData(this.id, this.glyph);

  /// Key of the full-colour 20x20 picture in [iconSprites].
  final String id;

  /// One-colour version for small sizes, where the picture would blur.
  /// Legend: `#` = main color, `+` = accent color, `.` = transparent.
  final List<String> glyph;
}

/// Pixel-art icon: a full-colour picture from [detailedFrom] up, or the
/// one-colour glyph (tinted with [color]) below that.
class PixelIcon extends StatelessWidget {
  const PixelIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.accent,
    this.muted = false,
  });

  static const double detailedFrom = 18;

  final PixelIconData icon;
  final double size;

  /// Glyph color; defaults to the ambient [IconTheme] color.
  final Color? color;

  /// Glyph accent color; defaults to a darker shade of [color].
  final Color? accent;

  /// Ashen version of the picture, for unselected or empty states.
  final bool muted;

  static final Map<(String, bool), Map<String, Color>> _palettes = {};

  static Color _ashen(Color c) {
    final light = 255 * (0.30 * c.r + 0.59 * c.g + 0.11 * c.b);
    int tone(double k, int base) => (light * k + base).round();
    return Color.fromARGB(255, tone(0.68, 20), tone(0.69, 21), tone(0.74, 27));
  }

  @override
  Widget build(BuildContext context) {
    final sprite = iconSprites[icon.id];
    if (sprite != null && size >= detailedFrom) {
      final palette = _palettes.putIfAbsent((icon.id, muted), () => {
            for (var i = 0; i < sprite.colors.length; i++)
              sprite.tokens[i]: muted
                  ? _ashen(Color(sprite.colors[i]))
                  : Color(sprite.colors[i]),
          });
      // Whole device pixels per sprite pixel: the picture may end up slightly
      // larger or smaller than the box, so it is centred and may overflow.
      return SizedBox.square(
        dimension: size,
        child: OverflowBox(
          minWidth: 0,
          minHeight: 0,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: PixelSprite(
            rows: sprite.rows,
            palette: palette,
            columns: sprite.width,
            pixelSize: size / sprite.width,
          ),
        ),
      );
    }

    final main = color ?? IconTheme.of(context).color ?? Colors.white;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _GridPainter(icon.glyph, main, accent ?? Color.lerp(main, Colors.black, 0.45)!),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.grid, this.main, this.accent);

  final List<String> grid;
  final Color main;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = grid.length;
    final cols = grid.fold<int>(0, (m, r) => r.length > m ? r.length : m);
    final cell = size.width / (cols > rows ? cols : rows);
    final mainPaint = Paint()..color = main;
    final accentPaint = Paint()..color = accent;
    for (var y = 0; y < rows; y++) {
      final row = grid[y];
      for (var x = 0; x < row.length; x++) {
        final c = row[x];
        if (c == '.') continue;
        // Slight overlap avoids hairline gaps between cells.
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell + 0.3, cell + 0.3),
          c == '+' ? accentPaint : mainPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.grid != grid || old.main != main || old.accent != accent;
}

/// Icon catalog. Pictures come from `tool/art/forge/icons.py`.
abstract final class PixelIcons {
  static const shield = PixelIconData('shield', [
    '..####..',
    '.######.',
    '.#++++#.',
    '.#+##+#.',
    '.#+##+#.',
    '..#++#..',
    '...##...',
    '........',
  ]);
  static const helm = PixelIconData('helm', [
    '..####..',
    '.######.',
    '.######.',
    '.#++++#.',
    '.##++##.',
    '.##++##.',
    '..#++#..',
    '........',
  ]);
  static const dumbbell = PixelIconData('dumbbell', [
    '........',
    '........',
    '##....##',
    '########',
    '##....##',
    '........',
    '........',
    '........',
  ]);
  static const coins = PixelIconData('coins', [
    '..####..',
    '.#++++#.',
    '#++##++#',
    '#++##++#',
    '#++##++#',
    '#++##++#',
    '.#++++#.',
    '..####..',
  ]);
  static const provisions = PixelIconData('provisions', [
    '...####.',
    '..#++++#',
    '..#++++#',
    '..#++++#',
    '..#+++#.',
    '.#####..',
    '###.....',
    '.##.....',
  ]);
  static const hourglass = PixelIconData('hourglass', [
    '########',
    '.#++++#.',
    '..#++#..',
    '...##...',
    '..#..#..',
    '.#.++.#.',
    '########',
    '........',
  ]);
  static const scroll = PixelIconData('scroll', [
    '.######.',
    '#+....+#',
    '.#.##.#.',
    '.#....#.',
    '.#.##.#.',
    '#+....+#',
    '.######.',
    '........',
  ]);
  static const grimoire = PixelIconData('grimoire', [
    '.######.',
    '##....#.',
    '##.++.#.',
    '##++++#.',
    '##.++.#.',
    '##....#.',
    '#######.',
    '.######.',
  ]);
  static const brand = PixelIconData('brand', [
    '..#.#...',
    '.##.##..',
    '.#####.#',
    '.######.',
    '#######.',
    '.##+##..',
    '.#+++#..',
    '..#+#...',
  ]);
  static const people = PixelIconData('people', [
    '....##..',
    '.##.###.',
    '####+##.',
    '#++#.#..',
    '.##.###.',
    '#######.',
    '#######.',
    '........',
  ]);
  static const map = PixelIconData('map', [
    '##.##.##',
    '########',
    '#..#.+.#',
    '#..#.#.#',
    '#.+#..##',
    '#+.#..##',
    '########',
    '.##..##.',
  ]);
  static const skull = PixelIconData('skull', [
    '.#####..',
    '#######.',
    '#+.#.+#.',
    '#..#..#.',
    '###.###.',
    '.#####..',
    '.#.#.#..',
    '........',
  ]);
  static const flame = PixelIconData('flame', [
    '...#....',
    '..##....',
    '..###.#.',
    '.##+###.',
    '.#+++##.',
    '.#++++#.',
    '..#++#..',
    '........',
  ]);
  static const star = PixelIconData('star', [
    '...#....',
    '...#....',
    '#######.',
    '..###...',
    '.##.##..',
    '#.....#.',
    '........',
    '........',
  ]);
  static const check = PixelIconData('check', [
    '........',
    '......#.',
    '.....##.',
    '#...##..',
    '##.##...',
    '.###....',
    '..#.....',
    '........',
  ]);
  static const gear = PixelIconData('gear', [
    '...##...',
    '.#.##.#.',
    '..####..',
    '###..###',
    '###..###',
    '..####..',
    '.#.##.#.',
    '...##...',
  ]);
  static const plus = PixelIconData('plus', [
    '........',
    '...##...',
    '...##...',
    '.######.',
    '.######.',
    '...##...',
    '...##...',
    '........',
  ]);
  static const back = PixelIconData('back', [
    '........',
    '...#....',
    '..##....',
    '.#######',
    '..##....',
    '...#....',
    '........',
    '........',
  ]);
  static const heart = PixelIconData('heart', [
    '........',
    '.##.##..',
    '#######.',
    '#######.',
    '.#####..',
    '..###...',
    '...#....',
    '........',
  ]);
  static const trophy = PixelIconData('trophy', [
    '#######.',
    '#.###.#.',
    '.#####..',
    '..###...',
    '...#....',
    '..###...',
    '.#####..',
    '........',
  ]);
  static const swords = PixelIconData('swords', [
    '#.....#.',
    '##...##.',
    '.##.##..',
    '..###...',
    '.#####..',
    '+.#.#.+.',
    '#.....#.',
    '........',
  ]);
  static const blowQuick = PixelIconData('blow_quick', [
    '......##',
    '.....##.',
    '+...##..',
    '.+.##...',
    '..##....',
    '.###....',
    '#.#.....',
    '........',
  ]);
  static const blowHeavy = PixelIconData('blow_heavy', [
    '..###...',
    '.#####..',
    '.######.',
    '..#####.',
    '..+.##..',
    '.+......',
    '+.......',
    '........',
  ]);
  static const blowSweep = PixelIconData('blow_sweep', [
    '..####..',
    '.##..##.',
    '......##',
    '......##',
    '..+...#.',
    '.+......',
    '+.......',
    '........',
  ]);
  static const blowGrab = PixelIconData('blow_grab', [
    '#.#.#...',
    '#.#.#.#.',
    '#.#.#.#.',
    '.######.',
    '.#####..',
    '.#####..',
    '..+++...',
    '........',
  ]);
  static const blowCharge = PixelIconData('blow_charge', [
    '+..+..+.',
    '..###...',
    '.#####..',
    '+#####+.',
    '.#####..',
    '..###...',
    '+..+..+.',
    '........',
  ]);
  static const blowCounter = PixelIconData('blow_counter', [
    '........',
    '..####..',
    '.#.++.#.',
    '#..++..#',
    '.#.++.#.',
    '..####..',
    '........',
    '........',
  ]);
  static const dodge = PixelIconData('dodge', [
    '...###..',
    '...###..',
    '+..###..',
    '...###..',
    '+..#####',
    '...#####',
    '........',
    '........',
  ]);
  static const parry = PixelIconData('parry', [
    '...#....',
    '...#..+.',
    '...#.+..',
    '.+.#+...',
    '...#....',
    '.#####..',
    '...#....',
    '........',
  ]);
}
