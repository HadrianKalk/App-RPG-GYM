import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../app/ui/pixel_sprite.dart';
import '../../../app/ui/scene_backdrop.dart';
import '../../../core/game/hero_appearance.dart';
import '../../../core/game/world/scene_places.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_state.dart';
import '../../../l10n/l10n.dart';

/// Backdrop file of a place of the story, without phase or extension.
String sceneryOf(ScenePlace place) => 'places/${place.name}';

/// Window at the top of the scene: the hero standing where the story is.
class SceneStage extends StatefulWidget {
  const SceneStage({
    super.key,
    required this.place,
    required this.title,
    required this.heroAppearance,
    this.equippedCosmeticId,
    this.isDeserted = false,
    this.badge,
  });

  /// Where the scene happens. Scenes saved before the places existed have
  /// none: the region and the kind of place are enough to guess.
  static ScenePlace placeOf(ScenePlace? place, WorldState? world) =>
      place ??
      (world == null
          ? ScenePlace.crownRoad
          : world.trip != null
              ? ScenePlace.crownRoad
              : ScenePlaces.byDefault(world.currentRegion, world.setting));

  /// Nobody walks around in a place that fell.
  static bool isDesertedIn(WorldState? world) =>
      world != null &&
      const {RegionStatus.fallen, RegionStatus.ruined}
          .contains(world.region(world.currentRegion).status);

  final ScenePlace place;

  /// Name the story gives to the place.
  final String title;
  final HeroAppearance heroAppearance;
  final String? equippedCosmeticId;
  final bool isDeserted;

  /// Small sign on the opposite corner of the title.
  final Widget? badge;

  @override
  State<SceneStage> createState() => _SceneStageState();
}

// Same scale as the battle stage, so the hero does not change size.
const double _stageHeight = 200;
const double _maxStageWidth = 480;
const double _pixel = 2;

/// Puts the soles on the front of the floor, ahead of whoever is behind.
const double _feetBottom = 6;

class _SceneStageState extends State<SceneStage> {
  static const _step = Duration(milliseconds: 360);

  /// Three frames a second are all the drawing has: a timer costs much less
  /// battery than an animation, and it stops while the scene is hidden.
  Timer? _timer;
  int _frame = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final moves = TickerMode.valuesOf(context).enabled && !MediaQuery.disableAnimationsOf(context);
    if (moves == (_timer != null)) return;
    _timer?.cancel();
    _timer = moves ? Timer.periodic(_step, (_) => setState(() => _frame++)) : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Breathes in for two frames and out for the other two.
    final breath = _frame % 4 < 2 ? 0.0 : _pixel / 2;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxStageWidth),
        child: Semantics(
          image: true,
          label: context.l10n.storyStageLabel(context.game.placeName(widget.place)),
          child: PixelFrame(
            key: const Key('story_stage'),
            padding: EdgeInsets.zero,
            color: AppTheme.obsidianBlack,
            child: SizedBox(
              height: _stageHeight,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: SceneBackdrop(
                        key: ValueKey(widget.place),
                        name: sceneryOf(widget.place),
                        phase: _frame % backdropPhases,
                        pixelSize: _pixel,
                        hasPeople: !widget.isDeserted,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: _feetBottom - breath,
                    child: Center(
                      child: ExcludeSemantics(
                        child: HeroAvatar(
                          key: const Key('story_stage_hero'),
                          appearance: widget.heroAppearance,
                          equippedCosmeticId: widget.equippedCosmeticId,
                          pixelSize: _pixel,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 6,
                    right: 6,
                    top: 6,
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: PixelTag(text: widget.title, color: AppTheme.emberGold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ?widget.badge,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
