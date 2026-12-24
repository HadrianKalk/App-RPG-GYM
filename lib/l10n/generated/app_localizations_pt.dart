// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get brandSubtitle => 'A Forja dos Heróis';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonGreat => 'Ótimo';

  @override
  String get commonGo => 'Ir';

  @override
  String get commonSettings => 'Configurações';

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
    return 'Erro ao carregar: $error';
  }

  @override
  String get navHero => 'Herói';

  @override
  String get navActivities => 'Atividades';

  @override
  String get navQuests => 'Missões';

  @override
  String get characterExperience => 'Experiência';

  @override
  String characterXpProgress(int current, int next) {
    return '$current / $next XP';
  }

  @override
  String characterLevel(int level) {
    return 'Nível $level';
  }

  @override
  String get characterAttributes => 'Atributos';

  @override
  String characterNextPoint(int percent) {
    return '$percent% para +1';
  }

  @override
  String get inspirationTooltip =>
      'Inspiração: ganhe completando missões diárias';

  @override
  String get onbBegin => 'Iniciar a Jornada';

  @override
  String get onbForge => 'Forjar Herói';

  @override
  String get onbPrologue =>
      'Nas terras cinzentas, heróis não nascem escolhidos pelos deuses. Eles se forjam — repetição após repetição, noite após noite, na dor e na disciplina.';

  @override
  String get onbLoreTraining =>
      'Treinos reais forjam Força, Destreza e Constituição.';

  @override
  String get onbLoreMind =>
      'Estudo afia a Inteligência; meditação, a Sabedoria.';

  @override
  String get onbLoreClass =>
      'Sua classe não é escolhida: ela emerge dos seus hábitos.';

  @override
  String get onbNameTitle => 'Quem é você?';

  @override
  String get onbNameSubtitle =>
      'O nome que os bardos cantarão — ou que os corvos esquecerão.';

  @override
  String get onbNameLabel => 'Nome do herói';

  @override
  String get onbFormQuestion => 'Como o narrador deve se referir a você?';

  @override
  String get onbOriginTitle => 'De onde você veio?';

  @override
  String get onbOriginSubtitle =>
      'Sua origem é apenas história: ela não muda seus atributos. Quem decide seus números é o seu esforço.';

  @override
  String get onbOathTitle => 'Seu juramento';

  @override
  String get onbOathSubtitle =>
      'Por que você treina? O narrador lembrará disso nos momentos difíceis. (Opcional)';

  @override
  String get onbOathHint =>
      'Ex.: Ficar forte o bastante para carregar meus filhos sem dor nas costas.';

  @override
  String onbSummaryLine(String title, String origin) {
    return '$title · $origin · Nível 1';
  }

  @override
  String get onbSummaryNote =>
      'Todos os atributos começam em 10. A partir de agora, cada treino, cada página estudada e cada noite bem dormida conta.';

  @override
  String onbForgeError(String error) {
    return 'Não foi possível forjar o herói: $error';
  }

  @override
  String get nameErrorEmpty => 'Todo herói precisa de um nome.';

  @override
  String get nameErrorTooShort => 'Nome muito curto.';

  @override
  String nameErrorTooLong(int max) {
    return 'Máximo de $max caracteres.';
  }

  @override
  String get workoutForgeTitle => 'Forjar o Corpo';

  @override
  String get workoutForgeBody =>
      'Cada série alimenta Força, Destreza e Constituição. Recordes Pessoais dão XP bônus na hora.';

  @override
  String get workoutStartEmpty => 'Iniciar treino vazio';

  @override
  String get workoutDefaultTitle => 'Treino Livre';

  @override
  String get activeEmpty => 'Nenhum exercício adicionado ainda.';

  @override
  String get addExercise => 'Adicionar exercício';

  @override
  String get exerciseShort => 'Exercício';

  @override
  String get finishWorkout => 'Finalizar';

  @override
  String get restLabel => 'Descanso';

  @override
  String get restSkip => 'Pular';

  @override
  String get colSet => 'SÉRIE';

  @override
  String get colKg => 'KG';

  @override
  String get colReps => 'REPS';

  @override
  String get addSet => 'Adicionar série';

  @override
  String get workoutDoneTitle => 'Treino Concluído!';

  @override
  String workoutDuration(String duration) {
    return 'Duração: $duration';
  }

  @override
  String get workoutDoneFlavor => 'O ferro cede, e você não.';

  @override
  String get workoutDoneButton => 'Retornar à Forja';

  @override
  String get pickerSearchHint => 'Buscar exercício...';

  @override
  String get pickerAll => 'Todos';

  @override
  String get pickerEmpty => 'Nenhum exercício encontrado.';

  @override
  String get activitiesTitle => 'Atividades';

  @override
  String get pomodoroTitle => 'Foco Pomodoro';

  @override
  String get pomodoroSubjectHint => 'O que você está estudando?';

  @override
  String get pomodoroDefaultSubject => 'Estudo focado';

  @override
  String get timerStart => 'Iniciar';

  @override
  String get timerPause => 'Pausar';

  @override
  String get timerFinishNow => 'Concluir agora';

  @override
  String get sleepTitle => 'Sono Reparador';

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get sleepLog => 'Registrar sono de ontem';

  @override
  String get wisdomSection => 'Sabedoria & Presença';

  @override
  String get meditationTitle => 'Meditação & Diário';

  @override
  String get meditationSubtitle => 'Quietude mental e presença';

  @override
  String get rewardIntTitle => 'Mente Forjada!';

  @override
  String rewardIntMessage(int minutes) {
    return '$minutes minutos de foco registrados.';
  }

  @override
  String get rewardConTitle => 'Corpo Recuperado!';

  @override
  String rewardConMessage(String hours) {
    return '$hours horas de descanso registradas.';
  }

  @override
  String get rewardWisTitle => 'Quietude Interior';

  @override
  String rewardWisMessage(int minutes) {
    return '$minutes minutos de presença e reflexão.';
  }

  @override
  String get questsTitle => 'Missões Diárias';

  @override
  String get questsBanner =>
      'Missões fortalecem seus pontos fracos e avançam sozinhas com o que você registra. Cada missão cumprida vale ✦ Inspiração.';

  @override
  String get questsToday => 'Objetivos de Hoje';

  @override
  String questProgress(int current, int target, String unit) {
    return '$current / $target $unit';
  }

  @override
  String get questHintStrength => 'Avança ao finalizar um treino.';

  @override
  String get questHintDexterity =>
      'Avança com exercícios de mobilidade no treino.';

  @override
  String get questHintConstitution =>
      'Avança com cardio no treino ou 8h+ de sono.';

  @override
  String get questHintIntelligence => 'Avança com sessões de Pomodoro.';

  @override
  String get questHintWisdom => 'Avança registrando meditação.';

  @override
  String get questHintCharisma =>
      'Avança com atividades de Carisma em Hábitos.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Padrão do aparelho';

  @override
  String get settingsFont => 'Estilo da fonte';

  @override
  String get fontPixel => 'Pixel';

  @override
  String get fontClassic => 'Clássica';

  @override
  String get fontPreview => 'Nível 7 · Força 14';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get creditsTitle => 'Créditos';

  @override
  String get creditsSubtitle => 'Quem ajuda a forjar este mundo';

  @override
  String get creditsIntro =>
      'Este jogo existe graças a quem acreditou nele desde a primeira faísca.';

  @override
  String get creditsPeople => 'Companheiros de Forja';

  @override
  String get creditRoleSupport => 'Apoio e ideias';

  @override
  String get creditsFonts => 'Fontes';

  @override
  String get creditsFontsBody =>
      'Jersey 10, Inter e Cinzel — SIL Open Font License.';

  @override
  String get updateReady => 'Há uma versão nova do jogo.';

  @override
  String get updateAction => 'Atualizar';

  @override
  String appVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get routinesTemplates => 'Modelos para começar';

  @override
  String get routinesMine => 'Minhas Rotinas';

  @override
  String get routinesNew => 'Nova rotina';

  @override
  String get routinesEmpty =>
      'Você ainda não criou rotinas. Monte a sua com os exercícios do app, ou copie um modelo.';

  @override
  String routineExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercícios',
      one: '1 exercício',
    );
    return '$_temp0';
  }

  @override
  String get routineStart => 'Iniciar treino';

  @override
  String get routineEdit => 'Editar';

  @override
  String get routineDuplicate => 'Copiar para minhas rotinas';

  @override
  String routineCopyName(String name) {
    return '$name (cópia)';
  }

  @override
  String get commonDelete => 'Excluir';

  @override
  String routineDeleteConfirm(String name) {
    return 'Excluir a rotina \"$name\"?';
  }

  @override
  String get editorTitleNew => 'Nova Rotina';

  @override
  String get editorTitleEdit => 'Editar Rotina';

  @override
  String get editorNameLabel => 'Nome da rotina';

  @override
  String get editorNameRequired => 'Dê um nome à rotina.';

  @override
  String get editorNoExercises => 'Adicione pelo menos um exercício.';

  @override
  String get editorSave => 'Salvar rotina';

  @override
  String get editorSets => 'Séries';

  @override
  String get editorRepsMin => 'Reps mín.';

  @override
  String get editorRepsMax => 'Reps máx.';

  @override
  String get editorDuration => 'Tempo';

  @override
  String get editorRest => 'Descanso';

  @override
  String get editorToFailure => 'Até a falha';

  @override
  String get editorRemove => 'Remover';

  @override
  String get editorReorderHint => 'Segure e arraste para reordenar.';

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
    return '$sets × até a falha';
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
      other: '$sets séries',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String targetRest(String time) {
    return 'descanso $time';
  }

  @override
  String get colPrevious => 'ANTERIOR';

  @override
  String get colTime => 'TEMPO';

  @override
  String get timeHint => 'm:ss';

  @override
  String get workoutDiscard => 'Descartar treino';

  @override
  String get workoutDiscardTitle => 'Descartar este treino?';

  @override
  String get workoutDiscardBody =>
      'As séries não serão salvas e nenhum XP será concedido.';

  @override
  String get workoutKeepGoing => 'Continuar treinando';

  @override
  String get workoutNeedOneSet =>
      'Marque pelo menos uma série como concluída para finalizar.';

  @override
  String get workoutRecordsTitle => 'Recordes Pessoais';

  @override
  String workoutRecordLine(String name, String weight, int reps) {
    return '$name: $weight kg × $reps';
  }

  @override
  String get workoutBaseline => 'primeira marca';

  @override
  String workoutSetsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries concluídas',
      one: '1 série concluída',
    );
    return '$_temp0';
  }

  @override
  String get exerciseRemove => 'Remover exercício';

  @override
  String get setRemove => 'Remover série';

  @override
  String get onbCustomOriginName => 'Nome da sua origem';

  @override
  String get onbCustomOriginNameHint => 'Ex.: Caçador das Montanhas';

  @override
  String get onbCustomOriginStory => 'Sua história (opcional)';

  @override
  String get onbCustomOriginStoryHint =>
      'De onde você veio? O que te trouxe até a forja?';

  @override
  String get setComplete => 'Concluir série';

  @override
  String rewardsSetsLine(int count) {
    return 'Séries efetivas ($count)';
  }

  @override
  String rewardsRecordLine(String name, String weight) {
    return 'Recorde Pessoal · $name $weight kg';
  }

  @override
  String rewardsQuestLine(String title) {
    return 'Missão: $title';
  }

  @override
  String bonusGoalMet(int day, int goal) {
    return 'Meta da semana cumprida ($day/$goal)';
  }

  @override
  String bonusBeyondDuty(int day) {
    return 'Além do Dever · $dayº dia de treino';
  }

  @override
  String bonusFlame(int weeks) {
    return 'Chama da Constância · $weeks semanas';
  }

  @override
  String bonusFlameReason(int percent) {
    return '+$percent% sobre os bônus da semana';
  }

  @override
  String get bonusWeekLabel => 'Semana';

  @override
  String get rewardsTotal => 'Total';

  @override
  String rewardsLevelUp(int level) {
    return 'Nível $level alcançado!';
  }

  @override
  String rewardsAttributeUp(String attribute, int score) {
    return '$attribute subiu para $score!';
  }

  @override
  String rewardsWeekProgress(int day, int goal) {
    return '$day/$goal dias de treino nesta semana';
  }

  @override
  String get rewardsWeekDone => 'Meta semanal batida!';

  @override
  String get rewardsNoWeeklyBonus =>
      'Você já treinou hoje: bônus semanais contam um treino por dia.';

  @override
  String get commonContinueShort => 'Continuar';

  @override
  String get streakTitle => 'Chama da Constância';

  @override
  String streakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
      zero: '0 semanas',
    );
    return '$_temp0';
  }

  @override
  String streakWeekStatus(int done, int goal) {
    return '$done/$goal nesta semana';
  }

  @override
  String streakGoalHit(int done, int goal) {
    return '$done/$goal · meta batida!';
  }

  @override
  String get weekdayLetters => 'S,T,Q,Q,S,S,D';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get historyOpen => 'Histórico & Recordes';

  @override
  String get historyOpenSubtitle =>
      'Treinos passados, calendário e evolução de carga';

  @override
  String get historyTabWorkouts => 'Treinos';

  @override
  String get historyTabCalendar => 'Calendário';

  @override
  String get historyTabRecords => 'Recordes';

  @override
  String get historyEmpty => 'Nenhum treino finalizado ainda. A forja espera.';

  @override
  String get recordsEmpty =>
      'Nenhum recorde ainda. Termine um treino com carga para registrar suas marcas.';

  @override
  String historyVolume(String volume) {
    return '$volume kg';
  }

  @override
  String historyRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordes',
      one: '1 recorde',
    );
    return '$_temp0';
  }

  @override
  String calendarMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de treino',
      one: '1 dia de treino',
      zero: 'Nenhum dia de treino',
    );
    return '$_temp0';
  }

  @override
  String recordBest(String weight, int reps) {
    return 'Melhor: $weight kg × $reps';
  }

  @override
  String recordE1rm(String value) {
    return '1RM estimado: $value kg';
  }

  @override
  String get progressTitle => 'Evolução';

  @override
  String get progressChartE1rm => '1RM estimado por treino (kg)';

  @override
  String get progressChartDuration => 'Melhor tempo por treino';

  @override
  String get progressChartReps => 'Mais repetições por treino';

  @override
  String get progressEmpty => 'Sem dados ainda.';

  @override
  String get progressSessions => 'Treinos com este exercício';

  @override
  String get settingsTraining => 'Treino';

  @override
  String get settingsWeeklyGoal => 'Meta semanal';

  @override
  String get settingsWeeklyGoalHint =>
      'Dias de treino por semana. Bater a meta dá bônus; cada dia acima dela dá ainda mais.';

  @override
  String settingsWeeklyGoalValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get settingsWaterGoal => 'Meta diária de água';

  @override
  String get settingsWaterGoalHint =>
      'Copos de 250 ml por dia. Cada copo até a meta concede XP de Constituição, com bônus ao atingir a meta.';

  @override
  String settingsWaterGoalValue(int cups, int ml) {
    return '$cups copos ($ml ml)';
  }

  @override
  String get hydrationTitle => 'Hidratação Diária';

  @override
  String get hydrationSubtitle =>
      'Cada copo (250 ml) até a meta fortalece Constituição.';

  @override
  String hydrationProgress(int cups, int goal, int ml) {
    return '$cups/$goal copos · $ml ml';
  }

  @override
  String get hydrationAddCup => '+1 copo (250 ml)';

  @override
  String get hydrationGoalMetBadge => 'Meta de água batida hoje!';

  @override
  String get hydrationBonusLine => 'Meta diária de hidratação batida';

  @override
  String get dietTitle => 'Nutrição & Dieta';

  @override
  String get dietSubtitle =>
      'Check-in diário de consistência alimentar (sem contagem neurótica).';

  @override
  String get dietOnTrackButton => 'Plano cumprido';

  @override
  String get dietPartialButton => 'Parcial / Equilibrado';

  @override
  String get dietDoneOnTrack => 'Check-in de hoje: Plano alimentar cumprido';

  @override
  String get dietDonePartial =>
      'Check-in de hoje: Alimentação parcial / equilibrada';

  @override
  String sleepLoggedToday(String hours) {
    return 'Último registro hoje: $hours h';
  }

  @override
  String get activitiesCatalogSection => 'Catálogo de Hábitos & Práticas';

  @override
  String get activitiesCustomButton => 'Registrar outra atividade';

  @override
  String get customActivityTitle => 'Nova Atividade';

  @override
  String get customActivityNameLabel => 'O que você praticou?';

  @override
  String get customActivityNameHint =>
      'Ex.: Aula de violão, conversa com amigo, trilha...';

  @override
  String get customActivityDefaultName => 'Prática focada';

  @override
  String get customActivityAttributeLabel => 'Atributo trabalhado';

  @override
  String get customActivityDurationLabel => 'Duração (minutos)';

  @override
  String get customActivityIntensityLabel => 'Intensidade';

  @override
  String get intensityLightLabel => 'Leve';

  @override
  String get intensityModerateLabel => 'Moderada';

  @override
  String get intensityHardLabel => 'Intensa';

  @override
  String get customActivitySubmit => 'Concluir e receber XP';

  @override
  String get activityRewardTitle => 'Atividade Concluída!';

  @override
  String activityRewardBaseLine(String name, int minutes) {
    return '$name ($minutes min)';
  }

  @override
  String get exerciseGuideTooltip => 'Como executar';

  @override
  String get exerciseGuideTitle => 'Guia de Execução';

  @override
  String get exerciseGuideStepsTitle => 'Passo a passo & Postura';

  @override
  String get exerciseGuideSpriteNote =>
      'Ilustração em pixel art do movimento em breve.';

  @override
  String get dailyCurveNote =>
      'Fôlego do Dia: parte do esforço entrou na curva diária de recuperação deste atributo. Seus recordes, missões e bônus continuam valendo 100%!';

  @override
  String get arenaBannerTitle => 'Arena da Forja';

  @override
  String get arenaBannerSubtitle =>
      'Desafie campeões NPC para conquistar títulos e cosméticos (sem ganho de XP)';

  @override
  String arenaTokensBadge(int remaining, int total) {
    return 'Fichas hoje: $remaining/$total';
  }

  @override
  String arenaChampionsBadge(int defeated, int total) {
    return 'Campeões: $defeated/$total';
  }

  @override
  String get heroCustomizeButton => 'Títulos & Cosméticos';

  @override
  String get heroTitlesSection => 'Títulos de Combate';

  @override
  String get heroCosmeticsSection => 'Cosméticos de Herói';

  @override
  String get heroUnequip => 'Nenhum (desequipar)';

  @override
  String heroLockedHint(String npc) {
    return 'Derrote $npc na Arena para desbloquear';
  }

  @override
  String get arenaScreenTitle => 'Arena da Forja';

  @override
  String get arenaTokensExplain =>
      '2 entradas grátis/dia + 1 por treino + 1 por missão diária + 1 por hábito de saúde.';

  @override
  String get arenaNoTokens =>
      'Sem fichas de Arena disponíveis hoje. Conclua um treino, missão ou meta de saúde para ganhar mais!';

  @override
  String arenaRecommendedLevel(int level) {
    return 'Nv. rec. $level';
  }

  @override
  String get arenaChallengeButton => 'Desafiar (1 ficha)';

  @override
  String arenaVictoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vitórias',
      one: '1 vitória',
      zero: 'Ainda não derrotado',
    );
    return '$_temp0';
  }

  @override
  String arenaRewardLabel(String title, String cosmetic) {
    return 'Recompensa: $title · $cosmetic';
  }

  @override
  String combatTurnLabel(int turn) {
    return 'Turno $turn';
  }

  @override
  String get combatHpLabel => 'PV';

  @override
  String get combatFocusLabel => 'FOCO';

  @override
  String get combatActionBasic => 'Golpe';

  @override
  String get combatActionDefend => 'Defender';

  @override
  String combatActionInspiration(int count) {
    return 'Inspiração ($count)';
  }

  @override
  String get combatLogTitle => 'Registro de Batalha';

  @override
  String combatLogHeroBasic(int dmg, String crit) {
    return 'Seu golpe causou $dmg de dano$crit.';
  }

  @override
  String combatLogHeroSkill(String skill, int dmg, String crit) {
    return '$skill causou $dmg de dano$crit!';
  }

  @override
  String combatLogHeroSkillHeal(String skill, int dmg, int heal) {
    return '$skill causou $dmg de dano e curou $heal PV!';
  }

  @override
  String combatLogHeroDefend(int heal) {
    return 'Postura defensiva (+$heal PV, +Foco).';
  }

  @override
  String combatLogHeroInspiration(int dmg) {
    return 'Inspiração Heroica! Crítico devastador de $dmg de dano!';
  }

  @override
  String combatLogEnemyGuard(int heal) {
    return 'O oponente ergueu guarda e recuperou $heal PV.';
  }

  @override
  String get combatLogEnemyStunned =>
      'O oponente está atordoado e perdeu o turno!';

  @override
  String get combatLogEnemyDodged => 'O oponente esquivou do seu ataque!';

  @override
  String get combatLogHeroDodged => 'Você esquivou do ataque inimigo!';

  @override
  String get combatVictoryTitle => 'Vitória na Arena!';

  @override
  String get combatDefeatTitle => 'Derrota na Arena';

  @override
  String get combatDefeatBody =>
      'O oponente prevaleceu desta vez. Fortaleça seus atributos com treinos e hábitos reais e volte mais forte!';

  @override
  String get combatUnlockedReward => 'Recompensas Desbloqueadas!';

  @override
  String get combatAlreadyUnlocked =>
      'Recompensas deste campeão já estão na sua coleção.';

  @override
  String get combatEquipNow => 'Equipar agora';

  @override
  String get combatBackToArena => 'Voltar à Arena';

  @override
  String get heroClassSection => 'Classe do Herói';

  @override
  String heroClassAuto(String className) {
    return 'Automática (Emergente: $className)';
  }

  @override
  String heroClassUnlockedHint(String skill) {
    return 'Habilidade: $skill';
  }

  @override
  String heroClassLockedHint(String attr1, String attr2, int score) {
    return 'Requer $attr1 ≥ $score e $attr2 ≥ $score';
  }

  @override
  String heroTournamentLockedHint(String tournament) {
    return 'Vença o $tournament para desbloquear';
  }

  @override
  String get arenaTabDuels => 'Duelos 1v1';

  @override
  String get arenaTabTournaments => 'Torneios';

  @override
  String tournamentRoundsBadge(int rounds) {
    return '$rounds rodadas';
  }

  @override
  String tournamentRoundProgress(int current, int total) {
    return 'Rodada $current/$total';
  }

  @override
  String get tournamentEnterButton => 'Entrar no Torneio (1 ficha)';

  @override
  String tournamentNextRoundTitle(int round) {
    return 'Rodada $round Concluída!';
  }

  @override
  String get tournamentNextRoundBody =>
      'Você recupera +35% de PV e +50% de Foco antes do próximo oponente.';

  @override
  String tournamentNextRoundButton(int next) {
    return 'Avançar para a Rodada $next';
  }

  @override
  String get tournamentVictoryTitle => 'Campeão do Torneio!';

  @override
  String get navCombat => 'Combate';

  @override
  String get combatHubTitle => 'Central de Combate';

  @override
  String get combatHubSubtitle =>
      'Ponha seus atributos reais à prova em duelos, torneios e masmorras (sem ganho de XP — recompensas de prestígio).';

  @override
  String get combatBackToHub => 'Voltar aos Modos';

  @override
  String get combatModeDuelsTitle => 'Arena de Duelos (1v1)';

  @override
  String get combatModeDuelsDescription =>
      'Duelos táticos 1v1 por turnos contra os campeões da Forja. Role o d20 + seu atributo principal contra a Classe de Armadura (CA) do inimigo, use sua habilidade de classe e conquiste títulos e cosméticos exclusivos.';

  @override
  String get combatModeDuelsButton => 'Entrar na Arena 1v1';

  @override
  String get combatModeTournamentsTitle => 'Torneios da Forja (Gauntlet)';

  @override
  String combatModeTournamentsBadge(int won, int total) {
    return 'Torneios: $won/$total';
  }

  @override
  String get combatModeTournamentsDescription =>
      'Chaves eliminatórias de múltiplas rodadas em sequência. Os adversários escalam de poder a cada liga e seu herói recupera apenas parte do PV (+35%) e Foco (+50%) entre as lutas.';

  @override
  String get combatModeTournamentsButton => 'Ver Chaves de Torneio';

  @override
  String get combatModeDungeonsTitle => 'Masmorras Profundas (Dungeons)';

  @override
  String combatModeDungeonsBadge(int completed, int total) {
    return 'Masmorras: $completed/$total';
  }

  @override
  String get combatModeDungeonsDescription =>
      'Explore salas perigosas com armadilhas, enigmas arcanos e provações que testam seus 6 atributos no d20 antes de enfrentar o Chefe da masmorra.';

  @override
  String get combatModeDungeonsButton => 'Explorar Masmorras';

  @override
  String combatArmorClassLabel(int ac) {
    return 'CA $ac';
  }

  @override
  String get combatD20CritTitle => '20 NATURAL! ACERTO CRÍTICO (2× DANO)!';

  @override
  String get combatD20FumbleTitle => '1 NATURAL! FALHA ABSURDA!';

  @override
  String combatD20HitTitle(int total, int ac) {
    return 'ACERTOU! (Total $total vs CA $ac)';
  }

  @override
  String combatD20MissTitle(int total, int ac) {
    return 'ERROU! (Total $total vs CA $ac)';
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
    return 'FALHA ABSURDA (1 no d20)! Você abriu a guarda e sofreu $dmg de dano!';
  }

  @override
  String get dungeonEnterButton => 'Explorar Masmorra (1 ficha)';

  @override
  String dungeonRoomsBadge(int rooms) {
    return '$rooms salas + Chefe';
  }

  @override
  String dungeonRoomProgress(int current, int total) {
    return 'Sala $current/$total';
  }

  @override
  String dungeonDifficultyLabel(int dc) {
    return 'CD $dc';
  }

  @override
  String dungeonRoomCheckButton(String attr, int dc) {
    return 'Rolar d20 + $attr (CD $dc)';
  }

  @override
  String get dungeonRoomBypassButton =>
      'Contornar com Cautela (-5% PV, -3 Foco)';

  @override
  String get dungeonRoomBlessingTitle => 'Provação Superada!';

  @override
  String dungeonRoomBlessingBody(String attr, int hp) {
    return 'Seu domínio de $attr abriu caminho! Você recuperou +$hp PV, +Foco e ganhou +1 Benção para o Chefe.';
  }

  @override
  String get dungeonRoomTrapTitle => 'Armadilha Acionada!';

  @override
  String dungeonRoomTrapBody(int dmg) {
    return 'A provação cobrou seu preço: você sofreu $dmg de dano ao atravessar a sala.';
  }

  @override
  String get dungeonRoomBypassTitle => 'Passagem Cautelosa';

  @override
  String dungeonRoomBypassBody(int dmg) {
    return 'Você contornou o perigo pelo caminho longo, gastando $dmg PV e 3 de Foco.';
  }

  @override
  String dungeonNextRoomButton(int next) {
    return 'Avançar para a Sala $next';
  }

  @override
  String get dungeonEnterBossButton => 'Enfrentar o Chefe da Masmorra';

  @override
  String get dungeonVictoryTitle => 'Masmorra Conquistada!';

  @override
  String heroDungeonLockedHint(String dungeon) {
    return 'Conquiste $dungeon para desbloquear';
  }

  @override
  String get testerButtonLabel => 'Modo Tester';

  @override
  String get testerActiveBadge => 'TESTER ATIVO';

  @override
  String get testerSheetTitle => 'Painel de Tester (Sandbox)';

  @override
  String get testerSheetSubtitle =>
      'Edite atributos, fichas e o dado d20 em memória para testar combates e classes sem alterar seu histórico real de XP.';

  @override
  String get testerEnableSwitch => 'Ativar atributos de Tester';

  @override
  String get testerInfiniteTokens => 'Fichas de Combate Infinitas';

  @override
  String get testerInspirationLabel => 'Inspiração Heroica';

  @override
  String get testerDiceModeTitle => 'Rolagem do Dado d20';

  @override
  String get testerDiceRandom => 'Aleatório (1d20)';

  @override
  String get testerDiceForce20 => 'Forçar 20 (Crítico)';

  @override
  String get testerDiceForce1 => 'Forçar 1 (Falha Absurda)';

  @override
  String get testerPresetNovice => 'Iniciante (10)';

  @override
  String get testerPresetBalanced => 'Veterano (16)';

  @override
  String get testerPresetLegend => 'Lenda (22)';

  @override
  String get testerResetButton => 'Voltar aos Atributos Reais';

  @override
  String get appearanceTabLook => 'Aparência (Visual)';

  @override
  String get appearanceTabHonors => 'Classe & Títulos';

  @override
  String get appearancePresetsTitle => 'Arquétipos Pré-Prontos';

  @override
  String get appearanceSkinTitle => 'Tom de Pele';

  @override
  String get appearanceEyesTitle => 'Olhos & Cicatriz';

  @override
  String get appearanceEyeColorTitle => 'Cor dos Olhos';

  @override
  String get appearanceHairTitle => 'Cabelo / Elmo';

  @override
  String get appearanceHairColorTitle => 'Cor do Cabelo';

  @override
  String get appearanceBeardTitle => 'Barba';

  @override
  String get appearanceTorsoTitle => 'Camisa / Peitoral';

  @override
  String get appearanceLegsTitle => 'Calças / Grevas';

  @override
  String get appearanceBootsTitle => 'Calçado / Botas';

  @override
  String get appearanceBackTitle => 'Capa & Arma nas Costas';

  @override
  String get appearanceTintTitle => 'Paleta da Armadura / Roupa';

  @override
  String get appearanceCustomizeButton => 'Editar Aparência do Herói';

  @override
  String get settingsSound => 'Áudio & Efeitos';

  @override
  String get settingsSoundEffects => 'Efeitos Sonoros (Retro SFX)';

  @override
  String get settingsSoundHint =>
      'Dado, golpes, descobertas, botões e treinos.';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsMusicHint =>
      'Toca na História e no Combate. Nas outras abas fica em silêncio, para não atrapalhar o seu treino.';

  @override
  String get d20DialogTapToRoll => 'TOQUE NO DADO PARA ROLAR';

  @override
  String get d20DialogRolling => 'Rolando na mesa de pedra...';

  @override
  String get d20DialogTapToContinue => 'Toque para executar o golpe!';

  @override
  String get d20DialogInspiredBanner =>
      'INSPIRAÇÃO HEROICA! CRÍTICO GARANTIDO (20)';

  @override
  String get settingsBackup => 'Backup & Dados';

  @override
  String get settingsBackupExportTitle => 'Exportar Backup (JSON)';

  @override
  String get settingsBackupExportHint =>
      'Salva treinos, herói, rotinas e XP em arquivo/área de transferência para proteger seus dados no PWA.';

  @override
  String get settingsBackupExportSuccessClipboard =>
      'Backup copiado para a área de transferência!';

  @override
  String get settingsBackupExportSuccessDownload =>
      'Arquivo .json baixado e copiado para a área de transferência!';

  @override
  String get settingsBackupRestoreTitle => 'Restaurar Backup (JSON)';

  @override
  String get settingsBackupRestoreHint =>
      'Importa um snapshot JSON exportado anteriormente, substituindo o estado atual.';

  @override
  String get settingsBackupPasteLabel =>
      'Cole aqui o conteúdo do backup (.json)';

  @override
  String get settingsBackupPasteFromClipboard =>
      'Colar da Área de Transferência';

  @override
  String settingsBackupPreviewSummary(String hero, int workouts, int xpCount) {
    return 'Herói: $hero · Treinos: $workouts · Registros XP: $xpCount';
  }

  @override
  String get settingsBackupConfirmButton => 'Restaurar e Substituir Dados';

  @override
  String get settingsBackupRestoreSuccess => 'Backup restaurado com sucesso!';

  @override
  String get settingsBackupInvalidError =>
      'JSON de backup inválido ou incompatível.';

  @override
  String combatLogLegendaryCounter(int dmg) {
    return 'Contra-golpe relâmpago! Você sofreu $dmg de dano.';
  }

  @override
  String combatLogLegendaryBleedTick(int dmg) {
    return 'Cortes amaldiçoados sangram ($dmg de dano).';
  }

  @override
  String combatLogLegendaryPhaseShift(int heal) {
    return 'Despertar Lendário! O chefe muda de forma e recupera +$heal PV.';
  }

  @override
  String get combatLogLegendaryPlateBroken => 'Placa de armadura rachada!';

  @override
  String get combatLogLegendaryBarrierPierced => 'O véu protetor foi rompido!';

  @override
  String combatLogLegendaryFocusDrain(int dmg) {
    return 'Pressão sombria drenou $dmg de Foco!';
  }

  @override
  String combatLogLegendarySurge(int dmg) {
    return 'Surto Lendário! O chefe desencadeou $dmg de dano massivo!';
  }

  @override
  String get combatModeLegendaryTitle => 'Chefes Semanais Lendários (18)';

  @override
  String get combatModeLegendaryBadge => '18 CHEFES · 0 XP';

  @override
  String get combatModeLegendaryDescription =>
      'Enfrente o Soberano Lendário desta semana com mecânicas únicas de D&D 5e. Seus treinos e hábitos reais enfraquecem o chefe. Ative o Modo Tester para desafiar todos os 18!';

  @override
  String get combatModeLegendaryEnterButton => 'Ver Chefes Lendários';

  @override
  String storyWeaknessSealsLabel(int seals) {
    return 'Selos de Enfraquecimento: $seals/7';
  }

  @override
  String get storyChronicleEmpty =>
      'Nenhuma cena registrada ainda. Escolha um caminho ou escreva sua ação!';

  @override
  String get storyInputHint => 'O que seu herói faz agora? (texto livre...)';

  @override
  String get storySendAction => 'Agir';

  @override
  String storyRerollInspiration(int count) {
    return 'Gastar 1 Inspiração para Re-rolar d20 ($count disp.)';
  }

  @override
  String get legendaryThisWeekBadge => 'CHEFE DESTA SEMANA';

  @override
  String get legendaryTesterAllBadge => 'TODOS OS 18 LENDÁRIOS (TESTER)';

  @override
  String get legendaryLockedTesterHint =>
      'Ative o Modo Tester para treinar contra outros chefes fora da rotação da semana.';

  @override
  String get legendaryFightButton => 'Enfrentar Lendário';

  @override
  String get workoutResumeBadge => 'TREINO EM ANDAMENTO';

  @override
  String get workoutResumeHint =>
      'Seu progresso está salvo automaticamente. Continue de onde parou a qualquer momento.';

  @override
  String get workoutResumeButton => 'Retomar Treino';

  @override
  String get workoutMinimizeTooltip => 'Minimizar treino (mantém tudo salvo)';

  @override
  String get workoutActiveExistsTitle => 'Treino já em andamento';

  @override
  String workoutActiveExistsBody(String title) {
    return 'Você já tem \"$title\" aberto. Deseja retomá-lo ou descartá-lo para iniciar um novo?';
  }

  @override
  String get workoutDiscardAndStart => 'Descartar e Iniciar Novo';

  @override
  String get settingsAiTitle => 'Mestre de Jogo (IA · BYOK)';

  @override
  String get settingsAiHint =>
      'Cole sua chave da API Gemini (salva apenas neste aparelho) para ativar narração livre por IA no Modo História. Sem chave ou sem sinal, o app usa o Narrador Offline.';

  @override
  String get settingsAiKeyLabel => 'Chave da API Gemini';

  @override
  String get settingsAiModelLabel => 'Modelo Gemini';

  @override
  String get settingsAiSaveButton => 'Salvar Chave';

  @override
  String get settingsAiClearButton => 'Limpar';

  @override
  String get settingsAiSavedToast => 'Configuração da IA salva neste aparelho!';

  @override
  String get settingsAiStatusActive => 'IA ATIVA';

  @override
  String get settingsAiStatusOffline => 'MODO OFFLINE';

  @override
  String get settingsAiTestButton => 'Testar';

  @override
  String get settingsAiTesting => 'Testando...';

  @override
  String get settingsAiTestSuccess =>
      'Conectado! Mestre IA pronto para narrar.';

  @override
  String settingsAiTestFailed(String reason) {
    return 'Falha ao conectar: $reason';
  }

  @override
  String get storyModeAiBadge => 'MESTRE IA';

  @override
  String get storyModeOfflineBadge => 'OFFLINE';

  @override
  String get storyAiOffline => 'A IA não narrou esta cena.';

  @override
  String get storyAiStillOffline =>
      'Tentamos agora e a IA ainda não respondeu.';

  @override
  String get storyAiRetryButton => 'Voltar para online';

  @override
  String get aiFailLimit =>
      'A chave chegou ao limite de uso do Google. O limite por minuto volta logo; o do dia, só no dia seguinte.';

  @override
  String get aiFailKey => 'O Google recusou a chave. Confira em Configurações.';

  @override
  String get aiFailBusy => 'O servidor do Google está cheio ou demorou demais.';

  @override
  String get aiFailNetwork => 'Parece que falta conexão com a internet.';

  @override
  String get aiFailOther => 'A resposta veio com defeito.';

  @override
  String survivalDay(int day, String period) {
    return 'Dia $day · $period';
  }

  @override
  String get survivalTitle => 'Dia e bolsa';

  @override
  String get survivalDayHelp =>
      'O dia passa sozinho com as cenas. Viagens e ações demoradas gastam mais tempo. Virar a noite sem dormir cansa.';

  @override
  String get survivalCoins => 'Moedas';

  @override
  String get survivalCoinsHelp =>
      'Você ganha em lutas, trabalhos e na história. Gasta em comida, estalagem e subornos.';

  @override
  String get survivalProvisions => 'Provisões';

  @override
  String get survivalProvisionsHelp =>
      'Cada uma é uma refeição, com água. Você come uma sozinho antes de dormir, se tiver.';

  @override
  String get survivalHunger => 'Fome';

  @override
  String get survivalHungerHelp => 'Uma refeição por dia basta.';

  @override
  String survivalHungerNotice(String level, int health, int power) {
    return '$level: as lutas da história começam com −$health% de vida, e seu dano cai $power%';
  }

  @override
  String get survivalEat => 'Comer';

  @override
  String survivalBuy(int price) {
    return 'Comprar comida ($price moedas)';
  }

  @override
  String survivalWork(int pay) {
    return 'Trabalhar (+$pay moedas)';
  }

  @override
  String get survivalNoShop =>
      'Não há onde comprar ou trabalhar aqui. Procure uma rua, um mercado ou uma taverna.';

  @override
  String get survivalWorkHelp =>
      'Uma vez por dia, enquanto há luz. Leva algumas horas.';

  @override
  String storyChangeDay(int day) {
    return 'Amanhece o dia $day';
  }

  @override
  String storyChangeHunger(String level) {
    return 'Fome: $level';
  }

  @override
  String storyChangeCoins(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'moedas',
      one: 'moeda',
    );
    return '$amount $_temp0';
  }

  @override
  String storyChangeProvisions(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'provisões',
      one: 'provisão',
    );
    return '$amount $_temp0';
  }

  @override
  String get fatigueTitle => 'Cansaço';

  @override
  String fatigueNotice(String level, int health, int power) {
    return '$level: as lutas da história começam com −$health% de vida, e seu dano cai $power%';
  }

  @override
  String fatigueEffect(int health, int power) {
    return 'As lutas da história começam com −$health% de vida, e seu dano cai $power%.';
  }

  @override
  String get fatigueHelp =>
      'Cada luta cansa, e uma luta difícil cansa mais. O fôlego volta com cenas sem luta, com as horas, dormindo na história ou registrando seu sono de verdade no app.';

  @override
  String storyChangeSetback(String setback) {
    return 'Consequência: $setback';
  }

  @override
  String storyChangeFatigue(String level) {
    return 'Seu corpo: $level';
  }

  @override
  String get navStory => 'História';

  @override
  String get storyTitle => 'Crônicas da Forja';

  @override
  String get storyCombatContinue => 'Continuar a história';

  @override
  String get activitySectionTraining => 'Treino';

  @override
  String get activitySectionHealth => 'Saúde';

  @override
  String get activitySectionFocus => 'Foco';

  @override
  String get activitySectionHabits => 'Hábitos';

  @override
  String get aiRefusedCommandTitle => 'A IA recusou este comando';

  @override
  String get aiRefusedCommandBody =>
      'O narrador não aceitou continuar com essa ação. Nada mudou na história e nenhum dado foi rolado. Escreva de outro jeito ou escolha outra ação.';

  @override
  String get aiRefusedSceneTitle => 'A IA recusou esta cena';

  @override
  String get aiRefusedSceneBody =>
      'A IA não quis narrar este trecho. O resultado do dado ou da luta continua valendo, e o narrador offline contou a cena no lugar dela.';

  @override
  String get aiRefusedConfirm => 'Entendi';

  @override
  String get storyGradeDisaster => '1 NATURAL! DESASTRE';

  @override
  String get storyGradeFailure => 'Falha';

  @override
  String get storyGradeCostlySuccess => 'Sucesso, com um preço';

  @override
  String get storyGradeSuccess => 'Sucesso';

  @override
  String get storyGradeTriumph => '20 NATURAL! TRIUNFO';

  @override
  String get storyCheckMark => 'Marca';

  @override
  String storyCheckOtherDie(int roll) {
    return 'o outro dado deu $roll';
  }

  @override
  String get storyCheckAdvantage =>
      'VANTAGEM: sua fama ajuda (2 dados, vale o maior)';

  @override
  String get storyCheckDisadvantage =>
      'DESVANTAGEM: sua fama pesa (2 dados, vale o menor)';

  @override
  String get storyCheckContinue => 'Toque para ver o que acontece';

  @override
  String get storyCheckAccept => 'Aceitar o resultado';

  @override
  String get storyFightButton => 'Entrar na luta';

  @override
  String storyChangeMark(String name) {
    return 'Nova Marca: $name';
  }

  @override
  String get appearanceNew => 'Quem apareceu';

  @override
  String get appearanceBack => 'De volta';

  @override
  String get appearanceOpponent => 'Quem você enfrenta';

  @override
  String storyChangeMood(String name, String mood) {
    return '$name $mood';
  }

  @override
  String storyChangeDied(String name) {
    return '$name morreu';
  }

  @override
  String storyChangeSecret(String note) {
    return 'Descobriram um segredo seu: $note';
  }

  @override
  String storyChangeRegion(String region, String status) {
    return '$region: $status';
  }

  @override
  String storyChangeWound(int penalty, String attribute) {
    return 'Ferida: −$penalty em $attribute até você se recuperar';
  }

  @override
  String get settingsIntensity => 'Intensidade da história';

  @override
  String get settingsIntensityHint =>
      'Vale para as cenas narradas pela IA. O sexo nunca é explícito.';

  @override
  String get intensityGrim => 'Sombrio: a crueldade existe, mas é só sugerida';

  @override
  String get intensityBrutal =>
      'Brutal: violência e horror descritos sem filtro';

  @override
  String get storySectionScene => 'Cena';

  @override
  String get storySectionMarks => 'Marcas';

  @override
  String get storySectionPeople => 'Pessoas';

  @override
  String get storySectionRealm => 'Mapa';

  @override
  String get storySectionChronicle => 'Crônica';

  @override
  String get marksIntro =>
      'Suas ações na história escrevem isto. O tempo não apaga uma Marca, só atos contrários.';

  @override
  String get marksNone => 'Sem Marca';

  @override
  String marksNext(int points, String name) {
    return '$points pts para $name';
  }

  @override
  String get marksSecret => 'SEGREDO';

  @override
  String get marksSecretHint =>
      'A parte apagada da barra só você sabe. Ela não muda os testes.';

  @override
  String marksEffect(String intent, String effect) {
    return '$intent: $effect';
  }

  @override
  String get checkAdvantageShort => 'vantagem';

  @override
  String get checkDisadvantageShort => 'desvantagem';

  @override
  String get woundsTitle => 'Feridas e cicatrizes';

  @override
  String get woundsNone => 'Seu corpo ainda não guarda nada desta história.';

  @override
  String woundOpen(int penalty, String attribute) {
    return 'Ferida: −$penalty em $attribute';
  }

  @override
  String woundHealing(int done, int total, String attribute, String date) {
    return 'Cura com $done/$total atividades de $attribute, ou sozinha em $date';
  }

  @override
  String woundCause(String name) {
    return 'Causada por $name';
  }

  @override
  String scarTitle(String attribute) {
    return 'Cicatriz: $attribute';
  }

  @override
  String attributeWounded(int score) {
    return '$score ferido';
  }

  @override
  String get secretsTitle => 'O que ninguém sabe';

  @override
  String get peopleHere => 'Por perto';

  @override
  String get peopleAway => 'Longe daqui';

  @override
  String get peopleDead => 'Mortos';

  @override
  String get peopleEmpty =>
      'Ninguém cruzou o seu caminho ainda. As pessoas da história aparecem aqui.';

  @override
  String get peopleRemembers => 'Lembra de você';

  @override
  String get peopleNoMemory => 'Ainda não viu nada que você fez.';

  @override
  String bondHeroPromised(String note) {
    return 'Você prometeu: $note';
  }

  @override
  String bondHeroOwes(String note) {
    return 'Você deve: $note';
  }

  @override
  String bondNpcOwes(String note) {
    return 'Deve a você: $note';
  }

  @override
  String get realmRegions => 'Regiões';

  @override
  String get realmPowers => 'Poderes';

  @override
  String get realmFacts => 'O que todos sabem';

  @override
  String get realmYouAreHere => 'VOCÊ ESTÁ AQUI';

  @override
  String realmHolder(String name) {
    return 'Domínio: $name';
  }

  @override
  String get realmNoHolder => 'Sem dono';

  @override
  String realmHeldBy(String name) {
    return 'Nas mãos de $name';
  }

  @override
  String chronicleWeek(String week, String year) {
    return 'Semana $week de $year';
  }

  @override
  String get chronicleMore => 'Mostrar mais antigas';

  @override
  String marksKnownAs(String name) {
    return 'Para os outros: $name';
  }

  @override
  String get storyEventBadge => 'Imprevisto';

  @override
  String get secretTitle => 'O segredo das Fornalhas';

  @override
  String get secretNone =>
      'Algo nas Fornalhas não fecha. Preste atenção ao que as pessoas evitam dizer.';

  @override
  String secretProgress(int found, int total) {
    return '$found de $total pistas';
  }

  @override
  String realmPlaces(String places) {
    return 'Lugares: $places';
  }

  @override
  String storyChangeClue(String clue) {
    return 'Você descobriu: $clue';
  }

  @override
  String mapProgressPlaces(int count, int total) {
    return 'Lugares descobertos: $count de $total';
  }

  @override
  String mapProgressFurnaces(int count, int total) {
    return 'Fornalhas acesas: $count de $total';
  }

  @override
  String get mapHint => 'Arraste para explorar. Toque num lugar para ver mais.';

  @override
  String mapTravel(int scenes) {
    String _temp0 = intl.Intl.pluralLogic(
      scenes,
      locale: localeName,
      other: '$scenes cenas',
      one: '1 cena',
    );
    return 'Viajar · $_temp0';
  }

  @override
  String get mapTravelBusy => 'Resolva primeiro o que espera por você na Cena.';

  @override
  String get mapTravelFar =>
      'Não há caminho direto daqui. Vá por um lugar vizinho.';

  @override
  String mapTravelClosed(String name) {
    return 'Passagem fechada: só abre para quem $name vê com bons olhos.';
  }

  @override
  String mapOnRoad(String place, int scenes) {
    String _temp0 = intl.Intl.pluralLogic(
      scenes,
      locale: localeName,
      other: 'faltam $scenes cenas até chegar',
      one: 'falta 1 cena até chegar',
      zero: 'você chega na próxima cena',
    );
    return 'Na estrada para $place: $_temp0.';
  }

  @override
  String get mapFurnaces => 'Fornalhas';

  @override
  String mapFurnaceOf(String name) {
    return 'Fornalha de $name';
  }

  @override
  String get mapFurnaceDark => 'apagada';

  @override
  String get mapFurnaceOwn => 'acesa com a sua Brasa';

  @override
  String get mapFurnaceWeak =>
      'enfraquecendo: mais uma semana abaixo da meta e ela apaga';

  @override
  String get mapFurnaceBurned => 'apagou nas suas mãos';

  @override
  String mapFurnaceKept(String name) {
    return 'acesa por: $name';
  }

  @override
  String get mapFurnaceLeft => 'apagada pela Vigília Muda';

  @override
  String get mapFurnaceDecide => 'Decidir';

  @override
  String get mapFurnaceRelease => 'Abrir mão';

  @override
  String furnaceDialogTitle(String name) {
    return 'O que será da Fornalha de $name?';
  }

  @override
  String get furnaceDialogLater => 'Agora não';

  @override
  String furnaceDialogFull(int max) {
    return 'Você já mantém $max Fornalhas. Abra mão de uma primeiro.';
  }

  @override
  String furnaceWaiting(String name) {
    return 'A Fornalha de $name espera a sua decisão';
  }

  @override
  String get emberTitle => 'A sua Brasa no mundo';

  @override
  String emberCount(int count, int max) {
    return 'Fornalhas que você mantém: $count de $max';
  }

  @override
  String emberCost(String percent) {
    return 'Vida nas lutas da história: −$percent%';
  }

  @override
  String emberWeek(int days, int goal) {
    return 'Treinos nesta semana: $days de $goal. Bater a meta mantém todas acesas.';
  }

  @override
  String get emberPause => 'Pausa por lesão, doença ou viagem';

  @override
  String get emberPauseHint =>
      'As Fornalhas esperam por você. As semanas da pausa não contam.';

  @override
  String get onbTownTitle => 'Onde a sua história começa?';

  @override
  String storyChangeArrived(String place) {
    return 'Você chegou: $place';
  }

  @override
  String storyChangePlace(String place) {
    return 'Novo lugar no mapa: $place';
  }

  @override
  String storyChangeFurnaceOwn(String name) {
    return 'A Fornalha de $name arde com a sua Brasa';
  }

  @override
  String storyChangeFurnaceDark(String name) {
    return 'A Fornalha de $name ficou apagada';
  }

  @override
  String storyChangeFurnaceKept(String name, String keeper) {
    return 'A Fornalha de $name passou para: $keeper';
  }

  @override
  String storyChangeFurnaceBurned(String name) {
    return 'A Fornalha de $name apagou: faltou treino por duas semanas';
  }

  @override
  String get campaignTitle => 'Flagelos daqui';

  @override
  String get campaignTargetTitle => 'Você se prepara para enfrentar';

  @override
  String get campaignNoTarget =>
      'Toque num lugar do mapa e escolha um Flagelo para enfrentar. Cada dia de treino passa a contar para essa luta.';

  @override
  String campaignStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrelas',
      one: '1 estrela',
    );
    return '$_temp0 de 5';
  }

  @override
  String get campaignStatusFree => 'Você o deixou ir';

  @override
  String get campaignStatusAllied => 'Seu aliado';

  @override
  String get campaignStatusSubdued => 'Obedece a você';

  @override
  String get campaignStatusDead => 'Morto';

  @override
  String get campaignStatusPending => 'Caído. Espera a sua decisão';

  @override
  String campaignStatusTarget(int points, int needed) {
    return 'Preparo: $points de $needed';
  }

  @override
  String get campaignStatusLoose => 'Ainda solto';

  @override
  String get campaignUnwritten => 'Ninguém sabe ainda como chegar até ele.';

  @override
  String campaignOpenSheet(String name) {
    return 'Ver a ficha de $name';
  }

  @override
  String get bossSheetPrepare => 'Preparo';

  @override
  String get bossSheetPrepareHint =>
      'Cada dia de treino vale 1 ponto, até a sua meta da semana. Descansar nunca tira pontos.';

  @override
  String bossSheetTrain(String attribute) {
    return 'Treine $attribute enquanto se prepara e comece a luta com vantagem.';
  }

  @override
  String bossSheetTrained(String attribute) {
    return 'Você treinou $attribute: vai começar a luta com vantagem.';
  }

  @override
  String get bossSheetChoose => 'Me preparar para ele';

  @override
  String get bossSheetChosen => 'Seus treinos contam para esta luta';

  @override
  String bossSheetSwitch(String name) {
    return 'Você está se preparando para $name. Os pontos de lá ficam guardados.';
  }

  @override
  String get bossSheetStudy => 'Estudo';

  @override
  String get bossSheetStudyHint =>
      'Descubra na história. Quem luta sem saber nada costuma perder.';

  @override
  String get discoveryBlow => 'Golpe';

  @override
  String get discoveryWeakness => 'Fraqueza';

  @override
  String get discoveryTerritory => 'Território';

  @override
  String get discoveryMotive => 'Motivo';

  @override
  String get discoveryRumor => 'Só um boato por enquanto. Falta confirmar.';

  @override
  String get bossSheetGoals => 'O que fazer agora';

  @override
  String get bossSheetHelp => 'O que você tem a favor';

  @override
  String bossSheetAlly(String name) {
    return '$name vai lutar ao seu lado';
  }

  @override
  String bossSheetContracts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contratos quebrados',
      one: '1 contrato quebrado',
    );
    return '$_temp0: ele tem menos vida';
  }

  @override
  String get bossSheetHonestDice => 'Os dados dele já não são viciados';

  @override
  String get bossSheetRelic => 'Relíquia levada para a luta';

  @override
  String get bossSheetRelicNone => 'Nenhuma';

  @override
  String get bossSheetFace => 'Confronto';

  @override
  String bossSheetNotReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count dias de treino',
      one: 'Falta 1 dia de treino',
    );
    return '$_temp0 para você estar pronto.';
  }

  @override
  String bossSheetFar(String place) {
    return 'Você está pronto, mas longe. Viaje até: $place.';
  }

  @override
  String get bossSheetWarnBlind =>
      'Você sabe pouco sobre ele. A luta vai ser bem mais difícil.';

  @override
  String get bossSheetWarnLock =>
      'A defesa dele continua de pé. Quase nada vai feri-lo.';

  @override
  String get bossSheetLoss => 'Perder custa metade do Preparo e uma Ferida.';

  @override
  String get wayFight => 'Lutar';

  @override
  String get wayParley => 'Conversar';

  @override
  String get wayDice => 'Jogar dados';

  @override
  String get wayReunion => 'Levar Alda até ele';

  @override
  String destinyTitle(String name) {
    return 'O que será de $name?';
  }

  @override
  String fateTitle(String name) {
    return '$name está à sua mercê';
  }

  @override
  String get fateNote =>
      'A luta acabou. O que você faz agora o mundo vai lembrar.';

  @override
  String get fateSpare => 'Poupar';

  @override
  String get fateSpareHint =>
      'Deixa viver. Pode voltar grato, ou voltar armado.';

  @override
  String get fateExecute => 'Executar';

  @override
  String get fateExecuteHint =>
      'Termina ali. Mete medo, e alguém pode querer vingança.';

  @override
  String get fateHumiliate => 'Humilhar';

  @override
  String get fateHumiliateHint =>
      'Vive, mas na vergonha. As pessoas veem, e a pessoa não esquece.';

  @override
  String get fateLeave => 'Ir embora';

  @override
  String get fateLeaveHint => 'Dá as costas e deixa como está.';

  @override
  String get fateWriteHint => 'Ou escreva o que você faz...';

  @override
  String get fateWriteButton => 'Fazer';

  @override
  String get destinyForever => 'Esta escolha é para sempre.';

  @override
  String destinyButton(String name) {
    return 'Decidir o destino de $name';
  }

  @override
  String get destinyAllied => 'Aliança';

  @override
  String get destinyAlliedHint =>
      'Você sabe por que ele faz o que faz, e pode oferecer outra coisa.';

  @override
  String get destinySubdued => 'Submissão';

  @override
  String get destinySubduedHint =>
      'Ele obedece, sem querer. Ninguém esquece quem mandou.';

  @override
  String get destinyDead => 'Morte';

  @override
  String get destinyDeadHint => 'Acaba aqui. Ele nunca mais volta.';

  @override
  String get destinyFree => 'Liberdade';

  @override
  String get destinyFreeHint =>
      'Ele vai embora vivo. O que fizer depois é com ele.';

  @override
  String get bookButton => 'Decidir o que fazer com o livro';

  @override
  String get bookTitle => 'O livro dos contratos';

  @override
  String get bookBurn => 'Queimar';

  @override
  String get bookBurnHint => 'Todos que assinaram ficam livres, na mesma hora.';

  @override
  String get bookKeep => 'Ficar com ele';

  @override
  String bookKeepHint(int percent) {
    return '+$percent% de vida nas lutas da história. Essa vida sai de quem assinou.';
  }

  @override
  String get decisionLater => 'Pensar mais um pouco';

  @override
  String get tableButton => 'Ir para a mesa de dados';

  @override
  String tableTitle(String name) {
    return 'A mesa de $name';
  }

  @override
  String tableRules(int rounds) {
    return 'Vence quem ganhar $rounds rodadas primeiro. Some mais que a casa: empate é dela. Toque nos dados que quer rolar de novo.';
  }

  @override
  String get tableLoaded => 'Os dados dele caem no 6 mais do que deviam.';

  @override
  String get tableHonest => 'Os dados na mão dele são os de Olavo: honestos.';

  @override
  String get tableHouse => 'Casa';

  @override
  String get tableYou => 'Você';

  @override
  String tableTotal(int total) {
    return 'Total: $total';
  }

  @override
  String tableRounds(int mine, int theirs) {
    return 'Rodadas: $mine a $theirs';
  }

  @override
  String tableExtra(int count) {
    return 'Rolagens extras: $count';
  }

  @override
  String tableMatchChance(int percent) {
    return 'Chance de vencer o jogo, jogando bem: $percent%';
  }

  @override
  String tableRoundChance(int percent) {
    return 'Rolando estes dados, você passa a casa em $percent% das vezes.';
  }

  @override
  String get tableRoll => 'Rolar de novo os escolhidos';

  @override
  String get tableNoRolls => 'Você já rolou de novo nesta rodada.';

  @override
  String get tableSettle => 'Parar assim';

  @override
  String get tableNext => 'Próxima rodada';

  @override
  String get tableRoundWon => 'Rodada sua.';

  @override
  String get tableRoundLost => 'Rodada da casa.';

  @override
  String get tableWon => 'Você venceu a casa.';

  @override
  String get tableLost => 'A casa venceu.';

  @override
  String get tableFlip => 'Virar a mesa e lutar';

  @override
  String get tableFlipHint =>
      'Ele vai estar esperando: lutará com os dados viciados.';

  @override
  String tableDie(int index, int value) {
    return 'Dado $index: $value';
  }

  @override
  String tableDieChosen(int index, int value) {
    return 'Dado $index: $value, escolhido';
  }

  @override
  String get tableLeave => 'Levantar e voltar depois';

  @override
  String get combatLockNoticed =>
      'Seus golpes quase não o ferem. Só um 20 natural atravessa.';

  @override
  String get combatRetreat => 'Recuar';

  @override
  String get combatRetreatHint =>
      'Recuar custa metade do Preparo e não deixa Ferida.';

  @override
  String get combatRetreatTitle => 'Você recuou';

  @override
  String get combatRetreatBody =>
      'Você saiu inteiro. Ainda falta descobrir como atravessar a defesa dele.';

  @override
  String combatAllyUp(String name) {
    return '$name luta ao seu lado';
  }

  @override
  String combatAllyHurt(String name) {
    return '$name está ferida';
  }

  @override
  String combatAllyDown(String name) {
    return '$name está fora da luta';
  }

  @override
  String combatHouseDie(int value) {
    return 'Dado da casa: $value';
  }

  @override
  String get combatHouseDieLow =>
      'A sorte está com você: seus golpes ferem mais.';

  @override
  String get combatHouseDieMid => 'Nada acontece nesta rodada.';

  @override
  String get combatHouseDieFive => 'Ele vai recuperar vida no fim da rodada.';

  @override
  String get combatHouseDieSix => 'Ele vai bater duas vezes. Defender ajuda.';

  @override
  String combatLogAllyStrike(String name, int damage) {
    return '$name acerta ($damage de dano)';
  }

  @override
  String combatLogAllyMissed(String name) {
    return '$name erra o golpe';
  }

  @override
  String combatLogAllyBlocks(String name) {
    return '$name segura o golpe pesado no seu lugar';
  }

  @override
  String combatLogAllySteals(String name) {
    return '$name aparece onde ele não olhava, e ele perde a vez';
  }

  @override
  String combatLogAllyHurt(String name) {
    return '$name é ferida';
  }

  @override
  String combatLogAllyFell(String name) {
    return '$name cai e sai da luta';
  }

  @override
  String get combatLogLockHeld => 'A defesa dele segura quase todo o golpe';

  @override
  String get combatLogHouseLuck => 'O dado da casa ajudou você';

  @override
  String combatLogHouseHeal(int heal) {
    return 'O dado dá 5, e ele recupera $heal de vida';
  }

  @override
  String combatLogHouseBlow(int damage) {
    return 'O dado dá 6, e ele bate de novo ($damage de dano)';
  }

  @override
  String get combatLogRetreat => 'Você recua';

  @override
  String get combatBeastWonBody =>
      'A fera caiu. O que ela carregava agora é seu.';

  @override
  String changeBossSettled(String name, String destiny) {
    return '$name: $destiny';
  }

  @override
  String changeRelic(String name) {
    return 'Relíquia: $name';
  }

  @override
  String changeDiscovery(String discovery, String name, String text) {
    return 'Descoberta ($discovery) sobre $name: $text';
  }

  @override
  String changeDiscoveryRumor(String discovery, String name) {
    return 'Boato ($discovery) sobre $name. Falta confirmar';
  }

  @override
  String changeKey(String name) {
    return 'A defesa de $name já pode ser vencida';
  }

  @override
  String changeAlly(String ally, String name) {
    return '$ally vai enfrentar $name com você';
  }

  @override
  String changeContract(String name) {
    return 'Contrato quebrado: $name perdeu parte da força';
  }

  @override
  String changeGoal(String text) {
    return 'Objetivo: $text';
  }

  @override
  String changePreparationLost(String name, int points, int needed) {
    return 'Seu Preparo contra $name caiu para $points de $needed';
  }

  @override
  String changeRumor(String name) {
    return 'Você ouviu falar de: $name';
  }

  @override
  String get changeBookBurned => 'O livro dos contratos virou cinza';

  @override
  String get changeBookKept => 'O livro dos contratos está com você';

  @override
  String get storyMustDecide => 'A história espera a sua decisão.';

  @override
  String storyStageLabel(String place) {
    return 'Cenário: $place';
  }

  @override
  String get combatPoiseLabel => 'POSTURA';

  @override
  String get combatSectionAttack => 'Atacar';

  @override
  String get combatSectionTechniques => 'Técnicas';

  @override
  String get combatSectionReact => 'Reagir';

  @override
  String get combatActionHeavy => 'Golpe Pesado';

  @override
  String get combatActionDodge => 'Esquivar';

  @override
  String get combatActionParry => 'Aparar';

  @override
  String get combatActionFinisher => 'Golpe Final';

  @override
  String combatCaptionGain(int focus) {
    return '+$focus Foco';
  }

  @override
  String combatCaptionCost(int focus) {
    return '$focus de Foco';
  }

  @override
  String combatCaptionHeavy(int focus) {
    return '$focus de Foco · abre guarda';
  }

  @override
  String combatCaptionCooldown(int turns) {
    return 'Volta em ${turns}t';
  }

  @override
  String combatCaptionLevel(int level) {
    return 'Nível $level';
  }

  @override
  String get combatCaptionInspiration => 'Crítico garantido';

  @override
  String get combatCaptionFinisher => 'Não erra e ignora armadura';

  @override
  String get combatTellHidden =>
      'Você ainda não sabe ler este inimigo. Cada golpe que ele mostrar, você aprende.';

  @override
  String get combatTellNew => 'Golpe novo';

  @override
  String get combatTellFeint => 'Pode ser finta';

  @override
  String get combatStaggeredHint =>
      'Ele perdeu o equilíbrio! Este turno é todo seu.';

  @override
  String get combatStunnedHint => 'Ele está atordoado e vai perder a vez.';

  @override
  String get combatOpeningHint => 'Abertura: seu próximo ataque dói mais.';

  @override
  String get combatKindQuick => 'Golpe rápido';

  @override
  String get combatKindHeavy => 'Golpe brutal';

  @override
  String get combatKindSweep => 'Varredura';

  @override
  String get combatKindGrab => 'Agarrão';

  @override
  String get combatKindCharge => 'Preparação';

  @override
  String get combatKindGuard => 'Guarda fechada';

  @override
  String get combatKindCounter => 'Contragolpe';

  @override
  String get combatConditionBleed => 'Sangramento';

  @override
  String get combatConditionBurn => 'Queimadura';

  @override
  String get combatConditionFear => 'Medo';

  @override
  String get combatConditionSunder => 'Armadura rachada';

  @override
  String get combatConditionSlow => 'Lentidão';

  @override
  String combatConditionTurns(String name, int turns) {
    return '$name · $turns';
  }

  @override
  String combatStatusStrong(int turns) {
    return 'Fortalecido · $turns';
  }

  @override
  String combatStatusWeak(int turns) {
    return 'Enfraquecido · $turns';
  }

  @override
  String get combatStatusYou => 'Você';

  @override
  String get combatStatusFoe => 'Inimigo';

  @override
  String get combatStatusStunned => 'Atordoado';

  @override
  String get combatHelpTitle => 'Como lutar';

  @override
  String get combatHelpIntro =>
      'O inimigo sempre avisa o que vai fazer. Leia o aviso, descubra que tipo de golpe é e responda.';

  @override
  String get combatHelpKindsTitle => 'O que ele faz, o que você faz';

  @override
  String combatHelpAnswers(String actions) {
    return 'Responda com: $actions';
  }

  @override
  String get combatHelpQuick => 'Movimento curto, sem aviso longo.';

  @override
  String get combatHelpHeavy =>
      'A arma sobe devagar, com o corpo todo atrás. Aparar não segura.';

  @override
  String get combatHelpSweep =>
      'O corpo gira e o golpe toma o chão inteiro. Não há para onde esquivar.';

  @override
  String get combatHelpGrab =>
      'Mãos abertas, vem para cima de você. Passa pela defesa.';

  @override
  String get combatHelpCharge =>
      'Junta força para um golpe enorme no turno seguinte. Interrompa.';

  @override
  String get combatHelpGuard =>
      'Se fecha e recupera vida. Golpes comuns quase não entram.';

  @override
  String get combatHelpCounter => 'Parado, esperando você atacar. Magia passa.';

  @override
  String get combatHelpMoreTitle => 'Para vencer';

  @override
  String get combatHelpPoise =>
      'A barra de Postura enche com golpes fortes e boas respostas. Cheia, ele cai: use o Golpe Final.';

  @override
  String get combatHelpOpening =>
      'Acertar a resposta em cheio cria uma Abertura: o próximo ataque dói mais.';

  @override
  String get combatHelpHabits =>
      'Ele também aprende. Se você repetir sempre a mesma coisa, ele vai punir.';

  @override
  String get combatHelpFeints =>
      'Alguns golpes começam iguais a outros. Depois de cair numa finta, você passa a desconfiar.';

  @override
  String combatHelpTension(int turn) {
    return 'Lutas longas cansam os dois: do turno $turn em diante, todo golpe dói mais.';
  }

  @override
  String combatTechniqueLocked(int level) {
    return 'Você aprende esta técnica no nível $level.';
  }

  @override
  String get combatLastTurnTitle => 'O que aconteceu';

  @override
  String combatLogTurn(int turn) {
    return 'Turno $turn';
  }

  @override
  String combatLogHeroHeavy(int dmg, String crit) {
    return 'Golpe Pesado: $dmg de dano$crit!';
  }

  @override
  String combatLogHeroFinisher(int dmg) {
    return 'Golpe Final! $dmg de dano!';
  }

  @override
  String combatLogHeroTechnique(String skill) {
    return 'Você usa $skill.';
  }

  @override
  String combatLogHeroTechniqueHeal(String skill, int heal) {
    return 'Você usa $skill e recupera $heal de vida.';
  }

  @override
  String combatLogHeroParry(String move) {
    return 'Aparou na hora certa: $move.';
  }

  @override
  String combatLogHeroParryLate(String move) {
    return 'Tarde demais para aparar: $move.';
  }

  @override
  String combatLogHeroParryWrong(String move) {
    return 'Isto não se apara: $move.';
  }

  @override
  String combatLogHeroEvade(String move) {
    return 'Você saiu da frente: $move.';
  }

  @override
  String combatLogHeroEvadeLate(String move) {
    return 'Tarde demais para esquivar: $move.';
  }

  @override
  String combatLogHeroEvadeWrong(String move) {
    return 'Disto não se esquiva: $move.';
  }

  @override
  String get combatLogHeroWaited =>
      'O golpe que você esperava não veio (+Foco).';

  @override
  String combatLogHeroCondition(String condition) {
    return 'Efeito em você: $condition.';
  }

  @override
  String combatLogEnemyCondition(String condition) {
    return 'Efeito no inimigo: $condition.';
  }

  @override
  String combatLogHeroTick(String condition, int dmg) {
    return '$condition: você perde $dmg de vida.';
  }

  @override
  String combatLogEnemyTick(String condition, int dmg) {
    return '$condition: o inimigo perde $dmg de vida.';
  }

  @override
  String combatLogEnemyMove(String move, int dmg) {
    return '$move: $dmg de dano em você.';
  }

  @override
  String combatLogEnemyMoveHeavy(String move, int dmg) {
    return '$move em cheio! $dmg de dano em você.';
  }

  @override
  String combatLogEnemyCharge(String move) {
    return '$move: o inimigo junta força. O próximo golpe vai ser enorme!';
  }

  @override
  String combatLogEnemyCounter(String move, int dmg) {
    return '$move: ele esperava o seu ataque. $dmg de dano em você!';
  }

  @override
  String combatLogEnemyWaited(String move) {
    return '$move: ele esperou um ataque que não veio.';
  }

  @override
  String combatLogEnemyFeeds(int heal) {
    return 'O inimigo recupera $heal de vida com o golpe.';
  }

  @override
  String combatLogEnemyInterrupted(String move) {
    return 'Você interrompeu o golpe dele: $move!';
  }

  @override
  String get combatLogGuardBroken => 'Guarda quebrada!';

  @override
  String get combatLogEnemyStaggered =>
      'O inimigo perdeu o equilíbrio! É a hora do Golpe Final.';

  @override
  String get combatPopupParry => 'APAROU!';

  @override
  String get combatPopupDodge => 'ESQUIVOU!';

  @override
  String get combatPopupMiss => 'ERROU!';

  @override
  String combatPopupFumble(int dmg) {
    return 'FALHA! -$dmg';
  }

  @override
  String combatPopupCrit(int dmg) {
    return 'CRÍTICO! -$dmg';
  }

  @override
  String combatPopupHeal(int heal) {
    return '+$heal PV';
  }

  @override
  String get combatPopupStunned => 'ATORDOADO!';

  @override
  String get combatPopupStaggered => 'CAIU!';

  @override
  String get combatPopupInterrupted => 'INTERROMPEU!';

  @override
  String get combatPopupGuardBroken => 'GUARDA ABERTA!';

  @override
  String get combatPopupCharge => 'PREPARANDO...';

  @override
  String get combatPopupBlocked => 'BLOQUEOU';

  @override
  String combatPhaseChip(int phase) {
    return 'FASE $phase';
  }

  @override
  String combatPlatesChip(int count) {
    return 'ARMADURA $count';
  }

  @override
  String combatBarrierChip(int turns) {
    return 'VÉU $turns';
  }

  @override
  String get d20DialogTapToReact => 'Toque para reagir!';
}
