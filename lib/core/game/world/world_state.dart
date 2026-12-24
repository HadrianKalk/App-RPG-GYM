import '../attributes.dart';
import '../xp_rules.dart';
import 'campaign/campaign_state.dart';
import 'setbacks.dart';
import 'survival.dart';
import 'world_catalog.dart';
import 'world_events.dart';
import 'world_furnaces.dart';
import 'world_map.dart';
import 'world_travel.dart';

// Immutable records of the player's world. Only `WorldEngine` changes them.

T _enum<T extends Enum>(List<T> values, Object? raw, T fallback) =>
    values.asNameMap()[raw] ?? fallback;

List<T> _enums<T extends Enum>(List<T> values, Object? raw) => [
      if (raw is List)
        for (final name in raw) ?values.asNameMap()[name],
    ];

DateTime _date(Object? raw) =>
    DateTime.tryParse(raw as String? ?? '')?.toLocal() ??
    DateTime.fromMillisecondsSinceEpoch(0);

/// Always in enum order, so an unchanged world encodes to the same text.
Map<String, int> _encodeScores<T extends Enum>(List<T> values, Map<T, int> scores) => {
      for (final v in values) v.name: ?scores[v],
    };

Map<T, int> _decodeScores<T extends Enum>(List<T> values, Object? raw) {
  final json = raw is Map ? raw : const {};
  return {
    for (final v in values)
      if (json[v.name] is num) v: (json[v.name] as num).toInt(),
  };
}

/// A trait the hero has earned, from grade 1 to 3.
typedef Mark = ({MarkTrait trait, int grade});

/// Something the hero did. Never edited, except to stop being a secret.
final class WorldDeed {
  const WorldDeed({
    required this.id,
    required this.kind,
    required this.region,
    required this.scene,
    required this.at,
    this.targetId,
    this.witnessIds = const [],
    this.isSecret = false,
    this.note = '',
  });

  factory WorldDeed.fromJson(Map<String, dynamic> json) => WorldDeed(
        id: json['id'] as String,
        kind: _enum(DeedKind.values, json['kind'], DeedKind.facedDanger),
        region: _enum(WorldRegion.values, json['region'], WorldRegion.obsidianGate),
        scene: (json['scene'] as num?)?.toInt() ?? 0,
        at: _date(json['at']),
        targetId: json['targetId'] as String?,
        witnessIds: [...?(json['witnessIds'] as List?)?.cast<String>()],
        isSecret: json['isSecret'] == true,
        note: json['note'] as String? ?? '',
      );

  final String id;
  final DeedKind kind;
  final WorldRegion region;
  final int scene;
  final DateTime at;
  final String? targetId;
  final List<String> witnessIds;

  /// Nobody alive saw it, so it does not count as fame yet.
  final bool isSecret;
  final String note;

  WorldDeed revealed() => WorldDeed(
        id: id,
        kind: kind,
        region: region,
        scene: scene,
        at: at,
        targetId: targetId,
        witnessIds: witnessIds,
        note: note,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'region': region.name,
        'scene': scene,
        'at': at.toUtc().toIso8601String(),
        'targetId': targetId,
        'witnessIds': witnessIds,
        'isSecret': isSecret,
        'note': note,
      };
}

/// Who owes whom.
enum BondKind { heroPromised, heroOwes, npcOwes }

/// A promise or debt between the hero and an NPC.
final class NpcBond {
  const NpcBond({required this.kind, required this.note, this.settled = false});

  factory NpcBond.fromJson(Map<String, dynamic> json) => NpcBond(
        kind: _enum(BondKind.values, json['kind'], BondKind.heroPromised),
        note: json['note'] as String? ?? '',
        settled: json['settled'] == true,
      );

  final BondKind kind;
  final String note;
  final bool settled;

  Map<String, dynamic> toJson() =>
      {'kind': kind.name, 'note': note, 'settled': settled};
}

/// How an NPC treats the hero, derived from trust and fear.
enum NpcDisposition { devoted, friendly, neutral, wary, terrified, hostile }

/// How a faction sees the hero, from its reputation score.
enum FactionStanding {
  hunted,
  resented,
  unknown,
  useful,
  trusted;

  static FactionStanding of(int reputation) => switch (reputation) {
        <= XpRules.factionHuntedReputation => hunted,
        <= XpRules.factionResentedReputation => resented,
        >= XpRules.factionTrustedReputation => trusted,
        >= XpRules.factionUsefulReputation => useful,
        _ => unknown,
      };
}

