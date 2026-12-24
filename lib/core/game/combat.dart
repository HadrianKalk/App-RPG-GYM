import 'dart:math' as math;

import 'attributes.dart';
import 'class_resolver.dart';
import 'class_skills.dart';
import 'combat_turn.dart';
import 'enemy_moves.dart';
import 'legendary_bosses.dart';
import 'progression.dart';
import 'story_fight.dart';
import 'xp_rules.dart';

export 'class_skills.dart';
export 'enemy_moves.dart';
export 'enemy_repertoires.dart';

/// Combat outcome state.
enum CombatStatus {
  ongoing,
  victory,
  defeat,

  /// The hero left on time. Only against a boss of the story with a lock.
  retreat,
}

/// Player actions available on each turn. What each one is good against is in
/// [CombatAnswers].
enum CombatAction {
  /// Fast blow: no Focus cost, restores a little, stops whoever tries to grab.
  basicStrike,

  /// Slow blow: strong, breaks guards, and leaves the hero open.
  heavyStrike,

  /// One of the techniques of the class (costs Focus and has a cooldown).
  classSkill,

  /// Turns a quick blow aside and opens the guard of the enemy.
  parry,

  /// Leaves the way of a heavy blow and opens the guard of the enemy.
  dodge,

  /// Holds: takes less damage, restores Focus and a little health.
  defend,

  /// Spends 1 real-world Inspiration (max 1 per battle) for a guaranteed critical hit.
  heroicInspiration,

  /// Ends whoever lost their footing. Only on a staggered enemy.
  finisher,
}

/// How dangerous the announced blow looks from afar.
enum EnemyIntent { strike, heavyBlow, guard }

/// Type of event recorded in the battle log (resolved to text by the UI).
enum CombatLogKind {
  heroBasicStrike,
  heroHeavyStrike,
  heroFinisher,
  heroClassSkill,
  heroDefend,

  /// A technique without a blow.
  heroTechnique,
  heroParry,
  heroParryFailed,
  heroEvade,
  heroEvadeFailed,

  /// Reacted to a blow that was not coming.
  heroWaited,
  heroCondition,
  heroConditionTick,
  heroInspirationStrike,
  heroCriticalFumble,
  enemyStrike,
  enemyHeavyBlow,
  enemyGuard,
  enemyCharge,
  enemyCounter,

  /// Waited for an attack that did not come.
  enemyWaited,
  enemyFeeds,
  enemyInterrupted,
  guardBroken,
  enemyStaggered,
  enemyPhase,
  enemyCondition,
  enemyConditionTick,
  enemyStunned,
  enemyDodged,
  heroDodged,
  legendaryCounter,
  legendaryBleedTick,
  legendaryPhaseShift,
  legendaryPlateBroken,
  legendaryBarrierPierced,
  legendaryFocusDrain,
  legendarySurge,

  // Boss fights of the story (see story_fight.dart)
  allyStrike,
  allyMissed,
  allyMoment,
  allyHurt,
  allyFell,

  /// The blow of the hero stopped at the lock.
  lockHeld,
  houseLuck,
  houseHeal,
  houseBlow,
  retreat,
  victory,
  defeat,
}

/// Outcome classification of a `1d20 + modifier` roll.
enum D20Outcome {
  /// Natural 20 (or Heroic Inspiration guaranteed critical): automatic hit and 2x damage.
  criticalHit,

  /// Total roll (`d20 + attributeModifier + proficiencyBonus`) >= target AC/DC.
  hit,

  /// Total roll < target AC/DC (and not a Natural 1 or 20).
  miss,

  /// Natural 1: catastrophic failure (automatic miss and self-opening recoil).
  criticalFumble,
}

/// Immutable snapshot of a single D&D 5e `1d20` check or attack roll.
final class D20RollResult {
  const D20RollResult({
    required this.naturalRoll,
    required this.attribute,
    required this.attributeModifier,
    required this.proficiencyBonus,
    required this.targetNumber,
    required this.outcome,
  });

  /// Face shown on the 20-sided die (`1..20`).
  final int naturalRoll;

  /// Attribute added to the roll.
  final Attribute attribute;

  /// Classic D&D 5e modifier `floor((score - 10) / 2)`.
  final int attributeModifier;

  /// Level-based proficiency bonus (`+2` to `+6`).
  final int proficiencyBonus;

  /// Target Armor Class (AC) or Difficulty Class (DC).
  final int targetNumber;

  /// Resulting outcome of the roll.
  final D20Outcome outcome;

  int get totalBonus => attributeModifier + proficiencyBonus;
  int get totalRoll => naturalRoll + totalBonus;
  bool get isHit =>
      outcome == D20Outcome.criticalHit || outcome == D20Outcome.hit;
  bool get isCriticalHit => outcome == D20Outcome.criticalHit;
  bool get isCriticalFumble => outcome == D20Outcome.criticalFumble;
}

/// Structured, language-neutral combat log entry.
final class CombatLogEntry {
  const CombatLogEntry({
    required this.turn,
    required this.kind,
    this.damage = 0,
    this.heal = 0,
    this.isCritical = false,
    this.skillId,
    this.roll,
    this.moveId,
    this.condition,
  });

  final int turn;
  final CombatLogKind kind;
  final int damage;
  final int heal;
  final bool isCritical;
  final String? skillId;
  final D20RollResult? roll;

  /// Blow of the enemy, see [EnemyMove].
  final String? moveId;
  final CombatCondition? condition;
}

/// Cosmetic and title reward unlocked by defeating an Arena opponent or
/// Tournament tier. Never grants XP (Decision #40).
final class CombatReward {
  const CombatReward({
    required this.titleId,
    required this.cosmeticId,
  });

  /// Unlockable hero title key (`combatTitle.<titleId>`).
  final String titleId;

  /// Unlockable cosmetic item key (`combatCosmetic.<cosmeticId>`).
  final String cosmeticId;
}

/// Static definition of an NPC challenger in the Arena.
final class ArenaOpponent {
  const ArenaOpponent({
    required this.id,
    required this.recommendedLevel,
    required this.maxHp,
    required this.attack,
    required this.defense,
    required this.initiative,
    required this.dodgeChance,
    required this.reward,
  });

  final String id;
  final int recommendedLevel;
  final int maxHp;
  final int attack;
  final int defense;
  final int initiative;
  final double dodgeChance;
  final CombatReward reward;

  /// Target Armor Class (AC) in D&D 5e (`1d20 + attackBonus >= armorClass`).
  int get armorClass =>
      (9 + (defense ~/ 2) + (dodgeChance * 15).round()).clamp(10, 20);
}

