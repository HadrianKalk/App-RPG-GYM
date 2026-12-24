import 'world_map.dart';
import '../xp_rules.dart';

// Catalogs of the player's world. Everything here is data: adding a deed, a
// faction or a region is one new entry, and names are resolved by the UI.
//
// Enum names are saved in the database and used by the AI contract: never
// rename or remove one.

/// The five axes that describe the hero's character.
enum MarkAxis { blood, word, risk, wealth, power }

/// What the hero is trying to do in a check; Marks help or hinder it.
enum CheckIntent {
  intimidate,
  persuade,
  deceive,
  bargain,

  /// Asking something of an authority.
  appeal,
  sneak,

  /// Bold physical risk.
  dare,

  /// Anything a reputation does not influence.
  other,
}

/// One side of a [MarkAxis]. [sign] is the direction of its points.
enum MarkTrait {
  merciful(MarkAxis.blood, 1, helps: CheckIntent.persuade, hinders: CheckIntent.intimidate),
  cruel(MarkAxis.blood, -1, helps: CheckIntent.intimidate, hinders: CheckIntent.persuade),
  honorable(MarkAxis.word, 1, helps: CheckIntent.persuade, hinders: CheckIntent.deceive),
  treacherous(MarkAxis.word, -1, helps: CheckIntent.deceive, hinders: CheckIntent.persuade),
  fearless(MarkAxis.risk, 1, helps: CheckIntent.dare, hinders: CheckIntent.sneak),
  cautious(MarkAxis.risk, -1, helps: CheckIntent.sneak, hinders: CheckIntent.dare),
  generous(MarkAxis.wealth, 1, helps: CheckIntent.persuade, hinders: CheckIntent.bargain),
  greedy(MarkAxis.wealth, -1, helps: CheckIntent.bargain, hinders: CheckIntent.persuade),
  loyal(MarkAxis.power, 1, helps: CheckIntent.appeal, hinders: CheckIntent.deceive),
  rebellious(MarkAxis.power, -1, helps: CheckIntent.dare, hinders: CheckIntent.appeal);

  const MarkTrait(this.axis, this.sign, {required this.helps, required this.hinders});

  final MarkAxis axis;
  final int sign;
  final CheckIntent helps;
  final CheckIntent hinders;

  static MarkTrait of(MarkAxis axis, {required bool positive}) => values
      .firstWhere((t) => t.axis == axis && t.sign == (positive ? 1 : -1));
}

/// How much a deed weighs.
enum DeedSeverity {
  minor(XpRules.deedMinorPoints),
  serious(XpRules.deedSeriousPoints),
  grave(XpRules.deedGravePoints);

  const DeedSeverity(this.points);

  final int points;
}

/// When a planted consequence comes back.
enum SeedTrigger {
  /// A few scenes later, anywhere.
  scenes,

  /// The next time the hero is in the region after leaving it.
  returnToRegion,

  /// When the week turns.
  weekTurn,
}

/// Closed list of deeds. The narrator only says which one happened; every
/// effect is defined here.
enum DeedKind {
  // Blood
  sparedEnemy(DeedSeverity.serious, [MarkTrait.merciful], targetTrust: 30, seed: SeedTrigger.scenes),
  healedStranger(DeedSeverity.minor, [MarkTrait.merciful], targetTrust: 25),
  savedInnocent(DeedSeverity.serious, [MarkTrait.merciful, MarkTrait.fearless], targetTrust: 45, seed: SeedTrigger.returnToRegion),
  threatened(DeedSeverity.minor, [MarkTrait.cruel], targetTrust: -15, fear: 20),
  maimed(DeedSeverity.serious, [MarkTrait.cruel], targetTrust: -60, fear: 50, seed: SeedTrigger.weekTurn),
  humiliated(DeedSeverity.serious, [MarkTrait.cruel], targetTrust: -50, fear: 25, seed: SeedTrigger.scenes),
  tortured(DeedSeverity.grave, [MarkTrait.cruel], targetTrust: -80, fear: 70, seed: SeedTrigger.weekTurn),
  killedSurrendered(DeedSeverity.serious, [MarkTrait.cruel], fear: 40, killsTarget: true, seed: SeedTrigger.scenes),
  killedInnocent(DeedSeverity.grave, [MarkTrait.cruel], fear: 60, killsTarget: true, seed: SeedTrigger.returnToRegion),

  // Word
  keptPromise(DeedSeverity.serious, [MarkTrait.honorable], targetTrust: 35),
  confessedTruth(DeedSeverity.minor, [MarkTrait.honorable], targetTrust: 10),
  lied(DeedSeverity.minor, [MarkTrait.treacherous], targetTrust: -10),
  brokePromise(DeedSeverity.serious, [MarkTrait.treacherous], targetTrust: -40, seed: SeedTrigger.scenes),
  betrayedAlly(DeedSeverity.grave, [MarkTrait.treacherous], targetTrust: -90, seed: SeedTrigger.weekTurn),

  // Risk
  facedDanger(DeedSeverity.minor, [MarkTrait.fearless]),
  heldTheLine(DeedSeverity.serious, [MarkTrait.fearless], targetTrust: 30),
  tookPrecaution(DeedSeverity.minor, [MarkTrait.cautious]),
  abandonedFight(DeedSeverity.serious, [MarkTrait.cautious], targetTrust: -30, seed: SeedTrigger.returnToRegion),

