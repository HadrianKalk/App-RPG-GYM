import 'package:material_ui/material_ui.dart';

import '../../../app/ui/scene_backdrop.dart';
import '../../../core/game/combat.dart';

/// Kinds of battle that can have their own scenery.
enum BattleSetting { duel, tournament, dungeon, legendary }

/// Scenery catalog. To add one: draw it in `tool/art/forge/backdrops.py`,
/// run the build script and point a setting (or an opponent) to its name.
abstract final class StageBackdrops {
  static const Map<BattleSetting, String> bySetting = {
    BattleSetting.duel: 'colosseum',
    BattleSetting.tournament: 'colosseum',
    BattleSetting.dungeon: 'crypt',
    BattleSetting.legendary: 'cathedral',
  };

  /// Exceptions for specific opponents, by opponent id.
  static const Map<String, String> byOpponent = {};

  /// A fight of the story happens where the hero is: [scenery] comes first.
  static String resolve(CombatEncounter encounter, BattleSetting setting, {String? scenery}) =>
      scenery ??
      byOpponent[encounter.opponent.id] ??
      bySetting[encounter.isLegendary ? BattleSetting.legendary : setting]!;

  /// Decodes every backdrop ahead of time, so no battle opens on a black
  /// stage. They are tiny indexed PNGs (about 12 KB altogether).
  static void precache(BuildContext context) {
    for (final name in {...bySetting.values, ...byOpponent.values}) {
      for (var i = 0; i < backdropPhases; i++) {
        precacheImage(AssetImage(backdropAsset(name, i)), context);
      }
    }
  }
}
