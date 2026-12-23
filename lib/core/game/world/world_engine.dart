import 'dart:math' as math;

import '../attributes.dart';
import '../combat.dart';
import '../legendary_bosses.dart';
import '../story.dart';
import '../xp_rules.dart';
import 'world_catalog.dart';
import 'world_events.dart';
import 'world_furnaces.dart';
import 'world_proposal.dart';
import 'world_state.dart';
import 'world_travel.dart';

/// Whether a check rolls one die, the best of two or the worst of two.
enum RollMode { normal, advantage, disadvantage }

/// The five outcomes of a Story check. None of them stops the story.
enum CheckGrade {
  /// Natural 1: the worst that makes sense.
  disaster,

  /// It does not work and things get worse.
  failure,

  /// It works, at a price.
  costlySuccess,
  success,

  /// Natural 20: more than what was asked.
  triumph;

  bool get isSuccess => index >= costlySuccess.index;
}

/// How the hero's fame changes a check.
typedef CheckModifier = ({int bonus, RollMode mode});

/// A resolved Story check: `1d20 + attribute + proficiency + Marks`.
final class StoryCheckResult {
  const StoryCheckResult({
    required this.natural,
    required this.discarded,
    required this.attribute,
    required this.attributeModifier,
    required this.proficiencyBonus,
    required this.markBonus,
    required this.target,
    required this.grade,
  });

  final int natural;

  /// The other die when rolling with advantage or disadvantage.
  final int? discarded;
  final Attribute attribute;
  final int attributeModifier;
  final int proficiencyBonus;
  final int markBonus;
  final int target;
  final CheckGrade grade;

  int get total => natural + attributeModifier + proficiencyBonus + markBonus;
}

/// What the engine puts in the next scene: a clue to be found, or the random
/// events the narrator may choose from.
typedef StoryTwist = ({SecretClue? clue, List<StoryEventKind> events});

const StoryTwist noTwist = (clue: null, events: []);

/// Rules of the player's world: Marks, witnesses, people, regions,
/// consequences and wounds.
///
/// Every method returns a new [WorldState]. The narrator may propose what
/// happened, but only this class decides how much it weighs.
abstract final class WorldEngine {
  // --- Scenes and weeks ------------------------------------------------------

  /// Starts a new scene, one step further on a journey under way. [region] puts
  /// the hero there directly.
  static WorldState beginScene(
    WorldState world, {
    WorldRegion? region,
    SceneSetting? setting,
  }) {
    final scene = world.sceneCount + 1;
    var next = world.copyWith(sceneCount: scene, setting: setting);
    if (region != null && region != world.currentRegion) {
      return TravelRules.place(next, region);
    }
    if (world.trip != null) {
      next = TravelRules.advance(next);
      return setting == null ? next : next.copyWith(setting: setting);
    }
    return TravelRules.hearTrails(next);
  }

  // --- Twists: what happens without the hero asking --------------------------

  /// Decides what breaks into the next scene. One thing at a time: a returning
  /// consequence comes first, then a clue of the secret, then a random event.
  static StoryTwist planTwist(WorldState world, math.Random random) {
    if (dueSeeds(world).isNotEmpty) return noTwist;
    if (dueClue(world) case final clue?) return (clue: clue, events: const []);
    if (random.nextInt(100) >= eventChance(world)) return noTwist;
    return (clue: null, events: _drawEvents(world, random));
  }

  /// Chance, in percent, of a random event in the next scene.
  static int eventChance(WorldState world) {
    final waited = world.sceneCount - world.lastEventScene - XpRules.storyEventRestScenes;
    if (waited < 0) return 0;
    final isTense = world.region(world.currentRegion).status != RegionStatus.safe;
    return XpRules.storyEventChance +
        waited * XpRules.storyEventChanceStep +
        (isTense ? XpRules.storyEventTenseBonus : 0) +
        (world.trip == null ? 0 : XpRules.storyEventRoadBonus);
  }

