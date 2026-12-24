import 'dart:math' as math;

import '../../attributes.dart';
import '../../combat.dart';
import '../../dice_match.dart';
import '../../legendary_bosses.dart';
import '../../story.dart';
import '../../story_fight.dart';
import '../../weekly_progress.dart';
import '../../xp_rules.dart';
import '../world_catalog.dart';
import '../world_engine.dart';
import '../world_events.dart';
import '../world_map.dart';
import '../world_state.dart';
import 'campaign_catalog.dart';
import 'campaign_state.dart';

/// Where a discovery stands.
enum StudyStatus {
  unknown,

  /// Part of the sources agree.
  rumor,
  known,
}

/// Rules of the bosses of the campaign: preparing, studying, facing and
/// deciding what becomes of them.
///
/// Every method returns a new [WorldState]. What is known or open is always
/// derived from the leads that worked, never stored twice.
abstract final class CampaignRules {
  // --- What the hero can do about each boss ----------------------------------

  static BossDestiny? destinyOf(WorldState world, String bossId) =>
      world.campaign.destinies[bossId];

  /// The boss is still out there, and their story is written.
  static bool canBeFaced(WorldState world, String bossId) =>
      CampaignCatalog.boss(bossId)?.chapter != null &&
      destinyOf(world, bossId) == null &&
      world.campaign.pending?.bossId != bossId;

  /// Frees the regions taken in the time when the boss of the week was part of
  /// the story: whoever has no story yet cannot be thrown out of a region.
  static WorldState releaseUnwritten(WorldState world) {
    final stuck = [
      for (final e in world.regions.entries)
        if (e.value.scourgeId case final id? when CampaignCatalog.boss(id)?.chapter == null) e.key,
    ];
    if (stuck.isEmpty) return world;
    return world.copyWith(
      regions: {
        for (final e in world.regions.entries)
          e.key: stuck.contains(e.key)
              ? RegionState(status: RegionStatus.tense, holder: e.key.initialHolder)
              : e.value,
      },
    );
  }

  /// Prepares for [bossId]. The points of the previous target are kept.
  static WorldState chooseTarget(WorldState world, String bossId, {required DateTime now}) {
    final c = world.campaign;
    if (!canBeFaced(world, bossId) || c.target == bossId) return world;
    // Training before choosing anybody does not count, except today's.
    final yesterday = WeekCalendar.dayOf(now).subtract(const Duration(milliseconds: 1));
    final counted = c.countedDay;
    return world.copyWith(
      campaign: c.copyWith(
        target: () => bossId,
        heard: {...c.heard, bossId},
        countedDay: counted != null && (c.target != null || counted.isAfter(yesterday))
            ? counted
            : yesterday,
      ),
    );
  }

  // --- Preparation -----------------------------------------------------------

  static int preparationOf(WorldState world, String bossId) => math.min(
        world.campaign.preparation[bossId] ?? 0,
        needed(world),
      );

  /// Training days every boss asks for: the weekly goal of the player.
  static int needed(WorldState world) =>
      WeeklyProgress.clampGoal(world.campaign.goal);

  static bool isPrepared(WorldState world, String bossId) =>
      preparationOf(world, bossId) >= needed(world);

  /// Gives the target one point for each training day not counted yet.
  /// Resting never takes anything away.
  ///
  /// [trained] holds the attributes trained in those days.
  static WorldState earnPreparation(
    WorldState world, {
    required int goal,
    required Iterable<DateTime> trainingDays,
    required DateTime now,
    Set<Attribute> trained = const {},
  }) {
    var c = world.campaign;
    if (c.goal != goal) c = c.copyWith(goal: goal);
    final target = c.target;
    final since = c.countedDay;
    if (target != null && since != null) {
      final today = WeekCalendar.dayOf(now);
      final days = [
        for (final d in trainingDays)
          if (d.isAfter(since) && !d.isAfter(today)) WeekCalendar.dayOf(d),
      ]..sort();
      if (days.isNotEmpty) {
        final points = (c.preparation[target] ?? 0) + days.toSet().length;
        c = c.copyWith(
          countedDay: days.last,
          preparation: {
            ...c.preparation,
            target: math.min(points, WeeklyProgress.clampGoal(goal)),
          },
        );
      }
      final main = LegendaryBossCatalog.byId(target)?.primaryAttribute;
      if (trained.contains(main) && !c.trained.contains(target)) {
        c = c.copyWith(trained: {...c.trained, target});
      }
    }
    return identical(c, world.campaign) ? world : world.copyWith(campaign: c);
  }