/// Built-in catalog of Arena NPCs.
abstract final class ArenaCatalog {
  static const List<ArenaOpponent> opponents = [
    ArenaOpponent(
      id: 'npc_ash_recruit',
      recommendedLevel: 1,
      maxHp: 48,
      attack: 11,
      defense: 2,
      initiative: 9,
      dodgeChance: 0.04,
      reward: CombatReward(
        titleId: 'title_pit_initiate',
        cosmeticId: 'cosmetic_rusted_crest',
      ),
    ),
    ArenaOpponent(
      id: 'npc_iron_sentinel',
      recommendedLevel: 3,
      maxHp: 78,
      attack: 17,
      defense: 6,
      initiative: 8,
      dodgeChance: 0.03,
      reward: CombatReward(
        titleId: 'title_iron_breaker',
        cosmeticId: 'cosmetic_iron_pauldrons',
      ),
    ),
    ArenaOpponent(
      id: 'npc_shadow_duelist',
      recommendedLevel: 5,
      maxHp: 90,
      attack: 19,
      defense: 4,
      initiative: 15,
      dodgeChance: 0.16,
      reward: CombatReward(
        titleId: 'title_shadow_hunter',
        cosmeticId: 'cosmetic_obsidian_cloak',
      ),
    ),
    ArenaOpponent(
      id: 'npc_blood_inquisitor',
      recommendedLevel: 8,
      maxHp: 130,
      attack: 27,
      defense: 8,
      initiative: 12,
      dodgeChance: 0.08,
      reward: CombatReward(
        titleId: 'title_crimson_victor',
        cosmeticId: 'cosmetic_crimson_halo',
      ),
    ),
    ArenaOpponent(
      id: 'npc_hollow_archmage',
      recommendedLevel: 12,
      maxHp: 180,
      attack: 36,
      defense: 9,
      initiative: 14,
      dodgeChance: 0.10,
      reward: CombatReward(
        titleId: 'title_spell_shatterer',
        cosmeticId: 'cosmetic_runic_aura',
      ),
    ),
    ArenaOpponent(
      id: 'npc_forge_colossus',
      recommendedLevel: 16,
      maxHp: 240,
      attack: 45,
      defense: 15,
      initiative: 10,
      dodgeChance: 0.05,
      reward: CombatReward(
        titleId: 'title_arena_champion',
        cosmeticId: 'cosmetic_ember_crown',
      ),
    ),
  ];

  static ArenaOpponent? byId(String id) {
    for (final npc in opponents) {
      if (npc.id == id) return npc;
    }
    return null;
  }
}

/// Multi-round Tournament (Gauntlet) bracket definition.
///
/// Opponents scale up or down according to [statScale] so early tournaments
/// are accessible and high-tier tournaments challenge end-game heroes.
/// Never grants XP (Decision #40); awards a prestige [reward] upon winning
/// all rounds.
final class TournamentDefinition {
  const TournamentDefinition({
    required this.id,
    required this.recommendedLevel,
    required this.statScale,
    required this.opponentIds,
    required this.reward,
  });

  final String id;
  final int recommendedLevel;

  /// Multiplier applied to each opponent's HP, attack, and defense.
  final double statScale;

  /// Ordered list of [ArenaOpponent.id]s fought sequentially in this bracket.
  final List<String> opponentIds;

  /// Prestige title and cosmetic unlocked when all rounds are cleared.
  final CombatReward reward;

  /// Builds the scaled sequence of opponents for this tournament.
  List<ArenaOpponent> get scaledOpponents => [
        for (final npcId in opponentIds)
          if (ArenaCatalog.byId(npcId) case final base?)
            ArenaOpponent(
              id: base.id,
              recommendedLevel: recommendedLevel,
              maxHp: math.max(10, (base.maxHp * statScale).round()),
              attack: math.max(2, (base.attack * statScale).round()),
              defense: math.max(0, (base.defense * statScale).round()),
              initiative: base.initiative,
              dodgeChance: base.dodgeChance,
              reward: reward,
            ),
      ];
}

/// Catalog of Forge Tournaments.
abstract final class TournamentCatalog {
  static const List<TournamentDefinition> tournaments = [
    TournamentDefinition(
      id: 'tournament_bronze',
      recommendedLevel: 3,
      statScale: 0.85,
      opponentIds: [
        'npc_ash_recruit',
        'npc_iron_sentinel',
        'npc_shadow_duelist',
      ],
      reward: CombatReward(
        titleId: 'title_bronze_gladiator',
        cosmeticId: 'cosmetic_bronze_laurel',
      ),
    ),
    TournamentDefinition(
      id: 'tournament_silver',
      recommendedLevel: 7,
      statScale: 1.00,
      opponentIds: [
        'npc_iron_sentinel',
        'npc_shadow_duelist',
        'npc_blood_inquisitor',
      ],
      reward: CombatReward(
        titleId: 'title_iron_champion',
        cosmeticId: 'cosmetic_steel_crest',
      ),
    ),
    TournamentDefinition(
      id: 'tournament_crimson',
      recommendedLevel: 12,
      statScale: 1.15,
      opponentIds: [
        'npc_shadow_duelist',
        'npc_blood_inquisitor',
        'npc_hollow_archmage',
      ],
      reward: CombatReward(
        titleId: 'title_crimson_warlord',
        cosmeticId: 'cosmetic_blood_mantle',
      ),
    ),
    TournamentDefinition(
      id: 'tournament_obsidian',
      recommendedLevel: 16,
      statScale: 1.30,
      opponentIds: [
        'npc_blood_inquisitor',
        'npc_hollow_archmage',
        'npc_forge_colossus',
        'npc_forge_colossus',
      ],
      reward: CombatReward(
        titleId: 'title_grand_monarch',
        cosmeticId: 'cosmetic_obsidian_wings',
      ),
    ),
  ];

  static TournamentDefinition? byId(String id) {
    for (final t in tournaments) {
      if (t.id == id) return t;
    }
    return null;
  }
}

/// Active multi-round Tournament state.
final class TournamentRun {
  const TournamentRun({
    required this.tournament,
    required this.rounds,
    required this.roundIndex,
    required this.encounter,
  });

  final TournamentDefinition tournament;
  final List<ArenaOpponent> rounds;
  final int roundIndex;
  final CombatEncounter encounter;

  int get currentRoundNumber => roundIndex + 1;
  int get totalRounds => rounds.length;
  bool get hasNextRound => roundIndex + 1 < rounds.length;

  /// True when the current round was won and another opponent awaits.
  bool get isRoundVictory =>
      encounter.status == CombatStatus.victory && hasNextRound;

