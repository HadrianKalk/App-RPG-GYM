import 'world_catalog.dart';
import 'world_events.dart';
import 'world_map.dart';

/// Every place that has its own scenery on the stage of the story.
///
/// This is the catalog: to add a place, draw it in `tool/art/forge/places_*.py`
/// under the same id, add it here and name it in the game content
/// (`place.<id>`). The ids are saved in the scene and used by the AI contract:
/// never rename or remove one.
enum ScenePlace {
  // --- Obsidian Gate
  obsidianGate(WorldRegion.obsidianGate, [SceneSetting.street, SceneSetting.road]),
  lastShiftTavern(WorldRegion.obsidianGate, [SceneSetting.tavern]),
  countingYard(WorldRegion.obsidianGate, [SceneSetting.hall, SceneSetting.market]),
  garrisonCells(WorldRegion.obsidianGate, []),
  reposeVillage(WorldRegion.obsidianGate, []),
  enclosure(WorldRegion.obsidianGate, []),
  enclosureWall(WorldRegion.obsidianGate, []),
  votelessFort(WorldRegion.obsidianGate, []),
  obsidianPalace(WorldRegion.obsidianGate, []),

  // --- Camp of the Grey
  ashenCamp(WorldRegion.ashenCamp, [SceneSetting.camp, SceneSetting.street, SceneSetting.wilds]),
  commonFire(WorldRegion.ashenCamp, [SceneSetting.tavern]),
  eldonForge(WorldRegion.ashenCamp, [SceneSetting.market]),
  closedTents(WorldRegion.ashenCamp, [SceneSetting.temple]),
  newBridge(WorldRegion.ashenCamp, []),

  // --- Sunken Crypt
  sunkenCrypt(WorldRegion.sunkenCrypt, [SceneSetting.street, SceneSetting.wilds]),
  floodedNave(WorldRegion.sunkenCrypt, [SceneSetting.temple, SceneSetting.hall]),
  drownedStairs(WorldRegion.sunkenCrypt, [SceneSetting.ruins]),
  ossuary(WorldRegion.sunkenCrypt, []),

  // --- Sanctum of Runes
  runedSanctum(WorldRegion.runedSanctum, [SceneSetting.street, SceneSetting.temple]),
  hallOfGaps(WorldRegion.runedSanctum, [SceneSetting.hall]),
  copyistsYard(WorldRegion.runedSanctum, [SceneSetting.market]),
  sealedCellar(WorldRegion.runedSanctum, [SceneSetting.ruins]),

  // --- Slag Bridge
  slagBridge(WorldRegion.slagBridge, [SceneSetting.street]),
  coldIronMarket(WorldRegion.slagBridge, [SceneSetting.market]),
  pawnHouse(WorldRegion.slagBridge, []),
  hookInn(WorldRegion.slagBridge, [SceneSetting.tavern]),
  lastRound(WorldRegion.slagBridge, []),
  underBridge(WorldRegion.slagBridge, [SceneSetting.ruins]),
  perpetuaOffice(WorldRegion.slagBridge, [SceneSetting.hall]),

  // --- Altar of the Sovereigns
  sovereignAltar(WorldRegion.sovereignAltar, [SceneSetting.street]),
  sweptSteps(WorldRegion.sovereignAltar, []),
  furnaceMouth(WorldRegion.sovereignAltar, [SceneSetting.ruins]),
  galleryOfEighteen(WorldRegion.sovereignAltar, [SceneSetting.temple, SceneSetting.hall]),

  // --- Last Kindling
  lastKindling(WorldRegion.lastKindling, [SceneSetting.street]),
  bertaInn(WorldRegion.lastKindling, [SceneSetting.tavern]),
  bertaRoom(WorldRegion.lastKindling, []),
  fourRoadsSquare(WorldRegion.lastKindling, [SceneSetting.hall]),
  ashFair(WorldRegion.lastKindling, [SceneSetting.market]),

  // --- Crooked Watch
  crookedWatch(WorldRegion.crookedWatch, [SceneSetting.street, SceneSetting.market]),
  crookedWall(WorldRegion.crookedWatch, [SceneSetting.ruins]),
  spearCemetery(WorldRegion.crookedWatch, [SceneSetting.temple]),
  guardCanteen(WorldRegion.crookedWatch, [SceneSetting.tavern, SceneSetting.hall]),

  // --- Cold Anvil
  coldAnvil(WorldRegion.coldAnvil, [SceneSetting.street]),
  olgaForge(WorldRegion.coldAnvil, [SceneSetting.hall]),
  metalDock(WorldRegion.coldAnvil, []),
  ordersYard(WorldRegion.coldAnvil, [SceneSetting.market]),

