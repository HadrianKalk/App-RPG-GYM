import 'world_catalog.dart';

// Catalogs of what may happen to the hero without being asked for: random
// events, the fixed cast and the clues of the Furnace secret.
//
// Enum names are saved in the database and used by the AI contract: never
// rename or remove one.

/// Kind of place a scene happens in. The narrator reports it.
enum SceneSetting {
  tavern,
  street,
  market,
  road,
  wilds,
  ruins,
  temple,

  /// Barracks, courts, archives: where authority works.
  hall,
  camp;

  static SceneSetting? tryParse(String? name) => values.asNameMap()[name?.trim()];
}

/// Something that breaks into the hero's plans.
///
/// The engine decides when one happens and which ones fit; the narrator picks
/// among those the one that suits what the hero is doing.
enum StoryEventKind {
  // Where people gather
  tavernBrawl([SceneSetting.tavern]),
  rowdyGamble([SceneSetting.tavern, SceneSetting.camp]),
  looseTongue([SceneSetting.tavern, SceneSetting.market]),
  pickpocket([SceneSetting.street, SceneSetting.market]),
  crookedDeal([SceneSetting.market]),
  hunted([SceneSetting.street, SceneSetting.market, SceneSetting.ruins, SceneSetting.temple]),
  publicPunishment([SceneSetting.street, SceneSetting.market, SceneSetting.hall]),
  shakedown([SceneSetting.street, SceneSetting.market, SceneSetting.hall, SceneSetting.road]),
  mistakenIdentity([SceneSetting.tavern, SceneSetting.street, SceneSetting.hall]),
  goingCold([SceneSetting.tavern, SceneSetting.street, SceneSetting.camp, SceneSetting.temple]),

  // On the way somewhere
  ambush([SceneSetting.road, SceneSetting.wilds, SceneSetting.ruins], isOnTheWay: true),
  stranded([SceneSetting.road, SceneSetting.wilds], isOnTheWay: true),
  blockedPath([SceneSetting.road, SceneSetting.wilds, SceneSetting.ruins], isOnTheWay: true),
  ashStorm([SceneSetting.road, SceneSetting.wilds, SceneSetting.camp], isOnTheWay: true),
  wanderingSlag([SceneSetting.road, SceneSetting.wilds, SceneSetting.ruins, SceneSetting.camp], isOnTheWay: true),
  followed([SceneSetting.street, SceneSetting.road, SceneSetting.wilds], isOnTheWay: true),

  // Quiet places
  nightThief([SceneSetting.camp, SceneSetting.tavern, SceneSetting.wilds]),
  strangerAtFire([SceneSetting.camp, SceneSetting.wilds]),
  scavengers([SceneSetting.ruins, SceneSetting.wilds]),
  collapse([SceneSetting.ruins, SceneSetting.temple]),
  strangeRite([SceneSetting.temple, SceneSetting.ruins]),

  // Drawn by what people say about the hero; they fit anywhere
  pleaForHelp([], trait: MarkTrait.merciful),
  terrifiedWitness([], trait: MarkTrait.cruel),
  askedToSwear([], trait: MarkTrait.honorable),
  schemeOffer([], trait: MarkTrait.treacherous),
  openChallenge([], trait: MarkTrait.fearless),
  quietWarning([], trait: MarkTrait.cautious),
  crowdOfNeedy([], trait: MarkTrait.generous),
  dirtyBargain([], trait: MarkTrait.greedy),
  officialErrand([], trait: MarkTrait.loyal),
  whisperedPlot([], trait: MarkTrait.rebellious),

  /// Somebody was paid to find the hero.
  hiredBlade([], needsEnemy: true);

  const StoryEventKind(
    this.settings, {
    this.isOnTheWay = false,
    this.trait,
    this.needsEnemy = false,
  });

  /// Places where it fits. Empty when the place does not matter.
  final List<SceneSetting> settings;

  /// Also fits from any place when the hero is travelling.
  final bool isOnTheWay;

  /// Mark people must know about the hero for it to happen.
  final MarkTrait? trait;

  /// Only while some faction wants the hero dead.
  final bool needsEnemy;

  static StoryEventKind? tryParse(String? name) => values.asNameMap()[name?.trim()];
}

/// People of the campaign who exist before the hero meets them.
enum CastMember {
  ilva(NpcTemper.stern, WorldRegion.obsidianGate, Faction.ironCrown),
  dago(NpcTemper.ruthless, WorldRegion.obsidianGate, Faction.ironCrown),
  vesna(NpcTemper.stern, WorldRegion.ashenCamp, Faction.ashen),

  /// Already present in old campaigns under this id.
  eldon(NpcTemper.kind, WorldRegion.ashenCamp, Faction.ashen, savedAs: 'npc_smith_eldon'),
  corva(NpcTemper.stern, WorldRegion.sunkenCrypt, Faction.muteVigil),
  teo(NpcTemper.outcast, WorldRegion.sunkenCrypt, Faction.muteVigil),
  anselmo(NpcTemper.kind, WorldRegion.runedSanctum, Faction.ironCrown),
  quirina(NpcTemper.ruthless, WorldRegion.runedSanctum, Faction.ironCrown),
  perpetua(NpcTemper.greedy, WorldRegion.slagBridge, Faction.saltHouse),
  rasgo(NpcTemper.outcast, WorldRegion.slagBridge, null),
  zelia(NpcTemper.kind, WorldRegion.sovereignAltar, null),
  ulme(NpcTemper.stern, WorldRegion.sovereignAltar, null),

  // People tied to the bosses (see campaign/campaign_catalog.dart)
  iria(NpcTemper.stern, WorldRegion.crookedWatch, null),
  noemia(NpcTemper.stern, WorldRegion.obsidianGate, null),
  jonas(NpcTemper.stern, WorldRegion.obsidianGate, null),
  amparo(NpcTemper.kind, WorldRegion.obsidianGate, null),
  mirela(NpcTemper.kind, WorldRegion.obsidianGate, null),
  alda(NpcTemper.stern, WorldRegion.ashenCamp, Faction.ashen),
  olavo(NpcTemper.stern, WorldRegion.slagBridge, null);

  const CastMember(this.temper, this.home, this.faction, {this.savedAs});

  final NpcTemper temper;
  final WorldRegion home;
  final Faction? faction;

  /// Set only when [id] is not the enum name.
  final String? savedAs;

  /// Id of this person in the world.
  String get id => savedAs ?? name;

  /// Id in the world of the member called [name].
  static String idOf(String name) => values.asNameMap()[name]?.id ?? name;

  static CastMember? byId(String id) {
    for (final member in values) {
      if (member.id == id) return member;
    }
    return null;
  }
}

/// Steps of the Furnace secret, in the order they are discovered.
enum SecretClue {
  secondBook(WorldRegion.obsidianGate),
  sweetSmoke(null),
  returningCarts(WorldRegion.slagBridge),
  boughtEmbers(WorldRegion.slagBridge),
  weighedLists(WorldRegion.runedSanctum),
  theFuel(null),
  firstFlame(WorldRegion.sovereignAltar);

  const SecretClue(this.region);

  /// Best place to find it; `null` when any will do.
  final WorldRegion? region;
}
