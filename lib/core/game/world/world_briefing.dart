import '../xp_rules.dart';
import 'world_engine.dart';
import 'world_events.dart';
import 'world_state.dart';

/// The slice of the world that matters to the current scene. Its size is
/// capped, so what is sent to the AI does not grow with the campaign.
final class WorldBriefing {
  factory WorldBriefing.of(WorldState world) {
    final deedsById = {for (final d in world.deeds) d.id: d};
    final due = WorldEngine.dueSeeds(world);
    // Whoever is tied to a returning consequence must be in the scene.
    final called = {
      for (final s in due)
        if (deedsById[s.deedId] case final deed?) ...[
          ?deed.targetId,
          ...deed.witnessIds,
        ],
    };
    int byLastSeen(WorldNpc a, WorldNpc b) =>
        b.lastSeenScene.compareTo(a.lastSeenScene);
    final alive = world.npcs.values.where((n) => n.isAlive).toList()..sort(byLastSeen);
    final people = [
      ...alive.where((n) => called.contains(n.id)),
      ...alive.where((n) => !called.contains(n.id) && n.region == world.currentRegion),
      // Elsewhere, only who has something pending with the hero.
      ...alive.where((n) =>
          !called.contains(n.id) &&
          n.region != world.currentRegion &&
          n.bonds.any((b) => !b.settled)),
    ];
    final dead = world.npcs.values.where((n) => !n.isAlive).toList()..sort(byLastSeen);

    List<WorldFact> last(bool Function(WorldFact) test) {
      final all = world.facts.where(test).toList();
      return all.skip(all.length > XpRules.briefingFacts ? all.length - XpRules.briefingFacts : 0).toList();
    }

    return WorldBriefing._(
      people: people.take(XpRules.briefingPeople).toList(),
      dead: dead.take(XpRules.briefingPeople).toList(),
      realmFacts: last((f) => f.region == null),
      localFacts: last((f) => f.region == world.currentRegion),
      castNearby: [
        for (final c in CastMember.values)
          if (c.home == world.currentRegion && !world.npcs.containsKey(c.id)) c,
      ],
      due: [
        for (final s in due)
          if (deedsById[s.deedId] case final deed?) (seed: s, deed: deed),
      ],
    );
  }

  const WorldBriefing._({
    required this.people,
    required this.dead,
    required this.realmFacts,
    required this.localFacts,
    required this.castNearby,
    required this.due,
  });

  final List<WorldNpc> people;

  /// So the narrator never brings them back.
  final List<WorldNpc> dead;
  final List<WorldFact> realmFacts;
  final List<WorldFact> localFacts;

  /// Fixed people of the region the hero has not met.
  final List<CastMember> castNearby;

  /// Consequences that return in this scene.
  final List<({WorldSeed seed, WorldDeed deed})> due;
}
