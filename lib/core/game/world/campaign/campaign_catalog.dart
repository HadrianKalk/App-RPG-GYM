import '../scene_places.dart';
import '../../attributes.dart';
import '../../class_resolver.dart';
import '../../combat.dart';
import '../../story.dart';
import '../world_catalog.dart';

// Catalogs of the bosses of the campaign: how strong they are, what can be
// found out about them, who knows it and what each answer opens. Everything
// here is data; the rules live in `CampaignRules`.
//
// Enum names and ids are saved in the database and used by the AI contract:
// never rename or remove one.

/// How hard it is to find out things about a boss.
enum BossSecrecy {
  /// Everybody has a story about them.
  spoken(StoryCheckDifficulty.easy),

  /// People know, but have reasons to keep quiet.
  guarded(StoryCheckDifficulty.medium),

  /// Almost nobody saw it.
  sealed(StoryCheckDifficulty.hard);

  const BossSecrecy(this.difficulty);

  final StoryCheckDifficulty difficulty;
}

/// The four things worth knowing about any boss.
enum Discovery {
  /// How they fight: shows the coming blow.
  blow,

  /// Where they fail: an advantage in the fight.
  weakness,

  /// How their place works: reaching them unhurt.
  territory,

  /// What they want and what they lost: opens the conversation.
  motive,
}

/// What became of a beaten boss. Permanent.
enum BossDestiny { free, allied, subdued, dead }

/// How the hero got the better of a boss.
enum VictoryWay {
  fight,

  /// Talked into it.
  parley,

  /// Won at the boss's own game.
  dice,

  /// Healed what made them so.
  reunion,
}

/// Kinds of damage. The class decides it, and a relic may change it.
enum AttackType {
  slash,
  impact,
  pierce,
  fire;

  static AttackType of(CharacterClass c) => switch (c) {
        CharacterClass.adventurer ||
        CharacterClass.warrior ||
        CharacterClass.barbarian ||
        CharacterClass.eldritchKnight ||
        CharacterClass.paladin =>
          slash,
        CharacterClass.templar ||
        CharacterClass.monk ||
        CharacterClass.artificer ||
        CharacterClass.druid ||
        CharacterClass.cleric =>
          impact,
        CharacterClass.ranger || CharacterClass.rogue || CharacterClass.bard => pierce,
        CharacterClass.sorcerer || CharacterClass.mage || CharacterClass.warlock => fire,
      };
}

/// An ability no number beats. Each one has a key, found by studying.
enum BossLock {
  /// Damage is left for tomorrow.
  tomorrow,

  /// The wall rebuilds itself every turn.
  risingWall,

  /// Every blow is returned.
  returnedBlow,

  /// Wears the face of the hero, who suffers what she suffers.
  stolenFace,

  /// The cold puts out the Focus.
  deadCold,

  /// Already knows everything the hero does.
  knowsYou,

  /// Crowns himself again when he falls.
  crownedAgain,
}

/// Something carried into a boss fight. It opens a door against somebody
/// specific and never gives attributes or XP.
enum Relic {
  stillFeather,
  siegeTusk(attack: AttackType.impact),
  deafSkin,
  blindMirror,
  warmHeart,
  crookedClaw,
  brokenCollar;

  const Relic({this.attack});

  /// Kind of damage the hero deals while carrying it.
  final AttackType? attack;

  LegendaryBeast get beast => LegendaryBeast.values.firstWhere((b) => b.relic == this);
}

/// Monsters whose relic opens the lock of one boss. Each exists once.
///
/// What a boss demands must be within reach before them: a test checks where
/// each beast lives and how strong it is.
enum LegendaryBeast {
  threeHourOwl(WorldRegion.lastKindling, 'boss_satorion', 2, Relic.stillFeather),
  siegeBoar(WorldRegion.crookedWatch, 'boss_reinor', 2, Relic.siegeTusk, isWritten: true),
  deafSerpent(WorldRegion.sunkenBell, 'boss_netherion', 3, Relic.deafSkin),
  shadelessStag(WorldRegion.slagBridge, 'boss_aforion', 3, Relic.blindMirror),
  ashBear(WorldRegion.coldAnvil, 'boss_arthorius', 4, Relic.warmHeart),
  crookedLynx(WorldRegion.highCrest, 'boss_sasukar', 4, Relic.crookedClaw),
  threeKingsHound(WorldRegion.brokenQuill, 'boss_vegor', 4, Relic.brokenCollar);

