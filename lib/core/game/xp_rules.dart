/// Centraliza todas as constantes e taxas de balanceamento do motor do jogo.
///
/// Alterar valores aqui rebalanceia o ganho de XP e evolução de forma global.
abstract final class XpRules {
  // --- Esforço Base e Treinos ---
  /// 1 minuto de esforço focado = 1 XP base
  static const double xpPerFocusedMinute = 1.0;

  /// Cada série efetiva de musculação concluída vale 4 XP base
  static const double xpPerWorkoutSet = 4.0;

  /// Bônus épico ao quebrar um Recorde Pessoal (PR) de carga ou volume
  static const double bonusXpPerPersonalRecord = 25.0;

  // --- Multiplicadores de Intensidade (RPE / Esforço Percebido) ---
  static const double intensityLight = 0.75;
  static const double intensityModerate = 1.0;
  static const double intensityHard = 1.25;

  // --- Retornos Decrescentes Diários (por atributo) ---
  // Evita "grind" abusivo e valoriza consistência sobre excessos.
  static const double tier1MaxMinutes = 60.0;  // 0 - 60 -> 100%
  static const double tier2MaxMinutes = 120.0; // 60 - 120 -> 75%
  static const double tier3MaxMinutes = 180.0; // 120 - 180 -> 50%
  static const double tier4MaxMinutes = 300.0; // 180 - 300 -> 25%
  // 300+ -> 0% (teto diário de esforço por atributo atingido)

  static const double tier1Efficiency = 1.0;
  static const double tier2Efficiency = 0.75;
  static const double tier3Efficiency = 0.50;
  static const double tier4Efficiency = 0.25;
  static const double tier5Efficiency = 0.0;

  // --- Missões Diárias ---
  /// Horas de sono que completam sozinhas a missão de Constituição.
  static const double questSleepHoursForCompletion = 8.0;

  /// Teto de minutos que um único treino pode creditar às missões
  /// (protege contra sessões esquecidas abertas por horas).
  static const double questMaxMinutesPerWorkout = 180.0;

  // --- Health & Activities (Constitution / Stage 4) ---
  /// Ideal sleep window (hours) and base XP tiers for sleep logs.
  static const double sleepIdealMinHours = 7.0;
  static const double sleepIdealMaxHours = 9.0;
  static const double sleepModerateMinHours = 5.0;
  static const double sleepIdealXp = 60.0;
  static const double sleepModerateXp = 40.0;
  static const double sleepLowXp = 20.0;

  /// Hydration tracking (cups of 250 ml).
  static const int waterCupMl = 250;
  static const int waterGoalDefaultCups = 8;
  static const int waterGoalMinCups = 4;
  static const int waterGoalMaxCups = 16;
  static const int waterMaxDailyCups = 24;

  /// XP per newly logged cup of water (up to the daily goal) and goal bonus.
  static const double xpPerWaterCup = 2.0;
  static const double waterGoalBonusXp = 10.0;

  /// Minutes credited to Constitution daily quests when hitting the water goal.
  static const double waterGoalQuestMinutes = 10.0;

  /// Daily nutrition / diet check-in rewards (once per day).
  static const double dietOnTrackXp = 25.0;
  static const double dietPartialXp = 12.0;
  static const double dietOnTrackQuestMinutes = 10.0;
  static const double dietPartialQuestMinutes = 5.0;

  /// Allowed duration range (in minutes) when logging a custom activity.
  static const int activityMinMinutes = 1;
  static const int activityMaxMinutes = 240;

  // --- Arena & Combat (Stage 5 — zero XP, cosmetic/title rewards only) ---
  /// Free Arena entries granted every day even before logging a workout.
  static const int arenaFreeDailyEntries = 2;

  /// Maximum turns before an Arena duel ends by exhaustion (prevents infinite loops).
  static const int combatMaxTurns = 30;

  /// Attribute score required in BOTH primary and secondary attributes of a
  /// class to unlock it for manual selection (Decision #41; score 12 = +1 mod).
  static const int classUnlockAttributeScore = 12;

  /// Fraction of max HP and max Focus restored between Tournament rounds.
  static const double tournamentBetweenRoundHpRecovery = 0.35;
  static const double tournamentBetweenRoundFocusRecovery = 0.50;

  /// Damage multiplier on a Natural 20 (or forced critical hit).
  static const double combatCriticalMultiplier = 2.0;

