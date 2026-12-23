import '../attributes.dart';
import 'world_catalog.dart';
import 'world_events.dart';
import 'world_furnaces.dart';
import 'world_map.dart';
import 'world_state.dart';

/// Something the player should be told after a turn.
sealed class WorldChange {
  const WorldChange();

  /// Compares the world before and after a turn, most important first.
  static List<WorldChange> between(WorldState before, WorldState after) {
    final oldMarks = {for (final m in before.earnedMarks) m.trait: m.grade};
    final oldSecrets = {
      for (final d in before.deeds)
        if (d.isSecret) d.id,
    };
    return [
      for (final c in after.clues)
        if (!before.clues.contains(c)) ClueFound(c),
      for (final id in WorldMap.allFurnaces)
        if (after.pendingFurnaces.contains(id) && !before.pendingFurnaces.contains(id))
          FurnaceWaiting(id)
        else if (before.burnedNews.contains(id) ||
            before.furnace(id).fate != after.furnace(id).fate ||
            before.furnace(id).keeper != after.furnace(id).keeper)
          FurnaceChanged(id, after.furnace(id)),
      for (final w in after.activeWounds)
        if (!before.activeWounds.any((o) => o.id == w.id && o.takenAt == w.takenAt))
          WoundTaken(w.attribute),
      for (final r in WorldRegion.values)
        if (before.region(r).status != after.region(r).status)
          RegionChanged(r, after.region(r).status),
      if (after.currentRegion != before.currentRegion) HeroArrived(after.currentRegion),
      for (final r in WorldRegion.values)
        if (after.known.contains(r) && !before.known.contains(r) && r != after.currentRegion)
          PlaceFound(r),
      for (final m in after.earnedMarks)
        if (m.grade > (oldMarks[m.trait] ?? 0)) MarkEarned(m),
      for (final d in after.deeds)
        if (!d.isSecret && oldSecrets.contains(d.id)) SecretRevealed(d),
      for (final n in after.npcs.values)
        if (before.npcs[n.id] case final old?) ...[
          if (old.isAlive && !n.isAlive)
            NpcDied(n)
          else if (old.disposition != n.disposition)
            NpcMoodChanged(n),
        ] else if (!n.isAlive)
          NpcDied(n)
        else if (n.knownDeedIds.isNotEmpty && n.disposition != NpcDisposition.neutral)
          NpcMoodChanged(n),
    ];
  }
}

final class ClueFound extends WorldChange {
  const ClueFound(this.clue);

  final SecretClue clue;
}

final class MarkEarned extends WorldChange {
  const MarkEarned(this.mark);

  final Mark mark;
}

final class NpcMoodChanged extends WorldChange {
  const NpcMoodChanged(this.npc);

  final WorldNpc npc;
}

final class NpcDied extends WorldChange {
  const NpcDied(this.npc);

  final WorldNpc npc;
}

final class SecretRevealed extends WorldChange {
  const SecretRevealed(this.deed);

  final WorldDeed deed;
}

final class RegionChanged extends WorldChange {
  const RegionChanged(this.region, this.status);

  final WorldRegion region;
  final RegionStatus status;
}

final class WoundTaken extends WorldChange {
  const WoundTaken(this.attribute);

  final Attribute attribute;
}

/// The Scourge fell and its Furnace waits for the hero to decide.
final class FurnaceWaiting extends WorldChange {
  const FurnaceWaiting(this.bossId);

  final String bossId;
}

final class FurnaceChanged extends WorldChange {
  const FurnaceChanged(this.bossId, this.furnace);

  final String bossId;
  final FurnaceState furnace;
}

final class HeroArrived extends WorldChange {
  const HeroArrived(this.region);

  final WorldRegion region;
}

final class PlaceFound extends WorldChange {
  const PlaceFound(this.region);

  final WorldRegion region;
}
