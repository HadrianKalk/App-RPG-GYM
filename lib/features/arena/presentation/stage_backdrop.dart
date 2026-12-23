import 'package:material_ui/material_ui.dart';

import '../../../core/game/combat.dart';

/// Kinds of battle that can have their own scenery.
enum BattleSetting { duel, tournament, dungeon, legendary }

/// Scenery catalog. To add one: draw it in `tool/art/forge/backdrops.py`,
/// run the build script and point a setting (or an opponent) to its name.
abstract final class StageBackdrops {
  static const Map<BattleSetting, String> bySetting = {
    BattleSetting.duel: 'colosseum',
    BattleSetting.tournament: 'colosseum',
    BattleSetting.dungeon: 'crypt',
    BattleSetting.legendary: 'cathedral',
  };

  /// Exceptions for specific opponents, by opponent id.
  static const Map<String, String> byOpponent = {};

  static String resolve(CombatEncounter encounter, BattleSetting setting) =>
      byOpponent[encounter.opponent.id] ??
      bySetting[encounter.isLegendary ? BattleSetting.legendary : setting]!;

  /// Flame animation phases of every backdrop.
  static const int phases = 3;

  /// Decodes every backdrop ahead of time, so no battle opens on a black
  /// stage. They are tiny indexed PNGs (about 12 KB altogether).
  static void precache(BuildContext context) {
    for (final name in {...bySetting.values, ...byOpponent.values}) {
      for (var i = 0; i < phases; i++) {
        precacheImage(AssetImage(asset(name, i)), context);
      }
    }
  }

  static String asset(String name, int phase) => 'assets/stages/${name}_$phase.png';
}

/// Draws a backdrop anchored to the floor and cropped at the sides.
///
/// Phase 0 is the full picture; the others only hold the pixels that change,
/// so they are layered on top of it. All stay mounted to avoid blinking.
class StageBackdrop extends StatelessWidget {
  const StageBackdrop({
    super.key,
    required this.name,
    required this.phase,
    required this.pixelSize,
  });

  static const int columns = 240;
  static const int rows = 100;

  final String name;
  final int phase;

  /// Same size as the fighters' pixels, snapped to device pixels.
  final double pixelSize;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final px = (pixelSize * dpr).round().clamp(1, 1 << 10) / dpr;
    return OverflowBox(
      alignment: Alignment.bottomCenter,
      minWidth: 0,
      minHeight: 0,
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: SizedBox(
        width: columns * px,
        height: rows * px,
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < StageBackdrops.phases; i++)
              Visibility(
                visible: i == 0 || i == phase,
                maintainState: true,
                child: Image.asset(
                  StageBackdrops.asset(name, i),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
