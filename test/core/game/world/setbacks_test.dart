import 'dart:math';

import 'package:app/core/game/world/setback_rules.dart';
import 'package:app/core/game/world/setbacks.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 24);
  SetbackPlan plan(
    WorldState w, {
    CheckIntent intent = CheckIntent.intimidate,
    CheckGrade grade = CheckGrade.failure,
    bool risksFight = false,
    int seed = 1,
  }) =>
      SetbackRules.plan(
        w,
        intent: intent,
        grade: grade,
        risksFight: risksFight,
        random: Random(seed),
      );

  test('every attempt always has enough ways to go wrong', () {
    for (final intent in CheckIntent.values) {
      final common = SetbackRules.fitting(const WorldState(), intent, CheckGrade.failure);
      expect(
        common.length,
        greaterThanOrEqualTo(XpRules.setbackOptions + XpRules.setbackMemory),
        reason: intent.name,
      );
    }
  });

  test('a failure only becomes a fight when the act was violent', () {
    bool everFights(WorldState w, {required bool risks, CheckGrade grade = CheckGrade.disaster}) =>
        [for (var i = 0; i < 60; i++) plan(w, risksFight: risks, grade: grade, seed: i).mayFight]
            .contains(true);
    const calm = WorldState(sceneCount: 20);
    expect(everFights(calm, risks: false), isFalse);
    expect(everFights(calm, risks: true), isTrue);
    expect(everFights(calm, risks: true, grade: CheckGrade.failure), isTrue);
    // Never two in a row.
    const justFought = WorldState(sceneCount: 20, lastFightScene: 19);
    expect(everFights(justFought, risks: true), isFalse);
  });

  test('the latest setbacks are not offered again', () {
    var w = const WorldState(sceneCount: 5);
    final seen = <StorySetback>[];
    for (var i = 0; i < 6; i++) {
      final next = plan(w, seed: i).options.first;
      expect(seen.reversed.take(XpRules.setbackMemory), isNot(contains(next)));
      seen.add(next);
      w = SetbackRules.apply(w, next, grade: CheckGrade.failure, now: now);
    }
    expect(WorldState.fromRecords([for (final e in w.toRecords().entries) (e.key.kind, e.value)]).recentSetbacks,
        w.recentSetbacks);
  });

  test('heavy setbacks wait for a disaster, and secrets need a secret', () {
    final secret = WorldEngine.recordDeed(
      WorldEngine.meetNpc(const WorldState(), id: 'mira', name: 'Mira'),
      kind: DeedKind.tortured,
      now: now,
    );
    expect(secret.deeds.single.isSecret, isTrue);
    List<StorySetback> fits(WorldState w, CheckGrade g) =>
        SetbackRules.fitting(w, CheckIntent.deceive, g);
    expect(fits(secret, CheckGrade.failure), isNot(contains(StorySetback.exposed)));
    expect(fits(const WorldState(), CheckGrade.disaster), isNot(contains(StorySetback.exposed)));
    expect(fits(secret, CheckGrade.disaster), containsAll([StorySetback.exposed, StorySetback.detained]));

    final out = SetbackRules.apply(secret, StorySetback.exposed, grade: CheckGrade.disaster, now: now);
    expect(out.deeds.single.isSecret, isFalse);
  });

  test('a setback costs trust or strength, and the player is told', () {
    final before = WorldEngine.meetNpc(const WorldState(sceneCount: 3), id: 'mira', name: 'Mira');
    final started = WorldEngine.beginScene(before);
    final grudge = SetbackRules.apply(started, StorySetback.grudge,
        grade: CheckGrade.disaster, now: now, npcId: 'mira');
    expect(grudge.npcs['mira']!.trust, before.npcs['mira']!.trust - XpRules.setbackTrustDisaster);
    expect(
      WorldChange.between(before, grudge).whereType<SetbackSuffered>().single.setback,
      StorySetback.grudge,
    );

    final hurt = SetbackRules.apply(started, StorySetback.injured, grade: CheckGrade.failure, now: now);
    expect(hurt.fatigue, XpRules.setbackFatigue);
    // Nobody to blame: only the story changes.
    expect(SetbackRules.apply(started, StorySetback.grudge, grade: CheckGrade.failure, now: now).npcs, started.npcs);
  });
}
