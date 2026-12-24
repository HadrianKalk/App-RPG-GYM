import 'package:material_ui/material_ui.dart';

/// Flame animation phases of every backdrop.
const int backdropPhases = 3;

/// Files of a backdrop of `assets/stages/`: `<name>_<phase>.png`, plus
/// `<name>_people.png` for the places with somebody in the background.
String backdropAsset(String name, int phase) => 'assets/stages/${name}_$phase.png';
String backdropPeopleAsset(String name) => 'assets/stages/${name}_people.png';

/// Draws a backdrop anchored to the floor and cropped at the sides.
///
/// Phase 0 is the full picture; the others only hold the pixels that change,
/// so they are layered on top of it. All stay mounted to avoid blinking.
class SceneBackdrop extends StatelessWidget {
  const SceneBackdrop({
    super.key,
    required this.name,
    required this.phase,
    required this.pixelSize,
    this.hasPeople = false,
  });

  static const int columns = 240;
  static const int rows = 100;

  final String name;
  final int phase;

  /// Same size as the characters' pixels, snapped to device pixels.
  final double pixelSize;

  /// Shows whoever is in the background. The file must exist.
  final bool hasPeople;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final px = (pixelSize * dpr).round().clamp(1, 1 << 10) / dpr;
    Widget layer(String asset) => Image.asset(
          asset,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.none,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        );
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
            for (var i = 0; i < backdropPhases; i++)
              Visibility(
                visible: i == 0 || i == phase,
                maintainState: true,
                child: layer(backdropAsset(name, i)),
              ),
            if (hasPeople) layer(backdropPeopleAsset(name)),
          ],
        ),
      ),
    );
  }
}
