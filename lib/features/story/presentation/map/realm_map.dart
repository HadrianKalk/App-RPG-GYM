import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_icon.dart';
import '../../../../core/game/world/campaign/campaign_catalog.dart';
import '../../../../core/game/world/campaign/campaign_rules.dart';
import '../../../../core/game/world/world_catalog.dart';
import '../../../../core/game/world/world_map.dart';
import '../../../../core/game/world/world_state.dart';
import '../../../../l10n/l10n.dart';
import 'realm_map_layout.dart';
import 'realm_map_painter.dart';

/// The realm as the hero knows it: drag, zoom and tap a place.
class RealmMap extends StatefulWidget {
  const RealmMap({
    super.key,
    required this.world,
    required this.selected,
    required this.onSelected,
  });

  final WorldState world;
  final WorldRegion selected;
  final ValueChanged<WorldRegion> onSelected;

  @override
  State<RealmMap> createState() => _RealmMapState();
}

class _RealmMapState extends State<RealmMap> {
  /// Screen pixels per pixel of the map at zoom 1.
  static const double _scale = 2;
  static const Size _canvas = Size(420 * _scale, 320 * _scale);

  final _view = TransformationController();
  Size? _viewport;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(RealmMap old) {
    super.didUpdateWidget(old);
    if (_heroAt(old.world) != _heroAt(widget.world)) _viewport = null;
  }

  /// Where the hero is, on a place or somewhere along the road.
  static Offset _heroAt(WorldState world) {
    final here = RealmMapLayout.places[world.currentRegion]!.at;
    final trip = world.trip;
    final path = trip == null ? null : WorldMap.between(world.currentRegion, trip.to);
    if (trip == null || path == null) return here;
    final road = RealmMapLayout.road(path);
    final done = (path.scenes - trip.scenesLeft) / (path.scenes + 1);
    final part = path.a == world.currentRegion ? done : 1 - done;
    return road[(part.clamp(0, 1) * (road.length - 1)).round()];
  }

  /// Opens the map centred on the hero, without showing anything beyond it.
  void _center(Size viewport) {
    if (_viewport == viewport) return;
    _viewport = viewport;
    final zoom = math.max(.85, _minZoom(viewport));
    final target = _heroAt(widget.world) * _scale * zoom;
    double shift(double at, double view, double canvas) =>
        (view / 2 - at).clamp(math.min(0, view - canvas), 0.0).toDouble();
    _view.value = Matrix4.identity()
      ..translateByDouble(
        shift(target.dx, viewport.width, _canvas.width * zoom),
        shift(target.dy, viewport.height, _canvas.height * zoom),
        0,
        1,
      )
      ..scaleByDouble(zoom, zoom, 1, 1);
  }

  static double _minZoom(Size viewport) => math.max(
        viewport.width / _canvas.width,
        viewport.height / _canvas.height,
      );

  @override
  Widget build(BuildContext context) {
    final world = widget.world;
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        _center(viewport);
        final hero = _heroAt(world) * _scale;
        // On the side of the place that has no name, to hide neither.
        final isNameAbove =
            world.trip == null && RealmMapLayout.places[world.currentRegion]!.label < 0;
        return ClipRect(
          child: InteractiveViewer(
            transformationController: _view,
            constrained: false,
            minScale: math.min(1, _minZoom(viewport)),
            maxScale: math.max(2, _minZoom(viewport)),
            child: SizedBox.fromSize(
              size: _canvas,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      RealmMapLayout.background,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Positioned.fill(
                    child: RepaintBoundary(child: CustomPaint(painter: RealmMapPainter(world))),
                  ),
                  for (final r in WorldRegion.values)
                    if (world.known.contains(r)) _place(context, r),
                  ..._marks(world),
                  Positioned(
                    left: hero.dx - 13,
                    top: hero.dy + (isNameAbove ? 14 : -44),
                    child: IgnorePointer(
                      child: Container(
                        key: const Key('map_hero'),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppTheme.darkBlood,
                          border: Border.all(color: AppTheme.emberGold, width: 2),
                        ),
                        child: const PixelIcon(PixelIcons.helm, size: 16, color: AppTheme.emberGold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// The boss the hero prepares for, and the beasts they heard of.
  static List<Widget> _marks(WorldState world) {
    Widget mark(WorldRegion region, String key, PixelIconData icon, Color color, double side) {
      final at = RealmMapLayout.places[region]!.at * _scale;
      return Positioned(
        left: at.dx + (side > 0 ? 16 : -40),
        top: at.dy - 12,
        child: IgnorePointer(
          child: Container(
            key: Key(key),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppTheme.obsidianBlack,
              border: Border.all(color: color, width: 2),
            ),
            child: PixelIcon(icon, size: 14, color: color),
          ),
        ),
      );
    }

    final c = world.campaign;
    return [
      if (c.target case final target? when world.known.contains(WorldMap.regionOf(target)))
        mark(WorldMap.regionOf(target), 'map_target', PixelIcons.skull, AppTheme.dangerRed, 1),
      for (final b in LegendaryBeast.values)
        if (c.heard.contains(b.name) && !CampaignRules.isBeastGone(world, b))
          mark(b.home, 'map_beast_${b.name}', PixelIcons.brand, AppTheme.emberGoldLight, -1),
    ];
  }

  Widget _place(BuildContext context, WorldRegion region) {
    final (:at, :label) = RealmMapLayout.places[region]!;
    final name = context.game.regionName(region);
    final isSelected = region == widget.selected;
    const width = 150.0;
    const height = 60.0;
    // The area to tap covers the drawing and the name.
    final top = (at.dy + label / 2) * _scale - height / 2;
    return Positioned(
      left: at.dx * _scale - width / 2,
      top: top,
      width: width,
      height: height,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: name,
        child: GestureDetector(
          key: Key('map_place_${region.name}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onSelected(region),
          child: Align(
            alignment: Alignment(0, label > 0 ? 1 : -1),
            child: ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: AppTheme.obsidianBlack.withValues(alpha: isSelected ? .95 : .7),
                  border: Border.all(
                    color: isSelected ? AppTheme.emberGold : Colors.transparent,
                  ),
                ),
                child: Text(
                  name,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: DisplayFont.from(context).style(
                    region.isTown ? 15 : 17,
                    height: 1.1,
                    color: region.isTown ? AppTheme.emberGold : AppTheme.ashWhite,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