  // --- Broken Quill
  brokenQuill(WorldRegion.brokenQuill, [SceneSetting.street, SceneSetting.market]),
  copyistWorkshop(WorldRegion.brokenQuill, [SceneSetting.hall]),
  inkAlley(WorldRegion.brokenQuill, []),
  paperDepot(WorldRegion.brokenQuill, []),

  // --- Sunken Bell
  sunkenBell(WorldRegion.sunkenBell, [SceneSetting.street, SceneSetting.market]),
  templeSteps(WorldRegion.sunkenBell, []),
  templeHall(WorldRegion.sunkenBell, [SceneSetting.temple]),
  rottenWalkways(WorldRegion.sunkenBell, [SceneSetting.wilds, SceneSetting.ruins]),
  ferrymenHouse(WorldRegion.sunkenBell, [SceneSetting.tavern, SceneSetting.hall]),

  // --- High Crest
  highCrest(WorldRegion.highCrest, [SceneSetting.street, SceneSetting.wilds]),
  crestHouse(WorldRegion.highCrest, [SceneSetting.hall]),
  landsYard(WorldRegion.highCrest, [SceneSetting.market]),
  scrapedChapel(WorldRegion.highCrest, [SceneSetting.temple]),

  // --- Roads and unnamed places: the story may use them anywhere
  crownRoad(null, [SceneSetting.road]),
  hiddenTrail(null, []),
  closedRoad(null, []),
  boarStream(null, []),
  roadsideInn(null, [SceneSetting.tavern]),
  backStreet(null, [SceneSetting.street, SceneSetting.market]),
  deadForest(null, [SceneSetting.wilds]),
  ashPlain(null, []),
  ruins(null, [SceneSetting.ruins]),
  roadShrine(null, [SceneSetting.temple]),
  audienceHall(null, [SceneSetting.hall]),
  roadCamp(null, [SceneSetting.camp]),
  humbleHouse(null, []),
  cellar(null, []),
  tunnel(null, []),
  cave(null, []),
  battlefield(null, []),
  gallows(null, []),
  mountainPass(null, []),
  rooftops(null, []),
  sickroom(null, []);

  const ScenePlace(this.region, this.settings);

  /// Region it belongs to; null fits anywhere.
  final WorldRegion? region;

  /// Kinds of place it stands for when nothing more exact is known.
  final List<SceneSetting> settings;

  static ScenePlace? tryParse(String? name) => values.asNameMap()[name?.trim()];

  bool fits(WorldRegion where) => region == null || region == where;
}

/// Chooses where the hero is standing.
abstract final class ScenePlaces {
  /// Where each boss of the campaign is faced.
  static const Map<String, ScenePlace> lairs = {
    'boss_gonnir': ScenePlace.votelessFort,
    'boss_vadric': ScenePlace.reposeVillage,
    'boss_reinor': ScenePlace.enclosureWall,
    'boss_kaibaron': ScenePlace.lastRound,
  };

  /// What a narrator can use in [region]: its own places, then the unnamed
  /// ones.
  static Iterable<ScenePlace> of(WorldRegion region) => [
        ...ScenePlace.values.where((p) => p.region == region),
        ...ScenePlace.values.where((p) => p.region == null),
      ];

  static ScenePlace onPath(PathKind? kind) => switch (kind) {
        PathKind.hiddenTrail => ScenePlace.hiddenTrail,
        PathKind.closed => ScenePlace.closedRoad,
        PathKind.crownRoad || null => ScenePlace.crownRoad,
      };

  /// The best place for a [setting] of [region].
  static ScenePlace byDefault(WorldRegion region, SceneSetting? setting) {
    for (final p in of(region)) {
      if (p.settings.contains(setting)) return p;
    }
    return of(region).first;
  }

  /// Where the scene happens, from the surest evidence to the weakest.
  ///
  /// [exact] is what the game itself knows (a lead, a lair, an opening).
  /// [told] is the id the narrator gave and [named] the place whose name is in
  /// the title of the scene. [before] is where the hero was: people do not
  /// jump around when nobody says they moved.
  static ScenePlace resolve({
    required WorldRegion region,
    ScenePlace? exact,
    ScenePlace? told,
    ScenePlace? named,
    ScenePlace? before,
    SceneSetting? setting,
    PathKind? road,
    bool isTravelling = false,
  }) {
    if (exact != null) return exact;
    if (isTravelling) {
      // On the road only unnamed places make sense.
      final stop = told ?? named;
      return stop != null && stop.region == null ? stop : onPath(road);
    }
    for (final p in [named, told]) {
      if (p != null && p.fits(region)) return p;
    }
    final stays = before != null &&
        before.fits(region) &&
        !_roads.contains(before) &&
        (setting == null || before.settings.contains(setting));
    return stays ? before : byDefault(region, setting);
  }

  static const _roads = {ScenePlace.crownRoad, ScenePlace.hiddenTrail, ScenePlace.closedRoad};
}