  static CampaignState _losePreparation(CampaignState c, String bossId, int needed) {
    final points = math.min(c.preparation[bossId] ?? 0, needed);
    return c.copyWith(
      preparation: {
        ...c.preparation,
        bossId: (points * (1 - XpRules.preparationLoss)).floor(),
      },
    );
  }

  // --- Study -----------------------------------------------------------------

  static bool _isDone(WorldState world, String? leadId) =>
      leadId != null && world.campaign.done.contains(leadId);

  static StudyStatus study(WorldState world, String bossId, Discovery discovery) {
    final leads = CampaignCatalog.boss(bossId)?.chapter?.study[discovery];
    if (leads == null) return StudyStatus.unknown;
    final done = leads.where((id) => _isDone(world, id)).length;
    if (done == leads.length) return StudyStatus.known;
    return done > 0 ? StudyStatus.rumor : StudyStatus.unknown;
  }

  static bool knows(WorldState world, String bossId, Discovery discovery) =>
      study(world, bossId, discovery) == StudyStatus.known;

  /// Whether the lock of [bossId] is open, by people or by the relic carried.
  static bool hasKey(WorldState world, String bossId) =>
      _hasPeopleKey(world, bossId) ||
      world.campaign.carried?.beast.bossId == bossId;

  static bool _hasPeopleKey(WorldState world, String bossId) =>
      CampaignCatalog.boss(bossId)?.chapter?.keys.any(
            (k) => k.leads.where((id) => _isDone(world, id)).length >= k.count,
          ) ??
      false;

  /// Somebody accepted to fight beside the hero.
  static StoryAlly? allyAgainst(WorldState world, String bossId) {
    final chapter = CampaignCatalog.boss(bossId)?.chapter;
    if (!_isDone(world, chapter?.allyLead)) return null;
    // Whoever was betrayed or died does not come.
    final person = world.npcs[chapter!.ally!.name];
    final isGone = person != null &&
        (!person.isAlive || person.disposition == NpcDisposition.hostile);
    return isGone || CampaignCatalog.lead(chapter.allyLead)!.closedBy.any((id) => _isDone(world, id))
        ? null
        : chapter.ally;
  }

  static int contractsBroken(WorldState world, String bossId) =>
      CampaignCatalog.boss(bossId)?.chapter?.contracts.where((id) => _isDone(world, id)).length ??
      0;

  // --- Leads -----------------------------------------------------------------

  static bool _isOpen(WorldState world, StoryLead lead) {
    final c = world.campaign;
    if (c.done.contains(lead.id) ||
        lead.region != world.currentRegion ||
        (c.closedUntil[lead.id] ?? 0) > world.sceneCount ||
        lead.closedBy.any(c.done.contains) ||
        !lead.needs.every(c.done.contains) ||
        (lead.needsAny.isNotEmpty && !lead.needsAny.any(c.done.contains))) {
      return false;
    }
    if (lead.beast case final beast?) return c.heard.contains(beast.name);
    if (!canBeFaced(world, lead.bossId!)) return false;
    // The dead tell nothing, and nobody insists with them.
    final person = lead.person == null ? null : world.npcs[CastMember.idOf(lead.person!)];
    return person?.isAlive ?? true;
  }

  /// Everything the hero could follow where they are, the target first and
  /// then whatever was offered less often.
  static List<StoryLead> openLeads(WorldState world) {
    final c = world.campaign;
    int rank(StoryLead l) => l.bossId == c.target || l.beast?.bossId == c.target ? 0 : 1;
    final open = [
      if (world.trip == null)
        for (final l in CampaignCatalog.leads)
          if (_isOpen(world, l)) l,
    ];
    final order = {for (final (i, l) in open.indexed) l.id: i};
    return open
      ..sort((a, b) => switch (rank(a) - rank(b)) {
            0 => switch ((c.offered[a.id] ?? 0) - (c.offered[b.id] ?? 0)) {
                0 => order[a.id]! - order[b.id]!,
                final n => n,
              },
            final n => n,
          });
  }

