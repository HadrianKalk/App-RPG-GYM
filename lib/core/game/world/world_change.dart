import '../attributes.dart';
import '../xp_rules.dart';
import 'campaign/campaign_catalog.dart';
import 'campaign/campaign_rules.dart';
import 'campaign/campaign_state.dart';
import 'fatigue.dart';
import 'setbacks.dart';
import 'survival.dart';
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
      for (final n in after.npcs.values)
        if (_hasAppeared(before.npcs[n.id], n))
          NpcAppeared(n, isNew: !before.npcs.containsKey(n.id)),
      ..._campaignChanges(before, after),
      if (after.recentSetbacks.lastOrNull case final setback?
          when after.lastSetbackScene > before.lastSetbackScene)
        SetbackSuffered(setback),
      if ((FatigueLevel.of(before.fatigue), FatigueLevel.of(after.fatigue))
          case (final old, final now) when old != now)
        FatigueChanged(now, isWorse: now.index > old.index),
      ..._survivalChanges(before.survival, after.survival),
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

  /// Somebody new, somebody back after a long time, or somebody the player
  /// only now can picture.
  static bool _hasAppeared(WorldNpc? old, WorldNpc now) =>
      old == null ||
      now.lastSeenScene - old.lastSeenScene >= XpRules.npcReturnScenes ||
      (old.look.isEmpty && now.look.isNotEmpty);

  static Iterable<WorldChange> _survivalChanges(Survival before, Survival after) sync* {
    if (after.day > before.day) yield DayBroke(after.day);
    if (after.hungerLevel != before.hungerLevel) {
      yield HungerChanged(
        after.hungerLevel,
        isWorse: after.hungerLevel.index > before.hungerLevel.index,
      );
    }
    if (after.coins != before.coins) {
      yield GoodsChanged(GoodsKind.coins, after.coins - before.coins);
    }
    if (after.provisions != before.provisions) {
      yield GoodsChanged(GoodsKind.provisions, after.provisions - before.provisions);
    }
  }

  static Iterable<WorldChange> _campaignChanges(WorldState before, WorldState after) sync* {
    final old = before.campaign;
    final now = after.campaign;
    for (final e in now.destinies.entries) {
      if (old.destinies[e.key] != e.value) yield BossSettled(e.key, e.value);
    }
    for (final r in now.relics) {
      if (!old.relics.contains(r)) yield RelicGained(r);
    }
    for (final boss in CampaignCatalog.bosses) {
      final id = boss.id;
      for (final d in Discovery.values) {
        final status = CampaignRules.study(after, id, d);
        if (status != CampaignRules.study(before, id, d)) yield DiscoveryMade(id, d, status);
      }
      if (boss.lock != null &&
          CampaignRules.hasKey(after, id) &&
          !CampaignRules.hasKey(before, id)) {
        yield KeyFound(id);
      }
      if (CampaignRules.allyAgainst(after, id) case final ally?
          when CampaignRules.allyAgainst(before, id) == null) {
        yield AllyJoined(id, ally);
      }
      if (CampaignRules.contractsBroken(after, id) case final count
          when count > CampaignRules.contractsBroken(before, id)) {
        yield ContractBroken(id, count);
      }
      if (CampaignRules.goals(after, id)
              .where((g) => !CampaignRules.goals(before, id).contains(g))
              .firstOrNull
          case final goal?) {
        yield GoalSet(id, goal);
      }
      final points = CampaignRules.preparationOf(after, id);
      if (points < CampaignRules.preparationOf(before, id) && now.destinies[id] == null && now.pending == null) {
        yield PreparationLost(id, points, CampaignRules.needed(after));
      }
    }
    for (final id in now.heard) {
      if (!old.heard.contains(id)) yield RumorHeard(id);
    }
    if (now.book case final fate? when old.book != fate) yield BookDecided(fate);
  }
}

/// What a failed roll cost.
final class SetbackSuffered extends WorldChange {
  const SetbackSuffered(this.setback);

  final StorySetback setback;
}

final class FatigueChanged extends WorldChange {
  const FatigueChanged(this.level, {required this.isWorse});

  final FatigueLevel level;
  final bool isWorse;
}

final class DayBroke extends WorldChange {
  const DayBroke(this.day);

  final int day;
}

final class HungerChanged extends WorldChange {
  const HungerChanged(this.level, {required this.isWorse});

  final HungerLevel level;
  final bool isWorse;
}

/// The hero has [amount] more, or less, of something.
final class GoodsChanged extends WorldChange {
  const GoodsChanged(this.kind, this.amount);

  final GoodsKind kind;
  final int amount;
}

/// What became of a boss, for good.
final class BossSettled extends WorldChange {
  const BossSettled(this.bossId, this.destiny);

  final String bossId;
  final BossDestiny destiny;
}

final class RelicGained extends WorldChange {
  const RelicGained(this.relic);

  final Relic relic;
}

/// Something about a boss was found out, or is still only a rumour.
final class DiscoveryMade extends WorldChange {
  const DiscoveryMade(this.bossId, this.discovery, this.status);

  final String bossId;
  final Discovery discovery;
  final StudyStatus status;
}

/// The lock of a boss can be opened now.
final class KeyFound extends WorldChange {
  const KeyFound(this.bossId);

  final String bossId;
}

final class AllyJoined extends WorldChange {
  const AllyJoined(this.bossId, this.ally);

  final String bossId;
  final StoryAlly ally;
}

/// Somebody was set free of the contract that feeds a boss.
final class ContractBroken extends WorldChange {
  const ContractBroken(this.bossId, this.count);

  final String bossId;
  final int count;
}

/// A new objective, by the id of the lead that left it.
final class GoalSet extends WorldChange {
  const GoalSet(this.bossId, this.leadId);

  final String bossId;
  final String leadId;
}

final class PreparationLost extends WorldChange {
  const PreparationLost(this.bossId, this.points, this.needed);

  final String bossId;
  final int points;
  final int needed;
}

/// The hero heard of a boss, or of a beast by its name.
final class RumorHeard extends WorldChange {
  const RumorHeard(this.id);

  final String id;
}

final class BookDecided extends WorldChange {
  const BookDecided(this.fate);

  final BookFate fate;
}

final class ClueFound extends WorldChange {
  const ClueFound(this.clue);

  final SecretClue clue;
}

final class MarkEarned extends WorldChange {
  const MarkEarned(this.mark);

  final Mark mark;
}

/// Somebody the player should be able to picture: who they are, how they look.
final class NpcAppeared extends WorldChange {
  const NpcAppeared(this.npc, {required this.isNew});

  final WorldNpc npc;
  final bool isNew;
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