  const LegendaryBeast(this.home, this.bossId, this.stars, this.relic, {this.isWritten = false});

  final WorldRegion home;

  /// Boss whose lock its relic opens.
  final String bossId;
  final int stars;
  final Relic relic;

  /// Whether its story already exists; the others are not in the game yet.
  final bool isWritten;

  /// Id as an opponent in a fight.
  String get opponentId => 'beast_$name';

  static LegendaryBeast? byOpponentId(String id) {
    for (final b in values) {
      if (b.opponentId == id) return b;
    }
    return null;
  }

  /// Numbers for a fight against a hero of [heroLevel].
  ArenaOpponent instantiate(int heroLevel) {
    final scale = (0.72 + heroLevel * 0.055).clamp(0.75, 1.55) * (0.58 + stars * 0.08);
    return ArenaOpponent(
      id: opponentId,
      recommendedLevel: heroLevel,
      maxHp: (150 * scale).round(),
      attack: (25 * scale).round(),
      defense: (7 * scale).round(),
      initiative: 11,
      dodgeChance: 0.05,
      reward: const CombatReward(titleId: '', cosmeticId: ''),
    );
  }
}

/// What an ally does once per fight, besides attacking.
enum AllyMoment {
  /// Stops the first heavy blow.
  blocksHeavyBlow,

  /// Makes the boss lose a turn when the hero is in danger.
  stealsTurn,
}

/// Somebody with a reason to face a boss beside the hero.
enum StoryAlly {
  iria(AllyMoment.blocksHeavyBlow),
  mirela(AllyMoment.stealsTurn);

  const StoryAlly(this.moment);

  final AllyMoment moment;
}

/// Something the hero can follow in a place to learn about a boss or to
/// prepare the confrontation.
///
/// The engine offers it among the actions of a scene, decides the roll and
/// what it opens; the texts (`lead.<id>.*`) say what is learned, so no
/// narrator has to make anything up.
final class StoryLead {
  const StoryLead(
    this.id, {
    required this.region,
    required this.place,
    this.bossId,
    this.beast,
    this.attribute = Attribute.charisma,
    this.difficulty,
    this.intent = CheckIntent.persuade,
    this.needs = const [],
    this.needsAny = const [],
    this.closedBy = const [],
    this.person,
    this.deed,
    this.easierAfter,
    this.isGuide = false,
    this.isHunt = false,
    this.hasSign = false,
    this.goalUntil,
  });

  final String id;

  /// Where it can be followed.
  final WorldRegion region;

  /// What the stage shows meanwhile.
  final ScenePlace place;

  /// Boss it is about.
  final String? bossId;

  /// Beast it is about, when it belongs to a hunt.
  final LegendaryBeast? beast;
  final Attribute attribute;

  /// By default, the secrecy of the boss.
  final StoryCheckDifficulty? difficulty;
  final CheckIntent intent;

  /// Leads that must have worked before: all of [needs], and one of
  /// [needsAny].
  final List<String> needs;
  final List<String> needsAny;

  /// Leads that make this one pointless.
  final List<String> closedBy;

  /// Who the hero deals with, by the id in `CastMember`.
  final String? person;

  /// What following it says about the hero.
  final DeedKind? deed;

  /// Lead, or boss that was not killed, that makes it easy.
  final String? easierAfter;

  /// Somebody who knows and leads the way: it becomes stronger when ignored.
  final bool isGuide;

  /// Is a fight against [beast] instead of a roll.
  final bool isHunt;

  /// Something out of place is seen before the hero acts (`lead.<id>.sign`).
  final bool hasSign;

  /// Once it works it leaves an objective (`lead.<id>.goal`), until one of
  /// these also works. Empty: until the boss falls. `null`: no objective.
  final List<String>? goalUntil;
}

/// The written part of a boss: what can be found out and what it opens.
final class BossChapter {
  const BossChapter({
    required this.study,
    this.ways = const [VictoryWay.fight, VictoryWay.parley],
    this.contracts = const [],
    this.ally,
    this.allyLead,
    this.keys = const [],
    this.dropsShield = false,
    this.rollsDie = false,
    this.weakTo,
    this.diceLead,
    this.tableHelp = const [],
    this.reunionLead,
    this.bookLead,
    this.clueLeads = const [],
    this.destinyDeeds = const {},
  });