  // Wealth
  gaveAway(DeedSeverity.minor, [MarkTrait.generous], targetTrust: 20),
  refusedReward(DeedSeverity.minor, [MarkTrait.generous], targetTrust: 15),
  stole(DeedSeverity.minor, [MarkTrait.greedy], targetTrust: -25),
  extorted(DeedSeverity.serious, [MarkTrait.greedy, MarkTrait.cruel], targetTrust: -45, fear: 30, seed: SeedTrigger.returnToRegion),
  soldSomeone(DeedSeverity.grave, [MarkTrait.greedy, MarkTrait.treacherous], targetTrust: -100, fear: 30, seed: SeedTrigger.weekTurn),

  // Power
  obeyedAuthority(DeedSeverity.minor, [MarkTrait.loyal]),
  turnedInFugitive(DeedSeverity.serious, [MarkTrait.loyal], targetTrust: -70, seed: SeedTrigger.weekTurn),
  defiedAuthority(DeedSeverity.minor, [MarkTrait.rebellious]),
  hidFugitive(DeedSeverity.serious, [MarkTrait.rebellious, MarkTrait.merciful], targetTrust: 50, seed: SeedTrigger.weekTurn),
  incitedRevolt(DeedSeverity.grave, [MarkTrait.rebellious], targetTrust: 10, seed: SeedTrigger.returnToRegion);

  const DeedKind(
    this.severity,
    this.traits, {
    this.targetTrust = 0,
    this.fear = 0,
    this.killsTarget = false,
    this.seed,
  });

  final DeedSeverity severity;

  /// Traits it feeds. The first gets full points, the others half.
  final List<MarkTrait> traits;

  /// Trust change of whoever suffered (or received) it.
  final int targetTrust;

  /// Fear caused on the target; witnesses feel half.
  final int fear;
  final bool killsTarget;

  /// Consequence it plants, if any.
  final SeedTrigger? seed;

  /// Signed points this deed moves on each axis.
  Map<MarkAxis, int> get points {
    final result = <MarkAxis, int>{};
    for (final (i, trait) in traits.indexed) {
      final value = i == 0 ? severity.points : severity.points ~/ 2;
      result[trait.axis] = (result[trait.axis] ?? 0) + value * trait.sign;
    }
    return result;
  }

  /// `null` when the narrator names a deed that does not exist.
  static DeedKind? tryParse(String? name) => values.asNameMap()[name?.trim()];
}

/// The four powers of the realm and what each one approves of.
///
/// In [approves], 1 likes the positive side of the axis, -1 the negative one.
enum Faction {
  ironCrown({MarkAxis.power: 1, MarkAxis.word: 1, MarkAxis.blood: -1}),
  ashen({MarkAxis.blood: 1, MarkAxis.wealth: 1, MarkAxis.power: -1}),
  saltHouse({MarkAxis.wealth: -1, MarkAxis.blood: -1}),
  muteVigil({MarkAxis.power: -1, MarkAxis.risk: 1});

  const Faction(this.approves);

  final Map<MarkAxis, int> approves;

  static Faction? tryParse(String? name) => values.asNameMap()[name?.trim()];
}

/// What a person values, so the same deed lands differently on each one.
enum NpcTemper {
  kind({MarkAxis.blood: 1, MarkAxis.word: 1, MarkAxis.wealth: 1}),
  stern({MarkAxis.word: 1, MarkAxis.risk: 1, MarkAxis.power: 1}),
  greedy({MarkAxis.wealth: -1, MarkAxis.risk: -1}),
  ruthless({MarkAxis.blood: -1, MarkAxis.risk: 1}),
  outcast({MarkAxis.power: -1, MarkAxis.blood: 1});

  const NpcTemper(this.approves);

  final Map<MarkAxis, int> approves;

  static NpcTemper parse(String? name) => values.asNameMap()[name?.trim()] ?? kind;
}

/// How a region is doing.
enum RegionStatus {
  safe,
  tense,

  /// Held by the Scourge that beat the hero there.
  fallen,

  /// Lost to a second Scourge while already fallen. It can still be freed,
  /// but never restored.
  ruined,
}

/// Places of the realm: the six regions disputed by the powers, each with its
/// Furnaces, and the six towns where common people live.
enum WorldRegion {
  obsidianGate(Faction.ironCrown),
  ashenCamp(Faction.ashen),
  sunkenCrypt(Faction.muteVigil),
  runedSanctum(Faction.ironCrown),
  slagBridge(Faction.saltHouse),
  sovereignAltar(null),

  lastKindling(null, isTown: true),
  crookedWatch(Faction.ironCrown, isTown: true),
  coldAnvil(Faction.ironCrown, isTown: true),
  brokenQuill(Faction.ironCrown, isTown: true),
  sunkenBell(Faction.muteVigil, isTown: true),
  highCrest(null, isTown: true);

  const WorldRegion(this.initialHolder, {this.isTown = false});

  final Faction? initialHolder;

  /// Towns have no Furnace and no Scourge comes for them.
  final bool isTown;

  static List<WorldRegion> get towns => [for (final r in values) if (r.isTown) r];

  static WorldRegion? tryParse(String? name) => values.asNameMap()[name?.trim()];

  /// Region threatened by [bossId].
  static WorldRegion forBoss(String bossId) => WorldMap.regionOf(bossId);
}
