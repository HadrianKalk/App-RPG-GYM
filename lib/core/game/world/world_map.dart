import 'world_catalog.dart';
import 'world_furnaces.dart';

// Shape of the realm: which places touch each other, what each road costs and
// which Furnace stands where. Pure data; where things are drawn belongs to the
// UI.

/// How a road is travelled.
enum PathKind {
  /// Fast and watched. Everybody knows it.
  crownRoad,

  /// Somebody has to show it.
  hiddenTrail,

  /// Only opens for those close to the power that keeps it.
  closed,
}

/// A road between two places. It works both ways.
final class WorldPath {
  const WorldPath(this.a, this.b, {required this.kind, this.scenes = 1, this.keeper});

  final WorldRegion a;
  final WorldRegion b;
  final PathKind kind;

  /// Scenes spent on the road.
  final int scenes;

  /// Power that decides who passes a [PathKind.closed] road.
  final Faction? keeper;

  bool touches(WorldRegion place) => a == place || b == place;

  WorldRegion other(WorldRegion from) => from == a ? b : a;
}

abstract final class WorldMap {
  static const List<WorldPath> paths = [
    WorldPath(WorldRegion.obsidianGate, WorldRegion.lastKindling, kind: PathKind.crownRoad),
    WorldPath(WorldRegion.lastKindling, WorldRegion.coldAnvil, kind: PathKind.crownRoad),
    WorldPath(WorldRegion.coldAnvil, WorldRegion.slagBridge, kind: PathKind.crownRoad),
    WorldPath(WorldRegion.obsidianGate, WorldRegion.crookedWatch, kind: PathKind.crownRoad),
    WorldPath(WorldRegion.crookedWatch, WorldRegion.slagBridge, kind: PathKind.crownRoad),
    WorldPath(WorldRegion.slagBridge, WorldRegion.runedSanctum, kind: PathKind.crownRoad, scenes: 2),
    WorldPath(WorldRegion.runedSanctum, WorldRegion.brokenQuill, kind: PathKind.crownRoad),
    WorldPath(WorldRegion.obsidianGate, WorldRegion.ashenCamp, kind: PathKind.hiddenTrail),
    WorldPath(WorldRegion.lastKindling, WorldRegion.highCrest, kind: PathKind.hiddenTrail),
    WorldPath(WorldRegion.highCrest, WorldRegion.ashenCamp, kind: PathKind.hiddenTrail),
    WorldPath(WorldRegion.highCrest, WorldRegion.sunkenBell, kind: PathKind.hiddenTrail),
    WorldPath(WorldRegion.sunkenBell, WorldRegion.sunkenCrypt, kind: PathKind.hiddenTrail),
    WorldPath(WorldRegion.ashenCamp, WorldRegion.sunkenCrypt, kind: PathKind.hiddenTrail, scenes: 2),
    WorldPath(WorldRegion.brokenQuill, WorldRegion.sovereignAltar,
        kind: PathKind.closed, scenes: 2, keeper: Faction.ironCrown),
    WorldPath(WorldRegion.sunkenBell, WorldRegion.sovereignAltar,
        kind: PathKind.closed, scenes: 3, keeper: Faction.muteVigil),
  ];

  /// The 18 Furnaces, named after the Scourge that kept each one.
  static const Map<WorldRegion, List<String>> furnaces = {
    WorldRegion.obsidianGate: ['boss_reinor', 'boss_gonnir', 'boss_vadric'],
    WorldRegion.ashenCamp: ['boss_netherion', 'boss_gerric', 'boss_saurath'],
    WorldRegion.sunkenCrypt: ['boss_satorion', 'boss_naruval', 'boss_meruvor'],
    WorldRegion.slagBridge: ['boss_kaibaron', 'boss_erendir', 'boss_ryomoth'],
    WorldRegion.runedSanctum: ['boss_aforion', 'boss_kakarion', 'boss_arthorius'],
    WorldRegion.sovereignAltar: ['boss_vegor', 'boss_toshirion', 'boss_sasukar'],
  };

  static Iterable<String> get allFurnaces => furnaces.values.expand((ids) => ids);

  /// The only three still burning when the campaign begins.
  static const Map<String, FurnaceState> _firstLights = {
    'boss_reinor': FurnaceState(fate: FurnaceFate.given, keeper: Faction.ironCrown),
    'boss_kaibaron': FurnaceState(fate: FurnaceFate.given, keeper: Faction.saltHouse),
    'boss_aforion': FurnaceState(fate: FurnaceFate.given, keeper: Faction.ironCrown),
  };

  static FurnaceState initialFurnace(String bossId) =>
      _firstLights[bossId] ?? const FurnaceState();

  /// Region the Scourge [bossId] threatens: where its Furnace stands.
  static WorldRegion regionOf(String bossId) {
    for (final MapEntry(:key, :value) in furnaces.entries) {
      if (value.contains(bossId)) return key;
    }
    return WorldRegion.obsidianGate;
  }

  static Iterable<WorldPath> pathsFrom(WorldRegion place) =>
      paths.where((p) => p.touches(place));

  static WorldPath? between(WorldRegion from, WorldRegion to) =>
      from == to ? null : paths.where((p) => p.touches(from) && p.touches(to)).firstOrNull;
}
