import 'dart:ui';

import '../../../../core/game/world/world_catalog.dart';
import '../../../../core/game/world/world_map.dart';

/// Where everything is drawn over `assets/map/realm.png`, in pixels of that
/// image. Kept in step with `tool/art/map_sketch.py`.
abstract final class RealmMapLayout {
  static const String background = 'assets/map/realm.png';
  static const Size size = Size(420, 320);

  /// Centre of each place and how far below it (or above) the name goes.
  static const Map<WorldRegion, ({Offset at, double label})> places = {
    WorldRegion.obsidianGate: (at: Offset(212, 266), label: 14),
    WorldRegion.ashenCamp: (at: Offset(92, 232), label: 13),
    WorldRegion.sunkenCrypt: (at: Offset(84, 106), label: 14),
    WorldRegion.runedSanctum: (at: Offset(322, 84), label: 14),
    WorldRegion.slagBridge: (at: Offset(328, 218), label: 13),
    WorldRegion.sovereignAltar: (at: Offset(212, 132), label: 13),
    WorldRegion.lastKindling: (at: Offset(212, 212), label: 12),
    WorldRegion.crookedWatch: (at: Offset(284, 268), label: -12),
    WorldRegion.coldAnvil: (at: Offset(290, 152), label: 12),
    WorldRegion.brokenQuill: (at: Offset(252, 72), label: -12),
    WorldRegion.sunkenBell: (at: Offset(146, 150), label: 12),
    WorldRegion.highCrest: (at: Offset(150, 200), label: 12),
  };

  /// Same order as `WorldMap.furnaces`.
  static const Map<WorldRegion, List<Offset>> _furnaces = {
    WorldRegion.obsidianGate: [Offset(190, 254), Offset(172, 248), Offset(252, 266)],
    WorldRegion.slagBridge: [Offset(350, 206), Offset(262, 232), Offset(380, 226)],
    WorldRegion.runedSanctum: [Offset(340, 72), Offset(300, 56), Offset(372, 104)],
    WorldRegion.ashenCamp: [Offset(96, 204), Offset(58, 240), Offset(120, 250)],
    WorldRegion.sunkenCrypt: [Offset(56, 84), Offset(112, 80), Offset(46, 124)],
    WorldRegion.sovereignAltar: [Offset(192, 166), Offset(232, 164), Offset(250, 136)],
  };

  static Offset furnace(String bossId) {
    final region = WorldMap.regionOf(bossId);
    return _furnaces[region]![WorldMap.furnaces[region]!.indexOf(bossId)];
  }

  /// Bends of each road, from `WorldPath.a` to `WorldPath.b`.
  static const Map<(WorldRegion, WorldRegion), List<Offset>> _roads = {
    (WorldRegion.obsidianGate, WorldRegion.lastKindling): [Offset(212, 262), Offset(208, 240), Offset(212, 218)],
    (WorldRegion.lastKindling, WorldRegion.coldAnvil): [Offset(218, 210), Offset(240, 190), Offset(262, 168), Offset(284, 154)],
    (WorldRegion.coldAnvil, WorldRegion.slagBridge): [Offset(296, 156), Offset(312, 178), Offset(324, 208)],
    (WorldRegion.obsidianGate, WorldRegion.crookedWatch): [Offset(222, 268), Offset(250, 274), Offset(276, 270)],
    (WorldRegion.crookedWatch, WorldRegion.slagBridge): [Offset(290, 264), Offset(312, 250), Offset(326, 226)],
    (WorldRegion.slagBridge, WorldRegion.runedSanctum): [Offset(334, 208), Offset(356, 170), Offset(350, 126), Offset(328, 96)],
    (WorldRegion.runedSanctum, WorldRegion.brokenQuill): [Offset(312, 80), Offset(288, 82), Offset(260, 74)],
    (WorldRegion.obsidianGate, WorldRegion.ashenCamp): [Offset(204, 264), Offset(164, 272), Offset(128, 254), Offset(100, 238)],
    (WorldRegion.lastKindling, WorldRegion.highCrest): [Offset(204, 212), Offset(180, 210), Offset(158, 202)],
    (WorldRegion.highCrest, WorldRegion.ashenCamp): [Offset(142, 202), Offset(122, 212), Offset(100, 228)],
    (WorldRegion.highCrest, WorldRegion.sunkenBell): [Offset(150, 194), Offset(154, 176), Offset(148, 158)],
    (WorldRegion.sunkenBell, WorldRegion.sunkenCrypt): [Offset(138, 146), Offset(120, 130), Offset(98, 112)],
    (WorldRegion.ashenCamp, WorldRegion.sunkenCrypt): [Offset(84, 224), Offset(62, 190), Offset(74, 152), Offset(82, 128)],
    (WorldRegion.brokenQuill, WorldRegion.sovereignAltar): [Offset(246, 78), Offset(240, 100), Offset(222, 126)],
    (WorldRegion.sunkenBell, WorldRegion.sovereignAltar): [Offset(154, 146), Offset(178, 142), Offset(202, 136)],
  };

  static bool hasRoad(WorldPath path) => _roads.containsKey((path.a, path.b));

  /// Points along [path], close enough to draw it as a curve.
  static List<Offset> road(WorldPath path) {
    final bends = _roads[(path.a, path.b)]!;
    final p = [bends.first, ...bends, bends.last];
    const steps = 24;
    return [
      for (var i = 1; i < p.length - 2; i++)
        for (var s = 0; s < steps; s++) _curve(p[i - 1], p[i], p[i + 1], p[i + 2], s / steps),
      bends.last,
    ];
  }

  /// Catmull-Rom, the same curve of the sketch.
  static Offset _curve(Offset a, Offset b, Offset c, Offset d, double t) =>
      (b * 2 +
          (c - a) * t +
          (a * 2 - b * 5 + c * 4 - d) * (t * t) +
          (b * 3 - a - c * 3 + d) * (t * t * t)) *
      .5;
}