  /// Fraction of max HP lost by the hero on a Natural 1 (Critical Fumble).
  static const double combatFumbleSelfDamageFraction = 0.06;

  // --- Blows and answers (see enemy_moves.dart and combat_turn.dart) ---
  // Damage is a share of the attack power of the hero, or of the enemy.
  static const double heroBlowScale = 0.62;
  static const double enemyBlowScale = 1.15;

  /// Levels where each class learns its three techniques.
  static const List<int> skillLevels = [1, 3, 6];

  static const int strikeFocus = 3;
  static const int strikePoise = 9;

  /// The heavy strike: stronger, harder to land, and it leaves the hero open.
  static const double heavyStrikeDamage = 1.5;
  static const int heavyStrikeFocus = 4;
  static const int heavyStrikePoise = 24;
  static const int heavyStrikePenalty = 2;
  static const double heavyStrikeExposure = 1.15;
  static const double heavyStrikeRisk = 1.4;

  /// Damage of the hero against a closed guard, a broken one and a counter.
  static const double guardStrikeDamage = 0.4;
  static const double guardSkillDamage = 0.65;
  static const double guardBrokenDamage = 1.15;
  static const double counteredDamage = 0.6;

  /// Parry and dodge: number to reach, plus a quarter of the level of the
  /// enemy, and what each result does to the damage taken.
  static const int reactionDifficulty = 8;
  static const double wrongAnswerDamage = 1.25;
  static const double lateAnswerDamage = 0.6;
  static const int reactionFocus = 5;
  static const int waitFocus = 3;
  static const double passiveDodge = 0.6;

  /// From this turn on both sides are tired, and every blow hurts more. Keeps
  /// a fight of two walls from lasting forever.
  static const int tensionTurn = 9;
  static const double tensionPerTurn = 0.08;

  static const double guardDamage = 0.5;
  static const double perfectGuardDamage = 0.15;
  static const int guardFocus = 8;

  /// Footing of the enemy.
  static const int parryPoise = 34;
  static const int dodgePoise = 16;
  static const int guardPoise = 14;
  static const int interruptPoise = 24;
  static const int guardPoiseRecovery = 20;
  static const int poiseRecovery = 8;
  static const double poiseGrowth = 0.3;

  /// Rewards of a perfect answer and of an enemy on the floor.
  static const double openingDamage = 1.5;
  static const double staggeredDamage = 1.25;
  static const double finisherDamage = 1.35;

  /// Lasting effects.
  static const int fearPenalty = 3;
  static const int slowPenalty = 5;
  static const double heroBurn = 0.04;
  static const double enemyTick = 0.14;
  static const int bossDrain = 3;

  /// Actions of the hero the enemy remembers, and blows that look heavy.
  static const int enemyMemory = 3;
  static const double heavyLookingPower = 1.6;

  /// Dungeon room attribute check rewards and trap penalties.
  static const double dungeonCheckBlessingHpRecovery = 0.15;
  static const double dungeonCheckBlessingFocusRecovery = 0.25;
  static const double dungeonCheckTrapDamageFraction = 0.12;
  static const double dungeonBypassHpFraction = 0.05;

  // --- Player's world (see world/) ---
  /// Marks, fame, faction reputation and NPC trust all run from -100 to 100.
  static const int worldScaleMax = 100;

  /// Points on a Mark axis needed for grades 1, 2 and 3.
  static const List<int> markGradeThresholds = [20, 50, 80];

  /// Points moved on a Mark axis by a minor, serious or grave deed.
  static const int deedMinorPoints = 8;
  static const int deedSeriousPoints = 20;
  static const int deedGravePoints = 35;

  /// Missing the target by up to this much still succeeds, at a price.
  static const int storyNearMissMargin = 3;

  /// Bonus (or penalty) of grade 1 and grade 3 Marks; grade 2 and above also
  /// give advantage (or disadvantage).
  static const int markMinorBonus = 1;
  static const int markMajorBonus = 2;

  /// Trust and fear limits that change how an NPC treats the hero.
  static const int npcFriendlyTrust = 30;
  static const int npcDevotedTrust = 70;
  static const int npcWaryTrust = -10;
  static const int npcHostileTrust = -40;
  static const int npcTerrifiedFear = 60;

  /// How many due consequences may come back in a single scene.
  static const int worldMaxSeedsPerScene = 2;

  /// Scenes before a "some scenes later" consequence returns.
  static const int worldSeedSceneDelay = 6;

  /// The same deed on the same person this soon is the narrator repeating it.
  static const int worldDeedRepeatScenes = 2;