  /// True when the final round of the tournament has been won.
  bool get isTournamentVictory =>
      encounter.status == CombatStatus.victory && !hasNextRound;
}

/// Single room/node inside a [DungeonDefinition] that challenges one of the
/// hero's 6 real-world D&D attributes (`1d20 + mod + proficiency >= difficultyClass`).
final class DungeonRoom {
  const DungeonRoom({
    required this.id,
    required this.attribute,
    required this.difficultyClass,
  });

  final String id;
  final Attribute attribute;
  final int difficultyClass;
}

/// Creatures that only live in dungeons: they are not listed as Arena duels.
abstract final class DungeonMonsterCatalog {
  static const List<ArenaOpponent> monsters = [
    // Fast and lightly armored: hits more often than the Iron Sentinel, but
    // is easier to wound.
    ArenaOpponent(
      id: 'npc_crypt_ghoul',
      recommendedLevel: 3,
      maxHp: 80,
      attack: 14,
      defense: 3,
      initiative: 13,
      dodgeChance: 0.10,
      // Replaced by the reward of the dungeon it guards.
      reward: CombatReward(
        titleId: 'title_crypt_delver',
        cosmeticId: 'cosmetic_crypt_lantern',
      ),
    ),
  ];

  static ArenaOpponent? byId(String id) {
    for (final monster in monsters) {
      if (monster.id == id) return monster;
    }
    return null;
  }
}

/// Static definition of a multi-room Dungeon culminating in a Boss fight.
///
/// Never grants XP (Decision #40); awards a prestige [reward] upon defeating
/// the final Boss.
final class DungeonDefinition {
  const DungeonDefinition({
    required this.id,
    required this.recommendedLevel,
    required this.rooms,
    required this.bossId,
    required this.statScale,
    required this.reward,
  });

  final String id;
  final int recommendedLevel;
  final List<DungeonRoom> rooms;
  final String bossId;
  final double statScale;
  final CombatReward reward;

  /// Boss opponent scaled for this dungeon's tier.
  ArenaOpponent get scaledBoss {
    final base = DungeonMonsterCatalog.byId(bossId) ??
        ArenaCatalog.byId(bossId) ??
        ArenaCatalog.opponents.first;
    return ArenaOpponent(
      id: base.id,
      recommendedLevel: recommendedLevel,
      maxHp: math.max(15, (base.maxHp * statScale).round()),
      attack: math.max(3, (base.attack * statScale).round()),
      defense: math.max(0, (base.defense * statScale).round()),
      initiative: base.initiative,
      dodgeChance: base.dodgeChance,
      reward: reward,
    );
  }
}

/// Built-in catalog of Forge Dungeons (Stage 5D).
abstract final class DungeonCatalog {
  static const List<DungeonDefinition> dungeons = [
    DungeonDefinition(
      id: 'dungeon_sunken_crypt',
      recommendedLevel: 3,
      statScale: 0.90,
      rooms: [
        DungeonRoom(
          id: 'room_crypt_pendulum',
          attribute: Attribute.dexterity,
          difficultyClass: 11,
        ),
        DungeonRoom(
          id: 'room_crypt_altar',
          attribute: Attribute.wisdom,
          difficultyClass: 11,
        ),
        DungeonRoom(
          id: 'room_crypt_gate',
          attribute: Attribute.strength,
          difficultyClass: 11,
        ),
      ],
      bossId: 'npc_crypt_ghoul',
      reward: CombatReward(
        titleId: 'title_crypt_delver',
        cosmeticId: 'cosmetic_crypt_lantern',
      ),
    ),
    DungeonDefinition(
      id: 'dungeon_arcane_sanctum',
      recommendedLevel: 8,
      statScale: 0.95,
      rooms: [
        DungeonRoom(
          id: 'room_sanctum_runes',
          attribute: Attribute.intelligence,
          difficultyClass: 13,
        ),
        DungeonRoom(
          id: 'room_sanctum_miasma',
          attribute: Attribute.constitution,
          difficultyClass: 13,
        ),
        DungeonRoom(
          id: 'room_sanctum_oath',
          attribute: Attribute.charisma,
          difficultyClass: 13,
        ),
      ],
      bossId: 'npc_hollow_archmage',
      reward: CombatReward(
        titleId: 'title_sanctum_breaker',
        cosmeticId: 'cosmetic_arcane_sigil',
      ),
    ),
    DungeonDefinition(
      id: 'dungeon_abyssal_forge',
      recommendedLevel: 14,
      statScale: 1.12,
      rooms: [
        DungeonRoom(
          id: 'room_abyss_chains',
          attribute: Attribute.strength,
          difficultyClass: 15,
        ),
        DungeonRoom(
          id: 'room_abyss_magma',
          attribute: Attribute.dexterity,
          difficultyClass: 15,
        ),
        DungeonRoom(
          id: 'room_abyss_eye',
          attribute: Attribute.wisdom,
          difficultyClass: 15,
        ),
      ],
      bossId: 'npc_forge_colossus',
      reward: CombatReward(
        titleId: 'title_abyss_conqueror',
        cosmeticId: 'cosmetic_abyssal_flame',
      ),
    ),
  ];

  static DungeonDefinition? byId(String id) {
    for (final d in dungeons) {
      if (d.id == id) return d;
    }
    return null;
  }
}

/// Active multi-room Dungeon expedition state.
final class DungeonRun {
  const DungeonRun({
    required this.dungeon,
    required this.hero,
    required this.roomIndex,
    required this.heroHp,
    required this.heroFocus,
    required this.blessingsEarned,
    required this.availableInspiration,
    this.lastRoomRoll,
    this.lastRoomBypassed = false,
    this.lastRoomDeltaHp = 0,
    this.roomResolved = false,
    this.bossEncounter,
  });

  final DungeonDefinition dungeon;
  final CombatStats hero;
  final int roomIndex;
  final int heroHp;
  final int heroFocus;
  final int blessingsEarned;
  final int availableInspiration;
  final D20RollResult? lastRoomRoll;
  final bool lastRoomBypassed;
  final int lastRoomDeltaHp;
  final bool roomResolved;
  final CombatEncounter? bossEncounter;

  bool get inBossPhase => bossEncounter != null;
  int get currentRoomNumber => roomIndex + 1;
  int get totalRooms => dungeon.rooms.length;
  DungeonRoom get currentRoom => dungeon.rooms[roomIndex];
  bool get isDungeonVictory =>
      bossEncounter != null && bossEncounter!.status == CombatStatus.victory;
  bool get isDungeonDefeat =>
      heroHp <= 0 ||
      (bossEncounter != null && bossEncounter!.status == CombatStatus.defeat);
}