  /// Events that suit where the hero is and what people say about them.
  static List<StoryEventKind> fittingEvents(WorldState world) {
    final known = {for (final m in world.knownMarks) m.trait};
    final hasEnemy =
        Faction.values.any((f) => world.standing(f) == FactionStanding.hunted);
    return [
      for (final e in StoryEventKind.values)
        if (!world.recentEvents.contains(e) &&
            (e.settings.isEmpty || e.isOnTheWay || e.settings.contains(world.setting)) &&
            (e.trait == null || known.contains(e.trait)) &&
            (!e.needsEnemy || hasEnemy))
          e,
    ];
  }

  /// Draws the options: at most one that depends on the hero travelling, so
  /// there is always something that suits standing still.
  static List<StoryEventKind> _drawEvents(WorldState world, math.Random random) {
    final fitting = fittingEvents(world)..shuffle(random);
    bool needsTrip(StoryEventKind e) =>
        e.isOnTheWay && !e.settings.contains(world.setting);
    final trip = fitting.where(needsTrip).take(1).toList();
    return [
      ...fitting.where((e) => !needsTrip(e)).take(XpRules.storyEventOptions - trip.length),
      ...trip,
    ];
  }

  /// Registers that [event] happened in the current scene.
  static WorldState recordEvent(WorldState world, StoryEventKind event) {
    final recent = [...world.recentEvents, event];
    return world.copyWith(
      recentEvents: recent
          .skip(math.max(0, recent.length - XpRules.storyEventMemory))
          .toList(),
      lastEventScene: world.sceneCount,
    );
  }

  /// Next clue of the secret, once it is time and the hero is in the right
  /// place, or has waited too long for it.
  static SecretClue? dueClue(WorldState world) {
    final waited = world.sceneCount - world.lastClueScene;
    if (waited < XpRules.secretMinScenes) return null;
    final next = SecretClue.values.where((c) => !world.clues.contains(c)).firstOrNull;
    final isHere = next?.region == null || next?.region == world.currentRegion;
    return isHere || waited >= XpRules.secretMaxScenes ? next : null;
  }

  static WorldState recordClue(WorldState world, SecretClue clue) =>
      world.clues.contains(clue)
          ? world
          : world.copyWith(
              clues: [...world.clues, clue],
              lastClueScene: world.sceneCount,
            );

  /// Moves the campaign to the week of [arc]. Skipped weeks do not pile up:
  /// time only passes when the player plays.
  static WorldState syncWeek(WorldState world, StoryArcState arc) {
    if (world.weekKey == arc.weekKey) return world;
    var next = world;
    // An unanswered Scourge only leaves its region tense.
    if (world.weekKey.isNotEmpty && !world.foughtWeekBoss) {
      final region = WorldRegion.forBoss(world.weekBossId);
      final state = world.region(region);
      if (state.status == RegionStatus.safe) {
        next = _setRegion(
          next,
          region,
          RegionState(status: RegionStatus.tense, holder: state.holder),
        );
      }
    }
    // The whole realm talks about where the new Scourge was seen.
    next = TravelRules.discover(next, [WorldRegion.forBoss(arc.weeklyBossId)]);
    return next.copyWith(
      weekKey: arc.weekKey,
      weekBossId: arc.weeklyBossId,
      foughtWeekBoss: false,
    );
  }

  /// Applies the result of a fight against the Scourge [bossId].
  static WorldState resolveScourgeFight(
    WorldState world, {
    required String bossId,
    required bool won,
  }) {
    // A Scourge that already holds a region is fought there.
    final region = WorldRegion.values.firstWhere(
      (r) => world.region(r).scourgeId == bossId,
      orElse: () => WorldRegion.forBoss(bossId),
    );
    if (won) world = FurnaceRules.offer(world, bossId);
    final current = world.region(region);
    final alreadyLost =
        current.status == RegionStatus.fallen || current.status == RegionStatus.ruined;
    final RegionState next;
    if (won) {
      // Beating one Scourge does not evict another that holds the region.
      final occupiedByOther =
          current.scourgeId != null && current.scourgeId != bossId;
      if (occupiedByOther) {
        return world.copyWith(
          foughtWeekBoss: world.foughtWeekBoss || bossId == world.weekBossId,
        );
      }
      // Ruins are freed but stay ruins.
      next = RegionState(
        status: current.status == RegionStatus.ruined
            ? RegionStatus.ruined
            : RegionStatus.safe,
        holder: current.holder ?? region.initialHolder,
      );
    } else {
      // Losing again to the same Scourge does not make it worse.
      final sameScourge = alreadyLost && current.scourgeId == bossId;
      next = RegionState(
        status: sameScourge
            ? current.status
            : alreadyLost
                ? RegionStatus.ruined
                : RegionStatus.fallen,
        holder: null,
        scourgeId: bossId,
      );
    }
    return _setRegion(world, region, next).copyWith(
      foughtWeekBoss: world.foughtWeekBoss || bossId == world.weekBossId,
    );
  }

