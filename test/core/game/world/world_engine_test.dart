import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/legendary_bosses.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 23, 12);
  final bosses = LegendaryBossCatalog.bosses;

  StoryArcState week(int n, {int boss = 0}) => StoryArcState(
        weekKey: '2026-W${40 + n}',
        weeklyBossId: bosses[boss].id,
        weaknessStacks: 0,
      );

  /// World with a gentle innkeeper and a ruthless recruiter.
  WorldState village() {
    var w = WorldEngine.beginScene(WorldEngine.syncWeek(const WorldState(), week(0)));
    w = WorldEngine.meetNpc(w, id: 'thief', name: 'Thief');
    w = WorldEngine.meetNpc(w, id: 'innkeeper', name: 'Innkeeper');
    return WorldEngine.meetNpc(
      w,
      id: 'recruiter',
      name: 'Recruiter',
      temper: NpcTemper.ruthless,
      faction: Faction.ironCrown,
    );
  }

  WorldState repeat(WorldState w, DeedKind kind, int times, {List<String> seenBy = const []}) {
    for (var i = 0; i < times; i++) {
      w = WorldEngine.recordDeed(w, kind: kind, now: now, witnessIds: seenBy);
    }
    return w;
  }

  group('deeds and Marks', () {
    test('a witnessed cruelty earns the Mark, scares people and splits opinions', () {
      final w = WorldEngine.recordDeed(
        village(),
        kind: DeedKind.maimed,
        now: now,
        targetId: 'thief',
        witnessIds: ['innkeeper', 'recruiter'],
      );

      expect(w.earnedMarks, [(trait: MarkTrait.cruel, grade: 1)]);
      expect(w.knownMarks, w.earnedMarks);
      expect(w.npcs['thief']!.disposition, NpcDisposition.hostile);
      expect(w.npcs['innkeeper']!.trust, isNegative);
      expect(w.npcs['innkeeper']!.fear, isPositive);
      expect(w.npcs['recruiter']!.trust, isPositive);
      expect(w.reputation[Faction.saltHouse], isPositive);
      expect(w.reputation[Faction.ashen], isNegative);
    });

    test('only opposite deeds undo a Mark, and scores never leave the scale', () {
      var w = repeat(village(), DeedKind.tortured, 10, seenBy: ['innkeeper']);
      expect(w.marks[MarkAxis.blood], -XpRules.worldScaleMax);
      expect(w.earnedMarks.first, (trait: MarkTrait.cruel, grade: 3));

      w = repeat(w, DeedKind.sparedEnemy, 5, seenBy: ['innkeeper']);
      expect(w.earnedMarks.where((m) => m.trait == MarkTrait.cruel), isEmpty);
    });

    test('a deed nobody survived to tell is a secret until revealed', () {
      final w = WorldEngine.recordDeed(
        village(),
        kind: DeedKind.killedSurrendered,
        now: now,
        targetId: 'thief',
      );
      expect(w.deeds.single.isSecret, isTrue);
      expect(w.earnedMarks, isNotEmpty);
      expect(w.knownMarks, isEmpty);
      expect(w.reputation, isEmpty);

      final known = WorldEngine.revealDeed(w, w.deeds.single.id);
      expect(known.knownMarks, w.earnedMarks);
      // Revealing twice does not count twice.
      expect(WorldEngine.revealDeed(known, w.deeds.single.id).fame, known.fame);
    });

    test('death is permanent and the dead see nothing', () {
      var w = WorldEngine.recordDeed(
        village(),
        kind: DeedKind.killedInnocent,
        now: now,
        targetId: 'innkeeper',
      );
      expect(w.npcs['innkeeper']!.isAlive, isFalse);

      w = WorldEngine.meetNpc(w, id: 'innkeeper', name: 'Innkeeper', note: 'back!');
      expect(w.npcs['innkeeper']!.isAlive, isFalse);
      expect(w.npcs['innkeeper']!.lastNote, isEmpty);

      w = WorldEngine.recordDeed(w, kind: DeedKind.stole, now: now, witnessIds: ['innkeeper']);
      expect(w.deeds.last.isSecret, isTrue);
      expect(WorldEngine.addBond(w, npcId: 'innkeeper', kind: BondKind.heroOwes, note: 'x').npcs, w.npcs);
    });

    test('newcomers judge the hero by fame, each in their own way', () {
      var w = repeat(village(), DeedKind.tortured, 2, seenBy: ['innkeeper']);
      w = WorldEngine.meetNpc(w, id: 'healer', name: 'Healer');
      w = WorldEngine.meetNpc(w, id: 'thug', name: 'Thug', temper: NpcTemper.ruthless);
      expect(w.npcs['healer']!.trust, isNegative);
      expect(w.npcs['healer']!.fear, isPositive);
      expect(w.npcs['thug']!.trust, isPositive);
    });

    test('names outside the catalog are ignored', () {
      expect(DeedKind.tryParse('blewUpTheMoon'), isNull);
      expect(DeedKind.tryParse(' maimed '), DeedKind.maimed);
      expect(Faction.tryParse(null), isNull);
    });

    test('the catalog is coherent', () {
      for (final d in DeedKind.values) {
        expect(d.traits, isNotEmpty, reason: d.name);
        expect(d.traits.map((t) => t.axis).toSet(), hasLength(d.traits.length), reason: d.name);
        if (d.severity == DeedSeverity.grave) expect(d.seed, isNotNull, reason: d.name);
      }
      for (final axis in MarkAxis.values) {
        expect(MarkTrait.of(axis, positive: true).sign, 1);
        expect(MarkTrait.of(axis, positive: false).sign, -1);
      }
      for (final region in WorldRegion.values) {
        expect(
          bosses.where((b) => WorldRegion.forBoss(b.id) == region),
          hasLength(region.isTown ? 0 : 3),
        );
      }
    });
  });

  group('facts and bonds', () {
    test('facts are permanent and not repeated', () {
      var w = WorldEngine.addFact(village(), 'The bridge fell', region: WorldRegion.slagBridge);
      w = WorldEngine.addFact(w, ' the BRIDGE fell ', region: WorldRegion.slagBridge);
      w = WorldEngine.addFact(w, '  ');
      expect(w.facts, hasLength(1));
    });

    test('a debt is registered and settled', () {
      var w = WorldEngine.addBond(village(), npcId: 'thief', kind: BondKind.npcOwes, note: 'his life');
      expect(w.npcs['thief']!.bonds.single.settled, isFalse);
      w = WorldEngine.settleBond(w, 'thief', 0);
      expect(w.npcs['thief']!.bonds.single.settled, isTrue);
      expect(WorldEngine.settleBond(w, 'thief', 7), same(w));
    });
  });

  group('consequences', () {
    test('"some scenes later" comes back once, and reveals the secret', () {
      var w = WorldEngine.recordDeed(village(), kind: DeedKind.killedSurrendered, now: now, targetId: 'thief');
      for (var i = 0; i < XpRules.worldSeedSceneDelay - 1; i++) {
        w = WorldEngine.beginScene(w);
      }
      expect(WorldEngine.dueSeeds(w), isEmpty);
      w = WorldEngine.beginScene(w);
      final seed = WorldEngine.dueSeeds(w).single;
      w = WorldEngine.fireSeed(w, seed.id);
      expect(WorldEngine.dueSeeds(w), isEmpty);
      expect(w.deeds.single.isSecret, isFalse);
    });

    test('"on return" needs leaving and coming back', () {
      var w = WorldEngine.recordDeed(village(), kind: DeedKind.abandonedFight, now: now);
      w = WorldEngine.beginScene(w);
      expect(WorldEngine.dueSeeds(w), isEmpty);
      w = WorldEngine.beginScene(w, region: WorldRegion.ashenCamp);
      expect(WorldEngine.dueSeeds(w), isEmpty);
      w = WorldEngine.beginScene(w, region: WorldRegion.obsidianGate);
      expect(WorldEngine.dueSeeds(w), hasLength(1));
    });

    test('"week turn" waits for the next week, and few return per scene', () {
      var w = repeat(village(), DeedKind.betrayedAlly, 4);
      expect(WorldEngine.dueSeeds(w), isEmpty);
      w = WorldEngine.syncWeek(w, week(1));
      expect(
        WorldEngine.dueSeeds(w).map((s) => s.id),
        [for (var i = 1; i <= XpRules.worldMaxSeedsPerScene; i++) 'seed_$i'],
      );
    });
  });

  group('regions and weeks', () {
    final boss = bosses.first.id;
    final region = WorldRegion.forBoss(boss);
    final start = WorldEngine.syncWeek(const WorldState(), week(0));

    test('winning frees, losing makes it fall, and it can be retaken', () {
      expect(WorldEngine.resolveScourgeFight(start, bossId: boss, won: true).region(region).status, RegionStatus.safe);

      var w = WorldEngine.resolveScourgeFight(start, bossId: boss, won: false);
      expect(w.region(region).status, RegionStatus.fallen);
      expect(w.region(region).scourgeId, boss);
      // Losing again to the same one does not make it worse.
      w = WorldEngine.resolveScourgeFight(w, bossId: boss, won: false);
      expect(w.region(region).status, RegionStatus.fallen);

      w = WorldEngine.resolveScourgeFight(w, bossId: boss, won: true);
      expect(w.region(region).status, RegionStatus.safe);
      expect(w.region(region).holder, region.initialHolder);
    });

    test('a second Scourge ruins it, and beating the wrong one frees nothing', () {
      final other = bosses.lastWhere((b) => WorldRegion.forBoss(b.id) == region).id;
      var w = WorldEngine.resolveScourgeFight(start, bossId: boss, won: false);
      expect(WorldEngine.resolveScourgeFight(w, bossId: other, won: true).region(region).scourgeId, boss);

      w = WorldEngine.resolveScourgeFight(w, bossId: other, won: false);
      expect(w.region(region).status, RegionStatus.ruined);
      w = WorldEngine.resolveScourgeFight(w, bossId: other, won: true);
      expect(w.region(region).status, RegionStatus.ruined);
      expect(w.region(region).scourgeId, isNull);
    });

    test('a week without playing only leaves the region tense', () {
      final idle = WorldEngine.syncWeek(start, week(5, boss: 1));
      expect(idle.region(region).status, RegionStatus.tense);
      expect(idle.regions, hasLength(1));

      final fought = WorldEngine.syncWeek(
        WorldEngine.resolveScourgeFight(start, bossId: boss, won: true),
        week(1, boss: 1),
      );
      expect(fought.region(region).status, RegionStatus.safe);
      expect(fought.foughtWeekBoss, isFalse);
      expect(WorldEngine.syncWeek(fought, week(1, boss: 1)), same(fought));
    });
  });

  group('checks', () {
    final hero = CombatStats.fromHero(
      level: 1,
      characterClass: CharacterClass.paladin,
      attributeScores: {for (final a in Attribute.values) a: 10},
    );
    CheckGrade grade(int die) => WorldEngine.resolveCheck(
          hero: hero,
          attribute: Attribute.charisma,
          target: 15,
          rolls: [die],
        ).grade;

    test('five grades', () {
      // +2 proficiency against 15.
      expect(grade(1), CheckGrade.disaster);
      expect(grade(9), CheckGrade.failure);
      expect(grade(10), CheckGrade.costlySuccess);
      expect(grade(12), CheckGrade.costlySuccess);
      expect(grade(13), CheckGrade.success);
      expect(grade(20), CheckGrade.triumph);
      expect(CheckGrade.costlySuccess.isSuccess, isTrue);
      expect(CheckGrade.failure.isSuccess, isFalse);
    });

    test('advantage keeps the best die, disadvantage the worst', () {
      StoryCheckResult roll(RollMode mode) => WorldEngine.resolveCheck(
            hero: hero,
            attribute: Attribute.charisma,
            target: 15,
            modifier: (bonus: 0, mode: mode),
            rolls: [4, 17],
          );
      expect(roll(RollMode.advantage).natural, 17);
      expect(roll(RollMode.advantage).discarded, 4);
      expect(roll(RollMode.disadvantage).natural, 4);
      expect(roll(RollMode.normal).discarded, isNull);
    });

    test('a feared hero intimidates better and persuades worse', () {
      final slightly = repeat(village(), DeedKind.maimed, 1, seenBy: ['innkeeper']);
      expect(WorldEngine.modifierFor(slightly, CheckIntent.intimidate), (bonus: 1, mode: RollMode.normal));
      expect(WorldEngine.modifierFor(slightly, CheckIntent.persuade), (bonus: -1, mode: RollMode.normal));

      final infamous = repeat(village(), DeedKind.tortured, 3, seenBy: ['innkeeper']);
      expect(WorldEngine.modifierFor(infamous, CheckIntent.intimidate), (bonus: 2, mode: RollMode.advantage));
      expect(WorldEngine.modifierFor(infamous, CheckIntent.persuade), (bonus: -2, mode: RollMode.disadvantage));
      expect(WorldEngine.modifierFor(infamous, CheckIntent.other), (bonus: 0, mode: RollMode.normal));

      // A secret does not change how people react.
      final hidden = repeat(village(), DeedKind.tortured, 3);
      expect(WorldEngine.modifierFor(hidden, CheckIntent.intimidate), (bonus: 0, mode: RollMode.normal));
    });
  });

  group('wounds', () {
    WorldState hurt(WorldState w, Attribute a, [DateTime? at]) =>
        WorldEngine.wound(w, attribute: a, cause: bosses.first.id, now: at ?? now);
    WorldState heal(WorldState w, DateTime at, [List<DateTime> done = const []]) =>
        WorldEngine.healWounds(w, now: at, activitiesSince: (_) => done);

    test('lowers only the wounded attribute, never the real score', () {
      final scores = {Attribute.strength: 16, Attribute.wisdom: 12};
      final w = hurt(const WorldState(), Attribute.strength);
      expect(WorldEngine.woundedScores(w, scores), {Attribute.strength: 14, Attribute.wisdom: 12});
      expect(scores[Attribute.strength], 16);
    });

    test('heals with three real activities or seven days, and leaves a scar', () {
      final w = hurt(const WorldState(), Attribute.strength);
      final days = [for (var i = 1; i <= 3; i++) now.add(Duration(days: i))];

      expect(heal(w, days.last, days.take(2).toList()), same(w));
      final trained = heal(w, days.last, days);
      expect(trained.activeWounds, isEmpty);
      expect(trained.scars.single.healedAt, days.last);

      expect(heal(w, now.add(const Duration(days: 6, hours: 23))).scars, isEmpty);
      final rested = heal(w, now.add(const Duration(days: 30)));
      expect(rested.scars.single.healedAt, now.add(const Duration(days: 7)));
    });

    test('at most three, and the same attribute restarts instead of stacking', () {
      var w = const WorldState();
      for (final a in Attribute.values) {
        w = hurt(w, a);
      }
      expect(w.activeWounds, hasLength(XpRules.woundMaxActive));

      final later = now.add(const Duration(days: 5));
      final again = hurt(w, w.activeWounds.first.attribute, later);
      expect(again.activeWounds, hasLength(XpRules.woundMaxActive));
      expect(again.activeWounds.first.takenAt, later);
    });
  });

  test('faction standing follows the reputation limits', () {
    expect(
      [-50, -49, -15, -14, 14, 15, 49, 50].map(FactionStanding.of),
      const [
        FactionStanding.hunted,
        FactionStanding.resented,
        FactionStanding.resented,
        FactionStanding.unknown,
        FactionStanding.unknown,
        FactionStanding.useful,
        FactionStanding.useful,
        FactionStanding.trusted,
      ],
    );
  });

  test('a region is threatened only until the Scourge is faced', () {
    const world = WorldState(weekBossId: 'boss_x');
    expect(const WorldState().threatenedRegion, isNull);
    expect(world.threatenedRegion, WorldRegion.forBoss('boss_x'));
    expect(world.copyWith(foughtWeekBoss: true).threatenedRegion, isNull);
  });
}