/// Derived combat numbers of the hero from their real-world D&D attributes.
///
/// Every attribute has a clear role:
/// - **STR**: physical strike power and guard penetration.
/// - **DEX**: initiative, Armor Class (AC), dodge chance, and agile strike power.
/// - **CON**: maximum HP, Armor Class (AC), and physical defense.
/// - **INT**: maximum Focus pool and arcane strike power.
/// - **WIS**: healing efficiency, defend recovery, and counter-insight.
/// - **CHA**: critical chance, buff/debuff potency, and Heroic Inspiration power.
final class CombatStats {
  const CombatStats({
    required this.level,
    required this.characterClass,
    required this.scores,
    required this.maxHp,
    required this.maxFocus,
    required this.defense,
    required this.initiative,
    required this.dodgeChance,
    required this.critChance,
    required this.healBonus,
    required this.presenceMultiplier,
    this.vigor = 1,
  });

  factory CombatStats.fromHero({
    required int level,
    required CharacterClass characterClass,
    required Map<Attribute, int> attributeScores,
  }) {
    int scoreOf(Attribute a) =>
        attributeScores[a] ?? XpRules.baseAttributeScore;
    int aboveBase(Attribute a) =>
        math.max(0, scoreOf(a) - XpRules.baseAttributeScore);

    final strAbove = aboveBase(Attribute.strength);
    final dexAbove = aboveBase(Attribute.dexterity);
    final conAbove = aboveBase(Attribute.constitution);
    final intAbove = aboveBase(Attribute.intelligence);
    final wisAbove = aboveBase(Attribute.wisdom);
    final chaAbove = aboveBase(Attribute.charisma);

    final safeLevel = level.clamp(1, XpRules.maxCharacterLevel);
    final maxHp = 42 + safeLevel * 8 + conAbove * 6 + strAbove * 2;
    final maxFocus = 20 + safeLevel * 2 + intAbove * 3 + wisAbove * 2;
    final defense = 2 + safeLevel + conAbove * 2 + (strAbove ~/ 2);
    final initiative =
        scoreOf(Attribute.dexterity) + Progression.calculateModifier(scoreOf(Attribute.wisdom));
    final dodgeChance = (0.05 + dexAbove * 0.015).clamp(0.05, 0.35);
    final critChance =
        (0.08 + dexAbove * 0.01 + chaAbove * 0.015).clamp(0.08, 0.45);
    final healBonus = 4 + wisAbove * 3 + conAbove;
    final presenceMultiplier = 1.0 + (chaAbove * 0.03).clamp(0.0, 0.45);

    return CombatStats(
      level: safeLevel,
      characterClass: characterClass,
      scores: {
        for (final a in Attribute.values) a: scoreOf(a),
      },
      maxHp: maxHp,
      maxFocus: maxFocus,
      defense: defense,
      initiative: initiative,
      dodgeChance: dodgeChance,
      critChance: critChance,
      healBonus: healBonus,
      presenceMultiplier: presenceMultiplier,
    );
  }

  final int level;
  final CharacterClass characterClass;
  final Map<Attribute, int> scores;
  final int maxHp;
  final int maxFocus;
  final int defense;
  final int initiative;
  final double dodgeChance;
  final double critChance;
  final int healBonus;
  final double presenceMultiplier;

  /// Part of the damage the hero still has the strength to deal.
  final double vigor;

  /// Classic D&D 5e proficiency bonus (`+2` at Lv 1–4 up to `+6` at Lv 17–20).
  int get proficiencyBonus => 2 + ((level - 1) ~/ 4);

  /// Same hero with only [factor] of the maximum health.
  CombatStats withHealthFactor(double factor) => factor == 1 ? this : _copy(health: factor);

  /// Same hero dealing only [vigor] of the damage.
  CombatStats withVigor(double vigor) => vigor == 1 ? this : _copy(vigor: vigor);

  CombatStats _copy({double health = 1, double? vigor}) => CombatStats(
          level: level,
          characterClass: characterClass,
          scores: scores,
          maxHp: math.max(1, (maxHp * health).round()),
          maxFocus: maxFocus,
          defense: defense,
          initiative: initiative,
          dodgeChance: dodgeChance,
          critChance: critChance,
          healBonus: healBonus,
          presenceMultiplier: presenceMultiplier,
          vigor: vigor ?? this.vigor,
        );

  /// Classic D&D 5e Armor Class (`10 + mod(DEX) + mod(CON)/2`).
  int get armorClass {
    final dexMod = attackModifierFor(Attribute.dexterity);
    final conMod = attackModifierFor(Attribute.constitution);
    return (10 + dexMod + (conMod ~/ 2)).clamp(10, 25);
  }

  /// D&D 5e attribute modifier `floor((score - 10) / 2)` for [attribute].
  int attackModifierFor(Attribute attribute) =>
      Progression.calculateModifier(
        scores[attribute] ?? XpRules.baseAttributeScore,
      );

  /// Total D20 attack/check bonus (`attributeModifier + proficiencyBonus`).
  int attackBonusFor(Attribute attribute) =>
      proficiencyBonus + attackModifierFor(attribute);

  /// Attribute that powers the hero's primary attack (class primary, or the
  /// highest attribute for Adventurer).
  Attribute get primaryAttackAttribute {
    if (characterClass.primary != null) return characterClass.primary!;
    var best = Attribute.strength;
    var bestScore = -1;
    for (final a in Attribute.values) {
      final s = scores[a] ?? XpRules.baseAttributeScore;
      if (s > bestScore) {
        bestScore = s;
        best = a;
      }
    }
    return best;
  }

  /// Attribute behind a [CombatAction.parry] or a [CombatAction.dodge].
  Attribute reactionAttribute(CombatAction reaction) => _best(
        reaction == CombatAction.parry
            ? const [Attribute.strength, Attribute.dexterity, Attribute.constitution]
            : const [Attribute.dexterity, Attribute.wisdom],
      );

  Attribute _best(List<Attribute> options) => options.reduce(
        (a, b) => attackModifierFor(b) > attackModifierFor(a) ? b : a,
      );

  /// Base offensive power for an attack scaling with [attribute].
  double attackPowerFor(Attribute attribute) {
    final primary = scores[attribute] ?? XpRules.baseAttributeScore;
    final primaryAbove = math.max(0, primary - XpRules.baseAttributeScore);
    final secondaryAttr = characterClass.secondary;
    final secondaryAbove = secondaryAttr == null
        ? 0
        : math.max(
            0,
            (scores[secondaryAttr] ?? XpRules.baseAttributeScore) -
                XpRules.baseAttributeScore,
          );
    return (10 + level * 2 + primaryAbove * 3 + secondaryAbove * 1.5) *
        presenceMultiplier *
        vigor;
  }
}