  static WorldState _setRegion(WorldState w, WorldRegion r, RegionState s) =>
      w.copyWith(regions: {...w.regions, r: s});

  // --- Deeds, fame and people ------------------------------------------------

  /// Records something the hero did and applies everything it causes.
  ///
  /// Unknown or dead people in [targetId] and [witnessIds] are ignored. With
  /// [targetUnaware] the target does not know yet: see [revealDeed].
  static WorldState recordDeed(
    WorldState world, {
    required DeedKind kind,
    required DateTime now,
    String? targetId,
    Iterable<String> witnessIds = const [],
    bool targetUnaware = false,
    String note = '',
  }) {
    final target = _living(world, targetId);
    final witnesses = {
      for (final id in witnessIds)
        if (id != target?.id && _living(world, id) != null) id,
    };
    // It is only known if somebody who saw it is still alive to tell.
    final survivorKnows = target != null && !kind.killsTarget && !targetUnaware;
    final deed = WorldDeed(
      id: 'deed_${world.deeds.length + 1}',
      kind: kind,
      region: world.currentRegion,
      scene: world.sceneCount,
      at: now,
      targetId: target?.id,
      witnessIds: [...witnesses],
      isSecret: witnesses.isEmpty && !survivorKnows,
      note: note,
    );

    final npcs = {...world.npcs};
    if (target != null && (survivorKnows || kind.killsTarget)) {
      npcs[target.id] = _suffered(target, deed).copyWith(
        isAlive: !kind.killsTarget,
        lastSeenScene: world.sceneCount,
      );
    }
    for (final id in witnesses) {
      final npc = npcs[id]!;
      npcs[id] = npc.copyWith(
        trust: npc.trust + _approval(npc.temper.approves, kind.points),
        fear: npc.fear + kind.fear ~/ 2,
        knownDeedIds: [...npc.knownDeedIds, deed.id],
        lastSeenScene: world.sceneCount,
      );
    }

    var next = world.copyWith(
      marks: _addPoints(world.marks, kind.points),
      deeds: [...world.deeds, deed],
      npcs: npcs,
      seeds: [
        ...world.seeds,
        if (kind.seed case final trigger?)
          WorldSeed(
            id: 'seed_${world.seeds.length + 1}',
            deedId: deed.id,
            trigger: trigger,
            region: world.currentRegion,
            plantedScene: world.sceneCount,
            plantedWeek: world.weekKey,
          ),
      ],
    );
    if (!deed.isSecret) next = _spread(next, kind);
    return next;
  }

  static WorldNpc _suffered(WorldNpc target, WorldDeed deed) => target.copyWith(
        trust: target.trust + deed.kind.targetTrust,
        fear: target.fear + deed.kind.fear,
        knownDeedIds: [...target.knownDeedIds, deed.id],
      );

  /// Makes a secret deed public, and its target finds out if they had not.
  static WorldState revealDeed(WorldState world, String deedId) {
    final deed = world.deeds.where((d) => d.id == deedId).firstOrNull;
    if (deed == null) return world;
    final target = _living(world, deed.targetId);
    if (target != null && !target.knownDeedIds.contains(deed.id)) {
      world = world.copyWith(
        npcs: {...world.npcs, target.id: _suffered(target, deed)},
      );
    }
    if (!deed.isSecret) return world;
    return _spread(
      world.copyWith(
        deeds: [
          for (final d in world.deeds) d.id == deedId ? d.revealed() : d,
        ],
      ),
      deed.kind,
    );
  }