  /// Random events: scenes of rest after one, the chance (in percent) once the
  /// rest is over, what each further scene adds, and the extra while the
  /// region is not at peace. On average, one every three or four scenes.
  static const int storyEventRestScenes = 2;
  static const int storyEventChance = 25;
  static const int storyEventChanceStep = 15;
  static const int storyEventTenseBonus = 10;

  /// Events offered to the narrator at once, and how many of the latest ones
  /// are not repeated.
  static const int storyEventOptions = 3;
  static const int storyEventMemory = 5;

  /// Failed rolls: setbacks offered to the narrator, how many of the latest
  /// ones are not repeated, the chance (in percent) of a fight when the act
  /// was already violent, and scenes of peace after any fight.
  static const int setbackOptions = 3;
  static const int setbackMemory = 3;
  static const int setbackFightChance = 35;
  static const int setbackFightChanceDisaster = 75;
  static const int storyFightRestScenes = 3;

  /// Trust lost with whoever a setback came from, and fatigue of an injury.
  static const int setbackTrust = 10;
  static const int setbackTrustDisaster = 20;
  static const int setbackFatigue = 15;
  static const int setbackFatigueDisaster = 30;

  /// Fatigue, from 0 to [fatigueMax]: where each level starts, what a fight
  /// adds (plus up to [fatigueHealthLost] for the health lost in it), and what
  /// an hour, a scene and a rest take away. See `FatigueLevel`.
  static const int fatigueMax = 100;
  static const int fatigueWinded = 20;
  static const int fatigueTired = 45;
  static const int fatigueExhausted = 70;
  static const int fatiguePerFight = 20;
  static const int fatigueHealthLost = 25;
  static const int fatiguePerHour = 10;
  static const int fatiguePerScene = 5;
  static const int fatigueRest = 50;

  /// Scenes between two rests.
  static const int storyRestScenes = 4;

  /// Days: short scenes that add up to a period of the day (morning,
  /// afternoon, night), and the fatigue of a night without sleep.
  static const int scenesPerPeriod = 4;
  static const int fatigueSleepless = 20;

  /// Hunger, in periods since the last meal. A supper a day keeps it away.
  static const int hungerHungry = 4;
  static const int hungerStarving = 7;
  static const int hungerMax = 12;

  /// Hunger from which the hero eats before sleeping.
  static const int hungerSupper = 2;

  /// Bag and purse: what a hero starts with, what fits, and how much each size
  /// of `GoodsSize` is worth.
  static const int coinsAtStart = 10;
  static const int coinsMax = 999;
  static const int provisionsAtStart = 3;
  static const int provisionsMax = 9;
  static const int provisionPrice = 3;
  static const int workPay = 6;
  static const int coinsSmall = 3;
  static const int coinsFair = 8;
  static const int coinsLarge = 20;
  static const int provisionsSmall = 1;
  static const int provisionsFair = 2;
  static const int provisionsLarge = 4;

  /// Scenes between two clues of the Furnace secret. After the longer wait the
  /// clue comes to the hero wherever they are.
  static const int secretMinScenes = 8;
  static const int secretMaxScenes = 16;

  /// Reputation from which a faction hates, resents, values or relies on the
  /// hero.
  static const int factionHuntedReputation = -50;
  static const int factionResentedReputation = -15;
  static const int factionUsefulReputation = 15;
  static const int factionTrustedReputation = 50;

  /// People and facts of each kind described to the AI in one scene.
  static const int briefingPeople = 6;

  /// Scenes out of sight after which somebody is introduced again.
  static const int npcReturnScenes = 12;
  static const int briefingFacts = 5;

  /// Wound: penalty in Story checks and fights after the hero falls. It heals
  /// with real activities of that attribute or with time, whichever is first.
  static const int woundAttributePenalty = 2;
  static const int woundActivitiesToHeal = 3;
  static const int woundDaysToHeal = 7;
  static const int woundMaxActive = 3;

  // --- Map and Furnaces (see world/) ---
  /// Scenes in the same place until somebody shows another hidden trail.
  static const int trailRevealScenes = 3;

  /// Extra chance (in percent) of a random event while on the road.
  static const int storyEventRoadBonus = 15;

  /// Furnaces lit with the hero's own Ember: how many at once, the part of the
  /// maximum health each one takes in story fights, and how many weeks in a
  /// row below the goal put it out.
  static const int furnaceMaxOwn = 3;
  static const double furnaceHealthCost = 0.05;
  static const int furnaceMissedWeeks = 2;