/// Immutable snapshot of an ongoing or finished 1v1 combat encounter.
final class CombatEncounter {
  const CombatEncounter({
    required this.hero,
    required this.opponent,
    this.turn = 1,
    required this.heroHp,
    required this.heroFocus,
    required this.enemyHp,
    required this.nextMove,
    this.cooldowns = const {},
    this.heroBuffTurns = 0,
    this.heroDefending = false,
    this.enemyWeakenTurns = 0,
    this.enemyStunned = false,
    this.availableInspiration = 0,
    this.inspirationUsed = false,
    this.status = CombatStatus.ongoing,
    this.log = const [],
    this.lastRoll,
    this.legendaryBoss,
    this.weaknessStacks = 0,
    this.legendaryBarrierTurns = 0,
    this.legendaryPlateStacks = 0,
    this.legendaryPhase = 1,
    this.heroBleedStacks = 0,
    this.lastHeroAction,
    this.repeatedHeroActionCount = 0,
    this.legendaryExposedTurns = 0,
    this.story,
    this.enemyPhase = 1,
    this.enemyPoise = 0,
    this.staggers = 0,
    this.isEnemyStaggered = false,
    this.hasOpening = false,
    this.heroConditions = const {},
    this.enemyConditions = const {},
    this.seenMoves = const {},
    this.habits = const [],
  });

  final CombatStats hero;
  final ArenaOpponent opponent;
  final int turn;
  final int heroHp;
  final int heroFocus;
  final int enemyHp;
  /// The blow the enemy announced for this turn.
  final EnemyMove nextMove;
  /// Turns until each technique can be used again, by id.
  final Map<String, int> cooldowns;
  final int heroBuffTurns;
  final bool heroDefending;
  final int enemyWeakenTurns;
  final bool enemyStunned;
  final int availableInspiration;
  final bool inspirationUsed;
  final CombatStatus status;
  final List<CombatLogEntry> log;
  /// Latest `1d20` rolled by the hero.
  final D20RollResult? lastRoll;
  /// Boss whose mechanics drive this fight, if any.
  final LegendaryBossSpec? legendaryBoss;
  /// Real-world weekly habit seals (`0..7`) weakening this boss.
  final int weaknessStacks;
  final int legendaryBarrierTurns;
  final int legendaryPlateStacks;
  final int legendaryPhase;
  final int heroBleedStacks;
  final CombatAction? lastHeroAction;
  final int repeatedHeroActionCount;
  final int legendaryExposedTurns;
  /// What the campaign brings to this fight, if it is one of its bosses.
  final StoryFight? story;
  /// Second half of the fight: the enemy shows other blows.
  final int enemyPhase;
  /// Impact taken so far. At [poiseLimit] the enemy loses its footing.
  final int enemyPoise;
  /// Times it already fell: each one makes the next harder.
  final int staggers;
  /// The enemy is down for this turn: the moment of the finisher.
  final bool isEnemyStaggered;
  /// The last answer was perfect, and the next attack hurts more.
  final bool hasOpening;
  /// Lasting effects, in turns. Bleeding of the hero is in [heroBleedStacks].
  final Map<CombatCondition, int> heroConditions;
  final Map<CombatCondition, int> enemyConditions;
  /// Blows the hero already saw land: now they know what they are.
  final Set<String> seenMoves;
  /// Last actions of the hero. The enemy watches.
  final List<CombatAction> habits;

  /// The hero saw the lock at work and may leave.
  bool get canRetreat =>
      status == CombatStatus.ongoing &&
      (story?.isLocked ?? false) &&
      story!.hasNoticedLock;

  bool get isLegendary => legendaryBoss != null;

  /// Dynamic Armor Class factoring active Legendary barriers, plates,
  /// tactical adaptation, and post-surge / all-out vow vulnerabilities.
  int get effectiveArmorClass {
    var ac = opponent.armorClass;
    if (legendaryBarrierTurns > 0) ac += 4;
    if (legendaryPlateStacks > 0) ac += math.min(4, legendaryPlateStacks);
    if (legendaryBoss?.hasMechanic(LegendaryMechanicKind.tacticalAdaptation) ==
            true &&
        repeatedHeroActionCount >= 2) {
      ac += 3;
    }
    if (legendaryExposedTurns > 0) ac -= 3;
    if (enemyConditions.containsKey(CombatCondition.slow)) ac -= 2;
    if (legendaryBoss?.hasMechanic(LegendaryMechanicKind.telegraphedTriad) ==
            true &&
        enemyHp <= (opponent.maxHp * 0.35).round()) {
      ac -= 3;
    }
    return ac.clamp(8, 28);
  }

  /// Number an attack has to reach.
  int attackTarget(CombatAction action) =>
      effectiveArmorClass +
      (action == CombatAction.heavyStrike ? XpRules.heavyStrikePenalty : 0) +
      (heroConditions.containsKey(CombatCondition.fear) ? XpRules.fearPenalty : 0);

  /// Number a parry or a dodge has to reach.
  int get reactionTarget =>
      XpRules.reactionDifficulty +
      opponent.recommendedLevel ~/ 4 +
      (heroConditions.containsKey(CombatCondition.slow) ? XpRules.slowPenalty : 0);

  /// The die the hero throws for [action], or null when there is none.
  ({Attribute attribute, int target})? rollFor(CombatAction action, {ClassSkill? skill}) =>
      switch (action) {
        CombatAction.defend => null,
        CombatAction.parry || CombatAction.dodge =>
          isEnemyStaggered || enemyStunned || !nextMove.isAttack
              ? null
              : (attribute: hero.reactionAttribute(action), target: reactionTarget),
        CombatAction.classSkill when !(skill ?? this.skill).isAttack => null,
        CombatAction.classSkill => (
            attribute: (skill ?? this.skill).scalesWith ?? hero.primaryAttackAttribute,
            target: attackTarget(action),
          ),
        _ => (attribute: hero.primaryAttackAttribute, target: attackTarget(action)),
      };

  /// What happened in the last turn played.
  List<CombatLogEntry> get lastTurn =>
      [for (final e in log) if (e.turn == log.last.turn) e];

  EnemyRepertoire get repertoire => EnemyRepertoire.of(opponent.id);

  int get poiseLimit =>
      (repertoire.poise * (1 + staggers * XpRules.poiseGrowth)).round();

  /// What the enemy seems to be doing: a feint shows another blow.
  EnemyMove get announced => repertoire.move(nextMove.looksLike) ?? nextMove;