  /// The few leads offered in the next scene.
  static List<StoryLead> offeredLeads(WorldState world) {
    final target = world.campaign.target;
    bool isMain(StoryLead l) =>
        target != null && (l.bossId == target || l.beast?.bossId == target);
    final open = openLeads(world);
    return [
      ...open.where(isMain).take(XpRules.leadsAboutTarget),
      ...open
          // Others only come up once the hero has heard of them.
          .where((l) => !isMain(l) && (l.beast != null || world.campaign.heard.contains(l.bossId)))
          .take(XpRules.leadsAboutOthers),
    ];
  }

  static WorldState recordOffers(WorldState world, Iterable<StoryLead> leads) {
    if (leads.isEmpty) return world;
    final c = world.campaign;
    return world.copyWith(
      campaign: c.copyWith(
        offered: {
          ...c.offered,
          for (final l in leads) l.id: (c.offered[l.id] ?? 0) + 1,
        },
      ),
    );
  }

  /// Whether the scene that offers [lead] shows what gives it away: the first
  /// time, and again every few scenes when somebody who knows is ignored.
  static bool showsSign(WorldState world, StoryLead lead) {
    if (!lead.hasSign) return false;
    final offered = world.campaign.offered[lead.id] ?? 0;
    return offered == 0 || (lead.isGuide && offered % XpRules.leadStrongerSign == 0);
  }

  /// Objectives left by the leads that worked, by the id of the lead: what
  /// to do next about [bossId].
  static List<String> goals(WorldState world, String bossId) => [
        if (canBeFaced(world, bossId))
          for (final l in CampaignCatalog.leads)
            if (l.bossId == bossId || l.beast?.bossId == bossId)
              if (_isDone(world, l.id))
                if (l.goalUntil case final until? when !until.any((id) => _isDone(world, id))) l.id,
      ];

  /// Somebody who knows was ignored for too long: their sign gets stronger.
  static bool isInsisting(WorldState world, StoryLead lead) =>
      lead.isGuide && (world.campaign.offered[lead.id] ?? 0) >= XpRules.leadStrongerSign;

  static StoryCheckDifficulty difficultyOf(WorldState world, StoryLead lead) {
    final base = lead.difficulty ??
        CampaignCatalog.boss(lead.bossId)?.secrecy.difficulty ??
        StoryCheckDifficulty.medium;
    final after = lead.easierAfter;
    if (after == null) return base;
    final destiny = destinyOf(world, after);
    final isEasier = _isDone(world, after) ||
        (destiny != null && destiny != BossDestiny.dead);
    return isEasier ? StoryCheckDifficulty.easy : base;
  }

  /// Applies the result of following [lead]. Failing closes it for a while and
  /// never for good.
  static WorldState resolveLead(
    WorldState world,
    StoryLead lead,
    CheckGrade grade, {
    required DateTime now,
    String personName = '',
  }) {
    if (world.campaign.done.contains(lead.id)) return world;
    if (!grade.isSuccess) {
      final wait = XpRules.leadRetryScenes * (grade == CheckGrade.disaster ? 2 : 1);
      return world.copyWith(
        campaign: world.campaign.copyWith(
          closedUntil: {...world.campaign.closedUntil, lead.id: world.sceneCount + wait},
        ),
      );
    }
    var next = world;
    // People first: the deed below is something they saw.
    final cast = lead.person == null ? null : CastMember.byId(CastMember.idOf(lead.person!));
    if (cast != null) {
      next = WorldEngine.meetNpc(
        next,
        id: cast.id,
        name: personName,
        temper: cast.temper,
        faction: cast.faction,
      );
    }
    if (lead.deed case final deed?) {
      next = WorldEngine.recordDeed(next, kind: deed, now: now, targetId: cast?.id);
    }
    final c = next.campaign;
    next = next.copyWith(campaign: c.copyWith(done: {...c.done, lead.id}));
    // The beast left on its own and what it carried stays with the hero.
    if (lead.beast case final beast? when lead.id == 'boarWater') {
      next = _gainRelic(next, beast.relic);
    }
    return next;
  }