  /// Leads that must all work for each discovery. With only part of them, it
  /// is still a rumour.
  final Map<Discovery, List<String>> study;

  /// Ways this boss can be faced.
  final List<VictoryWay> ways;

  final StoryAlly? ally;
  final String? allyLead;

  /// Sets of leads that open the lock, with how many of each set are enough.
  final List<({int count, List<String> leads})> keys;

  /// Lets go of the shield when losing: whoever knows it strikes better.
  final bool dropsShield;

  /// Rolls a die in the open every turn, and it changes the fight.
  final bool rollsDie;

  /// Damage that hurts more once the weakness is known.
  final AttackType? weakTo;

  /// People whose freedom takes strength from the boss.
  final List<String> contracts;

  /// Swaps the loaded dice for honest ones.
  final String? diceLead;

  /// Each of these gives one more roll at the dice table.
  final List<String> tableHelp;

  /// Opens the way without a fight.
  final String? reunionLead;

  /// Tells about the book of contracts.
  final String? bookLead;

  /// Hidden trails: they are followed without the game saying what for.
  final List<String> clueLeads;

  /// What each destiny says about the hero.
  final Map<BossDestiny, DeedKind> destinyDeeds;
}

/// A boss of the campaign.
final class StoryBoss {
  const StoryBoss(
    this.id, {
    required this.stars,
    required this.secrecy,
    required this.factor,
    this.lock,
    this.chapter,
  });

  final String id;

  /// How hard they hit and how much they take, from 1 to 5.
  final int stars;
  final BossSecrecy secrecy;

  /// Share of the strength of the weekly version of the same boss.
  final double factor;
  final BossLock? lock;

  /// `null` while the story of the boss is not written. They are on the map,
  /// but cannot be faced: what happens to a boss is permanent, and nobody
  /// should spend one before the story exists.
  final BossChapter? chapter;
}

/// The bosses of the campaign, from the outside in.
abstract final class CampaignCatalog {
  /// Suggested to whoever has not chosen anyone.
  static const String firstBoss = 'boss_gonnir';

  static const List<StoryBoss> bosses = [
    StoryBoss('boss_gonnir', stars: 1, secrecy: BossSecrecy.spoken, factor: .52, chapter: _gonnir),
    StoryBoss('boss_vadric', stars: 2, secrecy: BossSecrecy.spoken, factor: .46, chapter: _vadric),
    StoryBoss('boss_reinor',
        stars: 3, secrecy: BossSecrecy.guarded, factor: .60, lock: BossLock.risingWall, chapter: _reinor),
    StoryBoss('boss_kaibaron', stars: 2, secrecy: BossSecrecy.spoken, factor: .55, chapter: _kaibaron),
    StoryBoss('boss_erendir', stars: 2, secrecy: BossSecrecy.spoken, factor: .43),
    StoryBoss('boss_ryomoth', stars: 3, secrecy: BossSecrecy.guarded, factor: .67),
    StoryBoss('boss_gerric', stars: 1, secrecy: BossSecrecy.guarded, factor: .52),
    StoryBoss('boss_netherion', stars: 3, secrecy: BossSecrecy.sealed, factor: .79, lock: BossLock.returnedBlow),
    StoryBoss('boss_saurath', stars: 4, secrecy: BossSecrecy.guarded, factor: .68),
    StoryBoss('boss_satorion', stars: 2, secrecy: BossSecrecy.guarded, factor: .66, lock: BossLock.tomorrow),
    StoryBoss('boss_naruval', stars: 3, secrecy: BossSecrecy.sealed, factor: .78),
    StoryBoss('boss_meruvor', stars: 4, secrecy: BossSecrecy.guarded, factor: .59),
    StoryBoss('boss_kakarion', stars: 2, secrecy: BossSecrecy.spoken, factor: .52),
    StoryBoss('boss_aforion', stars: 4, secrecy: BossSecrecy.sealed, factor: .87, lock: BossLock.stolenFace),
    StoryBoss('boss_arthorius', stars: 4, secrecy: BossSecrecy.guarded, factor: .66, lock: BossLock.deadCold),
    StoryBoss('boss_toshirion', stars: 4, secrecy: BossSecrecy.guarded, factor: .81),
    StoryBoss('boss_sasukar', stars: 5, secrecy: BossSecrecy.sealed, factor: .97, lock: BossLock.knowsYou),
    StoryBoss('boss_vegor', stars: 5, secrecy: BossSecrecy.spoken, factor: .83, lock: BossLock.crownedAgain),
  ];

