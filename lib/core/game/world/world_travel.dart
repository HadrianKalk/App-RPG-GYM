import '../xp_rules.dart';
import 'world_catalog.dart';
import 'world_events.dart';
import 'world_map.dart';
import 'world_state.dart';

/// A journey under way. The hero belongs to the place they left until they
/// arrive.
final class WorldTrip {
  const WorldTrip({required this.to, required this.scenesLeft});

  final WorldRegion to;

  /// Scenes still to be spent on the road. With none, the next one arrives.
  final int scenesLeft;

  bool get arrivesNext => scenesLeft <= 0;

  static WorldTrip? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final to = WorldRegion.tryParse(raw['to'] as String?);
    return to == null
        ? null
        : WorldTrip(to: to, scenesLeft: (raw['scenesLeft'] as num?)?.toInt() ?? 0);
  }

  Map<String, dynamic> toJson() => {'to': to.name, 'scenesLeft': scenesLeft};
}

/// Rules of moving around the realm and of what the Night still covers.
abstract final class TravelRules {
  /// Puts the hero in the place where their story begins.
  static WorldState startAt(
    WorldState world,
    WorldRegion place, {
    Iterable<WorldRegion> leads = const [],
  }) =>
      _reach(world.copyWith(known: {?world.threatenedRegion}), place, leads: leads);

  /// Whether [path] lets the hero through from [from]. Coming down from the
  /// Altar is always possible.
  static bool isOpen(WorldState world, WorldPath path, {required WorldRegion from}) =>
      path.kind != PathKind.closed ||
      from == WorldRegion.sovereignAltar ||
      (path.keeper != null &&
          world.standing(path.keeper!).index >= FactionStanding.useful.index);

  /// Roads the hero can take now.
  static List<WorldPath> exits(WorldState world) => [
        if (world.trip == null)
          for (final p in WorldMap.pathsFrom(world.currentRegion))
            if (world.known.contains(p.other(world.currentRegion)) &&
                isOpen(world, p, from: world.currentRegion))
              p,
      ];

  static bool canTravel(WorldState world, WorldRegion to) =>
      exits(world).any((p) => p.touches(to) && to != world.currentRegion);

  /// Leaves for [to]. Anything that is not an open, known neighbour is ignored.
  static WorldState setOff(WorldState world, WorldRegion to) {
    if (!canTravel(world, to)) return world;
    final path = WorldMap.between(world.currentRegion, to)!;
    return world.copyWith(trip: () => WorldTrip(to: to, scenesLeft: path.scenes));
  }

  /// Moves the journey one scene forward, up to the arrival.
  static WorldState advance(WorldState world) {
    final trip = world.trip;
    if (trip == null) return world;
    if (trip.arrivesNext) return _reach(world, trip.to);
    return world.copyWith(
      trip: () => WorldTrip(to: trip.to, scenesLeft: trip.scenesLeft - 1),
      setting: SceneSetting.road,
    );
  }

  static WorldState place(WorldState world, WorldRegion region) => _reach(world, region);

  static WorldState _reach(
    WorldState world,
    WorldRegion place, {
    Iterable<WorldRegion> leads = const [],
  }) {
    var next = world.copyWith(
      currentRegion: place,
      regionEnteredScene: world.sceneCount,
      trip: () => null,
      known: {
        ...world.known,
        place,
        ...leads,
        for (final p in WorldMap.pathsFrom(place))
          if (p.kind == PathKind.crownRoad) p.other(place),
      },
    );
    // Nobody gets stuck: whoever lives there points at one way out.
    if (exits(next).isEmpty) next = revealTrail(next);
    return next;
  }

  static WorldState discover(WorldState world, Iterable<WorldRegion> places) =>
      places.every(world.known.contains)
          ? world
          : world.copyWith(known: {...world.known, ...places});

  /// Shows one more hidden trail that starts where the hero is.
  static WorldState revealTrail(WorldState world) => discover(world, [
        for (final p in WorldMap.pathsFrom(world.currentRegion))
          if (p.kind == PathKind.hiddenTrail) p.other(world.currentRegion),
      ].where((r) => !world.known.contains(r)).take(1));

  /// Staying in a place loosens tongues: a trail is shown every few scenes.
  static WorldState hearTrails(WorldState world) {
    final stayed = world.sceneCount - world.regionEnteredScene;
    return world.trip == null && stayed > 0 && stayed % XpRules.trailRevealScenes == 0
        ? revealTrail(world)
        : world;
  }
}
