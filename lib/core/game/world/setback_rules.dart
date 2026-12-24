import 'dart:math' as math;

import '../xp_rules.dart';
import 'fatigue.dart';
import 'setbacks.dart';
import 'world_catalog.dart';
import 'world_engine.dart';
import 'world_state.dart';

/// Decides what a failed roll may cost.
abstract final class SetbackRules {
  /// Options for a failed attempt of [intent]. It may become a fight only if
  /// the act already [risksFight], a while after the last one.
  static SetbackPlan plan(
    WorldState world, {
    required CheckIntent intent,
    required CheckGrade grade,
    required bool risksFight,
    required math.Random random,
  }) {
    final options = fitting(world, intent, grade)..shuffle(random);
    final chance = grade == CheckGrade.disaster
        ? XpRules.setbackFightChanceDisaster
        : XpRules.setbackFightChance;
    return (
      options: options.take(XpRules.setbackOptions).toList(),
      mayFight: risksFight && !hasJustFought(world) && random.nextInt(100) < chance,
    );
  }

  /// Setbacks that suit the attempt and did not happen lately.
  static List<StorySetback> fitting(WorldState world, CheckIntent intent, CheckGrade grade) => [
        for (final s in StorySetback.values)
          if (s.intents.contains(intent) &&
              !world.recentSetbacks.contains(s) &&
              (!s.isDisaster || grade == CheckGrade.disaster) &&
              (s.effect != SetbackEffect.exposes || world.deeds.any((d) => d.isSecret)))
            s,
      ];

  /// The hero is just out of a fight: another one would be too much.
  static bool hasJustFought(WorldState world) =>
      world.lastFightScene > 0 &&
      world.sceneCount - world.lastFightScene < XpRules.storyFightRestScenes;

  /// Applies [setback]. [npcId] is who it came from, when it is somebody.
  static WorldState apply(
    WorldState world,
    StorySetback setback, {
    required CheckGrade grade,
    required DateTime now,
    String? npcId,
  }) {
    final isDisaster = grade == CheckGrade.disaster;
    final recent = [...world.recentSetbacks, setback];
    final next = world.copyWith(
      recentSetbacks: recent.skip(math.max(0, recent.length - XpRules.setbackMemory)).toList(),
      lastSetbackScene: world.sceneCount,
    );
    switch (setback.effect) {
      case SetbackEffect.none:
        return next;
      case SetbackEffect.tires:
        return FatigueRules.strain(
          next,
          isDisaster ? XpRules.setbackFatigueDisaster : XpRules.setbackFatigue,
          now: now,
        );
      case SetbackEffect.sours:
        final npc = next.npcs[npcId];
        if (npc == null || !npc.isAlive) return next;
        final loss = isDisaster ? XpRules.setbackTrustDisaster : XpRules.setbackTrust;
        return next.copyWith(
          npcs: {...next.npcs, npc.id: npc.copyWith(trust: npc.trust - loss)},
        );
      case SetbackEffect.exposes:
        final secret = next.deeds.where((d) => d.isSecret).lastOrNull;
        return secret == null ? next : WorldEngine.revealDeed(next, secret.id);
    }
  }
}