  /// Whether the way the enemy moves says something to the hero. Bosses of the
  /// story only do it to whoever studied them, or already took that blow.
  bool get seesTell =>
      (story?.seesBlow ?? true) || seenMoves.contains(announced.id);

  /// Whether the hero knows what the announced blow is.
  bool get knowsBlow =>
      (story?.seesBlow ?? false) || seenMoves.contains(announced.id);

  /// The hero already fell for a feint that began like this.
  bool get mayBeFeint => repertoire.moves
      .any((m) => m.looksLike == announced.id && seenMoves.contains(m.id));

  EnemyIntent get enemyIntent => switch (nextMove.kind) {
        BlowKind.guard || BlowKind.charge || BlowKind.counter => EnemyIntent.guard,
        _ => nextMove.kind == BlowKind.heavy || nextMove.power >= XpRules.heavyLookingPower
            ? EnemyIntent.heavyBlow
            : EnemyIntent.strike,
      };

  /// Techniques of the class, with the ones still to be learned.
  List<ClassSkill> get skills => ClassSkillCatalog.allFor(hero.characterClass);

  /// The signature technique.
  ClassSkill get skill => skills.first;

  int cooldownOf(ClassSkill skill) => cooldowns[skill.id] ?? 0;

  int get heroSkillCooldown => cooldownOf(skill);

  bool canUse(ClassSkill skill) =>
      status == CombatStatus.ongoing &&
      skill.characterClass == hero.characterClass &&
      hero.level >= skill.unlockLevel &&
      cooldownOf(skill) <= 0 &&
      heroFocus >= skill.focusCost;

  bool get canUseClassSkill => canUse(skill);

  bool get canUseHeavyStrike =>
      status == CombatStatus.ongoing && heroFocus >= XpRules.heavyStrikeFocus;

  bool get canUseInspiration =>
      status == CombatStatus.ongoing &&
      !inspirationUsed &&
      availableInspiration > 0;

  CombatEncounter copyWith({
    int? turn,
    int? heroHp,
    int? heroFocus,
    int? enemyHp,
    EnemyMove? nextMove,
    Map<String, int>? cooldowns,
    int? heroBuffTurns,
    bool? heroDefending,
    int? enemyWeakenTurns,
    bool? enemyStunned,
    int? availableInspiration,
    bool? inspirationUsed,
    CombatStatus? status,
    List<CombatLogEntry>? log,
    D20RollResult? Function()? lastRoll,
    int? legendaryBarrierTurns,
    int? legendaryPlateStacks,
    int? legendaryPhase,
    int? heroBleedStacks,
    CombatAction? lastHeroAction,
    int? repeatedHeroActionCount,
    int? legendaryExposedTurns,
    StoryFight? story,
    int? enemyPhase,
    int? enemyPoise,
    int? staggers,
    bool? isEnemyStaggered,
    bool? hasOpening,
    Map<CombatCondition, int>? heroConditions,
    Map<CombatCondition, int>? enemyConditions,
    Set<String>? seenMoves,
    List<CombatAction>? habits,
  }) =>
      CombatEncounter(
        hero: hero,
        opponent: opponent,
        turn: turn ?? this.turn,
        heroHp: heroHp ?? this.heroHp,
        heroFocus: heroFocus ?? this.heroFocus,
        enemyHp: enemyHp ?? this.enemyHp,
        nextMove: nextMove ?? this.nextMove,
        cooldowns: cooldowns ?? this.cooldowns,
        heroBuffTurns: heroBuffTurns ?? this.heroBuffTurns,
        heroDefending: heroDefending ?? this.heroDefending,
        enemyWeakenTurns: enemyWeakenTurns ?? this.enemyWeakenTurns,
        enemyStunned: enemyStunned ?? this.enemyStunned,
        availableInspiration: availableInspiration ?? this.availableInspiration,
        inspirationUsed: inspirationUsed ?? this.inspirationUsed,
        status: status ?? this.status,
        log: log ?? this.log,
        lastRoll: lastRoll == null ? this.lastRoll : lastRoll(),
        legendaryBoss: legendaryBoss,
        weaknessStacks: weaknessStacks,
        legendaryBarrierTurns: legendaryBarrierTurns ?? this.legendaryBarrierTurns,
        legendaryPlateStacks: legendaryPlateStacks ?? this.legendaryPlateStacks,
        legendaryPhase: legendaryPhase ?? this.legendaryPhase,
        heroBleedStacks: heroBleedStacks ?? this.heroBleedStacks,
        lastHeroAction: lastHeroAction ?? this.lastHeroAction,
        repeatedHeroActionCount: repeatedHeroActionCount ?? this.repeatedHeroActionCount,
        legendaryExposedTurns: legendaryExposedTurns ?? this.legendaryExposedTurns,
        story: story ?? this.story,
        enemyPhase: enemyPhase ?? this.enemyPhase,
        enemyPoise: enemyPoise ?? this.enemyPoise,
        staggers: staggers ?? this.staggers,
        isEnemyStaggered: isEnemyStaggered ?? this.isEnemyStaggered,
        hasOpening: hasOpening ?? this.hasOpening,
        heroConditions: heroConditions ?? this.heroConditions,
        enemyConditions: enemyConditions ?? this.enemyConditions,
        seenMoves: seenMoves ?? this.seenMoves,
        habits: habits ?? this.habits,
      );
}

/// Rules for daily Arena entry tokens earned from real-world habits.
abstract final class ArenaTokenRules {
  /// Total Arena entries earned for today:
  /// - [XpRules.arenaFreeDailyEntries] free daily entries;
  /// - +1 per finished workout today;
  /// - +1 per completed daily quest today;
  /// - +1 when today's water goal or diet check-in is completed.
  static int totalEntriesToday({
    required int workoutsToday,
    required int questsCompletedToday,
    required bool healthHabitDoneToday,
  }) {
    return XpRules.arenaFreeDailyEntries +
        math.max<int>(0, workoutsToday) +
        math.max<int>(0, questsCompletedToday) +
        (healthHabitDoneToday ? 1 : 0);
  }
}

/// Pure-Dart turn-based combat and dungeon engine.
abstract final class CombatEngine {
  /// Rolls a uniform 20-sided die (`1..20`).
  ///
  /// Maps `0 -> 20` and `1..19 -> 1..19` so every face has exact `1/20`
  /// probability under `math.Random` while `nextInt(20) == 19` in deterministic
  /// test stubs yields `19` (a strong non-critical hit).
  static int rollD20([math.Random? random]) {
    final rng = random ?? math.Random();
    final raw = rng.nextInt(20);
    return raw == 0 ? 20 : raw;
  }

