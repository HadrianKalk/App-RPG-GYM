import 'package:app/core/game/legendary_bosses.dart';
import 'package:app/core/game/weekly_progress.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_furnaces.dart';
import 'package:app/core/game/world/world_map.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/world/world_travel.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:app/features/story/presentation/map/realm_map_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fallen = 'boss_gonnir'; // Its Furnace stands at the Gate.

  group('map', () {
    test('is coherent, connected and fully drawn', () {
      expect(WorldMap.allFurnaces.toSet(), {for (final b in LegendaryBossCatalog.bosses) b.id});
      final reached = {WorldRegion.obsidianGate};
      for (var i = 0; i < WorldRegion.values.length; i++) {
        for (final p in WorldMap.paths) {
          // Without counting on the passes that may never open.
          if (p.kind != PathKind.closed && (reached.contains(p.a) || reached.contains(p.b))) {
            reached.addAll([p.a, p.b]);
          }
        }
      }
      expect(reached, {...WorldRegion.values}..remove(WorldRegion.sovereignAltar));
      for (final p in WorldMap.paths) {
        expect(p.scenes, inInclusiveRange(1, 3));
        expect(p.keeper != null, p.kind == PathKind.closed);
        expect(RealmMapLayout.hasRoad(p), isTrue, reason: '${p.a.name}-${p.b.name}');
      }
      for (final r in WorldRegion.values) {
        expect(RealmMapLayout.places, contains(r));
        expect(WorldMap.furnaces[r]?.length ?? 0, r.isTown ? 0 : 3);
      }
    });

    test('nobody gets stuck where a story begins', () {
      for (final town in WorldRegion.towns) {
        final w = TravelRules.startAt(const WorldState(), town);
        expect(w.known, isNot(contains(WorldRegion.sovereignAltar)));
        expect(TravelRules.exits(w), isNotEmpty, reason: town.name);
      }
    });

    test('hidden trails are shown to whoever stays', () {
      var w = TravelRules.startAt(const WorldState(), WorldRegion.lastKindling);
      expect(TravelRules.canTravel(w, WorldRegion.highCrest), isFalse);
      for (var i = 0; i < XpRules.trailRevealScenes; i++) {
        w = WorldEngine.beginScene(w);
      }
      expect(TravelRules.canTravel(w, WorldRegion.highCrest), isTrue);
    });

    test('the pass to the Altar opens for who the keeper trusts, both ways down', () {
      var w = TravelRules.discover(
        TravelRules.startAt(const WorldState(), WorldRegion.brokenQuill),
        [WorldRegion.sovereignAltar],
      );
      expect(TravelRules.setOff(w, WorldRegion.sovereignAltar).trip, isNull);
      w = w.copyWith(reputation: {Faction.ironCrown: XpRules.factionUsefulReputation});
      expect(TravelRules.setOff(w, WorldRegion.sovereignAltar).trip!.scenesLeft, 2);
      w = TravelRules.place(w.copyWith(reputation: const {}), WorldRegion.sovereignAltar);
      expect(TravelRules.exits(w), isNotEmpty);
    });

    test('a campaign older than the map keeps what it had seen', () {
      final old = WorldEngine.meetNpc(
        WorldEngine.beginScene(const WorldState(), region: WorldRegion.sunkenCrypt),
        id: 'edda',
        name: 'Edda',
      );
      final records = [
        for (final MapEntry(:key, :value) in old.toRecords().entries)
          (key.kind, {...value}..remove('known')),
      ];
      final loaded = WorldState.fromRecords(records);
      expect(loaded.known, containsAll([WorldRegion.sunkenCrypt, WorldRegion.sunkenBell]));
      expect(TravelRules.exits(loaded), isNotEmpty);
    });
  });

  group('furnaces', () {
    final monday = DateTime(2026, 11, 16);
    final lighting = DateTime(2026, 11, 18, 20);
    DateTime week(int n) => WeekCalendar.addWeeks(monday, n);

    WorldState beaten([String id = fallen]) => WorldEngine.resolveScourgeFight(
          WorldEngine.meetNpc(const WorldState(), id: 'mira', name: 'Mira'),
          bossId: id,
          won: true,
        );
    WorldState lit() =>
        FurnaceRules.decide(beaten(), fallen, FurnaceFate.ownEmber, now: lighting);
    WorldState judge(WorldState w, int atWeek, Map<int, int> days) => FurnaceRules.settleWeeks(
          w,
          now: week(atWeek),
          goal: 3,
          trainingDaysByWeek: {for (final e in days.entries) week(e.key): e.value},
        );

    test('three burn at first, and a beaten Scourge leaves a choice', () {
      expect(FurnaceRules.litCount(const WorldState()), 3);
      expect(beaten().pendingFurnaces, [fallen]);
      // Beating it again before deciding does not ask twice.
      expect(
        WorldEngine.resolveScourgeFight(beaten(), bossId: fallen, won: true).pendingFurnaces,
        hasLength(1),
      );
      expect(
        FurnaceRules.decide(const WorldState(), fallen, FurnaceFate.dark, now: lighting).furnaces,
        isEmpty,
      );
    });

    test('each choice has its own price', () {
      final own = lit();
      expect(FurnaceRules.healthFactor(own), closeTo(.95, 1e-9));
      expect(own.npcs['mira']!.trust, XpRules.furnaceLitTrust);

      final dark = FurnaceRules.decide(beaten(), fallen, FurnaceFate.dark, now: lighting);
      expect(dark.region(WorldRegion.obsidianGate).status, RegionStatus.tense);
      expect(dark.npcs['mira']!.trust, -XpRules.furnaceDarkTrust);
      expect(dark.reputation[Faction.muteVigil], isPositive);

      WorldState give(Faction f) =>
          FurnaceRules.decide(beaten(), fallen, FurnaceFate.given, keeper: f, now: lighting);
      expect(give(Faction.ironCrown).furnace(fallen).isLit, isTrue);
      expect(give(Faction.ashen).reputation[Faction.ironCrown], isNegative);
      expect(give(Faction.muteVigil).furnace(fallen).isLit, isFalse);
    });

    test('a hero keeps three at most, and can let go of one', () {
      var w = const WorldState();
      final ids = WorldMap.allFurnaces.take(4).toList();
      for (final id in ids) {
        w = FurnaceRules.offer(w, id);
        w = FurnaceRules.decide(w, id, FurnaceFate.ownEmber, now: lighting);
      }
      expect(FurnaceRules.ownFurnaces(w), ids.take(3));
      expect(w.pendingFurnaces, [ids.last]);
      w = FurnaceRules.decide(w, ids.first, FurnaceFate.dark, now: lighting);
      w = FurnaceRules.decide(w, ids.last, FurnaceFate.ownEmber, now: lighting);
      expect(FurnaceRules.ownFurnaces(w), ids.skip(1));
    });

    test('two weeks in a row below the goal put it out', () {
      // The week of the lighting and the current one are never judged.
      expect(judge(lit(), 1, {}).furnace(fallen).isWeak, isFalse);
      final weak = judge(lit(), 2, {1: 2});
      expect(weak.furnace(fallen).isWeak, isTrue);
      expect(judge(weak, 3, {1: 2, 2: 3}).furnace(fallen).isWeak, isFalse);

      final out = judge(weak, 3, {1: 2});
      expect(out.furnace(fallen).fate, FurnaceFate.burnedOut);
      expect(out.burnedNews, [fallen]);
      expect(out.npcs['mira']!.trust, isNegative);
      expect(FurnaceRules.healthFactor(out), 1);
      // Judged once, whether or not the player opens the app every week.
      expect(judge(lit(), 3, {1: 2}).toRecords(), out.toRecords());
      expect(judge(out, 9, {}).toRecords(), out.toRecords());
    });

    test('a pause freezes the Furnaces, without forgiving what came before', () {
      final weak = judge(lit(), 2, {});
      final paused = FurnaceRules.pause(weak, week(2));
      expect(judge(paused, 8, {}).furnace(fallen).isOwn, isTrue);
      final back = FurnaceRules.resume(judge(paused, 8, {}), week(8));
      // The week of the return does not count either.
      expect(judge(back, 9, {}).furnace(fallen).missedWeeks, 1);
      expect(judge(back, 10, {}).furnace(fallen).fate, FurnaceFate.burnedOut);
    });

    test('everything survives being saved', () {
      final w = TravelRules.setOff(
        FurnaceRules.pause(FurnaceRules.offer(lit(), 'boss_vadric'), lighting).copyWith(
          known: WorldRegion.values.toSet(),
        ),
        WorldRegion.lastKindling,
      );
      expect(w.trip, isNotNull);
      final loaded = WorldState.fromRecords([
        for (final MapEntry(:key, :value) in w.toRecords().entries) (key.kind, value),
      ]);
      expect(loaded.toRecords(), w.toRecords());
      expect(loaded.furnace(fallen).nextWeek, w.furnace(fallen).nextWeek);
    });
  });
}