  // --- Beasts and relics -----------------------------------------------------

  static bool isBeastGone(WorldState world, LegendaryBeast beast) =>
      world.campaign.relics.contains(beast.relic);

  /// The hunt was won: the relic always drops, and the beast never comes back.
  static WorldState beastFell(WorldState world, LegendaryBeast beast) {
    final hunt = CampaignCatalog.leads.where((l) => l.beast == beast && l.isHunt).firstOrNull;
    final c = world.campaign;
    return _gainRelic(
      world.copyWith(campaign: c.copyWith(done: {...c.done, ?hunt?.id})),
      beast.relic,
    );
  }

  static WorldState _gainRelic(WorldState world, Relic relic) {
    final c = world.campaign;
    return world.copyWith(
      campaign: c.copyWith(
        relics: {...c.relics, relic},
        carried: c.carried == null ? () => relic : null,
      ),
    );
  }

  /// Chooses the one relic taken to the next boss; `null` takes none.
  static WorldState carry(WorldState world, Relic? relic) =>
      relic != null && !world.campaign.relics.contains(relic)
          ? world
          : world.copyWith(campaign: world.campaign.copyWith(carried: () => relic));

  // --- Rumours ---------------------------------------------------------------

  static Iterable<WorldRegion> _around(WorldRegion place) =>
      [place, for (final p in WorldMap.pathsFrom(place)) p.other(place)];

  /// Something people around here talk about and the hero has not heard: the
  /// id of a boss or the name of a beast.
  static String? dueRumor(WorldState world) {
    final c = world.campaign;
    if (world.trip != null ||
        world.sceneCount - c.lastRumorScene < XpRules.rumorRestScenes) {
      return null;
    }
    // The first case reaches every town where a hero may begin.
    if (!c.heard.contains(CampaignCatalog.firstBoss) &&
        canBeFaced(world, CampaignCatalog.firstBoss)) {
      return CampaignCatalog.firstBoss;
    }
    final near = _around(world.currentRegion);
    for (final beast in LegendaryBeast.values) {
      if (beast.isWritten &&
          !c.heard.contains(beast.name) &&
          !isBeastGone(world, beast) &&
          // Whoever chose the boss hears of it wherever they are.
          (near.contains(beast.home) || c.target == beast.bossId)) {
        return beast.name;
      }
    }
    for (final boss in CampaignCatalog.bosses) {
      if (canBeFaced(world, boss.id) &&
          !c.heard.contains(boss.id) &&
          near.contains(WorldMap.regionOf(boss.id))) {
        return boss.id;
      }
    }
    return null;
  }

  static WorldState hear(WorldState world, String rumor) {
    final c = world.campaign;
    final beast = LegendaryBeast.values.asNameMap()[rumor];
    final place = beast?.home ??
        (rumor == CampaignCatalog.firstBoss
            // Where the study of the first boss begins.
            ? WorldRegion.crookedWatch
            : WorldMap.regionOf(rumor));
    return world.copyWith(
      known: {...world.known, place},
      campaign: c.copyWith(heard: {...c.heard, rumor}, lastRumorScene: world.sceneCount),
    );
  }

  // --- Facing the boss -------------------------------------------------------

  static bool isAtDoor(WorldState world, String bossId) =>
      world.trip == null && world.currentRegion == WorldMap.regionOf(bossId);

  /// Ways open now. Empty until the hero is prepared and in the right place.
  static List<VictoryWay> openWays(WorldState world, String bossId) {
    final chapter = CampaignCatalog.boss(bossId)?.chapter;
    if (chapter == null ||
        !canBeFaced(world, bossId) ||
        !isPrepared(world, bossId) ||
        !isAtDoor(world, bossId)) {
      return const [];
    }
    return [
      for (final way in chapter.ways)
        if (switch (way) {
          VictoryWay.fight || VictoryWay.dice => true,
          VictoryWay.parley => knows(world, bossId, Discovery.motive),
          VictoryWay.reunion => _isDone(world, chapter.reunionLead),
        })
          way,
    ];
  }

