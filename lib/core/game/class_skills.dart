import 'attributes.dart';
import 'class_resolver.dart';
import 'combat.dart';
import 'xp_rules.dart';

/// Combat technique of a [CharacterClass].
///
/// Visible names and descriptions live in the game content, under
/// `skill.<id>.name` and `skill.<id>.description`.
final class ClassSkill {
  const ClassSkill({
    required this.id,
    required this.characterClass,
    required this.focusCost,
    required this.cooldownTurns,
    this.damageMultiplier = 0,
    this.tier = 1,
    this.scalesWith,
    this.ignoresDefense = false,
    this.selfHealFraction = 0,
    this.buffTurns = 0,
    this.weakenTurns = 0,
    this.stunsTarget = false,
    this.hitsTwice = false,
    this.guaranteedCritWhenBuffedOrWeaken = false,
    this.poise = 18,
    this.inflicts,
    this.conditionTurns = 3,
    this.stance,
    this.recovery = 0,
    this.focusGain = 0,
    this.healthCost = 0,
    this.breaksGuard = false,
  });

  final String id;
  final CharacterClass characterClass;
  final int focusCost;
  final int cooldownTurns;

  /// Strength of the blow; zero for a technique that does not attack.
  final double damageMultiplier;

  /// Order in which the class learns it, from 1 to 3.
  final int tier;

  /// Attribute that powers this skill (`null` = the one the class attacks with).
  final Attribute? scalesWith;

  /// True when the attack bypasses physical defense (Arcane/Piercing).
  final bool ignoresDefense;

  /// Fraction of dealt damage restored as HP.
  final double selfHealFraction;

  /// Turns of self-empowerment (+25% damage dealt, -25% damage taken).
  final int buffTurns;

  /// Turns of enemy weakening (-25% enemy attack damage).
  final int weakenTurns;

  /// True when the technique stuns the enemy for 1 turn.
  final bool stunsTarget;

  /// True when the technique strikes twice (e.g. Warrior's Action Surge).
  final bool hitsTwice;

  /// True when the technique is a guaranteed critical if the enemy is weakened
  /// or the hero is buffed (e.g. Rogue's Sneak Attack).
  final bool guaranteedCritWhenBuffedOrWeaken;

  /// How much it shakes the footing of the enemy.
  final int poise;

  final CombatCondition? inflicts;
  final int conditionTurns;

  /// Also works as this reaction, without needing the die: [CombatAction.parry],
  /// [CombatAction.dodge] or [CombatAction.defend]. The wrong stance for a blow
  /// is still wrong.
  final CombatAction? stance;

  /// Share of the maximum health recovered.
  final double recovery;
  final int focusGain;

  /// Share of the maximum health paid to use it.
  final double healthCost;
  final bool breaksGuard;

  int get unlockLevel => XpRules.skillLevels[tier - 1];

  bool get isAttack => damageMultiplier > 0;
}

/// Catalog of the techniques of the 16 classes, three for each.
abstract final class ClassSkillCatalog {
  static ClassSkill forClass(CharacterClass c) => allFor(c).first;

  /// The techniques of [c], in the order they are learned.
  static List<ClassSkill> allFor(CharacterClass c) =>
      byClass[c] ?? byClass[CharacterClass.adventurer]!;

  static ClassSkill? byId(String? id) {
    for (final list in byClass.values) {
      for (final s in list) {
        if (s.id == id) return s;
      }
    }
    return null;
  }