  /// Evaluates a D&D 5e `1d20 + attributeModifier + proficiencyBonus` roll
  /// against [targetNumber] (Armor Class or Difficulty Class).
  static D20RollResult resolveD20Check({
    required CombatStats hero,
    required Attribute attribute,
    required int targetNumber,
    required int naturalRoll,
    bool forceCritical = false,
  }) {
    final clamped = naturalRoll.clamp(1, 20);
    final mod = hero.attackModifierFor(attribute);
    final prof = hero.proficiencyBonus;
    final total = clamped + mod + prof;

    final D20Outcome outcome;
    if (clamped == 20 || (forceCritical && clamped > 1)) {
      outcome = D20Outcome.criticalHit;
    } else if (clamped == 1) {
      outcome = D20Outcome.criticalFumble;
    } else if (total >= targetNumber) {
      outcome = D20Outcome.hit;
    } else {
      outcome = D20Outcome.miss;
    }

    return D20RollResult(
      naturalRoll: clamped,
      attribute: attribute,
      attributeModifier: mod,
      proficiencyBonus: prof,
      targetNumber: targetNumber,
      outcome: outcome,
    );
  }

  static EnemyMove _firstMove(String enemyId, math.Random? random, {bool hasPlates = false}) =>
      EnemyMind.choose(
        EnemyRepertoire.of(enemyId),
        turn: 1,
        phase: 1,
        random: random ?? math.Random(),
        hasPlates: hasPlates,
        isWounded: false,
      );

  /// Starts a new 1v1 encounter between [hero] and [opponent].
  static CombatEncounter start({
    required CombatStats hero,
    required ArenaOpponent opponent,
    int availableInspiration = 0,
    int? heroHp,
    int? heroFocus,
    int buffTurns = 0,
    math.Random? random,
  }) =>
      CombatEncounter(
        hero: hero,
        opponent: opponent,
        heroHp: heroHp ?? hero.maxHp,
        heroFocus: heroFocus ?? hero.maxFocus,
        enemyHp: opponent.maxHp,
        heroBuffTurns: buffTurns,
        nextMove: _firstMove(opponent.id, random),
        availableInspiration: math.max(0, availableInspiration),
      );

  /// Starts a Weekly Legendary Boss battle with unique D&D mechanics and
  /// real-world weekly habit seals ([weaknessStacks], `0..7`).
  static CombatEncounter startLegendary({
    required CombatStats hero,
    required LegendaryBossSpec boss,
    int weaknessStacks = 0,
    int availableInspiration = 0,
    math.Random? random,
  }) {
    final seals = weaknessStacks.clamp(0, 7);
    final opponent = boss.instantiate(heroLevel: hero.level, weaknessStacks: seals);
    final plates = boss.hasMechanic(LegendaryMechanicKind.armorPlates)
        ? math.max(1, 4 - (seals ~/ 2))
        : 0;
    return CombatEncounter(
      hero: hero,
      opponent: opponent,
      heroHp: hero.maxHp,
      heroFocus: hero.maxFocus,
      enemyHp: opponent.maxHp,
      nextMove: _firstMove(boss.id, random, hasPlates: plates > 0),
      availableInspiration: math.max(0, availableInspiration),
      legendaryBoss: boss,
      weaknessStacks: seals,
      legendaryBarrierTurns: boss.hasMechanic(LegendaryMechanicKind.infinityBarrier)
          ? math.max(0, 3 - (seals ~/ 2))
          : 0,
      legendaryPlateStacks: plates,
    );
  }

  /// Resolves one full round: what the hero does and the blow the opponent had
  /// announced. See [CombatTurn].
  static CombatEncounter executeTurn(
    CombatEncounter state,
    CombatAction action, {
    String? skillId,
    math.Random? random,
    int? forcedD20,
  }) =>
      state.status != CombatStatus.ongoing
          ? state
          : CombatTurn(state, random ?? math.Random(), forcedD20: forcedD20)
              .play(action, skill: ClassSkillCatalog.byId(skillId));

  /// Leaves a fight against a lock the hero cannot open.
  static CombatEncounter retreat(CombatEncounter e) => e.canRetreat
      ? e.copyWith(
          status: CombatStatus.retreat,
          log: [...e.log, CombatLogEntry(turn: e.turn, kind: CombatLogKind.retreat)],
        )
      : e;

  /// Starts a boss fight of the campaign: [factor] is the strength given by
  /// its stars, and [story] what the hero found out. Weekly Seals do not count.
  static CombatEncounter startStoryBoss({
    required CombatStats hero,
    required LegendaryBossSpec boss,
    required double factor,
    required StoryFight story,
    double enemyHealth = 1,
    double heroHealth = 1,
    int edgeTurns = 0,
    bool rollsDie = false,
    int availableInspiration = 0,
    math.Random? random,
  }) {
    final base = boss.instantiate(heroLevel: hero.level);
    final opponent = ArenaOpponent(
      id: base.id,
      recommendedLevel: base.recommendedLevel,
      maxHp: math.max(1, (base.maxHp * factor * enemyHealth).round()),
      attack: math.max(1, (base.attack * factor).round()),
      defense: math.max(1, (base.defense * factor).round()),
      initiative: base.initiative,
      dodgeChance: base.dodgeChance,
      reward: base.reward,
    );
    final whole = startLegendary(hero: hero, boss: boss, random: random);
    return CombatEncounter(
      hero: hero,
      opponent: opponent,
      heroHp: math.max(1, (hero.maxHp * heroHealth).round()),
      heroFocus: hero.maxFocus,
      enemyHp: opponent.maxHp,
      heroBuffTurns: edgeTurns,
      nextMove: whole.nextMove,
      availableInspiration: math.max(0, availableInspiration),
      legendaryBoss: boss,
      legendaryBarrierTurns: whole.legendaryBarrierTurns,
      legendaryPlateStacks: whole.legendaryPlateStacks,
      story: story.copyWith(
        fullPlates: whole.legendaryPlateStacks,
        houseDie: rollsDie
            ? HouseDice.roll(random ?? math.Random(), loaded: story.isDieLoaded)
            : null,
      ),
    );
  }

  /// Starts a multi-round [tournament] run at round 1.
  static TournamentRun startTournament({
    required CombatStats hero,
    required TournamentDefinition tournament,
    int availableInspiration = 0,
  }) {
    final rounds = tournament.scaledOpponents;
    return TournamentRun(
      tournament: tournament,
      rounds: rounds,
      roundIndex: 0,
      encounter: start(
        hero: hero,
        opponent: rounds.first,
        availableInspiration: availableInspiration,
      ),
    );
  }

