import 'dart:math';

import 'package:app/core/audio/wav_synth.dart';
import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/features/arena/presentation/fight_sounds.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every fight is heard, and ends with the sound of how it went', () {
    final endings = <GameSfx>{};
    final answers = <GameSfx?>{};
    for (final score in [8, 20]) {
      for (var seed = 0; seed < 6; seed++) {
        final random = Random(seed);
        var fight = CombatEngine.start(
          hero: CombatStats.fromHero(
            level: score,
            characterClass: CharacterClass.values.first,
            attributeScores: {for (final a in Attribute.values) a: score},
          ),
          opponent: ArenaCatalog.opponents[seed % 3],
        );
        while (fight.status == CombatStatus.ongoing) {
          final next = CombatEngine.executeTurn(
            fight,
            CombatAction.basicStrike,
            forcedD20: random.nextInt(20) + 1,
          );
          final sound = fightAnswer(before: fight, after: next);
          (next.status == CombatStatus.ongoing ? answers : endings).add(sound ?? GameSfx.tap);
          fight = next;
        }
      }
    }
    expect(endings, everyElement(isIn([GameSfx.victory, GameSfx.defeat])));
    expect(answers, contains(GameSfx.enemyHit));
  });
}