  /// The check to win a boss over: easier for whoever knows more about them.
  static StoryCheckDifficulty parleyDifficulty(WorldState world, String bossId) {
    final hasHelp = allyAgainst(world, bossId) != null;
    return hasHelp ? StoryCheckDifficulty.medium : StoryCheckDifficulty.hard;
  }

  /// Dice game against [bossId]: which dice are on the table, and how many
  /// more rolls the study gave.
  static ({bool isLoaded, int help}) diceTable(WorldState world, String bossId) {
    final chapter = CampaignCatalog.boss(bossId)?.chapter;
    return (
      isLoaded: !_isDone(world, chapter?.diceLead),
      help: chapter?.tableHelp.where((id) => _isDone(world, id)).length ?? 0,
    );
  }

  /// Starts the fight against [bossId] with everything the hero found out.
  /// With [isWarned] he expects trouble: the swapped dice no longer help.
  static CombatEncounter startFight(
    WorldState world,
    String bossId,
    CombatStats hero, {
    int availableInspiration = 0,
    double heroHealth = 1,
    bool isWarned = false,
    math.Random? random,
  }) {
    final boss = CampaignCatalog.boss(bossId)!;
    final chapter = boss.chapter;
    final carried = world.campaign.carried;
    final isTurned = carried?.beast.bossId == bossId;
    return CombatEngine.startStoryBoss(
      hero: hero,
      boss: LegendaryBossCatalog.byId(bossId)!,
      factor: boss.factor,
      enemyHealth: 1 - contractsBroken(world, bossId) * XpRules.contractHealth,
      heroHealth: heroHealth *
          (knows(world, bossId, Discovery.territory) ? 1 : XpRules.unknownTerritoryHealth),
      edgeTurns: world.campaign.trained.contains(bossId) ? XpRules.trainedEdgeTurns : 0,
      rollsDie: chapter?.rollsDie ?? false,
      availableInspiration: availableInspiration,
      random: random,
      story: StoryFight(
        bossId: bossId,
        seesBlow: knows(world, bossId, Discovery.blow),
        knowsWeakness: knows(world, bossId, Discovery.weakness),
        dropsShield: chapter?.dropsShield ?? false,
        weakTo: chapter?.weakTo,
        attack: carried?.attack ?? AttackType.of(hero.characterClass),
        lock: boss.lock,
        isLockOpen: hasKey(world, bossId),
        relic: isTurned ? carried : null,
        ally: allyAgainst(world, bossId),
        isDieLoaded: isWarned || diceTable(world, bossId).isLoaded,
      ),
    );
  }

  /// The hero got the better of [bossId]. Healing what made them so needs no
  /// further decision.
  static WorldState win(WorldState world, String bossId, VictoryWay way) {
    if (!canBeFaced(world, bossId)) return world;
    final next = WorldEngine.resolveScourgeFight(world, bossId: bossId, won: true);
    final c = next.campaign;
    final isSettled = way == VictoryWay.reunion || way == VictoryWay.parley;
    return next.copyWith(
      campaign: c.copyWith(
        target: c.target == bossId ? () => null : null,
        table: () => null,
        pending: isSettled ? null : () => (bossId: bossId, way: way),
        destinies: isSettled ? {...c.destinies, bossId: BossDestiny.allied} : null,
        isBookPending: CampaignCatalog.boss(bossId)?.chapter?.bookLead != null ? true : null,
      ),
    );
  }

  /// The hero lost the fight: half the preparation is gone, the region falls,
  /// and somebody talks about what could have opened the lock.
  static WorldState lose(WorldState world, String bossId) {
    if (!canBeFaced(world, bossId)) return world;
    var next = WorldEngine.resolveScourgeFight(world, bossId: bossId, won: false);
    next = next.copyWith(campaign: _losePreparation(next.campaign, bossId, needed(world)));
    if (CampaignCatalog.boss(bossId)?.lock != null && !hasKey(world, bossId)) {
      final beast = LegendaryBeast.values.where((b) => b.bossId == bossId && b.isWritten).firstOrNull;
      if (beast != null && !next.campaign.heard.contains(beast.name)) next = hear(next, beast.name);
    }
    return next;
  }