  /// Adds a person or updates what the story says about them.
  ///
  /// Trust and fear are never taken from the narrator: newcomers start from
  /// the hero's fame. The dead stay dead.
  static WorldState meetNpc(
    WorldState world, {
    required String id,
    required String name,
    NpcTemper temper = NpcTemper.kind,
    Faction? faction,
    String note = '',
  }) {
    if (id.isEmpty || name.isEmpty) return world;
    final known = world.npcs[id];
    if (known != null && !known.isAlive) return world;
    final WorldNpc npc;
    if (known != null) {
      npc = known.copyWith(
        faction: faction,
        region: world.currentRegion,
        lastNote: note.isEmpty ? null : note,
        lastSeenScene: world.sceneCount,
      );
    } else {
      final cruelty = math.max(0, -(world.fame[MarkAxis.blood] ?? 0));
      npc = WorldNpc(
        id: id,
        name: name,
        temper: temper,
        faction: faction,
        region: world.currentRegion,
        lastNote: note,
        lastSeenScene: world.sceneCount,
      ).copyWith(
        trust: _approval(temper.approves, world.fame) +
            (faction == null ? 0 : (world.reputation[faction] ?? 0) ~/ 2),
        fear: cruelty ~/ 2,
      );
    }
    return world.copyWith(npcs: {...world.npcs, id: npc});
  }

  /// Registers a promise or a debt with a living NPC.
  static WorldState addBond(
    WorldState world, {
    required String npcId,
    required BondKind kind,
    required String note,
  }) {
    final npc = _living(world, npcId);
    if (npc == null) return world;
    return world.copyWith(
      npcs: {
        ...world.npcs,
        npcId: npc.copyWith(bonds: [...npc.bonds, NpcBond(kind: kind, note: note)]),
      },
    );
  }

  /// Closes the open bond at [index]. Keeping or breaking a promise is a deed
  /// of its own (`keptPromise`, `brokePromise`).
  static WorldState settleBond(WorldState world, String npcId, int index) {
    final npc = world.npcs[npcId];
    if (npc == null || index < 0 || index >= npc.bonds.length) return world;
    final bonds = [...npc.bonds];
    bonds[index] =
        NpcBond(kind: bonds[index].kind, note: bonds[index].note, settled: true);
    return world.copyWith(npcs: {...world.npcs, npcId: npc.copyWith(bonds: bonds)});
  }

  /// Registers a permanent fact. The same text in the same place counts once.
  static WorldState addFact(WorldState world, String text, {WorldRegion? region}) {
    final clean = text.trim();
    final isKnown = world.facts.any(
      (f) => f.region == region && f.text.toLowerCase() == clean.toLowerCase(),
    );
    if (clean.isEmpty || isKnown) return world;
    return world.copyWith(
      facts: [
        ...world.facts,
        WorldFact(
          id: 'fact_${world.facts.length + 1}',
          text: clean,
          scene: world.sceneCount,
          region: region,
        ),
      ],
    );
  }

  /// Applies what the narrator said happened in the current scene.
  static WorldState applyProposal(
    WorldState world,
    WorldProposal proposal, {
    required DateTime now,
  }) {
    var next = world;
    for (final n in proposal.npcs) {
      // An opponent id is a kind of enemy, not a person.
      if (_isOpponent(n.id)) continue;
      // The cast is who the catalog says, whatever the narrator claims.
      final cast = CastMember.byId(n.id);
      next = meetNpc(
        next,
        id: n.id,
        name: n.name,
        temper: cast?.temper ?? n.temper,
        faction: cast == null ? n.faction : cast.faction,
        note: n.note,
      );
    }
    for (final d in proposal.deeds) {
      if (_isRepeated(next, d)) continue;
      next = recordDeed(
        next,
        kind: d.kind,
        now: now,
        targetId: d.targetId,
        witnessIds: d.witnessIds,
        targetUnaware: d.targetUnaware,
        note: d.note,
      );
    }
    for (final f in proposal.facts) {
      next = addFact(next, f.text, region: f.region);
    }
    // Settled first: the indexes refer to the bonds the narrator was shown.
    for (final b in proposal.settledBonds) {
      next = settleBond(next, b.npcId, b.index);
    }
    for (final b in proposal.bonds) {
      next = addBond(next, npcId: b.npcId, kind: b.kind, note: b.note);
    }
    return next;
  }

  static bool _isOpponent(String id) =>
      ArenaCatalog.byId(id) != null ||
      LegendaryBossCatalog.byId(id) != null ||
      DungeonMonsterCatalog.monsters.any((m) => m.id == id);