  static const Map<CharacterClass, List<ClassSkill>> byClass = {
    CharacterClass.adventurer: [
      ClassSkill(
        id: 'skill_adventurer',
        characterClass: CharacterClass.adventurer,
        focusCost: 8,
        cooldownTurns: 2,
        damageMultiplier: 1.45,
        buffTurns: 1,
      ),
      ClassSkill(
        id: 'skill_improvise',
        characterClass: CharacterClass.adventurer,
        tier: 2,
        focusCost: 7,
        cooldownTurns: 3,
        damageMultiplier: 0.7,
        stance: CombatAction.dodge,
      ),
      ClassSkill(
        id: 'skill_second_wind',
        characterClass: CharacterClass.adventurer,
        tier: 3,
        focusCost: 8,
        cooldownTurns: 6,
        recovery: 0.22,
      ),
    ],
    CharacterClass.warrior: [
      ClassSkill(
        id: 'skill_warrior',
        characterClass: CharacterClass.warrior,
        scalesWith: Attribute.strength,
        focusCost: 10,
        cooldownTurns: 3,
        damageMultiplier: 0.90,
        hitsTwice: true,
      ),
      ClassSkill(
        id: 'skill_guard_breaker',
        characterClass: CharacterClass.warrior,
        tier: 2,
        scalesWith: Attribute.strength,
        focusCost: 9,
        cooldownTurns: 3,
        damageMultiplier: 1.0,
        poise: 45,
        breaksGuard: true,
      ),
      ClassSkill(
        id: 'skill_steel_wall',
        characterClass: CharacterClass.warrior,
        tier: 3,
        focusCost: 9,
        cooldownTurns: 4,
        stance: CombatAction.parry,
        buffTurns: 2,
      ),
    ],
    CharacterClass.barbarian: [
      ClassSkill(
        id: 'skill_barbarian',
        characterClass: CharacterClass.barbarian,
        scalesWith: Attribute.strength,
        focusCost: 9,
        cooldownTurns: 3,
        damageMultiplier: 1.40,
        buffTurns: 3,
      ),
      ClassSkill(
        id: 'skill_headbutt',
        characterClass: CharacterClass.barbarian,
        tier: 2,
        scalesWith: Attribute.strength,
        focusCost: 8,
        cooldownTurns: 3,
        damageMultiplier: 0.8,
        poise: 50,
      ),
      ClassSkill(
        id: 'skill_hot_blood',
        characterClass: CharacterClass.barbarian,
        tier: 3,
        scalesWith: Attribute.strength,
        focusCost: 6,
        cooldownTurns: 4,
        damageMultiplier: 1.9,
        healthCost: 0.08,
      ),
    ],
    CharacterClass.eldritchKnight: [
      ClassSkill(
        id: 'skill_eldritch_knight',
        characterClass: CharacterClass.eldritchKnight,
        scalesWith: Attribute.strength,
        focusCost: 10,
        cooldownTurns: 2,
        damageMultiplier: 1.50,
        ignoresDefense: true,
      ),
      ClassSkill(
        id: 'skill_arcane_ward',
        characterClass: CharacterClass.eldritchKnight,
        tier: 2,
        focusCost: 9,
        cooldownTurns: 4,
        stance: CombatAction.defend,
        buffTurns: 2,
      ),
      ClassSkill(
        id: 'skill_burning_edge',
        characterClass: CharacterClass.eldritchKnight,
        tier: 3,
        scalesWith: Attribute.strength,
        focusCost: 11,
        cooldownTurns: 3,
        damageMultiplier: 1.1,
        inflicts: CombatCondition.burn,
      ),
    ],
    CharacterClass.templar: [
      ClassSkill(
        id: 'skill_templar',
        characterClass: CharacterClass.templar,
        scalesWith: Attribute.strength,
        focusCost: 10,
        cooldownTurns: 3,
        damageMultiplier: 1.35,
        selfHealFraction: 0.30,
        buffTurns: 2,
      ),
      ClassSkill(
        id: 'skill_condemn',
        characterClass: CharacterClass.templar,
        tier: 2,
        scalesWith: Attribute.strength,
        focusCost: 9,
        cooldownTurns: 3,
        damageMultiplier: 0.9,
        inflicts: CombatCondition.sunder,
      ),
      ClassSkill(
        id: 'skill_last_bastion',
        characterClass: CharacterClass.templar,
        tier: 3,
        focusCost: 11,
        cooldownTurns: 5,
        stance: CombatAction.parry,
        recovery: 0.12,
      ),
    ],
    CharacterClass.paladin: [
      ClassSkill(
        id: 'skill_paladin',
        characterClass: CharacterClass.paladin,
        scalesWith: Attribute.strength,
        focusCost: 11,
        cooldownTurns: 3,
        damageMultiplier: 1.55,
        selfHealFraction: 0.40,
      ),
      ClassSkill(
        id: 'skill_vow_of_shelter',
        characterClass: CharacterClass.paladin,
        tier: 2,
        focusCost: 10,
        cooldownTurns: 5,
        stance: CombatAction.defend,
        recovery: 0.15,
      ),
      ClassSkill(
        id: 'skill_judgement',
        characterClass: CharacterClass.paladin,
        tier: 3,
        scalesWith: Attribute.strength,
        focusCost: 11,
        cooldownTurns: 4,
        damageMultiplier: 1.2,
        poise: 40,
        inflicts: CombatCondition.fear,
        conditionTurns: 2,
      ),
    ],
    CharacterClass.ranger: [
      ClassSkill(
        id: 'skill_ranger',
        characterClass: CharacterClass.ranger,
        scalesWith: Attribute.dexterity,
        focusCost: 9,
        cooldownTurns: 2,
        damageMultiplier: 1.50,
        ignoresDefense: true,
      ),
      ClassSkill(
        id: 'skill_backstep_shot',
        characterClass: CharacterClass.ranger,
        tier: 2,
        scalesWith: Attribute.dexterity,
        focusCost: 9,
        cooldownTurns: 3,
        damageMultiplier: 0.6,
        stance: CombatAction.dodge,
      ),
      ClassSkill(
        id: 'skill_barbed_arrow',
        characterClass: CharacterClass.ranger,
        tier: 3,
        scalesWith: Attribute.dexterity,
        focusCost: 9,
        cooldownTurns: 4,
        damageMultiplier: 0.9,
        inflicts: CombatCondition.bleed,
        conditionTurns: 4,
      ),
    ],
    CharacterClass.rogue: [
      ClassSkill(
        id: 'skill_rogue',
        characterClass: CharacterClass.rogue,
        scalesWith: Attribute.dexterity,
        focusCost: 9,
        cooldownTurns: 2,
        damageMultiplier: 1.45,
        guaranteedCritWhenBuffedOrWeaken: true,
      ),
      ClassSkill(
        id: 'skill_shadow_step',
        characterClass: CharacterClass.rogue,
        tier: 2,
        focusCost: 7,
        cooldownTurns: 3,
        stance: CombatAction.dodge,
        buffTurns: 2,
      ),
      ClassSkill(
        id: 'skill_venom_blade',
        characterClass: CharacterClass.rogue,
        tier: 3,
        scalesWith: Attribute.dexterity,
        focusCost: 9,
        cooldownTurns: 4,
        damageMultiplier: 0.8,
        inflicts: CombatCondition.bleed,
        conditionTurns: 4,
      ),
    ],
    CharacterClass.monk: [
      ClassSkill(
        id: 'skill_monk',
        characterClass: CharacterClass.monk,
        scalesWith: Attribute.dexterity,
        focusCost: 11,
        cooldownTurns: 3,
        damageMultiplier: 1.25,
        stunsTarget: true,
      ),
      ClassSkill(
        id: 'skill_empty_palm',
        characterClass: CharacterClass.monk,
        tier: 2,
        scalesWith: Attribute.dexterity,
        focusCost: 9,
        cooldownTurns: 3,
        damageMultiplier: 0.7,
        poise: 30,
        stance: CombatAction.parry,
      ),
      ClassSkill(
        id: 'skill_still_breath',
        characterClass: CharacterClass.monk,
        tier: 3,
        focusCost: 0,
        cooldownTurns: 5,
        recovery: 0.14,
        focusGain: 10,
        buffTurns: 1,
      ),
    ],
    CharacterClass.bard: [
      ClassSkill(
        id: 'skill_bard',
        characterClass: CharacterClass.bard,
        scalesWith: Attribute.charisma,
        focusCost: 9,
        cooldownTurns: 2,
        damageMultiplier: 1.30,
        weakenTurns: 2,
        buffTurns: 2,
      ),
      ClassSkill(
        id: 'skill_mockery',
        characterClass: CharacterClass.bard,
        tier: 2,
        scalesWith: Attribute.charisma,
        focusCost: 8,
        cooldownTurns: 4,
        damageMultiplier: 0.5,
        poise: 20,
        inflicts: CombatCondition.fear,
      ),
      ClassSkill(
        id: 'skill_song_of_courage',
        characterClass: CharacterClass.bard,
        tier: 3,
        focusCost: 11,
        cooldownTurns: 5,
        recovery: 0.14,
        buffTurns: 3,
      ),
    ],
    CharacterClass.artificer: [
      ClassSkill(
        id: 'skill_artificer',
        characterClass: CharacterClass.artificer,
        scalesWith: Attribute.intelligence,
        focusCost: 10,
        cooldownTurns: 3,
        damageMultiplier: 1.35,
        buffTurns: 3,
      ),
      ClassSkill(
        id: 'skill_shrapnel_bomb',
        characterClass: CharacterClass.artificer,
        tier: 2,
        scalesWith: Attribute.intelligence,
        focusCost: 10,
        cooldownTurns: 3,
        damageMultiplier: 1.0,
        breaksGuard: true,
        inflicts: CombatCondition.sunder,
      ),
      ClassSkill(
        id: 'skill_gear_shield',
        characterClass: CharacterClass.artificer,
        tier: 3,
        focusCost: 9,
        cooldownTurns: 4,
        stance: CombatAction.defend,
        poise: 30,
        buffTurns: 1,
      ),
    ],
    CharacterClass.druid: [
      ClassSkill(
        id: 'skill_druid',
        characterClass: CharacterClass.druid,
        scalesWith: Attribute.wisdom,
        focusCost: 10,
        cooldownTurns: 3,
        damageMultiplier: 1.30,
        weakenTurns: 2,
        selfHealFraction: 0.35,
      ),
      ClassSkill(
        id: 'skill_bark_skin',
        characterClass: CharacterClass.druid,
        tier: 2,
        focusCost: 10,
        cooldownTurns: 5,
        stance: CombatAction.defend,
        recovery: 0.12,
        buffTurns: 2,
      ),
      ClassSkill(
        id: 'skill_grasping_roots',
        characterClass: CharacterClass.druid,
        tier: 3,
        scalesWith: Attribute.wisdom,
        focusCost: 9,
        cooldownTurns: 3,
        damageMultiplier: 0.8,
        poise: 35,
        inflicts: CombatCondition.slow,
      ),
    ],
    CharacterClass.sorcerer: [
      ClassSkill(
        id: 'skill_sorcerer',
        characterClass: CharacterClass.sorcerer,
        scalesWith: Attribute.charisma,
        focusCost: 11,
        cooldownTurns: 3,
        damageMultiplier: 1.70,
        ignoresDefense: true,
      ),
      ClassSkill(
        id: 'skill_burst_of_flame',
        characterClass: CharacterClass.sorcerer,
        tier: 2,
        scalesWith: Attribute.charisma,
        focusCost: 12,
        cooldownTurns: 4,
        damageMultiplier: 1.2,
        inflicts: CombatCondition.burn,
      ),
      ClassSkill(
        id: 'skill_chaos_shift',
        characterClass: CharacterClass.sorcerer,
        tier: 3,
        scalesWith: Attribute.charisma,
        focusCost: 6,
        cooldownTurns: 3,
        damageMultiplier: 0.5,
        stance: CombatAction.dodge,
      ),
    ],
    CharacterClass.mage: [
      ClassSkill(
        id: 'skill_mage',
        characterClass: CharacterClass.mage,
        scalesWith: Attribute.intelligence,
        focusCost: 12,
        cooldownTurns: 3,
        damageMultiplier: 1.75,
        ignoresDefense: true,
      ),
      ClassSkill(
        id: 'skill_ether_step',
        characterClass: CharacterClass.mage,
        tier: 2,
        focusCost: 7,
        cooldownTurns: 3,
        stance: CombatAction.dodge,
        focusGain: 3,
      ),
      ClassSkill(
        id: 'skill_ice_prison',
        characterClass: CharacterClass.mage,
        tier: 3,
        scalesWith: Attribute.intelligence,
        focusCost: 11,
        cooldownTurns: 4,
        damageMultiplier: 0.9,
        poise: 45,
        inflicts: CombatCondition.slow,
      ),
    ],
    CharacterClass.warlock: [
      ClassSkill(
        id: 'skill_warlock',
        characterClass: CharacterClass.warlock,
        scalesWith: Attribute.charisma,
        focusCost: 10,
        cooldownTurns: 2,
        damageMultiplier: 1.45,
        selfHealFraction: 0.45,
        weakenTurns: 1,
      ),
      ClassSkill(
        id: 'skill_hex',
        characterClass: CharacterClass.warlock,
        tier: 2,
        scalesWith: Attribute.charisma,
        focusCost: 9,
        cooldownTurns: 4,
        damageMultiplier: 0.6,
        weakenTurns: 3,
        inflicts: CombatCondition.fear,
        conditionTurns: 2,
      ),
      ClassSkill(
        id: 'skill_blood_pact',
        characterClass: CharacterClass.warlock,
        tier: 3,
        scalesWith: Attribute.charisma,
        focusCost: 9,
        cooldownTurns: 4,
        damageMultiplier: 1.9,
        healthCost: 0.08,
        ignoresDefense: true,
      ),
    ],
    CharacterClass.cleric: [
      ClassSkill(
        id: 'skill_cleric',
        characterClass: CharacterClass.cleric,
        scalesWith: Attribute.wisdom,
        focusCost: 10,
        cooldownTurns: 2,
        damageMultiplier: 1.30,
        selfHealFraction: 0.60,
      ),
      ClassSkill(
        id: 'skill_sanctuary',
        characterClass: CharacterClass.cleric,
        tier: 2,
        focusCost: 11,
        cooldownTurns: 5,
        stance: CombatAction.defend,
        recovery: 0.18,
      ),
      ClassSkill(
        id: 'skill_hammer_of_faith',
        characterClass: CharacterClass.cleric,
        tier: 3,
        scalesWith: Attribute.wisdom,
        focusCost: 10,
        cooldownTurns: 3,
        damageMultiplier: 1.1,
        poise: 45,
        breaksGuard: true,
      ),
    ],
  };
}