  /// Leaving in time costs half the preparation, and nothing else.
  static WorldState retreat(WorldState world, String bossId) => world.copyWith(
        campaign: _losePreparation(world.campaign, bossId, needed(world)),
      );

  // --- The dice table --------------------------------------------------------

  /// Sits at the table of [bossId]. A game already open goes on.
  static WorldState sitAtTable(WorldState world, String bossId, math.Random random) {
    if (world.campaign.table != null || !openWays(world, bossId).contains(VictoryWay.dice)) {
      return world;
    }
    final (:isLoaded, :help) = diceTable(world, bossId);
    final match = DiceMatch.start(isLoaded: isLoaded, help: help, random: random);
    return keepTable(world, bossId, match);
  }

  static WorldState keepTable(WorldState world, String bossId, DiceMatch match) => world.copyWith(
        campaign: world.campaign.copyWith(table: () => (bossId: bossId, match: match)),
      );

  static WorldState leaveTable(WorldState world) =>
      world.copyWith(campaign: world.campaign.copyWith(table: () => null));

  /// Lost at the dice table: no Wound, but the house collects one day.
  static WorldState loseDice(WorldState world, String bossId) => world.copyWith(
        campaign: retreat(world, bossId).campaign.copyWith(owesHouse: true, table: () => null),
      );

  // --- Deciding --------------------------------------------------------------

  /// What can become of the boss waiting for a decision.
  static List<BossDestiny> openDestinies(WorldState world) {
    final pending = world.campaign.pending;
    if (pending == null) return const [];
    return [
      if (knows(world, pending.bossId, Discovery.motive)) BossDestiny.allied,
      BossDestiny.subdued,
      // He keeps his word at the table, and nobody is killed over it.
      if (pending.way == VictoryWay.fight) BossDestiny.dead,
      BossDestiny.free,
    ];
  }

  static WorldState decideDestiny(
    WorldState world,
    BossDestiny destiny, {
    required DateTime now,
    String note = '',
  }) {
    final pending = world.campaign.pending;
    if (pending == null || !openDestinies(world).contains(destiny)) return world;
    final bossId = pending.bossId;
    final chapter = CampaignCatalog.boss(bossId)?.chapter;
    var next = world;
    if (chapter?.destinyDeeds[destiny] case final deed?) {
      next = WorldEngine.recordDeed(
        next,
        kind: deed,
        now: now,
        witnessIds: [?chapter?.ally?.name],
        note: note,
      );
    }
    // Killing a father whose daughter the hero had found weighs much more.
    if (destiny == BossDestiny.dead && _isDone(world, 'reinorAlda') && bossId == 'boss_reinor') {
      next = WorldEngine.recordDeed(next, kind: DeedKind.betrayedAlly, now: now, targetId: 'alda');
    }
    return next.copyWith(
      campaign: next.campaign.copyWith(
        pending: () => null,
        destinies: {...next.campaign.destinies, bossId: destiny},
      ),
    );
  }

  /// Burning the book frees everybody. Keeping it turns their life into
  /// health in story fights, and it is the worst thing a hero can do here.
  static WorldState decideBook(
    WorldState world,
    BookFate fate, {
    required DateTime now,
    String note = '',
  }) {
    if (!world.campaign.isBookPending) return world;
    final next = WorldEngine.recordDeed(
      world,
      kind: fate == BookFate.burned ? DeedKind.savedInnocent : DeedKind.soldSomeone,
      now: now,
      targetId: 'noemia',
      note: note,
    );
    return next.copyWith(
      campaign: next.campaign.copyWith(isBookPending: false, book: fate),
    );
  }

  /// Share of the maximum health in story fights that comes from the campaign.
  static double healthFactor(WorldState world) =>
      world.campaign.book == BookFate.kept ? 1 + XpRules.cursedBookHealth : 1;
}