  static bool _isRepeated(WorldState world, ProposedDeed deed) =>
      deed.targetId != null &&
      world.deeds.any(
        (d) =>
            d.kind == deed.kind &&
            d.targetId == deed.targetId &&
            world.sceneCount - d.scene <= XpRules.worldDeedRepeatScenes,
      );

  static WorldNpc? _living(WorldState world, String? id) {
    final npc = world.npcs[id];
    return npc != null && npc.isAlive ? npc : null;
  }

  /// A known deed changes the hero's fame and standing with every faction.
  static WorldState _spread(WorldState world, DeedKind kind) => world.copyWith(
        fame: _addPoints(world.fame, kind.points),
        reputation: {
          for (final f in Faction.values)
            f: _clamp((world.reputation[f] ?? 0) + _approval(f.approves, kind.points)),
        },
      );

  /// Half the points on each axis, for or against, by what is valued.
  static int _approval(Map<MarkAxis, int> approves, Map<MarkAxis, int> points) {
    var sum = 0;
    for (final e in approves.entries) {
      sum += e.value * (points[e.key] ?? 0);
    }
    return sum ~/ 2;
  }

  static Map<MarkAxis, int> _addPoints(Map<MarkAxis, int> a, Map<MarkAxis, int> b) => {
        ...a,
        for (final e in b.entries) e.key: _clamp((a[e.key] ?? 0) + e.value),
      };

  static int _clamp(int v) => v.clamp(-XpRules.worldScaleMax, XpRules.worldScaleMax);

  // --- Consequences ----------------------------------------------------------

  /// Consequences that must come back in the current scene, oldest first.
  static List<WorldSeed> dueSeeds(WorldState world) {
    bool isDue(WorldSeed s) => switch (s.trigger) {
          SeedTrigger.scenes =>
            world.sceneCount - s.plantedScene >= XpRules.worldSeedSceneDelay,
          SeedTrigger.weekTurn => world.weekKey != s.plantedWeek,
          // Must have left and come back, so it never fires on the spot.
          SeedTrigger.returnToRegion => world.currentRegion == s.region &&
              world.regionEnteredScene > s.plantedScene,
        };
    return world.seeds
        .where((s) => !s.hasFired && isDue(s))
        .take(XpRules.worldMaxSeedsPerScene)
        .toList();
  }

  /// Marks a consequence as told. If its deed was a secret, the truth is out.
  static WorldState fireSeed(WorldState world, String seedId) {
    final seed =
        world.seeds.where((s) => s.id == seedId && !s.hasFired).firstOrNull;
    if (seed == null) return world;
    return revealDeed(
      world.copyWith(
        seeds: [for (final s in world.seeds) s.id == seedId ? s.fired() : s],
      ),
      seed.deedId,
    );
  }

  // --- Checks ----------------------------------------------------------------

  /// What a Mark of [grade] adds to the checks it helps, and takes from the
  /// ones it hinders.
  static ({int bonus, bool extraDie}) markWeight(int grade) => (
        bonus: switch (grade) {
          1 => XpRules.markMinorBonus,
          >= 3 => XpRules.markMajorBonus,
          _ => 0,
        },
        extraDie: grade >= 2,
      );

  /// How the hero's known Marks help or hinder [intent].
  static CheckModifier modifierFor(WorldState world, CheckIntent intent) {
    var bonus = 0;
    var edge = 0;
    for (final (:trait, :grade) in world.knownMarks) {
      final sign = trait.helps == intent ? 1 : (trait.hinders == intent ? -1 : 0);
      if (sign == 0 || intent == CheckIntent.other) continue;
      final weight = markWeight(grade);
      bonus += sign * weight.bonus;
      if (weight.extraDie) edge += sign;
    }
    return (
      bonus: bonus,
      mode: edge > 0
          ? RollMode.advantage
          : edge < 0
              ? RollMode.disadvantage
              : RollMode.normal,
    );
  }