  static StoryBoss? boss(String? id) {
    for (final b in bosses) {
      if (b.id == id) return b;
    }
    return null;
  }

  static StoryLead? lead(String? id) {
    for (final l in leads) {
      if (l.id == id) return l;
    }
    return null;
  }

  // --- Brannoc ---------------------------------------------------------------
  static const _gonnir = BossChapter(
    study: {
      Discovery.blow: ['gonnirCanteen', 'gonnirDago'],
      Discovery.weakness: ['gonnirIria'],
      Discovery.territory: ['gonnirSmugglers'],
      Discovery.motive: ['gonnirNames'],
    },
    ally: StoryAlly.iria,
    allyLead: 'gonnirPact',
    dropsShield: true,
    destinyDeeds: {
      BossDestiny.free: DeedKind.sparedEnemy,
      BossDestiny.allied: DeedKind.sparedEnemy,
      BossDestiny.dead: DeedKind.killedSurrendered,
    },
  );

  // --- Morgrave --------------------------------------------------------------
  static const _vadric = BossChapter(
    study: {
      Discovery.blow: ['vadricFighter'],
      Discovery.weakness: ['vadricCandle'],
      Discovery.territory: ['vadricBearers'],
      Discovery.motive: ['vadricRamp'],
    },
    contracts: ['vadricMother', 'vadricSmith', 'vadricDancer'],
    bookLead: 'vadricCandle',
  );

  // --- Ferrhold --------------------------------------------------------------
  static const _reinor = BossChapter(
    study: {
      Discovery.blow: ['reinorJonas'],
      Discovery.weakness: ['reinorWall'],
      Discovery.territory: ['reinorAmparo'],
      Discovery.motive: ['reinorList'],
    },
    ways: [VictoryWay.fight, VictoryWay.parley, VictoryWay.reunion],
    ally: StoryAlly.mirela,
    allyLead: 'reinorPact',
    keys: [
      (count: 2, leads: ['reinorJonas', 'reinorAmparo', 'reinorMirela']),
      (count: 1, leads: ['reinorThreat']),
      (count: 1, leads: ['boarTell']),
    ],
    weakTo: AttackType.impact,
    reunionLead: 'reinorReturn',
    clueLeads: ['reinorSpear', 'reinorVoice', 'reinorBridge', 'reinorAlda'],
    destinyDeeds: {
      BossDestiny.free: DeedKind.sparedEnemy,
      BossDestiny.allied: DeedKind.sparedEnemy,
    },
  );

  // --- Lúdrigo ---------------------------------------------------------------
  static const _kaibaron = BossChapter(
    study: {
      Discovery.blow: ['kaibaronCounter'],
      Discovery.weakness: ['kaibaronDice'],
      Discovery.territory: ['kaibaronRasgo'],
      Discovery.motive: ['kaibaronLedger'],
    },
    ways: [VictoryWay.dice, VictoryWay.fight, VictoryWay.parley],
    rollsDie: true,
    diceLead: 'kaibaronDice',
    tableHelp: ['kaibaronCounter', 'kaibaronLedger', 'kaibaronTable'],
    destinyDeeds: {
      BossDestiny.free: DeedKind.sparedEnemy,
      BossDestiny.allied: DeedKind.sparedEnemy,
    },
  );