  /// Advances a [TournamentRun] to the next opponent after a round victory,
  /// restoring a portion of the hero's HP and Focus.
  static TournamentRun advanceTournamentRound(TournamentRun run) {
    if (!run.isRoundVictory) return run;
    final nextIndex = run.roundIndex + 1;
    final nextOpponent = run.rounds[nextIndex];
    final prev = run.encounter;
    final hpGain =
        (prev.hero.maxHp * XpRules.tournamentBetweenRoundHpRecovery).round();
    final focusGain =
        (prev.hero.maxFocus * XpRules.tournamentBetweenRoundFocusRecovery)
            .round();

    final restoredHp = math.min<int>(prev.hero.maxHp, prev.heroHp + hpGain);
    final restoredFocus =
        math.min<int>(prev.hero.maxFocus, prev.heroFocus + focusGain);

    return TournamentRun(
      tournament: run.tournament,
      rounds: run.rounds,
      roundIndex: nextIndex,
      encounter: start(
        hero: prev.hero,
        opponent: nextOpponent,
        heroHp: restoredHp,
        heroFocus: restoredFocus,
        availableInspiration: prev.availableInspiration,
      ).copyWith(inspirationUsed: prev.inspirationUsed),
    );
  }

  /// Starts a new [dungeon] expedition at room 1.
  static DungeonRun startDungeon({
    required CombatStats hero,
    required DungeonDefinition dungeon,
    int availableInspiration = 0,
  }) {
    return DungeonRun(
      dungeon: dungeon,
      hero: hero,
      roomIndex: 0,
      heroHp: hero.maxHp,
      heroFocus: hero.maxFocus,
      blessingsEarned: 0,
      availableInspiration: math.max(0, availableInspiration),
    );
  }

  /// Resolves the current [DungeonRoom] attribute check using `1d20 + mod + proficiency`.
  static DungeonRun resolveDungeonRoom(
    DungeonRun run, {
    math.Random? random,
    int? forcedD20,
  }) {
    if (run.inBossPhase || run.roomResolved) return run;
    final room = run.currentRoom;
    final nat = forcedD20 ?? rollD20(random);
    final roll = resolveD20Check(
      hero: run.hero,
      attribute: room.attribute,
      targetNumber: room.difficultyClass,
      naturalRoll: nat,
    );

    if (roll.isHit) {
      final mult = roll.isCriticalHit ? 1.5 : 1.0;
      final hpGain =
          (run.hero.maxHp * XpRules.dungeonCheckBlessingHpRecovery * mult)
              .round();
      final focusGain =
          (run.hero.maxFocus * XpRules.dungeonCheckBlessingFocusRecovery * mult)
              .round();
      final nextHp = math.min<int>(run.hero.maxHp, run.heroHp + hpGain);
      final nextFocus =
          math.min<int>(run.hero.maxFocus, run.heroFocus + focusGain);
      return DungeonRun(
        dungeon: run.dungeon,
        hero: run.hero,
        roomIndex: run.roomIndex,
        heroHp: nextHp,
        heroFocus: nextFocus,
        blessingsEarned: run.blessingsEarned + (roll.isCriticalHit ? 2 : 1),
        availableInspiration: run.availableInspiration,
        lastRoomRoll: roll,
        lastRoomBypassed: false,
        lastRoomDeltaHp: nextHp - run.heroHp,
        roomResolved: true,
      );
    } else {
      final mult = roll.isCriticalFumble ? 1.6 : 1.0;
      final trapDmg = math.max(
        2,
        (run.hero.maxHp * XpRules.dungeonCheckTrapDamageFraction * mult)
            .round(),
      );
      // Leave at least 1 HP on normal trap failure, or allow 0 HP if already at 1 HP on fumble.
      final nextHp = roll.isCriticalFumble
          ? math.max<int>(1, run.heroHp - trapDmg)
          : math.max<int>(1, run.heroHp - trapDmg);
      return DungeonRun(
        dungeon: run.dungeon,
        hero: run.hero,
        roomIndex: run.roomIndex,
        heroHp: nextHp,
        heroFocus: run.heroFocus,
        blessingsEarned: run.blessingsEarned,
        availableInspiration: run.availableInspiration,
        lastRoomRoll: roll,
        lastRoomBypassed: false,
        lastRoomDeltaHp: nextHp - run.heroHp,
        roomResolved: true,
      );
    }
  }

  /// Cautiously bypasses the current [DungeonRoom] without rolling the d20,
  /// paying a small stamina toll (`-5% HP`, `-3 Focus`).
  static DungeonRun bypassDungeonRoom(DungeonRun run) {
    if (run.inBossPhase || run.roomResolved) return run;
    final toll = math.max(
      1,
      (run.hero.maxHp * XpRules.dungeonBypassHpFraction).round(),
    );
    final nextHp = math.max<int>(1, run.heroHp - toll);
    final nextFocus = math.max<int>(0, run.heroFocus - 3);
    return DungeonRun(
      dungeon: run.dungeon,
      hero: run.hero,
      roomIndex: run.roomIndex,
      heroHp: nextHp,
      heroFocus: nextFocus,
      blessingsEarned: run.blessingsEarned,
      availableInspiration: run.availableInspiration,
      lastRoomRoll: null,
      lastRoomBypassed: true,
      lastRoomDeltaHp: nextHp - run.heroHp,
      roomResolved: true,
    );
  }

  /// Advances the [DungeonRun] after a resolved room to either the next room
  /// or the final Boss chamber.
  static DungeonRun advanceDungeon(DungeonRun run) {
    if (!run.roomResolved || run.inBossPhase) return run;
    if (run.roomIndex + 1 < run.dungeon.rooms.length) {
      return DungeonRun(
        dungeon: run.dungeon,
        hero: run.hero,
        roomIndex: run.roomIndex + 1,
        heroHp: run.heroHp,
        heroFocus: run.heroFocus,
        blessingsEarned: run.blessingsEarned,
        availableInspiration: run.availableInspiration,
      );
    }

    // Enter Boss Chamber carrying current HP, Focus, and earned blessings as initial buff turns!
    final boss = run.dungeon.scaledBoss;
    return DungeonRun(
      dungeon: run.dungeon,
      hero: run.hero,
      roomIndex: run.roomIndex,
      heroHp: run.heroHp,
      heroFocus: run.heroFocus,
      blessingsEarned: run.blessingsEarned,
      availableInspiration: run.availableInspiration,
      roomResolved: true,
      bossEncounter: start(
        hero: run.hero,
        opponent: boss,
        heroHp: run.heroHp,
        heroFocus: run.heroFocus,
        buffTurns: run.blessingsEarned,
        availableInspiration: run.availableInspiration,
      ),
    );
  }
}
