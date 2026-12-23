import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';

/// A plain hero with every attribute at [score].
CombatStats heroForTests({
  int level = 3,
  int score = 12,
  CharacterClass characterClass = CharacterClass.paladin,
}) =>
    CombatStats.fromHero(
      level: level,
      characterClass: characterClass,
      attributeScores: {for (final a in Attribute.values) a: score},
    );
