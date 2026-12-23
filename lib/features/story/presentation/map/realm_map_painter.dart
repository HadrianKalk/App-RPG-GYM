import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../core/game/world/world_furnaces.dart';
import '../../../../core/game/world/world_map.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../core/game/world/world_travel.dart';
import 'realm_map_layout.dart';

/// What the story changes on the map: light, roads, Furnaces and the Night
/// over what the hero has not found. Everything snaps to the pixels of the
/// background.
class RealmMapPainter extends CustomPainter {
  RealmMapPainter(this.world);

  final WorldState world;

  /// Ordered dither, so gradients keep the look of pixel art.
  static const _bayer = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];

  static const _litRows = ['..k.k..', '.kfkfk.', '.koook.', 'kmmmmmk', 'kmrfrmk', 'kmmmmmk', 'kkkkkkk'];
  static const _darkRows = ['.......', '..kkk..', '.kdddk.', 'kdmmmdk', 'kdkkkdk', 'kdmmmdk', 'kkkkkkk'];
  static const _colors = {
    'k': Color(0xFF0B0B10),
    'd': Color(0xFF2E2B36),
    'm': Color(0xFF514C5A),
    'o': AppTheme.emberGold,
    'f': Color(0xFFFFCF7A),
    'r': Color(0xFFD1493F),
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / RealmMapLayout.size.width);
    final roads = [
      for (final p in WorldMap.paths)
        if (world.known.contains(p.a) && world.known.contains(p.b)) (p, RealmMapLayout.road(p)),
    ];
    final lit = [
      for (final id in WorldMap.allFurnaces)
        if (world.furnace(id).isLit) (id, RealmMapLayout.furnace(id)),
    ];
    _glow(canvas, [for (final (_, at) in lit) at]);
    for (final (path, points) in roads) {
      _road(canvas, path, points);
    }
    for (final id in WorldMap.allFurnaces) {
      _sprite(canvas, RealmMapLayout.furnace(id), world.furnace(id));
    }
    _night(canvas, [for (final (_, points) in roads) ...points]);
  }

  /// Paints a cell grid, joining equal neighbours of a row in one rectangle.
  void _cells(Canvas canvas, int cell, Color color, double Function(double x, double y) alphaAt) {
    final columns = RealmMapLayout.size.width ~/ cell;
    final rows = RealmMapLayout.size.height ~/ cell;
    const levels = 6;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows; y++) {
      var start = 0;
      var current = 0;
      for (var x = 0; x <= columns; x++) {
        var level = 0;
        if (x < columns) {
          final dither = _bayer[(y % 4) * 4 + x % 4] / 16;
          final alpha = alphaAt((x + .5) * cell, (y + .5) * cell).clamp(0.0, 1.0);
          level = (alpha * levels + dither).floor().clamp(0, levels);
        }
        if (x == columns || level != current) {
          if (current > 0) {
            canvas.drawRect(
              Rect.fromLTWH(start * cell * 1.0, y * cell * 1.0, (x - start) * cell * 1.0, cell * 1.0),
              paint..color = color.withValues(alpha: color.a * current / levels),
            );
          }
          start = x;
          current = level;
        }
      }
    }
  }

  void _glow(Canvas canvas, List<Offset> lights) {
    if (lights.isEmpty) return;
    _cells(canvas, 2, const Color(0x99D9822F), (x, y) {
      var best = 0.0;
      for (final l in lights) {
        best = math.max(best, 1 - (l - Offset(x, y)).distance / 52);
      }
      return best;
    });
  }

  void _road(Canvas canvas, WorldPath path, List<Offset> points) {
    final isOpen = TravelRules.isOpen(world, path, from: path.a);
    final isWide = path.kind == PathKind.crownRoad;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = switch (path.kind) {
        PathKind.crownRoad => const Color(0xFFC98F55),
        PathKind.hiddenTrail => const Color(0xFFB0A494),
        PathKind.closed => isOpen ? const Color(0xFFC98F55) : const Color(0xFFB3453F),
      };
    final (period, dash) = isWide ? (7.0, 5.0) : (6.0, 2.4);
    var walked = 0.0;
    var last = points.first;
    for (final p in points) {
      walked += (p - last).distance;
      last = p;
      if (walked % period >= dash) continue;
      final side = isWide ? 2.0 : 1.5;
      canvas.drawRect(
        Rect.fromLTWH(p.dx.floorToDouble() - 1, p.dy.floorToDouble() - 1, side, side),
        paint,
      );
    }
  }

  void _sprite(Canvas canvas, Offset at, FurnaceState furnace) {
    final paint = Paint()..isAntiAlias = false;
    final rows = furnace.isLit ? _litRows : _darkRows;
    for (final (y, row) in rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        final color = _colors[row[x]];
        if (color == null) continue;
        canvas.drawRect(Rect.fromLTWH(at.dx - 3 + x, at.dy - 3 + y, 1.02, 1.02), paint..color = color);
      }
    }
    // The hero's own light stands out from the others.
    if (furnace.isOwn) {
      canvas.drawRect(
        Rect.fromLTWH(at.dx - 5, at.dy - 5, 11, 11),
        Paint()
          ..isAntiAlias = false
          ..style = PaintingStyle.stroke
          ..color = furnace.isWeak ? AppTheme.dangerRed : AppTheme.emberGoldLight,
      );
    }
  }

  void _night(Canvas canvas, List<Offset> roads) {
    final places = [for (final r in world.known) RealmMapLayout.places[r]!.at];
    // One point in six is enough to clear a road.
    final trail = [for (final (i, p) in roads.indexed) if (i % 6 == 0) p];
    _cells(canvas, 4, const Color(0xFF09090D), (x, y) {
      final at = Offset(x, y);
      var clear = 0.0;
      for (final p in places) {
        clear = math.max(clear, (66 - (p - at).distance) / 26);
      }
      for (final p in trail) {
        clear = math.max(clear, (30 - (p - at).distance) / 18);
      }
      return 1 - clear;
    });
  }

  @override
  bool shouldRepaint(RealmMapPainter old) => old.world != world;
}
