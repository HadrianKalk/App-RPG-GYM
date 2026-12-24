// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get brandSubtitle => 'The Heroes\' Forge';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonGreat => 'Great';

  @override
  String get commonGo => 'Go';

  @override
  String get commonSettings => 'Settings';

  @override
  String xpGain(String xp) {
    return '+$xp XP';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String plusMinutes(int minutes) {
    return '+$minutes min';
  }

  @override
  String loadError(String error) {
    return 'Failed to load: $error';
  }

  @override
  String get navHero => 'Hero';

  @override
  String get navActivities => 'Activities';

  @override
  String get navQuests => 'Quests';

  @override
  String get characterExperience => 'Experience';

  @override
  String characterXpProgress(int current, int next) {
    return '$current / $next XP';
  }

  @override
  String characterLevel(int level) {
    return 'Level $level';
  }

  @override
  String get characterAttributes => 'Attributes';

  @override
  String characterNextPoint(int percent) {
    return '$percent% to +1';
  }

  @override
  String get inspirationTooltip =>
      'Inspiration: earn it by completing daily quests';

  @override
  String get onbBegin => 'Begin the Journey';

  @override
  String get onbForge => 'Forge Hero';

  @override
  String get onbPrologue =>
      'In the grey lands, heroes are not chosen by the gods. They are forged — rep after rep, night after night, through pain and discipline.';

  @override
  String get onbLoreTraining =>
      'Real workouts forge Strength, Dexterity and Constitution.';

  @override
  String get onbLoreMind => 'Study sharpens Intelligence; meditation, Wisdom.';

  @override
  String get onbLoreClass =>
      'Your class is not chosen: it emerges from your habits.';

  @override
  String get onbNameTitle => 'Who are you?';

  @override
  String get onbNameSubtitle =>
      'The name the bards will sing — or the crows will forget.';

  @override
  String get onbNameLabel => 'Hero name';

  @override
  String get onbFormQuestion => 'How should the narrator refer to you?';

  @override
  String get onbOriginTitle => 'Where do you come from?';

  @override
  String get onbOriginSubtitle =>
      'Your origin is only story: it does not change your attributes. Your effort decides your numbers.';

  @override
  String get onbOathTitle => 'Your oath';

  @override
  String get onbOathSubtitle =>
      'Why do you train? The narrator will remember it in hard times. (Optional)';

  @override
  String get onbOathHint =>
      'E.g.: Get strong enough to carry my kids without back pain.';

  @override
  String onbSummaryLine(String title, String origin) {
    return '$title · $origin · Level 1';
  }

  @override
  String get onbSummaryNote =>
      'Every attribute starts at 10. From now on, every workout, every page studied and every good night of sleep counts.';

  @override
  String onbForgeError(String error) {
    return 'Could not forge the hero: $error';
  }

  @override
  String get nameErrorEmpty => 'Every hero needs a name.';

  @override
  String get nameErrorTooShort => 'Name too short.';

  @override
  String nameErrorTooLong(int max) {
    return 'Maximum of $max characters.';
  }

  @override
  String get workoutForgeTitle => 'Forge the Body';

  @override
  String get workoutForgeBody =>
      'Every set feeds Strength, Dexterity and Constitution. Personal Records grant instant bonus XP.';

  @override
  String get workoutStartEmpty => 'Start empty workout';

  @override
  String get workoutDefaultTitle => 'Free Workout';

  @override
  String get activeEmpty => 'No exercises added yet.';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get exerciseShort => 'Exercise';

  @override
  String get finishWorkout => 'Finish';

  @override
  String get restLabel => 'Rest';

  @override
  String get restSkip => 'Skip';

  @override
  String get colSet => 'SET';

  @override
  String get colKg => 'KG';

  @override
  String get colReps => 'REPS';

  @override
  String get addSet => 'Add set';

  @override
  String get workoutDoneTitle => 'Workout Complete!';

  @override
  String workoutDuration(String duration) {
    return 'Duration: $duration';
  }

  @override
  String get workoutDoneFlavor => 'The iron yields. You don\'t.';

  @override
  String get workoutDoneButton => 'Back to the Forge';

  @override
  String get pickerSearchHint => 'Search exercise...';

  @override
  String get pickerAll => 'All';

  @override
  String get pickerEmpty => 'No exercise found.';

  @override
  String get activitiesTitle => 'Activities';

  @override
  String get pomodoroTitle => 'Pomodoro Focus';

  @override
  String get pomodoroSubjectHint => 'What are you studying?';

  @override
  String get pomodoroDefaultSubject => 'Focused study';

  @override
  String get timerStart => 'Start';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerFinishNow => 'Finish now';

  @override
  String get sleepTitle => 'Restful Sleep';

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get sleepLog => 'Log last night\'s sleep';

  @override
  String get wisdomSection => 'Wisdom & Presence';

  @override
  String get meditationTitle => 'Meditation & Journal';

  @override
  String get meditationSubtitle => 'Mental stillness and presence';

  @override
  String get rewardIntTitle => 'Mind Forged!';

  @override
  String rewardIntMessage(int minutes) {
    return '$minutes minutes of focus logged.';
  }

  @override
  String get rewardConTitle => 'Body Restored!';

  @override
  String rewardConMessage(String hours) {
    return '$hours hours of rest logged.';
  }

  @override
  String get rewardWisTitle => 'Inner Stillness';

  @override
  String rewardWisMessage(int minutes) {
    return '$minutes minutes of presence and reflection.';
  }

  @override
  String get questsTitle => 'Daily Quests';

  @override
  String get questsBanner =>
      'Quests strengthen your weak points and advance on their own from what you log. Every completed quest grants ✦ Inspiration.';

  @override
  String get questsToday => 'Today\'s Objectives';

  @override
  String questProgress(int current, int target, String unit) {
    return '$current / $target $unit';
  }

  @override
  String get questHintStrength => 'Advances when you finish a workout.';

  @override
  String get questHintDexterity =>
      'Advances with mobility exercises in a workout.';

  @override
  String get questHintConstitution =>
      'Advances with cardio in a workout or 8h+ of sleep.';

  @override
  String get questHintIntelligence => 'Advances with Pomodoro sessions.';

  @override
  String get questHintWisdom => 'Advances by logging meditation.';

  @override
  String get questHintCharisma =>
      'Advances with Charisma activities in Habits.';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Device default';

  @override
  String get settingsFont => 'Font style';

  @override
  String get fontPixel => 'Pixel';

  @override
  String get fontClassic => 'Classic';

  @override
  String get fontPreview => 'Level 7 · Strength 14';

  @override
  String get settingsAbout => 'About';

  @override
  String get creditsTitle => 'Credits';

  @override
  String get creditsSubtitle => 'Those who help forge this world';

  @override
  String get creditsIntro =>
      'This game exists thanks to those who believed in it from the first spark.';

  @override
  String get creditsPeople => 'Forge Companions';

  @override
  String get creditRoleSupport => 'Support & ideas';

  @override
  String get creditsFonts => 'Fonts';

  @override
  String get creditsFontsBody =>
      'Jersey 10, Inter and Cinzel — SIL Open Font License.';

  @override
  String get updateReady => 'A new version of the game is ready.';

  @override
  String get updateAction => 'Update';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get routinesTemplates => 'Starter templates';

  @override
  String get routinesMine => 'My Routines';

  @override
  String get routinesNew => 'New routine';

  @override
  String get routinesEmpty =>
      'You haven\'t created routines yet. Build one from the app\'s exercises, or copy a template.';

  @override
  String routineExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get routineStart => 'Start workout';

  @override
  String get routineEdit => 'Edit';

  @override
  String get routineDuplicate => 'Copy to my routines';

  @override
  String routineCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get commonDelete => 'Delete';

  @override
  String routineDeleteConfirm(String name) {
    return 'Delete the routine \"$name\"?';
  }

  @override
  String get editorTitleNew => 'New Routine';

  @override
  String get editorTitleEdit => 'Edit Routine';

  @override
  String get editorNameLabel => 'Routine name';

  @override
  String get editorNameRequired => 'Give the routine a name.';

  @override
  String get editorNoExercises => 'Add at least one exercise.';

  @override
  String get editorSave => 'Save routine';

  @override
  String get editorSets => 'Sets';

  @override
  String get editorRepsMin => 'Min reps';

  @override
  String get editorRepsMax => 'Max reps';

  @override
  String get editorDuration => 'Time';

  @override
  String get editorRest => 'Rest';

  @override
  String get editorToFailure => 'To failure';

  @override
  String get editorRemove => 'Remove';

  @override
  String get editorReorderHint => 'Hold and drag to reorder.';

  @override
  String targetReps(int sets, int min, int max) {
    return '$sets × $min–$max reps';
  }

  @override
  String targetRepsFixed(int sets, int reps) {
    return '$sets × $reps reps';
  }

  @override
  String targetFailure(int sets) {
    return '$sets × to failure';
  }

  @override
  String targetDuration(int sets, String time) {
    return '$sets × $time';
  }

  @override
  String targetSetsOnly(int sets) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String targetRest(String time) {
    return 'rest $time';
  }

  @override
  String get colPrevious => 'PREVIOUS';

  @override
  String get colTime => 'TIME';

  @override
  String get timeHint => 'm:ss';

  @override
  String get workoutDiscard => 'Discard workout';

  @override
  String get workoutDiscardTitle => 'Discard this workout?';

  @override
  String get workoutDiscardBody =>
      'Sets won\'t be saved and no XP will be granted.';

  @override
  String get workoutKeepGoing => 'Keep training';

  @override
  String get workoutNeedOneSet => 'Check at least one set as done to finish.';

  @override
  String get workoutRecordsTitle => 'Personal Records';

  @override
  String workoutRecordLine(String name, String weight, int reps) {
    return '$name: $weight kg × $reps';
  }

  @override
  String get workoutBaseline => 'first mark';

  @override
  String workoutSetsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets done',
      one: '1 set done',
    );
    return '$_temp0';
  }

  @override
  String get exerciseRemove => 'Remove exercise';

  @override
  String get setRemove => 'Remove set';

  @override
  String get onbCustomOriginName => 'Your origin\'s name';

  @override
  String get onbCustomOriginNameHint => 'E.g.: Mountain Hunter';

  @override
  String get onbCustomOriginStory => 'Your story (optional)';

  @override
  String get onbCustomOriginStoryHint =>
      'Where do you come from? What brought you to the forge?';

  @override
  String get setComplete => 'Complete set';

  @override
  String rewardsSetsLine(int count) {
    return 'Working sets ($count)';
  }

  @override
  String rewardsRecordLine(String name, String weight) {
    return 'Personal Record · $name $weight kg';
  }

  @override
  String rewardsQuestLine(String title) {
    return 'Quest: $title';
  }

  @override
  String bonusGoalMet(int day, int goal) {
    return 'Weekly goal met ($day/$goal)';
  }

  @override
  String bonusBeyondDuty(int day) {
    return 'Beyond Duty · training day $day';
  }

  @override
  String bonusFlame(int weeks) {
    return 'Flame of Constancy · $weeks weeks';
  }

  @override
  String bonusFlameReason(int percent) {
    return '+$percent% on this week\'s bonuses';
  }

  @override
  String get bonusWeekLabel => 'Week';

  @override
  String get rewardsTotal => 'Total';

  @override
  String rewardsLevelUp(int level) {
    return 'Level $level reached!';
  }

  @override
  String rewardsAttributeUp(String attribute, int score) {
    return '$attribute rose to $score!';
  }

  @override
  String rewardsWeekProgress(int day, int goal) {
    return '$day/$goal training days this week';
  }

  @override
  String get rewardsWeekDone => 'Weekly goal smashed!';

  @override
  String get rewardsNoWeeklyBonus =>
      'You already trained today: weekly bonuses count one workout per day.';

  @override
  String get commonContinueShort => 'Continue';

  @override
  String get streakTitle => 'Flame of Constancy';

  @override
  String streakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
      zero: '0 weeks',
    );
    return '$_temp0';
  }

  @override
  String streakWeekStatus(int done, int goal) {
    return '$done/$goal this week';
  }

  @override
  String streakGoalHit(int done, int goal) {
    return '$done/$goal · goal hit!';
  }

  @override
  String get weekdayLetters => 'M,T,W,T,F,S,S';

  @override
  String get historyTitle => 'History';

  @override
  String get historyOpen => 'History & Records';

  @override
  String get historyOpenSubtitle => 'Past workouts, calendar and load progress';

  @override
  String get historyTabWorkouts => 'Workouts';

  @override
  String get historyTabCalendar => 'Calendar';

  @override
  String get historyTabRecords => 'Records';

  @override
  String get historyEmpty => 'No finished workouts yet. The forge awaits.';

  @override
  String get recordsEmpty =>
      'No records yet. Finish a weighted workout to set your marks.';

  @override
  String historyVolume(String volume) {
    return '$volume kg';
  }

  @override
  String historyRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String calendarMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count training days',
      one: '1 training day',
      zero: 'No training days',
    );
    return '$_temp0';
  }

  @override
  String recordBest(String weight, int reps) {
    return 'Best: $weight kg × $reps';
  }

  @override
  String recordE1rm(String value) {
    return 'Estimated 1RM: $value kg';
  }

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressChartE1rm => 'Estimated 1RM per workout (kg)';

  @override
  String get progressChartDuration => 'Best time per workout';

  @override
  String get progressChartReps => 'Most reps per workout';

  @override
  String get progressEmpty => 'No data yet.';

  @override
  String get progressSessions => 'Workouts with this exercise';

  @override
  String get settingsTraining => 'Training';

  @override
  String get settingsWeeklyGoal => 'Weekly goal';

  @override
  String get settingsWeeklyGoalHint =>
      'Training days per week. Hitting the goal grants a bonus; each day beyond it grants more.';

  @override
  String settingsWeeklyGoalValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get settingsWaterGoal => 'Daily water goal';

  @override
  String get settingsWaterGoalHint =>
      '250 ml cups per day. Every cup up to the goal grants Constitution XP, plus a bonus when you hit the goal.';

  @override
  String settingsWaterGoalValue(int cups, int ml) {
    return '$cups cups ($ml ml)';
  }

  @override
  String get hydrationTitle => 'Daily Hydration';

  @override
  String get hydrationSubtitle =>
      'Each cup (250 ml) up to your goal builds Constitution.';

  @override
  String hydrationProgress(int cups, int goal, int ml) {
    return '$cups/$goal cups · $ml ml';
  }

  @override
  String get hydrationAddCup => '+1 cup (250 ml)';

  @override
  String get hydrationGoalMetBadge => 'Water goal met today!';

  @override
  String get hydrationBonusLine => 'Daily hydration goal met';

  @override
  String get dietTitle => 'Nutrition & Diet';

  @override
  String get dietSubtitle =>
      'Daily food consistency check-in (no neurotic calorie counting).';

  @override
  String get dietOnTrackButton => 'On track';

  @override
  String get dietPartialButton => 'Partial / Balanced';

  @override
  String get dietDoneOnTrack => 'Today\'s check-in: Nutrition plan on track';

  @override
  String get dietDonePartial =>
      'Today\'s check-in: Partial / balanced nutrition';

  @override
  String sleepLoggedToday(String hours) {
    return 'Last logged today: $hours h';
  }

  @override
  String get activitiesCatalogSection => 'Habit & Practice Catalog';

  @override
  String get activitiesCustomButton => 'Log another activity';

  @override
  String get customActivityTitle => 'Log Activity';

  @override
  String get customActivityNameLabel => 'What did you practice?';

  @override
  String get customActivityNameHint =>
      'e.g. Guitar practice, catching up with a friend, hike...';

  @override
  String get customActivityDefaultName => 'Focused practice';

  @override
  String get customActivityAttributeLabel => 'Trained attribute';

  @override
  String get customActivityDurationLabel => 'Duration (minutes)';

  @override
  String get customActivityIntensityLabel => 'Intensity';

  @override
  String get intensityLightLabel => 'Light';

  @override
  String get intensityModerateLabel => 'Moderate';

  @override
  String get intensityHardLabel => 'Hard';

  @override
  String get customActivitySubmit => 'Complete & claim XP';

  @override
  String get activityRewardTitle => 'Activity Complete!';

  @override
  String activityRewardBaseLine(String name, int minutes) {
    return '$name ($minutes min)';
  }

  @override
  String get exerciseGuideTooltip => 'How to perform';

  @override
  String get exerciseGuideTitle => 'Execution Guide';

  @override
  String get exerciseGuideStepsTitle => 'Step-by-step & Form';

  @override
  String get exerciseGuideSpriteNote =>
      'Pixel-art movement illustration coming soon.';

  @override
  String get dailyCurveNote =>
      'Daily Stamina: part of today\'s effort entered this attribute\'s recovery curve. Your records, quests and bonuses still count 100%!';

  @override
  String get arenaBannerTitle => 'Forge Arena';

  @override
  String get arenaBannerSubtitle =>
      'Challenge NPC champions to unlock titles and cosmetics (no XP granted)';

  @override
  String arenaTokensBadge(int remaining, int total) {
    return 'Tokens today: $remaining/$total';
  }

  @override
  String arenaChampionsBadge(int defeated, int total) {
    return 'Champions: $defeated/$total';
  }

  @override
  String get heroCustomizeButton => 'Titles & Cosmetics';

  @override
  String get heroTitlesSection => 'Combat Titles';

  @override
  String get heroCosmeticsSection => 'Hero Cosmetics';

  @override
  String get heroUnequip => 'None (unequip)';

  @override
  String heroLockedHint(String npc) {
    return 'Defeat $npc in the Arena to unlock';
  }

  @override
  String get arenaScreenTitle => 'Forge Arena';

  @override
  String get arenaTokensExplain =>
      '2 free entries/day + 1 per workout + 1 per daily quest + 1 per health habit.';

  @override
  String get arenaNoTokens =>
      'No Arena tokens left today. Complete a workout, quest, or health habit to earn more!';

  @override
  String arenaRecommendedLevel(int level) {
    return 'Rec. Lv. $level';
  }

  @override
  String get arenaChallengeButton => 'Challenge (1 token)';

  @override
  String arenaVictoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count victories',
      one: '1 victory',
      zero: 'Not defeated yet',
    );
    return '$_temp0';
  }

  @override
  String arenaRewardLabel(String title, String cosmetic) {
    return 'Reward: $title · $cosmetic';
  }

  @override
  String combatTurnLabel(int turn) {
    return 'Turn $turn';
  }

  @override
  String get combatHpLabel => 'HP';

  @override
  String get combatFocusLabel => 'FOCUS';

  @override
  String get combatActionBasic => 'Strike';

  @override
  String get combatActionDefend => 'Guard';

  @override
  String combatActionInspiration(int count) {
    return 'Inspiration ($count)';
  }

  @override
  String get combatLogTitle => 'Battle Log';

  @override
  String combatLogHeroBasic(int dmg, String crit) {
    return 'Your strike dealt $dmg damage$crit.';
  }

  @override
  String combatLogHeroSkill(String skill, int dmg, String crit) {
    return '$skill dealt $dmg damage$crit!';
  }

  @override
  String combatLogHeroSkillHeal(String skill, int dmg, int heal) {
    return '$skill dealt $dmg damage and healed $heal HP!';
  }

  @override
  String combatLogHeroDefend(int heal) {
    return 'Defensive stance (+$heal HP, +Focus).';
  }

  @override
  String combatLogHeroInspiration(int dmg) {
    return 'Heroic Inspiration! Devastating critical for $dmg damage!';
  }

  @override
  String combatLogEnemyGuard(int heal) {
    return 'Opponent guarded and recovered $heal HP.';
  }

  @override
  String get combatLogEnemyStunned =>
      'Opponent is stunned and lost their turn!';

  @override
  String get combatLogEnemyDodged => 'Opponent dodged your attack!';

  @override
  String get combatLogHeroDodged => 'You dodged the enemy attack!';

  @override
  String get combatVictoryTitle => 'Arena Victory!';

  @override
  String get combatDefeatTitle => 'Arena Defeat';

  @override
  String get combatDefeatBody =>
      'The opponent prevailed this time. Strengthen your attributes with real-world workouts and habits and return stronger!';

  @override
  String get combatUnlockedReward => 'Rewards Unlocked!';

  @override
  String get combatAlreadyUnlocked =>
      'This champion\'s rewards are already in your collection.';

  @override
  String get combatEquipNow => 'Equip now';

  @override
  String get combatBackToArena => 'Back to Arena';

  @override
  String get heroClassSection => 'Hero Class';

  @override
  String heroClassAuto(String className) {
    return 'Automatic (Emergent: $className)';
  }

  @override
  String heroClassUnlockedHint(String skill) {
    return 'Skill: $skill';
  }

  @override
  String heroClassLockedHint(String attr1, String attr2, int score) {
    return 'Requires $attr1 ≥ $score and $attr2 ≥ $score';
  }

  @override
  String heroTournamentLockedHint(String tournament) {
    return 'Win $tournament to unlock';
  }

  @override
  String get arenaTabDuels => '1v1 Duels';

  @override
  String get arenaTabTournaments => 'Tournaments';

  @override
  String tournamentRoundsBadge(int rounds) {
    return '$rounds rounds';
  }

  @override
  String tournamentRoundProgress(int current, int total) {
    return 'Round $current/$total';
  }

  @override
  String get tournamentEnterButton => 'Enter Tournament (1 token)';

  @override
  String tournamentNextRoundTitle(int round) {
    return 'Round $round Cleared!';
  }

  @override
  String get tournamentNextRoundBody =>
      'You recover +35% HP and +50% Focus before the next challenger.';

  @override
  String tournamentNextRoundButton(int next) {
    return 'Advance to Round $next';
  }

  @override
  String get tournamentVictoryTitle => 'Tournament Champion!';

  @override
  String get navCombat => 'Combat';

  @override
  String get combatHubTitle => 'Combat Hub';

  @override
  String get combatHubSubtitle =>
      'Put your real-world attributes to the test in duels, tournaments, and dungeons (zero XP — prestige rewards).';

  @override
  String get combatBackToHub => 'Back to Modes';

  @override
  String get combatModeDuelsTitle => 'Duel Arena (1v1)';

  @override
  String get combatModeDuelsDescription =>
      'Tactical turn-based 1v1 duels against Forge champions. Roll d20 + your primary attribute against the enemy\'s Armor Class (AC), unleash your class skill, and claim exclusive titles and cosmetics.';

  @override
  String get combatModeDuelsButton => 'Enter 1v1 Arena';

  @override
  String get combatModeTournamentsTitle => 'Forge Tournaments (Gauntlet)';

  @override
  String combatModeTournamentsBadge(int won, int total) {
    return 'Tournaments: $won/$total';
  }

  @override
  String get combatModeTournamentsDescription =>
      'Multi-round elimination brackets fought sequentially. Opponents scale in power with each league and your hero recovers only part of their HP (+35%) and Focus (+50%) between fights.';

  @override
  String get combatModeTournamentsButton => 'View Tournament Brackets';

  @override
  String get combatModeDungeonsTitle => 'Deep Dungeons';

  @override
  String combatModeDungeonsBadge(int completed, int total) {
    return 'Dungeons: $completed/$total';
  }

  @override
  String get combatModeDungeonsDescription =>
      'Explore hazardous chambers filled with traps, arcane riddles, and trials that test all 6 attributes on the d20 before facing the Dungeon Boss.';

  @override
  String get combatModeDungeonsButton => 'Explore Dungeons';

  @override
  String combatArmorClassLabel(int ac) {
    return 'AC $ac';
  }

  @override
  String get combatD20CritTitle => 'NATURAL 20! CRITICAL HIT (2× DAMAGE)!';

  @override
  String get combatD20FumbleTitle => 'NATURAL 1! CRITICAL FUMBLE!';

  @override
  String combatD20HitTitle(int total, int ac) {
    return 'HIT! (Total $total vs AC $ac)';
  }

  @override
  String combatD20MissTitle(int total, int ac) {
    return 'MISS! (Total $total vs AC $ac)';
  }

  @override
  String combatD20Formula(
    int roll,
    String attr,
    String mod,
    int prof,
    int total,
    String targetLabel,
    int target,
  ) {
    return 'd20 ($roll) + $attr ($mod) + Prof (+$prof) = $total vs $targetLabel $target';
  }

  @override
  String combatLogHeroFumble(int dmg) {
    return 'CRITICAL FUMBLE (Nat 1)! You left your guard open and took $dmg damage!';
  }

  @override
  String get dungeonEnterButton => 'Explore Dungeon (1 token)';

  @override
  String dungeonRoomsBadge(int rooms) {
    return '$rooms rooms + Boss';
  }

  @override
  String dungeonRoomProgress(int current, int total) {
    return 'Room $current/$total';
  }

  @override
  String dungeonDifficultyLabel(int dc) {
    return 'DC $dc';
  }

  @override
  String dungeonRoomCheckButton(String attr, int dc) {
    return 'Roll d20 + $attr (DC $dc)';
  }

  @override
  String get dungeonRoomBypassButton => 'Cautious Bypass (-5% HP, -3 Focus)';

  @override
  String get dungeonRoomBlessingTitle => 'Trial Overcome!';

  @override
  String dungeonRoomBlessingBody(String attr, int hp) {
    return 'Your mastery of $attr cleared the way! You recovered +$hp HP, +Focus, and gained +1 Blessing for the Boss.';
  }

  @override
  String get dungeonRoomTrapTitle => 'Trap Triggered!';

  @override
  String dungeonRoomTrapBody(int dmg) {
    return 'The trial took its toll: you suffered $dmg damage crossing the chamber.';
  }

  @override
  String get dungeonRoomBypassTitle => 'Cautious Passage';

  @override
  String dungeonRoomBypassBody(int dmg) {
    return 'You bypassed the hazard via the long route, spending $dmg HP and 3 Focus.';
  }

  @override
  String dungeonNextRoomButton(int next) {
    return 'Advance to Room $next';
  }

  @override
  String get dungeonEnterBossButton => 'Face the Dungeon Boss';

  @override
  String get dungeonVictoryTitle => 'Dungeon Conquered!';

  @override
  String heroDungeonLockedHint(String dungeon) {
    return 'Conquer $dungeon to unlock';
  }

  @override
  String get testerButtonLabel => 'Tester Mode';

  @override
  String get testerActiveBadge => 'TESTER ACTIVE';

  @override
  String get testerSheetTitle => 'Tester Panel (Sandbox)';

  @override
  String get testerSheetSubtitle =>
      'Edit attributes, tokens, and the d20 roll in memory to test combat and classes without altering your real XP history.';

  @override
  String get testerEnableSwitch => 'Enable Tester attribute override';

  @override
  String get testerInfiniteTokens => 'Infinite Combat Tokens';

  @override
  String get testerInspirationLabel => 'Heroic Inspiration';

  @override
  String get testerDiceModeTitle => 'd20 Roll Mode';

  @override
  String get testerDiceRandom => 'Random (1d20)';

  @override
  String get testerDiceForce20 => 'Force 20 (Critical)';

  @override
  String get testerDiceForce1 => 'Force 1 (Fumble)';

  @override
  String get testerPresetNovice => 'Novice (10)';

  @override
  String get testerPresetBalanced => 'Veteran (16)';

  @override
  String get testerPresetLegend => 'Legend (22)';

  @override
  String get testerResetButton => 'Restore Real Attributes';

  @override
  String get appearanceTabLook => 'Appearance (Look)';

  @override
  String get appearanceTabHonors => 'Class & Titles';

  @override
  String get appearancePresetsTitle => 'Pre-Made Archetypes';

  @override
  String get appearanceSkinTitle => 'Skin Tone';

  @override
  String get appearanceEyesTitle => 'Eyes & Scar';

  @override
  String get appearanceEyeColorTitle => 'Eye Color';

  @override
  String get appearanceHairTitle => 'Hair / Helm';

  @override
  String get appearanceHairColorTitle => 'Hair Color';

  @override
  String get appearanceBeardTitle => 'Beard';

  @override
  String get appearanceTorsoTitle => 'Shirt / Chest Armor';

  @override
  String get appearanceLegsTitle => 'Pants / Greaves';

  @override
  String get appearanceBootsTitle => 'Footwear / Boots';

  @override
  String get appearanceBackTitle => 'Cape & Back Weapon';

  @override
  String get appearanceTintTitle => 'Armor / Outfit Palette';

  @override
  String get appearanceCustomizeButton => 'Edit Hero Appearance';

  @override
  String get settingsSound => 'Audio & Effects';

  @override
  String get settingsSoundEffects => 'Sound Effects (Retro SFX)';

  @override
  String get settingsSoundHint =>
      'Dice, blows, discoveries, buttons and workouts.';

  @override
  String get settingsMusic => 'Music';

  @override
  String get settingsMusicHint =>
      'Plays in Story and Combat. The other tabs stay silent, so it never gets in the way of your workout.';

  @override
  String get d20DialogTapToRoll => 'TAP THE DIE TO ROLL';

  @override
  String get d20DialogRolling => 'Rolling across the stone table...';

  @override
  String get d20DialogTapToContinue => 'Tap to unleash the strike!';

  @override
  String get d20DialogInspiredBanner =>
      'HEROIC INSPIRATION! GUARANTEED CRIT (20)';

  @override
  String get settingsBackup => 'Backup & Data';

  @override
  String get settingsBackupExportTitle => 'Export Backup (JSON)';

  @override
  String get settingsBackupExportHint =>
      'Saves workouts, hero, routines, and XP to a file/clipboard so your PWA progress stays safe.';

  @override
  String get settingsBackupExportSuccessClipboard =>
      'Backup copied to clipboard!';

  @override
  String get settingsBackupExportSuccessDownload =>
      'JSON file downloaded and copied to clipboard!';

  @override
  String get settingsBackupRestoreTitle => 'Restore Backup (JSON)';

  @override
  String get settingsBackupRestoreHint =>
      'Imports a previously exported JSON snapshot, replacing the current local save.';

  @override
  String get settingsBackupPasteLabel =>
      'Paste your backup (.json) payload here';

  @override
  String get settingsBackupPasteFromClipboard => 'Paste from Clipboard';

  @override
  String settingsBackupPreviewSummary(String hero, int workouts, int xpCount) {
    return 'Hero: $hero · Workouts: $workouts · XP entries: $xpCount';
  }

  @override
  String get settingsBackupConfirmButton => 'Restore & Replace Data';

  @override
  String get settingsBackupRestoreSuccess => 'Backup restored successfully!';

  @override
  String get settingsBackupInvalidError =>
      'Invalid or incompatible backup JSON.';

  @override
  String combatLogLegendaryCounter(int dmg) {
    return 'Lightning counter-strike! You took $dmg damage.';
  }

  @override
  String combatLogLegendaryBleedTick(int dmg) {
    return 'Cursed wounds bleed for $dmg damage.';
  }

  @override
  String combatLogLegendaryPhaseShift(int heal) {
    return 'Legendary Awakening! The boss shifts forms and recovers +$heal HP.';
  }

  @override
  String get combatLogLegendaryPlateBroken => 'An armor plate shatters!';

  @override
  String get combatLogLegendaryBarrierPierced =>
      'The protective veil is shattered!';

  @override
  String combatLogLegendaryFocusDrain(int dmg) {
    return 'Dark pressure drained $dmg Focus!';
  }

  @override
  String combatLogLegendarySurge(int dmg) {
    return 'Legendary Surge! The boss unleashed $dmg massive damage!';
  }

  @override
  String get combatModeLegendaryTitle => 'Weekly Legendary Bosses (18)';

  @override
  String get combatModeLegendaryBadge => '18 BOSSES · 0 XP';

  @override
  String get combatModeLegendaryDescription =>
      'Face this week\'s Legendary Sovereign with unique D&D 5e mechanics. Real-world workouts and habits weaken the boss. Enable Tester Mode to spar all 18!';

  @override
  String get combatModeLegendaryEnterButton => 'View Legendary Bosses';

  @override
  String storyWeaknessSealsLabel(int seals) {
    return 'Weakness Seals: $seals/7';
  }

  @override
  String get storyChronicleEmpty =>
      'No scenes logged yet. Pick an option or type your own action!';

  @override
  String get storyInputHint => 'What does your hero do next? (free action...)';

  @override
  String get storySendAction => 'Act';

  @override
  String storyRerollInspiration(int count) {
    return 'Spend 1 Inspiration to Re-roll d20 ($count left)';
  }

  @override
  String get legendaryThisWeekBadge => 'THIS WEEK\'S BOSS';

  @override
  String get legendaryTesterAllBadge => 'ALL 18 LEGENDARY BOSSES (TESTER)';

  @override
  String get legendaryLockedTesterHint =>
      'Enable Tester Mode to spar other bosses outside this week\'s rotation.';

  @override
  String get legendaryFightButton => 'Fight Legendary';

  @override
  String get workoutResumeBadge => 'WORKOUT IN PROGRESS';

  @override
  String get workoutResumeHint =>
      'Your sets and weights are saved automatically. Resume anytime, even after closing the app.';

  @override
  String get workoutResumeButton => 'Resume Workout';

  @override
  String get workoutMinimizeTooltip =>
      'Minimize workout (keeps everything saved)';

  @override
  String get workoutActiveExistsTitle => 'Workout Already in Progress';

  @override
  String workoutActiveExistsBody(String title) {
    return 'You already have \"$title\" in progress. Resume it or discard it to start a new workout?';
  }

  @override
  String get workoutDiscardAndStart => 'Discard & Start New';

  @override
  String get settingsAiTitle => 'Game Master (AI · BYOK)';

  @override
  String get settingsAiHint =>
      'Paste your Gemini API key (stored locally on this device only) to enable live AI storytelling in Story Mode. Without a key or signal, the Offline Narrator runs automatically.';

  @override
  String get settingsAiKeyLabel => 'Gemini API Key';

  @override
  String get settingsAiModelLabel => 'Gemini Model';

  @override
  String get settingsAiSaveButton => 'Save Key';

  @override
  String get settingsAiClearButton => 'Clear';

  @override
  String get settingsAiSavedToast => 'AI configuration saved on this device!';

  @override
  String get settingsAiStatusActive => 'AI ACTIVE';

  @override
  String get settingsAiStatusOffline => 'OFFLINE MODE';

  @override
  String get settingsAiTestButton => 'Test';

  @override
  String get settingsAiTesting => 'Testing...';

  @override
  String get settingsAiTestSuccess => 'Connected! AI Game Master is ready.';

  @override
  String settingsAiTestFailed(String reason) {
    return 'Connection failed: $reason';
  }

  @override
  String get storyModeAiBadge => 'AI GM';

  @override
  String get storyModeOfflineBadge => 'OFFLINE';

  @override
  String get storyAiOffline => 'The AI did not tell this scene.';

  @override
  String get storyAiStillOffline =>
      'We just tried and the AI still does not answer.';

  @override
  String get storyAiRetryButton => 'Go back online';

  @override
  String get aiFailLimit =>
      'The key reached Google\'s usage limit. The limit per minute comes back soon; the daily one, only the next day.';

  @override
  String get aiFailKey => 'Google refused the key. Check it in Settings.';

  @override
  String get aiFailBusy => 'Google\'s server is full or took too long.';

  @override
  String get aiFailNetwork => 'There seems to be no internet connection.';

  @override
  String get aiFailOther => 'The answer came back broken.';

  @override
  String survivalDay(int day, String period) {
    return 'Day $day · $period';
  }

  @override
  String get survivalTitle => 'Day and bag';

  @override
  String get survivalDayHelp =>
      'The day goes by with the scenes. Journeys and long actions take more time. Staying up all night is tiring.';

  @override
  String get survivalCoins => 'Coins';

  @override
  String get survivalCoinsHelp =>
      'You earn them in fights, at work and in the story. You spend them on food, inns and bribes.';

  @override
  String get survivalProvisions => 'Provisions';

  @override
  String get survivalProvisionsHelp =>
      'Each one is a meal, water included. You eat one by yourself before sleeping, if you have any.';

  @override
  String get survivalHunger => 'Hunger';

  @override
  String get survivalHungerHelp => 'One meal a day is enough.';

  @override
  String survivalHungerNotice(String level, int health, int power) {
    return '$level: story fights start with −$health% health, and you deal $power% less damage';
  }

  @override
  String get survivalEat => 'Eat';

  @override
  String survivalBuy(int price) {
    return 'Buy food ($price coins)';
  }

  @override
  String survivalWork(int pay) {
    return 'Work (+$pay coins)';
  }

  @override
  String get survivalNoShop =>
      'There is nowhere to buy or work here. Look for a street, a market or a tavern.';

  @override
  String get survivalWorkHelp =>
      'Once a day, while there is light. It takes a few hours.';

  @override
  String storyChangeDay(int day) {
    return 'Day $day breaks';
  }

  @override
  String storyChangeHunger(String level) {
    return 'Hunger: $level';
  }

  @override
  String storyChangeCoins(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'coins',
      one: 'coin',
    );
    return '$amount $_temp0';
  }

  @override
  String storyChangeProvisions(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'provisions',
      one: 'provision',
    );
    return '$amount $_temp0';
  }

  @override
  String get fatigueTitle => 'Fatigue';

  @override
  String fatigueNotice(String level, int health, int power) {
    return '$level: story fights start with −$health% health, and you deal $power% less damage';
  }

  @override
  String fatigueEffect(int health, int power) {
    return 'Story fights start with −$health% health, and you deal $power% less damage.';
  }

  @override
  String get fatigueHelp =>
      'Every fight tires you, and a hard one tires you more. Your breath comes back with scenes without a fight, with the hours, by sleeping in the story or by logging your real sleep in the app.';

  @override
  String storyChangeSetback(String setback) {
    return 'Consequence: $setback';
  }

  @override
  String storyChangeFatigue(String level) {
    return 'Your body: $level';
  }

  @override
  String get navStory => 'Story';

  @override
  String get storyTitle => 'Forge Chronicles';

  @override
  String get storyCombatContinue => 'Continue the story';

  @override
  String get activitySectionTraining => 'Workout';

  @override
  String get activitySectionHealth => 'Health';

  @override
  String get activitySectionFocus => 'Focus';

  @override
  String get activitySectionHabits => 'Habits';

  @override
  String get aiRefusedCommandTitle => 'The AI refused this command';

  @override
  String get aiRefusedCommandBody =>
      'The narrator would not go on with that action. Nothing changed in the story and no dice were rolled. Write it another way or pick a different action.';

  @override
  String get aiRefusedSceneTitle => 'The AI refused this scene';

  @override
  String get aiRefusedSceneBody =>
      'The AI would not tell this part. The result of the roll or fight still stands, and the offline narrator told the scene instead.';

  @override
  String get aiRefusedConfirm => 'Got it';

  @override
  String get storyGradeDisaster => 'NATURAL 1! DISASTER';

  @override
  String get storyGradeFailure => 'Failure';

  @override
  String get storyGradeCostlySuccess => 'Success, at a price';

  @override
  String get storyGradeSuccess => 'Success';

  @override
  String get storyGradeTriumph => 'NATURAL 20! TRIUMPH';

  @override
  String get storyCheckMark => 'Mark';

  @override
  String storyCheckOtherDie(int roll) {
    return 'the other die was $roll';
  }

  @override
  String get storyCheckAdvantage =>
      'ADVANTAGE: your fame helps (2 dice, keep the highest)';

  @override
  String get storyCheckDisadvantage =>
      'DISADVANTAGE: your fame weighs on you (2 dice, keep the lowest)';

  @override
  String get storyCheckContinue => 'Tap to see what happens';

  @override
  String get storyCheckAccept => 'Accept the result';

  @override
  String get storyFightButton => 'Enter the fight';

  @override
  String storyChangeMark(String name) {
    return 'New Mark: $name';
  }

  @override
  String get appearanceNew => 'Someone new';

  @override
  String get appearanceBack => 'Back again';

  @override
  String get appearanceOpponent => 'Who you face';

  @override
  String storyChangeMood(String name, String mood) {
    return '$name $mood';
  }

  @override
  String storyChangeDied(String name) {
    return '$name is dead';
  }

  @override
  String storyChangeSecret(String note) {
    return 'One of your secrets is out: $note';
  }

  @override
  String storyChangeRegion(String region, String status) {
    return '$region: $status';
  }

  @override
  String storyChangeWound(int penalty, String attribute) {
    return 'Wound: −$penalty $attribute until you recover';
  }

  @override
  String get settingsIntensity => 'Story intensity';

  @override
  String get settingsIntensityHint =>
      'Applies to scenes told by the AI. Sex is never explicit.';

  @override
  String get intensityGrim => 'Grim: cruelty is real, but only suggested';

  @override
  String get intensityBrutal =>
      'Brutal: violence and horror told without a filter';

  @override
  String get storySectionScene => 'Scene';

  @override
  String get storySectionMarks => 'Marks';

  @override
  String get storySectionPeople => 'People';

  @override
  String get storySectionRealm => 'Map';

  @override
  String get storySectionChronicle => 'Chronicle';

  @override
  String get marksIntro =>
      'Your actions in the story write this. Time does not erase a Mark, only opposite deeds do.';

  @override
  String get marksNone => 'No Mark';

  @override
  String marksNext(int points, String name) {
    return '$points pts to $name';
  }

  @override
  String get marksSecret => 'SECRET';

  @override
  String get marksSecretHint =>
      'Only you know the faded part of the bar. It does not change checks.';

  @override
  String marksEffect(String intent, String effect) {
    return '$intent: $effect';
  }

  @override
  String get checkAdvantageShort => 'advantage';

  @override
  String get checkDisadvantageShort => 'disadvantage';

  @override
  String get woundsTitle => 'Wounds and scars';

  @override
  String get woundsNone => 'Your body carries nothing from this story yet.';

  @override
  String woundOpen(int penalty, String attribute) {
    return 'Wound: −$penalty $attribute';
  }

  @override
  String woundHealing(int done, int total, String attribute, String date) {
    return 'Heals with $done/$total $attribute activities, or by itself on $date';
  }

  @override
  String woundCause(String name) {
    return 'Caused by $name';
  }

  @override
  String scarTitle(String attribute) {
    return 'Scar: $attribute';
  }

  @override
  String attributeWounded(int score) {
    return '$score wounded';
  }

  @override
  String get secretsTitle => 'What nobody knows';

  @override
  String get peopleHere => 'Nearby';

  @override
  String get peopleAway => 'Far from here';

  @override
  String get peopleDead => 'Dead';

  @override
  String get peopleEmpty =>
      'Nobody has crossed your path yet. People from the story show up here.';

  @override
  String get peopleRemembers => 'What they remember';

  @override
  String get peopleNoMemory => 'Has not seen anything you did yet.';

  @override
  String bondHeroPromised(String note) {
    return 'You promised: $note';
  }

  @override
  String bondHeroOwes(String note) {
    return 'You owe: $note';
  }

  @override
  String bondNpcOwes(String note) {
    return 'Owes you: $note';
  }

  @override
  String get realmRegions => 'Regions';

  @override
  String get realmPowers => 'Powers';

  @override
  String get realmFacts => 'What everyone knows';

  @override
  String get realmYouAreHere => 'YOU ARE HERE';

  @override
  String realmHolder(String name) {
    return 'Ruled by $name';
  }

  @override
  String get realmNoHolder => 'Held by no one';

  @override
  String realmHeldBy(String name) {
    return 'In the hands of $name';
  }

  @override
  String chronicleWeek(String week, String year) {
    return 'Week $week of $year';
  }

  @override
  String get chronicleMore => 'Show older';

  @override
  String marksKnownAs(String name) {
    return 'To others: $name';
  }

  @override
  String get storyEventBadge => 'Unexpected';

  @override
  String get secretTitle => 'The secret of the Furnaces';

  @override
  String get secretNone =>
      'Something about the Furnaces does not add up. Notice what people avoid saying.';

  @override
  String secretProgress(int found, int total) {
    return '$found of $total clues';
  }

  @override
  String realmPlaces(String places) {
    return 'Places: $places';
  }

  @override
  String storyChangeClue(String clue) {
    return 'You found out: $clue';
  }

  @override
  String mapProgressPlaces(int count, int total) {
    return 'Places found: $count of $total';
  }

  @override
  String mapProgressFurnaces(int count, int total) {
    return 'Furnaces alight: $count of $total';
  }

  @override
  String get mapHint => 'Drag to explore. Tap a place to see more.';

  @override
  String mapTravel(int scenes) {
    String _temp0 = intl.Intl.pluralLogic(
      scenes,
      locale: localeName,
      other: '$scenes scenes',
      one: '1 scene',
    );
    return 'Travel · $_temp0';
  }

  @override
  String get mapTravelBusy =>
      'First settle what is waiting for you in the Scene.';

  @override
  String get mapTravelFar =>
      'There is no direct way from here. Go through a neighbouring place.';

  @override
  String mapTravelClosed(String name) {
    return 'Closed pass: it only opens for those $name looks kindly on.';
  }

  @override
  String mapOnRoad(String place, int scenes) {
    String _temp0 = intl.Intl.pluralLogic(
      scenes,
      locale: localeName,
      other: '$scenes scenes left before arriving',
      one: '1 scene left before arriving',
      zero: 'you arrive in the next scene',
    );
    return 'On the road to $place: $_temp0.';
  }

  @override
  String get mapFurnaces => 'Furnaces';

  @override
  String mapFurnaceOf(String name) {
    return 'Furnace of $name';
  }

  @override
  String get mapFurnaceDark => 'dark';

  @override
  String get mapFurnaceOwn => 'lit with your Ember';

  @override
  String get mapFurnaceWeak =>
      'fading: one more week below your goal and it goes out';

  @override
  String get mapFurnaceBurned => 'died in your hands';

  @override
  String mapFurnaceKept(String name) {
    return 'lit by: $name';
  }

  @override
  String get mapFurnaceLeft => 'put out by the Mute Vigil';

  @override
  String get mapFurnaceDecide => 'Decide';

  @override
  String get mapFurnaceRelease => 'Let go';

  @override
  String furnaceDialogTitle(String name) {
    return 'What becomes of the Furnace of $name?';
  }

  @override
  String get furnaceDialogLater => 'Not now';

  @override
  String furnaceDialogFull(int max) {
    return 'You already keep $max Furnaces. Let go of one first.';
  }

  @override
  String furnaceWaiting(String name) {
    return 'The Furnace of $name awaits your decision';
  }

  @override
  String get emberTitle => 'Your Ember in the world';

  @override
  String emberCount(int count, int max) {
    return 'Furnaces you keep alight: $count of $max';
  }

  @override
  String emberCost(String percent) {
    return 'Health in story fights: −$percent%';
  }

  @override
  String emberWeek(int days, int goal) {
    return 'Workouts this week: $days of $goal. Meeting your goal keeps them all alight.';
  }

  @override
  String get emberPause => 'Pause for injury, illness or travel';

  @override
  String get emberPauseHint =>
      'The Furnaces wait for you. Paused weeks do not count.';

  @override
  String get onbTownTitle => 'Where does your story begin?';

  @override
  String storyChangeArrived(String place) {
    return 'You arrived: $place';
  }

  @override
  String storyChangePlace(String place) {
    return 'New place on the map: $place';
  }

  @override
  String storyChangeFurnaceOwn(String name) {
    return 'The Furnace of $name burns with your Ember';
  }

  @override
  String storyChangeFurnaceDark(String name) {
    return 'The Furnace of $name stays dark';
  }

  @override
  String storyChangeFurnaceKept(String name, String keeper) {
    return 'The Furnace of $name now belongs to: $keeper';
  }

  @override
  String storyChangeFurnaceBurned(String name) {
    return 'The Furnace of $name went out: two weeks below your goal';
  }

  @override
  String get campaignTitle => 'Scourges here';

  @override
  String get campaignTargetTitle => 'You are preparing to face';

  @override
  String get campaignNoTarget =>
      'Tap a place on the map and choose a Scourge to face. Every training day then counts towards that fight.';

  @override
  String campaignStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0 out of 5';
  }

  @override
  String get campaignStatusFree => 'You let them go';

  @override
  String get campaignStatusAllied => 'Your ally';

  @override
  String get campaignStatusSubdued => 'Obeys you';

  @override
  String get campaignStatusDead => 'Dead';

  @override
  String get campaignStatusPending => 'Beaten. Awaits your decision';

  @override
  String campaignStatusTarget(int points, int needed) {
    return 'Preparation: $points of $needed';
  }

  @override
  String get campaignStatusLoose => 'Still at large';

  @override
  String get campaignUnwritten => 'Nobody knows yet how to reach them.';

  @override
  String campaignOpenSheet(String name) {
    return 'See the sheet of $name';
  }

  @override
  String get bossSheetPrepare => 'Preparation';

  @override
  String get bossSheetPrepareHint =>
      'Each training day is worth 1 point, up to your weekly goal. Resting never takes points away.';

  @override
  String bossSheetTrain(String attribute) {
    return 'Train $attribute while you prepare to start the fight with advantage.';
  }

  @override
  String bossSheetTrained(String attribute) {
    return 'You trained $attribute: you will start the fight with advantage.';
  }

  @override
  String get bossSheetChoose => 'Prepare for them';

  @override
  String get bossSheetChosen => 'Your workouts count for this fight';

  @override
  String bossSheetSwitch(String name) {
    return 'You are preparing for $name. Those points are kept.';
  }

  @override
  String get bossSheetStudy => 'Study';

  @override
  String get bossSheetStudyHint =>
      'Find out in the story. Whoever fights knowing nothing tends to lose.';

  @override
  String get discoveryBlow => 'Blow';

  @override
  String get discoveryWeakness => 'Weakness';

  @override
  String get discoveryTerritory => 'Territory';

  @override
  String get discoveryMotive => 'Motive';

  @override
  String get discoveryRumor => 'Only a rumour so far. It needs confirming.';

  @override
  String get bossSheetGoals => 'What to do now';

  @override
  String get bossSheetHelp => 'What you have on your side';

  @override
  String bossSheetAlly(String name) {
    return '$name will fight beside you';
  }

  @override
  String bossSheetContracts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contracts broken',
      one: '1 contract broken',
    );
    return '$_temp0: he has less health';
  }

  @override
  String get bossSheetHonestDice => 'His dice are no longer loaded';

  @override
  String get bossSheetRelic => 'Relic carried to the fight';

  @override
  String get bossSheetRelicNone => 'None';

  @override
  String get bossSheetFace => 'Confrontation';

  @override
  String bossSheetNotReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count training days',
      one: '1 training day',
    );
    return '$_temp0 left until you are ready.';
  }

  @override
  String bossSheetFar(String place) {
    return 'You are ready, but far away. Travel to: $place.';
  }

  @override
  String get bossSheetWarnBlind =>
      'You know little about them. The fight will be much harder.';

  @override
  String get bossSheetWarnLock =>
      'Their defence still stands. Almost nothing will hurt them.';

  @override
  String get bossSheetLoss => 'Losing costs half the Preparation and a Wound.';

  @override
  String get wayFight => 'Fight';

  @override
  String get wayParley => 'Talk';

  @override
  String get wayDice => 'Play dice';

  @override
  String get wayReunion => 'Bring Alda to him';

  @override
  String destinyTitle(String name) {
    return 'What becomes of $name?';
  }

  @override
  String fateTitle(String name) {
    return '$name is at your mercy';
  }

  @override
  String get fateNote =>
      'The fight is over. The world will remember what you do now.';

  @override
  String get fateSpare => 'Spare';

  @override
  String get fateSpareHint =>
      'Lets them live. They may come back grateful, or armed.';

  @override
  String get fateExecute => 'Execute';

  @override
  String get fateExecuteHint =>
      'Ends it here. It spreads fear, and somebody may want revenge.';

  @override
  String get fateHumiliate => 'Humiliate';

  @override
  String get fateHumiliateHint =>
      'They live, in shame. People see it, and they will not forget.';

  @override
  String get fateLeave => 'Walk away';

  @override
  String get fateLeaveHint => 'Turns your back and leaves it as it is.';

  @override
  String get fateWriteHint => 'Or write what you do...';

  @override
  String get fateWriteButton => 'Do it';

  @override
  String get destinyForever => 'This choice is forever.';

  @override
  String destinyButton(String name) {
    return 'Decide the fate of $name';
  }

  @override
  String get destinyAllied => 'Alliance';

  @override
  String get destinyAlliedHint =>
      'You know why they do what they do, and can offer something else.';

  @override
  String get destinySubdued => 'Submission';

  @override
  String get destinySubduedHint =>
      'They obey, unwillingly. Nobody forgets who gave the order.';

  @override
  String get destinyDead => 'Death';

  @override
  String get destinyDeadHint => 'It ends here. They never come back.';

  @override
  String get destinyFree => 'Freedom';

  @override
  String get destinyFreeHint =>
      'They leave alive. What they do next is up to them.';

  @override
  String get bookButton => 'Decide what to do with the book';

  @override
  String get bookTitle => 'The book of contracts';

  @override
  String get bookBurn => 'Burn it';

  @override
  String get bookBurnHint => 'Everyone who signed is free, at once.';

  @override
  String get bookKeep => 'Keep it';

  @override
  String bookKeepHint(int percent) {
    return '+$percent% health in story fights. That life comes from those who signed.';
  }

  @override
  String get decisionLater => 'Think a little longer';

  @override
  String get tableButton => 'Go to the dice table';

  @override
  String tableTitle(String name) {
    return 'The table of $name';
  }

  @override
  String tableRules(int rounds) {
    return 'First to win $rounds rounds takes it. Beat the total of the house: it wins ties. Tap the dice you want to roll again.';
  }

  @override
  String get tableLoaded => 'His dice land on 6 more often than they should.';

  @override
  String get tableHonest =>
      'The dice in his hand are the ones from Olavo: honest.';

  @override
  String get tableHouse => 'House';

  @override
  String get tableYou => 'You';

  @override
  String tableTotal(int total) {
    return 'Total: $total';
  }

  @override
  String tableRounds(int mine, int theirs) {
    return 'Rounds: $mine to $theirs';
  }

  @override
  String tableExtra(int count) {
    return 'Extra rolls: $count';
  }

  @override
  String tableMatchChance(int percent) {
    return 'Chance of winning the game, playing well: $percent%';
  }

  @override
  String tableRoundChance(int percent) {
    return 'Rolling these dice, you beat the house $percent% of the time.';
  }

  @override
  String get tableRoll => 'Roll the chosen dice again';

  @override
  String get tableNoRolls => 'You already rolled again this round.';

  @override
  String get tableSettle => 'Stand';

  @override
  String get tableNext => 'Next round';

  @override
  String get tableRoundWon => 'You take the round.';

  @override
  String get tableRoundLost => 'The house takes the round.';

  @override
  String get tableWon => 'You beat the house.';

  @override
  String get tableLost => 'The house won.';

  @override
  String get tableFlip => 'Flip the table and fight';

  @override
  String get tableFlipHint =>
      'He will be expecting it, and will fight with loaded dice.';

  @override
  String tableDie(int index, int value) {
    return 'Die $index: $value';
  }

  @override
  String tableDieChosen(int index, int value) {
    return 'Die $index: $value, chosen';
  }

  @override
  String get tableLeave => 'Step away and come back later';

  @override
  String get combatLockNoticed =>
      'Your blows barely hurt them. Only a natural 20 gets through.';

  @override
  String get combatRetreat => 'Retreat';

  @override
  String get combatRetreatHint =>
      'Retreating costs half the Preparation and leaves no Wound.';

  @override
  String get combatRetreatTitle => 'You retreated';

  @override
  String get combatRetreatBody =>
      'You got out in one piece. You still have to find out how to get past their defence.';

  @override
  String combatAllyUp(String name) {
    return '$name fights beside you';
  }

  @override
  String combatAllyHurt(String name) {
    return '$name is hurt';
  }

  @override
  String combatAllyDown(String name) {
    return '$name is out of the fight';
  }

  @override
  String combatHouseDie(int value) {
    return 'Die of the house: $value';
  }

  @override
  String get combatHouseDieLow => 'Luck is with you: your blows hurt more.';

  @override
  String get combatHouseDieMid => 'Nothing happens this turn.';

  @override
  String get combatHouseDieFive =>
      'He will recover health at the end of the turn.';

  @override
  String get combatHouseDieSix => 'He will strike twice. Defending helps.';

  @override
  String combatLogAllyStrike(String name, int damage) {
    return '$name hits ($damage damage)';
  }

  @override
  String combatLogAllyMissed(String name) {
    return '$name misses';
  }

  @override
  String combatLogAllyBlocks(String name) {
    return '$name takes the heavy blow for you';
  }

  @override
  String combatLogAllySteals(String name) {
    return '$name shows up where he was not looking, and he loses his turn';
  }

  @override
  String combatLogAllyHurt(String name) {
    return '$name is hurt';
  }

  @override
  String combatLogAllyFell(String name) {
    return '$name falls and leaves the fight';
  }

  @override
  String get combatLogLockHeld => 'Their defence stops almost all of the blow';

  @override
  String get combatLogHouseLuck => 'The die of the house helped you';

  @override
  String combatLogHouseHeal(int heal) {
    return 'The die shows 5, and he recovers $heal health';
  }

  @override
  String combatLogHouseBlow(int damage) {
    return 'The die shows 6, and he strikes again ($damage damage)';
  }

  @override
  String get combatLogRetreat => 'You retreat';

  @override
  String get combatBeastWonBody =>
      'The beast has fallen. What it carried is now yours.';

  @override
  String changeBossSettled(String name, String destiny) {
    return '$name: $destiny';
  }

  @override
  String changeRelic(String name) {
    return 'Relic: $name';
  }

  @override
  String changeDiscovery(String discovery, String name, String text) {
    return 'Discovery ($discovery) about $name: $text';
  }

  @override
  String changeDiscoveryRumor(String discovery, String name) {
    return 'Rumour ($discovery) about $name. It needs confirming';
  }

  @override
  String changeKey(String name) {
    return 'The defence of $name can be beaten now';
  }

  @override
  String changeAlly(String ally, String name) {
    return '$ally will face $name with you';
  }

  @override
  String changeContract(String name) {
    return 'Contract broken: $name lost part of his strength';
  }

  @override
  String changeGoal(String text) {
    return 'Objective: $text';
  }

  @override
  String changePreparationLost(String name, int points, int needed) {
    return 'Your Preparation against $name fell to $points of $needed';
  }

  @override
  String changeRumor(String name) {
    return 'You heard of: $name';
  }

  @override
  String get changeBookBurned => 'The book of contracts is ash';

  @override
  String get changeBookKept => 'You keep the book of contracts';

  @override
  String get storyMustDecide => 'The story awaits your decision.';

  @override
  String storyStageLabel(String place) {
    return 'Scenery: $place';
  }

  @override
  String get combatPoiseLabel => 'FOOTING';

  @override
  String get combatSectionAttack => 'Attack';

  @override
  String get combatSectionTechniques => 'Techniques';

  @override
  String get combatSectionReact => 'React';

  @override
  String get combatActionHeavy => 'Heavy Strike';

  @override
  String get combatActionDodge => 'Dodge';

  @override
  String get combatActionParry => 'Parry';

  @override
  String get combatActionFinisher => 'Finisher';

  @override
  String combatCaptionGain(int focus) {
    return '+$focus Focus';
  }

  @override
  String combatCaptionCost(int focus) {
    return '$focus Focus';
  }

  @override
  String combatCaptionHeavy(int focus) {
    return '$focus Focus · opens guards';
  }

  @override
  String combatCaptionCooldown(int turns) {
    return 'Back in ${turns}t';
  }

  @override
  String combatCaptionLevel(int level) {
    return 'Level $level';
  }

  @override
  String get combatCaptionInspiration => 'Guaranteed critical';

  @override
  String get combatCaptionFinisher => 'Never misses, ignores armor';

  @override
  String get combatTellHidden =>
      'You cannot read this enemy yet. You learn every blow it shows you.';

  @override
  String get combatTellNew => 'New blow';

  @override
  String get combatTellFeint => 'May be a feint';

  @override
  String get combatStaggeredHint =>
      'They lost their footing! This turn is all yours.';

  @override
  String get combatStunnedHint => 'They are stunned and will lose the turn.';

  @override
  String get combatOpeningHint => 'Opening: your next attack hurts more.';

  @override
  String get combatKindQuick => 'Quick blow';

  @override
  String get combatKindHeavy => 'Crushing blow';

  @override
  String get combatKindSweep => 'Sweep';

  @override
  String get combatKindGrab => 'Grab';

  @override
  String get combatKindCharge => 'Wind-up';

  @override
  String get combatKindGuard => 'Closed guard';

  @override
  String get combatKindCounter => 'Counter';

  @override
  String get combatConditionBleed => 'Bleeding';

  @override
  String get combatConditionBurn => 'Burning';

  @override
  String get combatConditionFear => 'Fear';

  @override
  String get combatConditionSunder => 'Cracked armor';

  @override
  String get combatConditionSlow => 'Slowed';

  @override
  String combatConditionTurns(String name, int turns) {
    return '$name · $turns';
  }

  @override
  String combatStatusStrong(int turns) {
    return 'Strengthened · $turns';
  }

  @override
  String combatStatusWeak(int turns) {
    return 'Weakened · $turns';
  }

  @override
  String get combatStatusYou => 'You';

  @override
  String get combatStatusFoe => 'Enemy';

  @override
  String get combatStatusStunned => 'Stunned';

  @override
  String get combatHelpTitle => 'How to fight';

  @override
  String get combatHelpIntro =>
      'The enemy always shows what is coming. Read the sign, work out which kind of blow it is, and answer it.';

  @override
  String get combatHelpKindsTitle => 'What they do, what you do';

  @override
  String combatHelpAnswers(String actions) {
    return 'Answer with: $actions';
  }

  @override
  String get combatHelpQuick => 'A short movement, with little warning.';

  @override
  String get combatHelpHeavy =>
      'The weapon goes up slowly, with the whole body behind it. A parry cannot hold it.';

  @override
  String get combatHelpSweep =>
      'The body turns and the blow takes the whole floor. There is nowhere to dodge to.';

  @override
  String get combatHelpGrab =>
      'Open hands, coming at you. It goes past your guard.';

  @override
  String get combatHelpCharge =>
      'Gathers strength for a huge blow next turn. Interrupt it.';

  @override
  String get combatHelpGuard =>
      'Closes up and recovers health. Common strikes barely get in.';

  @override
  String get combatHelpCounter =>
      'Standing still, waiting for you to attack. Magic gets through.';

  @override
  String get combatHelpMoreTitle => 'To win';

  @override
  String get combatHelpPoise =>
      'The Footing bar fills with strong blows and good answers. When it is full they fall: use the Finisher.';

  @override
  String get combatHelpOpening =>
      'The perfect answer creates an Opening: your next attack hurts more.';

  @override
  String get combatHelpHabits =>
      'They learn too. If you keep repeating the same thing, they will punish it.';

  @override
  String get combatHelpFeints =>
      'Some blows begin just like others. Once you fall for a feint, you learn to suspect it.';

  @override
  String combatHelpTension(int turn) {
    return 'Long fights wear both sides down: after turn $turn, every blow hurts more.';
  }

  @override
  String combatTechniqueLocked(int level) {
    return 'You learn this technique at level $level.';
  }

  @override
  String get combatLastTurnTitle => 'What happened';

  @override
  String combatLogTurn(int turn) {
    return 'Turn $turn';
  }

  @override
  String combatLogHeroHeavy(int dmg, String crit) {
    return 'Heavy Strike: $dmg damage$crit!';
  }

  @override
  String combatLogHeroFinisher(int dmg) {
    return 'Finisher! $dmg damage!';
  }

  @override
  String combatLogHeroTechnique(String skill) {
    return 'You use $skill.';
  }

  @override
  String combatLogHeroTechniqueHeal(String skill, int heal) {
    return 'You use $skill and recover $heal health.';
  }

  @override
  String combatLogHeroParry(String move) {
    return 'Parried just in time: $move.';
  }

  @override
  String combatLogHeroParryLate(String move) {
    return 'Too late to parry: $move.';
  }

  @override
  String combatLogHeroParryWrong(String move) {
    return 'This cannot be parried: $move.';
  }

  @override
  String combatLogHeroEvade(String move) {
    return 'You stepped out of the way: $move.';
  }

  @override
  String combatLogHeroEvadeLate(String move) {
    return 'Too late to dodge: $move.';
  }

  @override
  String combatLogHeroEvadeWrong(String move) {
    return 'This cannot be dodged: $move.';
  }

  @override
  String get combatLogHeroWaited =>
      'The blow you expected did not come (+Focus).';

  @override
  String combatLogHeroCondition(String condition) {
    return 'Effect on you: $condition.';
  }

  @override
  String combatLogEnemyCondition(String condition) {
    return 'Effect on the enemy: $condition.';
  }

  @override
  String combatLogHeroTick(String condition, int dmg) {
    return '$condition: you lose $dmg health.';
  }

  @override
  String combatLogEnemyTick(String condition, int dmg) {
    return '$condition: the enemy loses $dmg health.';
  }

  @override
  String combatLogEnemyMove(String move, int dmg) {
    return '$move: $dmg damage to you.';
  }

  @override
  String combatLogEnemyMoveHeavy(String move, int dmg) {
    return '$move lands in full! $dmg damage to you.';
  }

  @override
  String combatLogEnemyCharge(String move) {
    return '$move: the enemy gathers strength. The next blow will be huge!';
  }

  @override
  String combatLogEnemyCounter(String move, int dmg) {
    return '$move: they were waiting for your attack. $dmg damage to you!';
  }

  @override
  String combatLogEnemyWaited(String move) {
    return '$move: they waited for an attack that never came.';
  }

  @override
  String combatLogEnemyFeeds(int heal) {
    return 'The enemy recovers $heal health from the blow.';
  }

  @override
  String combatLogEnemyInterrupted(String move) {
    return 'You broke their blow: $move!';
  }

  @override
  String get combatLogGuardBroken => 'Guard broken!';

  @override
  String get combatLogEnemyStaggered =>
      'The enemy lost their footing! Time for the Finisher.';

  @override
  String get combatPopupParry => 'PARRY!';

  @override
  String get combatPopupDodge => 'DODGED!';

  @override
  String get combatPopupMiss => 'MISS!';

  @override
  String combatPopupFumble(int dmg) {
    return 'FUMBLE! -$dmg';
  }

  @override
  String combatPopupCrit(int dmg) {
    return 'CRIT! -$dmg';
  }

  @override
  String combatPopupHeal(int heal) {
    return '+$heal HP';
  }

  @override
  String get combatPopupStunned => 'STUNNED!';

  @override
  String get combatPopupStaggered => 'STAGGERED!';

  @override
  String get combatPopupInterrupted => 'INTERRUPTED!';

  @override
  String get combatPopupGuardBroken => 'GUARD BROKEN!';

  @override
  String get combatPopupCharge => 'WINDING UP...';

  @override
  String get combatPopupBlocked => 'BLOCKED';

  @override
  String combatPhaseChip(int phase) {
    return 'PHASE $phase';
  }

  @override
  String combatPlatesChip(int count) {
    return 'ARMOR $count';
  }

  @override
  String combatBarrierChip(int turns) {
    return 'VEIL $turns';
  }

  @override
  String get d20DialogTapToReact => 'Tap to react!';
}
