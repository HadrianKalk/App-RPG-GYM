import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/legendary_bosses.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/world/campaign/campaign_rules.dart';
import 'package:app/core/game/world/campaign/campaign_state.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_furnaces.dart';
import 'package:app/core/game/world/world_map.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/heroes.dart';

const brannoc = 'boss_gonnir';
const morgrave = 'boss_vadric';
const ferrhold = 'boss_reinor';
const ludrigo = 'boss_kaibaron';

void main() {
  final monday = DateTime(2026, 12, 21, 10);
  DateTime day(int n) => DateTime(2026, 12, 21 + n);

  /// The hero at [at], with [done] already found out about the bosses.
  WorldState world({
    WorldRegion at = WorldRegion.obsidianGate,
    Set<String> done = const {},
    String? target,
    int points = 3,
    Relic? relic,
  }) =>
      WorldState(
        currentRegion: at,
        sceneCount: 20,
        campaign: CampaignState(
          target: target,
          goal: 3,
          done: done,
          heard: {for (final b in CampaignCatalog.bosses) b.id, 'siegeBoar'},
          lastRumorScene: 20,
          preparation: {?target: points},
          relics: {?relic},
          carried: relic,
        ),
      );

  /// Fewest scenes on the road between two places, counting every trail.
  int? scenesBetween(WorldRegion from, WorldRegion to) {
    final best = {from: 0};
    final queue = [from];
    while (queue.isNotEmpty) {
      final here = queue.removeAt(0);
      for (final p in WorldMap.pathsFrom(here)) {
        final cost = best[here]! + p.scenes;
        if (cost < (best[p.other(here)] ?? 999)) {
          best[p.other(here)] = cost;
          queue.add(p.other(here));
        }
      }
    }
    return best[to];
  }

  group('catalog', () {
    test('covers every boss once', () {
      expect(
        [for (final b in CampaignCatalog.bosses) b.id]..sort(),
        [for (final b in LegendaryBossCatalog.bosses) b.id]..sort(),
      );
      for (final b in CampaignCatalog.bosses) {
        expect(b.stars, inInclusiveRange(1, 5));
        if (b.stars == 1) expect(b.lock, isNull, reason: '${b.id}: the easy ones have no lock');
      }
    });

    test('what a boss demands is within reach before them', () {
      for (final beast in LegendaryBeast.values) {
        final boss = CampaignCatalog.boss(beast.bossId)!;
        final place = WorldMap.regionOf(boss.id);
        expect(boss.lock, isNotNull, reason: beast.name);
        expect(beast.stars, lessThanOrEqualTo(boss.stars), reason: beast.name);
        expect(beast.home, isNot(place), reason: beast.name);
        expect(
          scenesBetween(beast.home, place),
          lessThanOrEqualTo(boss.stars == 5 ? XpRules.beastMaxScenesTop : XpRules.beastMaxScenes),
          reason: beast.name,
        );
        expect(beast.relic.beast, beast);
      }
      final locked = [for (final b in CampaignCatalog.bosses) if (b.lock != null) b.id];
      expect({for (final b in LegendaryBeast.values) b.bossId}, locked.toSet());
    });

    test('every lead mentioned exists and every person is in the cast', () {
      final ids = [for (final l in CampaignCatalog.leads) l.id];
      expect(ids.toSet(), hasLength(ids.length));
      for (final l in CampaignCatalog.leads) {
        expect(ids, containsAll([...l.needs, ...l.needsAny, ...l.closedBy]), reason: l.id);
        expect((l.bossId == null) != (l.beast == null), isTrue, reason: l.id);
        if (l.person case final person?) {
          expect(CastMember.byId(CastMember.idOf(person)), isNotNull, reason: l.id);
        }
      }
      for (final b in CampaignCatalog.bosses) {
        final c = b.chapter;
        if (c == null) continue;
        expect(c.study.keys.toSet(), Discovery.values.toSet(), reason: b.id);
        expect(ids, containsAll({
          for (final s in c.study.values) ...s,
          for (final k in c.keys) ...k.leads,
          ...c.contracts, ...c.tableHelp, ...c.clueLeads,
          ?c.allyLead, ?c.diceLead, ?c.reunionLead, ?c.bookLead, //
        }));
        // Two ways to every key: by people and by hunting.
        if (b.lock != null) {
          expect(c.keys, isNotEmpty);
          expect(LegendaryBeast.values.any((x) => x.bossId == b.id && x.isWritten), isTrue);
        }
      }
    });
  });

  group('preparation', () {
    WorldState train(WorldState w, List<int> days, {int goal = 3, int today = 6, Set<Attribute> trained = const {}}) =>
        CampaignRules.earnPreparation(
          w,
          goal: goal,
          trainingDays: [for (final d in days) day(d)],
          now: day(today).add(const Duration(hours: 20)),
          trained: trained,
        );

    test('one point per training day, up to the goal, from the day of the choice', () {
      var w = CampaignRules.chooseTarget(const WorldState(), brannoc, now: monday);
      w = train(w, [-3, -1, 0], today: 0);
      expect(CampaignRules.preparationOf(w, brannoc), 1);
      // The same day never counts twice.
      expect(train(w, [-3, -1, 0], today: 0), same(w));

      w = train(w, [0, 2, 3, 4, 5]);
      expect(CampaignRules.preparationOf(w, brannoc), 3);
      expect(CampaignRules.isPrepared(w, brannoc), isTrue);
      // Resting takes nothing away.
      expect(CampaignRules.preparationOf(train(w, [], today: 60), brannoc), 3);
    });

    test('changing target keeps the points of the other', () {
      var w = CampaignRules.chooseTarget(const WorldState(), brannoc, now: monday);
      w = train(w, [0, 1], today: 1);
      w = CampaignRules.chooseTarget(w, morgrave, now: day(1));
      w = train(w, [0, 1, 2], today: 2);
      expect(CampaignRules.preparationOf(w, brannoc), 2);
      expect(CampaignRules.preparationOf(w, morgrave), 1);
    });

    test('days without a target are not saved for later', () {
      var w = CampaignRules.chooseTarget(const WorldState(), brannoc, now: monday);
      w = train(w, [0], today: 0);
      w = w.copyWith(campaign: w.campaign.copyWith(target: () => null));
      w = CampaignRules.chooseTarget(w, morgrave, now: day(5));
      expect(CampaignRules.preparationOf(train(w, [0, 1, 2, 3]), morgrave), 0);
    });

    test('training the main attribute of the boss is an advantage', () {
      final hero = _hero;
      var w = CampaignRules.chooseTarget(const WorldState(), brannoc, now: monday);
      expect(CampaignRules.startFight(w, brannoc, hero).heroBuffTurns, 0);
      w = train(w, [0], trained: {Attribute.strength});
      expect(CampaignRules.startFight(w, brannoc, hero).heroBuffTurns, XpRules.trainedEdgeTurns);
    });

    test('a boss without a written story cannot be spent', () {
      const w = WorldState();
      expect(CampaignRules.chooseTarget(w, 'boss_vegor', now: monday), same(w));
      expect(CampaignRules.canBeFaced(w, 'boss_vegor'), isFalse);
    });
  });

  group('study', () {
    WorldState follow(WorldState w, String id, {CheckGrade grade = CheckGrade.success}) =>
        CampaignRules.resolveLead(w, CampaignCatalog.lead(id)!, grade, now: monday, personName: 'X');
    List<String> open(WorldState w) => [for (final l in CampaignRules.openLeads(w)) l.id];

    test('one version is a rumour, two that match are the truth', () {
      var w = follow(world(target: brannoc), 'gonnirDago');
      expect(CampaignRules.study(w, brannoc, Discovery.blow), StudyStatus.rumor);
      w = follow(w, 'gonnirCanteen');
      expect(CampaignRules.study(w, brannoc, Discovery.blow), StudyStatus.known);
    });

    test('leads belong to a place and may need another one first', () {
      final w = world(at: WorldRegion.crookedWatch, target: brannoc);
      expect(open(w), containsAll(['gonnirCanteen', 'gonnirSmugglers']));
      expect(open(w), isNot(contains('gonnirIria')));
      expect(open(w), isNot(contains('gonnirDago')));
      expect(open(follow(w, 'gonnirCanteen')), contains('gonnirIria'));
    });

    test('failing closes a lead for a while, never for good', () {
      final w = world(at: WorldRegion.crookedWatch, target: brannoc);
      final failed = follow(w, 'gonnirCanteen', grade: CheckGrade.failure);
      expect(open(failed), isNot(contains('gonnirCanteen')));
      expect(
        open(failed.copyWith(sceneCount: w.sceneCount + XpRules.leadRetryScenes)),
        contains('gonnirCanteen'),
      );
    });

    test('the target comes first, and whoever knows insists', () {
      var w = world(target: morgrave);
      final offered = CampaignRules.offeredLeads(w);
      expect(offered.take(XpRules.leadsAboutTarget).every((l) => l.bossId == morgrave), isTrue);
      expect(offered, hasLength(XpRules.leadsAboutTarget + XpRules.leadsAboutOthers));

      final noemia = CampaignCatalog.lead('vadricNoemia')!;
      expect(CampaignRules.isInsisting(w, noemia), isFalse);
      for (var i = 0; i < XpRules.leadStrongerSign; i++) {
        w = CampaignRules.recordOffers(w, [noemia]);
      }
      expect(CampaignRules.isInsisting(w, noemia), isTrue);
    });

    test('sparing one boss makes the next one easier', () {
      final list = CampaignCatalog.lead('reinorList')!;
      final before = CampaignRules.difficultyOf(world(), list);
      WorldState after(BossDestiny d) => world().copyWith(
            campaign: CampaignState(destinies: {brannoc: d}),
          );
      expect(CampaignRules.difficultyOf(after(BossDestiny.allied), list).index, lessThan(before.index));
      expect(CampaignRules.difficultyOf(after(BossDestiny.dead), list), before);
    });

    test('the dead cannot tell anything', () {
      var w = follow(world(at: WorldRegion.slagBridge, target: ludrigo), 'kaibaronOlavo');
      expect(open(w), contains('kaibaronDice'));
      w = WorldEngine.recordDeed(w, kind: DeedKind.killedInnocent, now: monday, targetId: 'olavo');
      expect(open(w), isNot(contains('kaibaronDice')));
    });
  });

  group('locks', () {
    test('Ferrhold opens to two neighbours, to a tusk or to cruelty', () {
      expect(CampaignRules.hasKey(world(), ferrhold), isFalse);
      expect(CampaignRules.hasKey(world(done: {'reinorJonas'}), ferrhold), isFalse);
      expect(CampaignRules.hasKey(world(done: {'reinorJonas', 'reinorAmparo'}), ferrhold), isTrue);
      expect(CampaignRules.hasKey(world(done: {'reinorThreat'}), ferrhold), isTrue);
      expect(CampaignRules.hasKey(world(done: {'boarTell'}), ferrhold), isTrue);
      expect(CampaignRules.hasKey(world(relic: Relic.siegeTusk), ferrhold), isTrue);
      expect(CampaignRules.hasKey(world(relic: Relic.siegeTusk), 'boss_satorion'), isFalse);
    });

    test('threatening the neighbours costs the ally', () {
      final w = world(done: {'reinorMirela', 'reinorPact'});
      expect(CampaignRules.allyAgainst(w, ferrhold), StoryAlly.mirela);
      expect(CampaignRules.allyAgainst(world(done: {'reinorPact', 'reinorThreat'}), ferrhold), isNull);
    });

    test('the boar gives its tusk whether it is killed or helped', () {
      final hunted = CampaignRules.beastFell(world(), LegendaryBeast.siegeBoar);
      final helped = CampaignRules.resolveLead(
        world(at: WorldRegion.crookedWatch, done: {'boarTrail'}),
        CampaignCatalog.lead('boarWater')!,
        CheckGrade.success,
        now: monday,
      );
      for (final w in [hunted, helped]) {
        expect(w.campaign.carried, Relic.siegeTusk);
        expect(CampaignRules.isBeastGone(w, LegendaryBeast.siegeBoar), isTrue);
      }
      final left = CampaignRules.carry(hunted, null);
      expect(left.campaign.carried, isNull);
      expect(left.campaign.relics, {Relic.siegeTusk});
      expect(CampaignRules.carry(left, Relic.warmHeart), same(left));
    });
  });

  group('confrontation', () {
    test('asks for preparation and for being there', () {
      expect(CampaignRules.openWays(world(target: brannoc), brannoc), [VictoryWay.fight]);
      expect(CampaignRules.openWays(world(target: brannoc, points: 2), brannoc), isEmpty);
      expect(CampaignRules.openWays(world(target: brannoc, at: WorldRegion.coldAnvil), brannoc), isEmpty);
      expect(
        CampaignRules.openWays(world(target: brannoc, done: {'gonnirNames'}), brannoc),
        [VictoryWay.fight, VictoryWay.parley],
      );
      expect(
        CampaignRules.openWays(world(target: ferrhold, done: {'reinorReturn'}), ferrhold),
        contains(VictoryWay.reunion),
      );
      expect(
        CampaignRules.openWays(world(target: ludrigo, at: WorldRegion.slagBridge), ludrigo).first,
        VictoryWay.dice,
      );
    });

    test('losing costs half the preparation and shows the way to the key', () {
      final w = world(target: ferrhold).copyWith(
        campaign: const CampaignState(goal: 4, target: ferrhold, preparation: {ferrhold: 4}),
      );
      final lost = CampaignRules.lose(w, ferrhold);
      expect(CampaignRules.preparationOf(lost, ferrhold), 2);
      expect(lost.campaign.heard, contains('siegeBoar'));
      expect(lost.region(WorldRegion.obsidianGate).status, RegionStatus.fallen);

      final left = CampaignRules.retreat(w, ferrhold);
      expect(CampaignRules.preparationOf(left, ferrhold), 2);
      expect(left.regions, isEmpty);

      final dice = CampaignRules.loseDice(w, ferrhold);
      expect(dice.campaign.owesHouse, isTrue);
      expect(dice.wounds, isEmpty);
    });

    test('a victory asks for a destiny, and it is permanent', () {
      final won = CampaignRules.win(world(target: brannoc), brannoc, VictoryWay.fight);
      expect(won.campaign.target, isNull);
      expect(won.pendingFurnaces, [brannoc]);
      // Without knowing what he wants, there is no alliance.
      expect(CampaignRules.openDestinies(won), isNot(contains(BossDestiny.allied)));
      expect(CampaignRules.decideDestiny(won, BossDestiny.allied, now: monday), same(won));

      final dead = CampaignRules.decideDestiny(won, BossDestiny.dead, now: monday);
      expect(dead.campaign.destinies, {brannoc: BossDestiny.dead});
      expect(CampaignRules.chooseTarget(dead, brannoc, now: monday), same(dead));
      expect(CampaignRules.decideDestiny(dead, BossDestiny.free, now: monday), same(dead));
      expect(CampaignRules.win(dead, brannoc, VictoryWay.fight), same(dead));
    });

    test('nobody dies over a game of dice, and a reunion decides itself', () {
      final table = CampaignRules.win(
        world(target: ludrigo, at: WorldRegion.slagBridge, done: {'kaibaronLedger'}),
        ludrigo,
        VictoryWay.dice,
      );
      expect(CampaignRules.openDestinies(table), isNot(contains(BossDestiny.dead)));
      expect(CampaignRules.openDestinies(table), contains(BossDestiny.allied));

      final home = CampaignRules.win(world(target: ferrhold), ferrhold, VictoryWay.reunion);
      expect(home.campaign.destinies, {ferrhold: BossDestiny.allied});
      expect(home.campaign.pending, isNull);
      // It already burns for the Crown: the hero still decides about it.
      expect(home.pendingFurnaces, contains(ferrhold));
    });

    test('the book of Morgrave: burned for all, or kept at a price', () {
      final won = CampaignRules.win(world(target: morgrave), morgrave, VictoryWay.fight);
      expect(won.campaign.isBookPending, isTrue);
      expect(CampaignRules.healthFactor(CampaignRules.decideBook(won, BookFate.burned, now: monday)), 1);
      final kept = CampaignRules.decideBook(won, BookFate.kept, now: monday);
      expect(CampaignRules.healthFactor(kept), greaterThan(1));
      expect(kept.deeds.single.kind.severity, DeedSeverity.grave);
      expect(FurnaceRules.healthFactor(kept), 1);
    });
  });

  group('rumours', () {
    test('the first case reaches every town where a hero may begin', () {
      for (final town in WorldRegion.towns) {
        final w = WorldState(currentRegion: town, known: {town}, sceneCount: 3);
        expect(CampaignRules.dueRumor(w), CampaignCatalog.firstBoss, reason: town.name);
        final heard = CampaignRules.hear(w, CampaignCatalog.firstBoss);
        expect(heard.known, contains(WorldRegion.crookedWatch));
        expect(CampaignRules.dueRumor(heard), isNull, reason: 'one at a time');
      }
    });

    test('a beast is talked about nearby, or wherever its boss is the target', () {
      WorldState at(WorldRegion r, {String? target}) => WorldState(
            currentRegion: r,
            sceneCount: 9,
            campaign: CampaignState(heard: const {brannoc}, target: target),
          );
      expect(CampaignRules.dueRumor(at(WorldRegion.crookedWatch)), 'siegeBoar');
      expect(CampaignRules.dueRumor(at(WorldRegion.highCrest)), isNull);
      expect(CampaignRules.dueRumor(at(WorldRegion.highCrest, target: ferrhold)), 'siegeBoar');
    });
  });

  test('the campaign survives saving, and old worlds begin without one', () {
    final w = CampaignRules.win(
      world(target: morgrave, done: {'vadricRamp'}, relic: Relic.siegeTusk),
      morgrave,
      VictoryWay.fight,
    );
    final json = [for (final e in w.toRecords().entries) (e.key.kind, e.value)];
    final back = WorldState.fromRecords(json);
    expect(back.campaign.toJson(), w.campaign.toJson());
    expect(back.campaign.pending, (bossId: morgrave, way: VictoryWay.fight));

    final old = WorldState.fromRecords([
      (WorldRecordKind.core, {'weekKey': 'w', 'weekBossId': brannoc, 'foughtWeekBoss': true}),
    ]);
    expect(old.campaign.toJson(), const CampaignState().toJson());
  });
}

final _hero = heroForTests();
