import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/fatigue.dart';
import 'package:app/core/game/world/world_change.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 24, 20);
  final hero = CombatStats.fromHero(
    level: 5,
    characterClass: CharacterClass.paladin,
    attributeScores: {for (final a in Attribute.values) a: 12},
  );
  CombatEncounter fight(double left) => CombatEngine.start(
        hero: hero,
        opponent: ArenaCatalog.opponents.first,
        heroHp: (hero.maxHp * left).round(),
      );

  test('fights in a row wear the hero out, hard ones faster', () {
    var easy = const WorldState(sceneCount: 1);
    var hard = easy;
    for (var i = 0; i < 4; i++) {
      easy = FatigueRules.afterFight(easy, fight(0.95), now: now);
      hard = FatigueRules.afterFight(hard, fight(0.1), now: now);
    }
    expect(hard.fatigue, greaterThan(easy.fatigue));
    expect(FatigueLevel.of(hard.fatigue), FatigueLevel.exhausted);
    expect(hard.fatigue, lessThanOrEqualTo(XpRules.fatigueMax));
    expect(easy.lastFightScene, 1);
  });

  test('a tired hero starts with less health and hits weaker', () {
    const level = FatigueLevel.tired;
    final tired = hero.withVigor(level.power);
    expect(tired.attackPowerFor(Attribute.strength),
        closeTo(hero.attackPowerFor(Attribute.strength) * level.power, 0.001));
    expect(tired.withHealthFactor(0.5).vigor, level.power);

    final e = StoryEngine.startStoryCombat(
      hero: tired,
      heroHealth: level.health,
      spec: StoryCombatSpec(
        tier: StoryCombatTier.normal,
        opponentId: ArenaCatalog.opponents.first.id,
        reason: '',
      ),
    );
    expect(e.hero.maxHp, hero.maxHp);
    expect(e.heroHp, (hero.maxHp * level.health).round());
  });

  test('scenes, hours, sleep and rest give the breath back', () {
    final worn = FatigueRules.strain(const WorldState(sceneCount: 9), 60, now: now);
    expect(WorldEngine.beginScene(worn).fatigue, 60 - XpRules.fatiguePerScene);

    final later = FatigueRules.recover(worn, now: now.add(const Duration(hours: 2)));
    expect(later.fatigue, 60 - 2 * XpRules.fatiguePerHour);
    // Looking again right after gives nothing more.
    expect(
      identical(FatigueRules.recover(later, now: now.add(const Duration(hours: 2))), later),
      isTrue,
    );
    expect(FatigueRules.recover(worn, now: now, hasSlept: true).fatigue, 0);

    expect(FatigueRules.canRest(worn), isTrue);
    final rested = FatigueRules.rest(worn);
    expect(rested.fatigue, 60 - XpRules.fatigueRest);
    // Tired again too soon: no second rest yet.
    final again = FatigueRules.strain(rested, 60, now: now);
    expect(FatigueRules.canRest(again), isFalse);
    expect(FatigueRules.canRest(again.copyWith(sceneCount: 9 + XpRules.storyRestScenes)), isTrue);
    expect(FatigueRules.canRest(const WorldState()), isFalse);
  });

  test('fatigue is saved, and only a new level is news', () {
    final worn = FatigueRules.strain(const WorldState(sceneCount: 2), 50, now: now);
    final read = WorldState.fromRecords([for (final e in worn.toRecords().entries) (e.key.kind, e.value)]);
    expect((read.fatigue, read.fatigueSince), (50, now));
    expect(
      WorldChange.between(const WorldState(), worn).whereType<FatigueChanged>().single.level,
      FatigueLevel.tired,
    );
    expect(WorldChange.between(worn, worn.copyWith(fatigue: 48)).whereType<FatigueChanged>(), isEmpty);
  });
}
