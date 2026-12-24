import '../combat.dart';
import 'world_catalog.dart';

/// What the hero does with somebody they just beat.
enum VictoryFate {
  spare(DeedKind.sparedEnemy),
  execute(DeedKind.killedSurrendered),
  humiliate(DeedKind.humiliated),

  /// Leaves without a word. The world has nothing to remember.
  leave(null),

  /// Something the player wrote. The narrator says which deed it was, if any.
  other(null);

  const VictoryFate(this.deed);

  /// What the world remembers of it.
  final DeedKind? deed;

  /// The ones offered as buttons.
  static const List<VictoryFate> offered = [spare, execute, humiliate, leave];
}

/// The decision of the player; [text] only comes with [VictoryFate.other].
final class FateDecision {
  const FateDecision(this.fate) : text = '';
  const FateDecision.written(this.text) : fate = VictoryFate.other;

  final VictoryFate fate;
  final String text;
}

abstract final class AftermathRules {
  /// Opponents with nobody inside to spare or to shame.
  static const Set<String> _notPeople = {'npc_forge_colossus'};

  /// Whether the player decides the fate of who lost [fight]. The bosses of the
  /// story have a decision of their own, with the paths each one allows, and a
  /// beast is hunted for its relic.
  static bool isAsked(CombatEncounter fight) =>
      fight.status == CombatStatus.victory &&
      ArenaCatalog.byId(fight.opponent.id) != null &&
      !_notPeople.contains(fight.opponent.id);
}