/// A person who matters to the campaign.
final class WorldNpc {
  const WorldNpc({
    required this.id,
    required this.name,
    this.temper = NpcTemper.kind,
    this.faction,
    this.region = WorldRegion.obsidianGate,
    this.trust = 0,
    this.fear = 0,
    this.isAlive = true,
    this.knownDeedIds = const [],
    this.bonds = const [],
    this.look = '',
    this.lastNote = '',
    this.lastSeenScene = 0,
  });

  factory WorldNpc.fromJson(Map<String, dynamic> json) => WorldNpc(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        temper: NpcTemper.parse(json['temper'] as String?),
        faction: Faction.tryParse(json['faction'] as String?),
        region: _enum(WorldRegion.values, json['region'], WorldRegion.obsidianGate),
        trust: (json['trust'] as num?)?.toInt() ?? 0,
        fear: (json['fear'] as num?)?.toInt() ?? 0,
        isAlive: json['isAlive'] != false,
        knownDeedIds: [...?(json['knownDeedIds'] as List?)?.cast<String>()],
        bonds: [
          for (final b in json['bonds'] as List? ?? const [])
            NpcBond.fromJson(b as Map<String, dynamic>),
        ],
        look: json['look'] as String? ?? '',
        lastNote: json['lastNote'] as String? ?? '',
        lastSeenScene: (json['lastSeenScene'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String name;
  final NpcTemper temper;
  final Faction? faction;
  final WorldRegion region;

  /// -100 (hatred) to 100 (devotion).
  final int trust;

  /// 0 to 100.
  final int fear;

  /// Death is permanent: `WorldEngine` never brings anyone back.
  final bool isAlive;
  final List<String> knownDeedIds;
  final List<NpcBond> bonds;

  /// How they look, as told when the hero first saw them. It never changes.
  /// Empty for the cast, whose looks are game content, and for people met
  /// before looks existed, until somebody describes them.
  final String look;
  final String lastNote;
  final int lastSeenScene;

  /// Fear beats everything but devotion: a terrified person obeys and hates.
  NpcDisposition get disposition {
    if (trust >= XpRules.npcDevotedTrust) return NpcDisposition.devoted;
    if (fear >= XpRules.npcTerrifiedFear) return NpcDisposition.terrified;
    if (trust <= XpRules.npcHostileTrust) return NpcDisposition.hostile;
    if (trust <= XpRules.npcWaryTrust) return NpcDisposition.wary;
    if (trust >= XpRules.npcFriendlyTrust) return NpcDisposition.friendly;
    return NpcDisposition.neutral;
  }

  WorldNpc copyWith({
    String? name,
    Faction? faction,
    WorldRegion? region,
    int? trust,
    int? fear,
    bool? isAlive,
    List<String>? knownDeedIds,
    List<NpcBond>? bonds,
    String? look,
    String? lastNote,
    int? lastSeenScene,
  }) =>
      WorldNpc(
        id: id,
        name: name ?? this.name,
        temper: temper,
        faction: faction ?? this.faction,
        region: region ?? this.region,
        trust: (trust ?? this.trust)
            .clamp(-XpRules.worldScaleMax, XpRules.worldScaleMax),
        fear: (fear ?? this.fear).clamp(0, XpRules.worldScaleMax),
        isAlive: isAlive ?? this.isAlive,
        knownDeedIds: knownDeedIds ?? this.knownDeedIds,
        bonds: bonds ?? this.bonds,
        look: look ?? this.look,
        lastNote: lastNote ?? this.lastNote,
        lastSeenScene: lastSeenScene ?? this.lastSeenScene,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'temper': temper.name,
        'faction': faction?.name,
        'region': region.name,
        'trust': trust,
        'fear': fear,
        'isAlive': isAlive,
        'knownDeedIds': knownDeedIds,
        'bonds': [for (final b in bonds) b.toJson()],
        'look': look,
        'lastNote': lastNote,
        'lastSeenScene': lastSeenScene,
      };
}

/// Something that became true and cannot be undone ("the bridge fell").
final class WorldFact {
  const WorldFact({
    required this.id,
    required this.text,
    required this.scene,
    this.region,
  });

  factory WorldFact.fromJson(Map<String, dynamic> json) => WorldFact(
        id: json['id'] as String,
        text: json['text'] as String? ?? '',
        scene: (json['scene'] as num?)?.toInt() ?? 0,
        region: WorldRegion.tryParse(json['region'] as String?),
      );

  final String id;
  final String text;
  final int scene;

  /// `null` when the whole realm knows it.
  final WorldRegion? region;

  Map<String, dynamic> toJson() =>
      {'id': id, 'text': text, 'scene': scene, 'region': region?.name};
}

/// A consequence waiting for its moment.
final class WorldSeed {
  const WorldSeed({
    required this.id,
    required this.deedId,
    required this.trigger,
    required this.region,
    required this.plantedScene,
    required this.plantedWeek,
    this.hasFired = false,
  });

  factory WorldSeed.fromJson(Map<String, dynamic> json) => WorldSeed(
        id: json['id'] as String,
        deedId: json['deedId'] as String? ?? '',
        trigger: _enum(SeedTrigger.values, json['trigger'], SeedTrigger.scenes),
        region: _enum(WorldRegion.values, json['region'], WorldRegion.obsidianGate),
        plantedScene: (json['plantedScene'] as num?)?.toInt() ?? 0,
        plantedWeek: json['plantedWeek'] as String? ?? '',
        hasFired: json['hasFired'] == true,
      );

  final String id;
  final String deedId;
  final SeedTrigger trigger;
  final WorldRegion region;
  final int plantedScene;
  final String plantedWeek;
  final bool hasFired;

  WorldSeed fired() => WorldSeed(
        id: id,
        deedId: deedId,
        trigger: trigger,
        region: region,
        plantedScene: plantedScene,
        plantedWeek: plantedWeek,
        hasFired: true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'deedId': deedId,
        'trigger': trigger.name,
        'region': region.name,
        'plantedScene': plantedScene,
        'plantedWeek': plantedWeek,
        'hasFired': hasFired,
      };
}

/// What a fall costs the hero. Once healed it stays as a scar.
final class HeroWound {
  const HeroWound({
    required this.id,
    required this.attribute,
    required this.takenAt,
    required this.cause,
    this.healedAt,
  });

  factory HeroWound.fromJson(Map<String, dynamic> json) => HeroWound(
        id: json['id'] as String,
        attribute: _enum(Attribute.values, json['attribute'], Attribute.constitution),
        takenAt: _date(json['takenAt']),
        cause: json['cause'] as String? ?? '',
        healedAt: json['healedAt'] == null ? null : _date(json['healedAt']),
      );

  final String id;
  final Attribute attribute;
  final DateTime takenAt;

  /// What caused it (e.g. an opponent id), so the story can recall it.
  final String cause;
  final DateTime? healedAt;

  bool get isScar => healedAt != null;

  /// Day the wound heals by itself.
  DateTime get healsBy =>
      takenAt.add(const Duration(days: XpRules.woundDaysToHeal));

  Map<String, dynamic> toJson() => {
        'id': id,
        'attribute': attribute.name,
        'takenAt': takenAt.toUtc().toIso8601String(),
        'cause': cause,
        'healedAt': healedAt?.toUtc().toIso8601String(),
      };
}

/// Current state of a region. [scourgeId] is the boss holding it, if any.
final class RegionState {
  const RegionState({this.status = RegionStatus.safe, this.holder, this.scourgeId});

  factory RegionState.fromJson(Map<String, dynamic> json) => RegionState(
        status: _enum(RegionStatus.values, json['status'], RegionStatus.safe),
        holder: Faction.tryParse(json['holder'] as String?),
        scourgeId: json['scourgeId'] as String?,
      );

  final RegionStatus status;
  final Faction? holder;
  final String? scourgeId;

  Map<String, dynamic> toJson() =>
      {'status': status.name, 'holder': holder?.name, 'scourgeId': scourgeId};
}

/// Everything the campaign remembers about one player's world.
final class WorldState {
  const WorldState({
    this.marks = const {},
    this.fame = const {},
    this.reputation = const {},
    this.regions = const {},
    this.currentRegion = WorldRegion.obsidianGate,
    this.regionEnteredScene = 0,
    this.sceneCount = 0,
    this.weekKey = '',
    this.deeds = const [],
    this.npcs = const {},
    this.facts = const [],
    this.seeds = const [],
    this.wounds = const [],
    this.setting = SceneSetting.street,
    this.recentEvents = const [],
    this.lastEventScene = 0,
    this.recentSetbacks = const [],
    this.lastSetbackScene = 0,
    this.lastFightScene = 0,
    this.fatigue = 0,
    this.fatigueSince,
    this.lastRestScene = 0,
    this.survival = const Survival(),
    this.clues = const [],
    this.lastClueScene = 0,
    this.known = const {WorldRegion.obsidianGate},
    this.trip,
    this.furnaces = const {},
    this.pendingFurnaces = const [],
    this.burnedNews = const [],
    this.pausedSince,
    this.campaign = const CampaignState(),
  });

  /// Who the hero really is: every deed counts.
  final Map<MarkAxis, int> marks;

  /// Who people think the hero is: only deeds that became known count.
  final Map<MarkAxis, int> fame;
  final Map<Faction, int> reputation;
  final Map<WorldRegion, RegionState> regions;
  final WorldRegion currentRegion;

  /// Scene in which the hero arrived at [currentRegion].
  final int regionEnteredScene;
  final int sceneCount;
  final String weekKey;

  final List<WorldDeed> deeds;
  final Map<String, WorldNpc> npcs;
  final List<WorldFact> facts;
  final List<WorldSeed> seeds;
  final List<HeroWound> wounds;

  /// Kind of place the hero is in.
  final SceneSetting setting;

  /// Latest random events, oldest first, and the scene of the last one.
  final List<StoryEventKind> recentEvents;
  final int lastEventScene;

  /// Latest setbacks of failed rolls, oldest first, and the scene of the last.
  final List<StorySetback> recentSetbacks;
  final int lastSetbackScene;

  /// Scene of the last fight; 0 before the first.
  final int lastFightScene;

  /// How worn out the hero is, since when it has been healing, and the scene
  /// of the last rest. See `FatigueRules`.
  final int fatigue;
  final DateTime? fatigueSince;
  final int lastRestScene;

  /// Day, hunger, provisions and money.
  final Survival survival;

  /// What the hero found out about the Furnaces, and when.
  final List<SecretClue> clues;
  final int lastClueScene;

  /// Places the Night no longer hides from the hero.
  final Set<WorldRegion> known;

  /// Journey under way, if any.
  final WorldTrip? trip;

  /// Furnaces whose fate changed, by the id of their Scourge. See [furnace].
  final Map<String, FurnaceState> furnaces;

  /// Furnaces waiting for the hero to decide.
  final List<String> pendingFurnaces;

  /// Furnaces that died in the hero's hands and no scene has told yet.
  final List<String> burnedNews;

  /// Monday of the week in which the player paused the Furnaces.
  final DateTime? pausedSince;

  /// The bosses: who is the target, what was found out, what became of them.
  final CampaignState campaign;

  FurnaceState furnace(String bossId) =>
      furnaces[bossId] ?? WorldMap.initialFurnace(bossId);

  FactionStanding standing(Faction faction) =>
      FactionStanding.of(reputation[faction] ?? 0);

  RegionState region(WorldRegion region) =>
      regions[region] ?? RegionState(holder: region.initialHolder);

  /// Traits earned in secret or not, strongest first.
  List<Mark> get earnedMarks => _marksOf(marks);

  /// Traits people react to, strongest first.
  List<Mark> get knownMarks => _marksOf(fame);

  List<HeroWound> get activeWounds => [
        for (final w in wounds)
          if (!w.isScar) w,
      ];

  List<HeroWound> get scars => [
        for (final w in wounds)
          if (w.isScar) w,
      ];

  static List<Mark> _marksOf(Map<MarkAxis, int> scores) => [
        for (final e in scores.entries)
          if (gradeOf(e.value) case final grade when grade > 0)
            (trait: MarkTrait.of(e.key, positive: e.value > 0), grade: grade),
      ]..sort((a, b) => b.grade.compareTo(a.grade));

  /// Grade (0 to 3) of a signed axis score.
  static int gradeOf(int score) =>
      XpRules.markGradeThresholds.where((t) => score.abs() >= t).length;

  WorldState copyWith({
    Map<MarkAxis, int>? marks,
    Map<MarkAxis, int>? fame,
    Map<Faction, int>? reputation,
    Map<WorldRegion, RegionState>? regions,
    WorldRegion? currentRegion,
    int? regionEnteredScene,
    int? sceneCount,
    String? weekKey,
    List<WorldDeed>? deeds,
    Map<String, WorldNpc>? npcs,
    List<WorldFact>? facts,
    List<WorldSeed>? seeds,
    List<HeroWound>? wounds,
    SceneSetting? setting,
    List<StoryEventKind>? recentEvents,
    int? lastEventScene,
    List<StorySetback>? recentSetbacks,
    int? lastSetbackScene,
    int? lastFightScene,
    int? fatigue,
    DateTime? Function()? fatigueSince,
    int? lastRestScene,
    Survival? survival,
    List<SecretClue>? clues,
    int? lastClueScene,
    Set<WorldRegion>? known,
    // Functions, so they can be set back to nothing.
    WorldTrip? Function()? trip,
    Map<String, FurnaceState>? furnaces,
    List<String>? pendingFurnaces,
    List<String>? burnedNews,
    DateTime? Function()? pausedSince,
    CampaignState? campaign,
  }) =>
      WorldState(
        marks: marks ?? this.marks,
        fame: fame ?? this.fame,
        reputation: reputation ?? this.reputation,
        regions: regions ?? this.regions,
        currentRegion: currentRegion ?? this.currentRegion,
        regionEnteredScene: regionEnteredScene ?? this.regionEnteredScene,
        sceneCount: sceneCount ?? this.sceneCount,
        weekKey: weekKey ?? this.weekKey,
        deeds: deeds ?? this.deeds,
        npcs: npcs ?? this.npcs,
        facts: facts ?? this.facts,
        seeds: seeds ?? this.seeds,
        wounds: wounds ?? this.wounds,
        setting: setting ?? this.setting,
        recentEvents: recentEvents ?? this.recentEvents,
        lastEventScene: lastEventScene ?? this.lastEventScene,
        recentSetbacks: recentSetbacks ?? this.recentSetbacks,
        lastSetbackScene: lastSetbackScene ?? this.lastSetbackScene,
        lastFightScene: lastFightScene ?? this.lastFightScene,
        fatigue: fatigue ?? this.fatigue,
        fatigueSince: fatigueSince == null ? this.fatigueSince : fatigueSince(),
        lastRestScene: lastRestScene ?? this.lastRestScene,
        survival: survival ?? this.survival,
        clues: clues ?? this.clues,
        lastClueScene: lastClueScene ?? this.lastClueScene,
        known: known ?? this.known,
        trip: trip == null ? this.trip : trip(),
        furnaces: furnaces ?? this.furnaces,
        pendingFurnaces: pendingFurnaces ?? this.pendingFurnaces,
        burnedNews: burnedNews ?? this.burnedNews,
        pausedSince: pausedSince == null ? this.pausedSince : pausedSince(),
        campaign: campaign ?? this.campaign,
      );

  /// Splits the world into small records, so saving a scene only rewrites
  /// what changed. Inverse of [WorldState.fromRecords].
  Map<WorldRecordKey, Map<String, dynamic>> toRecords() => {
        (kind: WorldRecordKind.core, id: 'main'): {
          'marks': _encodeScores(MarkAxis.values, marks),
          'fame': _encodeScores(MarkAxis.values, fame),
          'reputation': _encodeScores(Faction.values, reputation),
          'regions': {
            for (final r in WorldRegion.values)
              if (regions[r] case final state?) r.name: state.toJson(),
          },
          'currentRegion': currentRegion.name,
          'regionEnteredScene': regionEnteredScene,
          'sceneCount': sceneCount,
          'weekKey': weekKey,
          'setting': setting.name,
          'recentEvents': [for (final e in recentEvents) e.name],
          'lastEventScene': lastEventScene,
          'recentSetbacks': [for (final s in recentSetbacks) s.name],
          'lastSetbackScene': lastSetbackScene,
          'lastFightScene': lastFightScene,
          'fatigue': fatigue,
          'fatigueSince': fatigueSince?.toIso8601String(),
          'lastRestScene': lastRestScene,
          'survival': survival.toJson(),
          'clues': [for (final c in clues) c.name],
          'lastClueScene': lastClueScene,
          'known': [for (final r in WorldRegion.values) if (known.contains(r)) r.name],
          'trip': trip?.toJson(),
          'furnaces': {
            for (final id in WorldMap.allFurnaces)
              if (furnaces[id] case final f?) id: f.toJson(),
          },
          'pendingFurnaces': pendingFurnaces,
          'burnedNews': burnedNews,
          'pausedSince': pausedSince?.toIso8601String(),
          'campaign': campaign.toJson(),
        },
        for (final d in deeds) (kind: WorldRecordKind.deed, id: d.id): d.toJson(),
        for (final n in npcs.values) (kind: WorldRecordKind.npc, id: n.id): n.toJson(),
        for (final f in facts) (kind: WorldRecordKind.fact, id: f.id): f.toJson(),
        for (final s in seeds) (kind: WorldRecordKind.seed, id: s.id): s.toJson(),
        for (final w in wounds) (kind: WorldRecordKind.wound, id: w.id): w.toJson(),
      };

  /// Rebuilds the world. [records] must be in creation order.
  factory WorldState.fromRecords(
    Iterable<(WorldRecordKind, Map<String, dynamic>)> records,
  ) {
    List<T> all<T>(WorldRecordKind kind, T Function(Map<String, dynamic>) decode) =>
        [for (final (k, json) in records) if (k == kind) decode(json)];

    final core = all(WorldRecordKind.core, (json) => json).firstOrNull ?? const {};
    final regionsJson = core['regions'] as Map? ?? const {};
    final furnacesJson = core['furnaces'] as Map? ?? const {};
    final deeds = all(WorldRecordKind.deed, WorldDeed.fromJson);
    final npcs = all(WorldRecordKind.npc, WorldNpc.fromJson);
    final here = _enum(WorldRegion.values, core['currentRegion'], WorldRegion.obsidianGate);
    return WorldState(
      marks: _decodeScores(MarkAxis.values, core['marks']),
      fame: _decodeScores(MarkAxis.values, core['fame']),
      reputation: _decodeScores(Faction.values, core['reputation']),
      regions: {
        for (final r in WorldRegion.values)
          if (regionsJson[r.name] case final Map<String, dynamic> json)
            r: RegionState.fromJson(json),
      },
      currentRegion: here,
      regionEnteredScene: (core['regionEnteredScene'] as num?)?.toInt() ?? 0,
      sceneCount: (core['sceneCount'] as num?)?.toInt() ?? 0,
      weekKey: core['weekKey'] as String? ?? '',
      deeds: deeds,
      npcs: {for (final n in npcs) n.id: n},
      facts: all(WorldRecordKind.fact, WorldFact.fromJson),
      seeds: all(WorldRecordKind.seed, WorldSeed.fromJson),
      wounds: all(WorldRecordKind.wound, HeroWound.fromJson),
      setting: _enum(SceneSetting.values, core['setting'], SceneSetting.street),
      recentEvents: _enums(StoryEventKind.values, core['recentEvents']),
      lastEventScene: (core['lastEventScene'] as num?)?.toInt() ?? 0,
      recentSetbacks: _enums(StorySetback.values, core['recentSetbacks']),
      lastSetbackScene: (core['lastSetbackScene'] as num?)?.toInt() ?? 0,
      lastFightScene: (core['lastFightScene'] as num?)?.toInt() ?? 0,
      fatigue: (core['fatigue'] as num?)?.toInt() ?? 0,
      fatigueSince: DateTime.tryParse(core['fatigueSince'] as String? ?? ''),
      lastRestScene: (core['lastRestScene'] as num?)?.toInt() ?? 0,
      survival: Survival.fromJson(core['survival']),
      clues: _enums(SecretClue.values, core['clues']),
      lastClueScene: (core['lastClueScene'] as num?)?.toInt() ?? 0,
      known: core['known'] is List
          ? {here, ..._enums(WorldRegion.values, core['known'])}
          // Campaigns older than the map: where the hero is, what lies on the
          // road from there, and wherever something already happened.
          : {
              here,
              for (final p in WorldMap.pathsFrom(here)) p.other(here),
              for (final d in deeds) d.region,
              for (final n in npcs) n.region,
            },
      trip: WorldTrip.tryParse(core['trip']),
      furnaces: {
        for (final id in WorldMap.allFurnaces)
          if (furnacesJson[id] case final Map<String, dynamic> json)
            id: FurnaceState.fromJson(json),
      },
      pendingFurnaces: [...?(core['pendingFurnaces'] as List?)?.cast<String>()],
      burnedNews: [...?(core['burnedNews'] as List?)?.cast<String>()],
      pausedSince: DateTime.tryParse(core['pausedSince'] as String? ?? ''),
      campaign: CampaignState.fromJson(core['campaign']),
    );
  }
}

/// Kinds of saved record. A new kind needs no database migration.
///
/// [scene] is the scene on screen; it is stored with the world but is not part
/// of [WorldState].
enum WorldRecordKind { core, deed, npc, fact, seed, wound, scene }

typedef WorldRecordKey = ({WorldRecordKind kind, String id});
