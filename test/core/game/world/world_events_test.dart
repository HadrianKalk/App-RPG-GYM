import 'dart:math';

import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_proposal.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 23);

  group('random events', () {
    test('never right after another, then more likely each scene', () {
      final chances = [
        for (var scene = 10; scene < 17; scene++)
          WorldEngine.eventChance(WorldState(sceneCount: scene, lastEventScene: 10)),
      ];
      expect(chances.take(XpRules.storyEventRestScenes), everyElement(0));
      expect(chances[2], XpRules.storyEventChance);
      expect(chances[3], greaterThan(chances[2]));
      expect(
        WorldEngine.eventChance(const WorldState(sceneCount: 7)),
        greaterThanOrEqualTo(100),
      );
    });

    test('the options suit the place, and travel ones are at most one', () {
      for (final setting in SceneSetting.values) {
        final world = WorldState(sceneCount: 7, setting: setting);
        for (var seed = 0; seed < 40; seed++) {
          final (:clue, :events) = WorldEngine.planTwist(world, Random(seed));
          expect(clue, isNull);
          expect(events, hasLength(XpRules.storyEventOptions));
          final elsewhere = events.where((e) => !e.settings.contains(setting));
          expect(elsewhere.length, lessThanOrEqualTo(1), reason: '$setting $events');
          expect(elsewhere.every((e) => e.isOnTheWay), isTrue);
        }
      }
    });

    test('some events only find a hero with that fame or those enemies', () {
      const nobody = WorldState();
      const monster = WorldState(
        fame: {MarkAxis.blood: -60},
        reputation: {Faction.ashen: -60},
      );
      final forMonster = WorldEngine.fittingEvents(monster);
      expect(WorldEngine.fittingEvents(nobody), isNot(contains(StoryEventKind.terrifiedWitness)));
      expect(WorldEngine.fittingEvents(nobody), isNot(contains(StoryEventKind.hiredBlade)));
      expect(forMonster, contains(StoryEventKind.terrifiedWitness));
      expect(forMonster, contains(StoryEventKind.hiredBlade));
      expect(forMonster, isNot(contains(StoryEventKind.pleaForHelp)));
    });

    test('the latest events do not repeat', () {
      var w = const WorldState(sceneCount: 5, setting: SceneSetting.tavern);
      w = WorldEngine.recordEvent(w, StoryEventKind.tavernBrawl);
      expect(w.lastEventScene, 5);
      expect(WorldEngine.fittingEvents(w), isNot(contains(StoryEventKind.tavernBrawl)));
      for (final e in StoryEventKind.values.skip(1).take(XpRules.storyEventMemory)) {
        w = WorldEngine.recordEvent(w, e);
      }
      expect(w.recentEvents, hasLength(XpRules.storyEventMemory));
      expect(WorldEngine.fittingEvents(w), contains(StoryEventKind.tavernBrawl));
    });
  });

  group('the secret', () {
    test('clues come in order, in their place or after a long wait', () {
      WorldState at(int scene, WorldRegion region, List<SecretClue> clues) =>
          WorldState(sceneCount: scene, currentRegion: region, clues: clues);
      const gate = WorldRegion.obsidianGate;
      const two = [SecretClue.secondBook, SecretClue.sweetSmoke];

      expect(WorldEngine.dueClue(at(XpRules.secretMinScenes - 1, gate, [])), isNull);
      expect(WorldEngine.dueClue(at(XpRules.secretMinScenes, gate, [])), SecretClue.secondBook);
      expect(WorldEngine.dueClue(at(XpRules.secretMinScenes, gate, two)), isNull);
      expect(
        WorldEngine.dueClue(at(XpRules.secretMinScenes, WorldRegion.slagBridge, two)),
        SecretClue.returningCarts,
      );
      expect(
        WorldEngine.dueClue(at(XpRules.secretMaxScenes, gate, two)),
        SecretClue.returningCarts,
      );
      expect(WorldEngine.dueClue(at(99, gate, SecretClue.values)), isNull);
    });

    test('a clue is told to the player once and starts a new wait', () {
      const before = WorldState(sceneCount: 9);
      final after = WorldEngine.recordClue(before, SecretClue.secondBook);
      expect(WorldChange.between(before, after).single, isA<ClueFound>());
      expect(WorldEngine.recordClue(after, SecretClue.secondBook), same(after));
      expect(WorldEngine.dueClue(after), isNull);
    });
  });

  test('a returning consequence comes before clues and events', () {
    var w = const WorldState(sceneCount: 1);
    w = WorldEngine.meetNpc(w, id: 'mira', name: 'Mira');
    w = WorldEngine.recordDeed(w, kind: DeedKind.sparedEnemy, now: now, targetId: 'mira');
    w = w.copyWith(sceneCount: 40);
    expect(WorldEngine.dueSeeds(w), isNotEmpty);
    expect(WorldEngine.planTwist(w, Random(1)), noTwist);
  });

  test('cast and opponents keep their identity whatever the narrator says', () {
    final w = WorldEngine.applyProposal(
      const WorldState(),
      const WorldProposal(
        npcs: [
          ProposedNpc(id: 'dago', name: 'Dago', temper: NpcTemper.kind, faction: Faction.ashen),
          ProposedNpc(id: 'npc_ash_recruit', name: 'Recruta'),
        ],
      ),
      now: now,
    );
    expect(w.npcs.keys, ['dago']);
    expect(w.npcs['dago']!.temper, CastMember.dago.temper);
    expect(w.npcs['dago']!.faction, CastMember.dago.faction);
  });

  test('place, events and clues survive saving', () {
    const w = WorldState(
      setting: SceneSetting.tavern,
      recentEvents: [StoryEventKind.tavernBrawl],
      lastEventScene: 4,
      clues: [SecretClue.secondBook],
      lastClueScene: 3,
    );
    final loaded = WorldState.fromRecords([
      for (final e in w.toRecords().entries) (e.key.kind, e.value),
    ]);
    expect(loaded.toRecords(), w.toRecords());
    expect(loaded.clues, w.clues);
  });
}