  static const List<StoryLead> leads = [
    // Brannoc: a version only counts when another one matches it.
    StoryLead('gonnirCanteen', place: ScenePlace.guardCanteen, bossId: 'boss_gonnir', region: WorldRegion.crookedWatch),
    StoryLead('gonnirDago',
        place: ScenePlace.obsidianGate,
        bossId: 'boss_gonnir', region: WorldRegion.obsidianGate, person: 'dago', intent: CheckIntent.appeal),
    StoryLead('gonnirIria',
        place: ScenePlace.spearCemetery,
        bossId: 'boss_gonnir',
        region: WorldRegion.crookedWatch,
        attribute: Attribute.wisdom,
        needs: ['gonnirCanteen'],
        person: 'iria',
        hasSign: true, goalUntil: ['gonnirPact']),
    StoryLead('gonnirPact',
        place: ScenePlace.spearCemetery,
        bossId: 'boss_gonnir',
        region: WorldRegion.crookedWatch,
        difficulty: StoryCheckDifficulty.medium,
        needs: ['gonnirIria'],
        person: 'iria'),
    StoryLead('gonnirSmugglers',
        place: ScenePlace.crookedWall,
        bossId: 'boss_gonnir',
        region: WorldRegion.crookedWatch,
        attribute: Attribute.dexterity,
        intent: CheckIntent.sneak),
    StoryLead('gonnirNames',
        place: ScenePlace.countingYard,
        bossId: 'boss_gonnir',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.intelligence,
        intent: CheckIntent.appeal,
        person: 'ilva'),

    // Morgrave: whoever refused the contract leads the way.
    StoryLead('vadricFighter', place: ScenePlace.guardCanteen, bossId: 'boss_vadric', region: WorldRegion.crookedWatch),
    StoryLead('vadricNoemia',
        place: ScenePlace.reposeVillage,
        bossId: 'boss_vadric',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.wisdom,
        person: 'noemia',
        isGuide: true,
        hasSign: true, goalUntil: ['vadricCandle']),
    StoryLead('vadricCandle',
        place: ScenePlace.humbleHouse,
        bossId: 'boss_vadric',
        region: WorldRegion.obsidianGate,
        needs: ['vadricNoemia'],
        person: 'noemia',
        isGuide: true, goalUntil: []),
    StoryLead('vadricMother',
        place: ScenePlace.reposeVillage,
        bossId: 'boss_vadric',
        region: WorldRegion.obsidianGate,
        difficulty: StoryCheckDifficulty.medium,
        deed: DeedKind.healedStranger),
    StoryLead('vadricSmith',
        place: ScenePlace.reposeVillage,
        bossId: 'boss_vadric',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.intelligence,
        difficulty: StoryCheckDifficulty.medium,
        deed: DeedKind.healedStranger),
    StoryLead('vadricDancer',
        place: ScenePlace.reposeVillage,
        bossId: 'boss_vadric',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.wisdom,
        difficulty: StoryCheckDifficulty.medium,
        deed: DeedKind.healedStranger),
    StoryLead('vadricBearers',
        place: ScenePlace.reposeVillage,
        bossId: 'boss_vadric',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.wisdom,
        intent: CheckIntent.other),
    StoryLead('vadricRamp',
        place: ScenePlace.reposeVillage,
        bossId: 'boss_vadric',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.dexterity,
        intent: CheckIntent.sneak),

    // Ferrhold: whoever lives inside does not want the wall to fall.
    StoryLead('reinorJonas',
        place: ScenePlace.enclosure,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.intelligence,
        intent: CheckIntent.appeal,
        person: 'jonas'),
    StoryLead('reinorWall',
        place: ScenePlace.enclosureWall,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.wisdom,
        intent: CheckIntent.other),
    StoryLead('reinorAmparo', place: ScenePlace.enclosure, bossId: 'boss_reinor', region: WorldRegion.obsidianGate, person: 'amparo'),
    StoryLead('reinorList',
        place: ScenePlace.countingYard,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.intelligence,
        intent: CheckIntent.appeal,
        easierAfter: 'boss_gonnir'),
    StoryLead('reinorMirela',
        place: ScenePlace.enclosure,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        person: 'mirela',
        goalUntil: ['reinorPact', 'reinorThreat']),
    StoryLead('reinorPact',
        place: ScenePlace.enclosure,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        needs: ['reinorMirela'],
        closedBy: ['reinorThreat'],
        person: 'mirela'),
    StoryLead('reinorThreat',
        place: ScenePlace.enclosure,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.strength,
        difficulty: StoryCheckDifficulty.easy,
        intent: CheckIntent.intimidate,
        deed: DeedKind.extorted),
    // The daughter: any of the first three trails is enough to find her.
    StoryLead('reinorSpear',
        place: ScenePlace.spearCemetery,
        bossId: 'boss_reinor',
        region: WorldRegion.crookedWatch,
        attribute: Attribute.wisdom,
        intent: CheckIntent.other),
    StoryLead('reinorVoice',
        place: ScenePlace.enclosure,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        attribute: Attribute.wisdom,
        difficulty: StoryCheckDifficulty.easy,
        needs: ['reinorAmparo'],
        person: 'amparo'),
    StoryLead('reinorBridge',
        place: ScenePlace.newBridge,
        bossId: 'boss_reinor',
        region: WorldRegion.ashenCamp,
        attribute: Attribute.intelligence,
        intent: CheckIntent.other),
    StoryLead('reinorAlda',
        place: ScenePlace.newBridge,
        bossId: 'boss_reinor',
        region: WorldRegion.ashenCamp,
        difficulty: StoryCheckDifficulty.easy,
        needsAny: ['reinorSpear', 'reinorVoice', 'reinorBridge'],
        person: 'alda', goalUntil: ['reinorReturn']),
    StoryLead('reinorReturn',
        place: ScenePlace.newBridge,
        bossId: 'boss_reinor',
        region: WorldRegion.ashenCamp,
        difficulty: StoryCheckDifficulty.hard,
        needs: ['reinorAlda'],
        easierAfter: 'reinorVoice',
        person: 'alda', goalUntil: []),

    // The Siege Boar, on the road of Crooked Watch.
    StoryLead('boarTrail',
        place: ScenePlace.boarStream,
        beast: LegendaryBeast.siegeBoar,
        region: WorldRegion.crookedWatch,
        attribute: Attribute.wisdom,
        difficulty: StoryCheckDifficulty.easy,
        intent: CheckIntent.other, goalUntil: ['boarHunt', 'boarWater']),
    StoryLead('boarHunt',
        place: ScenePlace.boarStream,
        beast: LegendaryBeast.siegeBoar,
        region: WorldRegion.crookedWatch,
        needs: ['boarTrail'],
        closedBy: ['boarWater'],
        isHunt: true),
    StoryLead('boarWater',
        place: ScenePlace.boarStream,
        beast: LegendaryBeast.siegeBoar,
        region: WorldRegion.crookedWatch,
        attribute: Attribute.intelligence,
        difficulty: StoryCheckDifficulty.medium,
        intent: CheckIntent.other,
        needs: ['boarTrail'],
        closedBy: ['boarHunt'],
        deed: DeedKind.healedStranger, goalUntil: ['boarTell']),
    StoryLead('boarTell',
        place: ScenePlace.enclosure,
        bossId: 'boss_reinor',
        region: WorldRegion.obsidianGate,
        difficulty: StoryCheckDifficulty.easy,
        needs: ['boarWater']),

    // Lúdrigo: everybody talks, and he pays them to lie.
    StoryLead('kaibaronCounter',
        place: ScenePlace.slagBridge,
        bossId: 'boss_kaibaron',
        region: WorldRegion.slagBridge,
        attribute: Attribute.intelligence,
        intent: CheckIntent.other),
    StoryLead('kaibaronOlavo',
        place: ScenePlace.coldIronMarket,
        bossId: 'boss_kaibaron',
        region: WorldRegion.slagBridge,
        attribute: Attribute.wisdom,
        person: 'olavo',
        isGuide: true,
        hasSign: true, goalUntil: ['kaibaronDice']),
    StoryLead('kaibaronDice',
        place: ScenePlace.coldIronMarket,
        bossId: 'boss_kaibaron',
        region: WorldRegion.slagBridge,
        needs: ['kaibaronOlavo'],
        person: 'olavo',
        isGuide: true, goalUntil: []),
    StoryLead('kaibaronRasgo',
        place: ScenePlace.underBridge,
        bossId: 'boss_kaibaron',
        region: WorldRegion.slagBridge,
        intent: CheckIntent.bargain,
        person: 'rasgo'),
    StoryLead('kaibaronLedger',
        place: ScenePlace.perpetuaOffice,
        bossId: 'boss_kaibaron',
        region: WorldRegion.slagBridge,
        attribute: Attribute.dexterity,
        intent: CheckIntent.sneak),
    StoryLead('kaibaronTable',
        place: ScenePlace.lastRound,
        bossId: 'boss_kaibaron',
        region: WorldRegion.slagBridge,
        difficulty: StoryCheckDifficulty.medium,
        deed: DeedKind.savedInnocent),
  ];
}