  /// Trust of the people around a Furnace after each outcome.
  static const int furnaceLitTrust = 20;
  static const int furnaceDarkTrust = 10;
  static const int furnaceBurnedTrust = 25;

  /// Reputation with whoever receives a Furnace, and with whoever likes (or
  /// hates) what was done to it.
  static const int furnaceGiftFavor = 15;
  static const int furnaceDarkFavor = 10;

  // --- Campaign bosses (see world/campaign/ and story_fight.dart) ---
  /// Scenes until a lead that failed can be tried again, doubled after a
  /// natural 1.
  static const int leadRetryScenes = 3;

  /// Leads offered in one scene: about the target, and about anything else.
  static const int leadsAboutTarget = 2;
  static const int leadsAboutOthers = 1;

  /// Scenes ignoring somebody who knows, until their sign becomes stronger.
  static const int leadStrongerSign = 3;

  /// Scenes between two rumours.
  static const int rumorRestScenes = 2;

  /// Part of the preparation lost by losing to a boss or retreating.
  static const double preparationLoss = 0.5;

  /// Farthest a beast may live from the boss it is needed for, in scenes on
  /// the road; the last number is for bosses of five stars.
  static const int beastMaxScenes = 3;
  static const int beastMaxScenesTop = 4;

  /// Health left when the hero has to go through the guards of a boss.
  static const double unknownTerritoryHealth = 0.90;

  /// Turns of strength for having trained the main attribute of the boss.
  static const int trainedEdgeTurns = 2;

  /// Damage that still goes through a closed lock. A natural 20 ignores it.
  static const double lockedDamage = 0.10;

  /// Extra damage on a known weakness.
  static const double weaknessDamage = 1.25;

  /// Health Morgrave loses for each contract broken.
  static const double contractHealth = 0.08;

  /// Health the hero gets, in the story, from keeping his book.
  static const double cursedBookHealth = 0.10;

  /// The ally: share of the strength of the hero, blows they take, and chance
  /// (in percent) of the boss going for them.
  static const double allyDamage = 0.17;
  static const int allyHitBonus = 5;
  static const int allyMaxHits = 2;
  static const int allyTargetChance = 20;

  /// The die Lúdrigo rolls each turn of the fight.
  static const double houseLuckDamage = 1.5;
  static const double houseHeal = 0.08;
  static const double houseSecondBlow = 0.5;

  /// The dice game: rounds to win, and what he rolls again.
  static const int diceRoundsToWin = 3;
  static const int diceHouseRerollMax = 3;

  // --- Weekly consistency (see weekly_progress.dart) ---
  /// Default weekly goal: training days per week.
  static const int weeklyGoalDefault = 3;
  static const int weeklyGoalMin = 1;
  static const int weeklyGoalMax = 7;

  /// "Goal Met": bonus on the training day that reaches the weekly goal.
  static const double weeklyGoalMetXp = 50.0;

  /// "Beyond Duty": bonus for each training day above the goal:
  /// base, base + step, base + 2*step... (days are capped at 7 per week).
  static const double beyondDutyBaseXp = 15.0;
  static const double beyondDutyStepXp = 5.0;

  /// "Flame of Constancy": +10% on weekly bonuses per consecutive week with
  /// the goal met (the current week counts from the 2nd week on), max +50%.
  static const double streakBonusPerWeek = 0.10;
  static const double streakBonusMax = 0.50;

  // --- Pontuação de Atributo e Níveis ---
  /// Todo atributo começa no valor padrão humano do D&D (10)
  static const int baseAttributeScore = 10;

  /// Nível inicial do personagem
  static const int baseCharacterLevel = 1;

  /// Nível máximo suportado na progressão
  static const int maxCharacterLevel = 20;

  /// XP necessário para avançar cada ponto de atributo:
  /// Custo para ir de S para S+1 = baseCost * ((S - 9) ^ exponent)
  static const double attributeCostBase = 300.0;
  static const double attributeCostExponent = 1.5;

  /// XP acumulado total necessário para cada nível de personagem (1 a 20)
  static int xpRequiredForLevel(int level) {
    if (level <= 1) return 0;
    if (level > maxCharacterLevel) level = maxCharacterLevel;
    // Curva progressiva cúbica suave estilo RPG clássico
    final l = level - 1;
    return (150 * (l * l * 1.2) + 200 * l).round();
  }
}