  /// Resolves a check. [rolls] holds the dice already rolled (the interactive
  /// die); missing ones are rolled here.
  static StoryCheckResult resolveCheck({
    required CombatStats hero,
    required Attribute attribute,
    required int target,
    CheckModifier modifier = (bonus: 0, mode: RollMode.normal),
    List<int> rolls = const [],
    math.Random? random,
  }) {
    int die(int i) =>
        i < rolls.length ? rolls[i].clamp(1, 20) : CombatEngine.rollD20(random);
    var natural = die(0);
    int? discarded;
    if (modifier.mode != RollMode.normal) {
      final other = die(1);
      final keepOther = modifier.mode == RollMode.advantage
          ? other > natural
          : other < natural;
      discarded = keepOther ? natural : other;
      if (keepOther) natural = other;
    }

    final attributeModifier = hero.attackModifierFor(attribute);
    final total =
        natural + attributeModifier + hero.proficiencyBonus + modifier.bonus;
    final grade = switch (natural) {
      1 => CheckGrade.disaster,
      20 => CheckGrade.triumph,
      _ when total >= target => CheckGrade.success,
      _ when total >= target - XpRules.storyNearMissMargin =>
        CheckGrade.costlySuccess,
      _ => CheckGrade.failure,
    };
    return StoryCheckResult(
      natural: natural,
      discarded: discarded,
      attribute: attribute,
      attributeModifier: attributeModifier,
      proficiencyBonus: hero.proficiencyBonus,
      markBonus: modifier.bonus,
      target: target,
      grade: grade,
    );
  }

  // --- Wounds ----------------------------------------------------------------

  /// The hero falls: opens a wound on [attribute].
  ///
  /// The same attribute is never wounded twice: its healing starts over. With
  /// [XpRules.woundMaxActive] wounds open, a fall costs no further status.
  static WorldState wound(
    WorldState world, {
    required Attribute attribute,
    required String cause,
    required DateTime now,
  }) {
    final open =
        world.activeWounds.where((w) => w.attribute == attribute).firstOrNull;
    if (open == null && world.activeWounds.length >= XpRules.woundMaxActive) {
      return world;
    }
    final fresh = HeroWound(
      id: open?.id ?? 'wound_${world.wounds.length + 1}',
      attribute: attribute,
      takenAt: now,
      cause: cause,
    );
    return world.copyWith(
      wounds: open == null
          ? [...world.wounds, fresh]
          : [for (final w in world.wounds) w.id == open.id ? fresh : w],
    );
  }

  /// Attribute hurt by losing [fight]: the Scourge's own, or the one the hero
  /// was fighting with.
  static Attribute woundedBy(CombatEncounter fight) =>
      LegendaryBossCatalog.byId(fight.opponent.id)?.primaryAttribute ??
      fight.hero.primaryAttackAttribute;

  /// Heals every wound that had enough time or enough real activities.
  ///
  /// [activitiesSince] returns when each real activity of the attribute was
  /// done after the wound, in order.
  static WorldState healWounds(
    WorldState world, {
    required DateTime now,
    required List<DateTime> Function(HeroWound wound) activitiesSince,
  }) {
    var changed = false;
    HeroWound heal(HeroWound w) {
      if (w.isScar) return w;
      final done = activitiesSince(w);
      final trained = done.length >= XpRules.woundActivitiesToHeal
          ? done[XpRules.woundActivitiesToHeal - 1]
          : null;
      final rested = now.isBefore(w.healsBy) ? null : w.healsBy;
      final healedAt = switch ((trained, rested)) {
        (final a?, final b?) => a.isBefore(b) ? a : b,
        (final a, final b) => a ?? b,
      };
      if (healedAt == null) return w;
      changed = true;
      return HeroWound(
        id: w.id,
        attribute: w.attribute,
        takenAt: w.takenAt,
        cause: w.cause,
        healedAt: healedAt,
      );
    }

    final wounds = [for (final w in world.wounds) heal(w)];
    return changed ? world.copyWith(wounds: wounds) : world;
  }

  /// Scores to use in Story checks and fights. The real ones never change:
  /// they come from training (`xp_ledger`).
  static Map<Attribute, int> woundedScores(
    WorldState world,
    Map<Attribute, int> scores,
  ) =>
      {
        for (final e in scores.entries)
          e.key: world.activeWounds.any((w) => w.attribute == e.key)
              ? math.max(1, e.value - XpRules.woundAttributePenalty)
              : e.value,
      };
}
