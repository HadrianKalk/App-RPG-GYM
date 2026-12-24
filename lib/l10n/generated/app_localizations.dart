import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @brandSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'A Forja dos Heróis'**
  String get brandSubtitle;

  /// No description provided for @commonContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonGreat.
  ///
  /// In pt, this message translates to:
  /// **'Ótimo'**
  String get commonGreat;

  /// No description provided for @commonGo.
  ///
  /// In pt, this message translates to:
  /// **'Ir'**
  String get commonGo;

  /// No description provided for @commonSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get commonSettings;

  /// No description provided for @xpGain.
  ///
  /// In pt, this message translates to:
  /// **'+{xp} XP'**
  String xpGain(String xp);

  /// No description provided for @minutesShort.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @plusMinutes.
  ///
  /// In pt, this message translates to:
  /// **'+{minutes} min'**
  String plusMinutes(int minutes);

  /// No description provided for @loadError.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar: {error}'**
  String loadError(String error);

  /// No description provided for @navHero.
  ///
  /// In pt, this message translates to:
  /// **'Herói'**
  String get navHero;

  /// No description provided for @navActivities.
  ///
  /// In pt, this message translates to:
  /// **'Atividades'**
  String get navActivities;

  /// No description provided for @navQuests.
  ///
  /// In pt, this message translates to:
  /// **'Missões'**
  String get navQuests;

  /// No description provided for @characterExperience.
  ///
  /// In pt, this message translates to:
  /// **'Experiência'**
  String get characterExperience;

  /// No description provided for @characterXpProgress.
  ///
  /// In pt, this message translates to:
  /// **'{current} / {next} XP'**
  String characterXpProgress(int current, int next);

  /// No description provided for @characterLevel.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level}'**
  String characterLevel(int level);

  /// No description provided for @characterAttributes.
  ///
  /// In pt, this message translates to:
  /// **'Atributos'**
  String get characterAttributes;

  /// No description provided for @characterNextPoint.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% para +1'**
  String characterNextPoint(int percent);

  /// No description provided for @inspirationTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Inspiração: ganhe completando missões diárias'**
  String get inspirationTooltip;

  /// No description provided for @onbBegin.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar a Jornada'**
  String get onbBegin;

  /// No description provided for @onbForge.
  ///
  /// In pt, this message translates to:
  /// **'Forjar Herói'**
  String get onbForge;

  /// No description provided for @onbPrologue.
  ///
  /// In pt, this message translates to:
  /// **'Nas terras cinzentas, heróis não nascem escolhidos pelos deuses. Eles se forjam — repetição após repetição, noite após noite, na dor e na disciplina.'**
  String get onbPrologue;

  /// No description provided for @onbLoreTraining.
  ///
  /// In pt, this message translates to:
  /// **'Treinos reais forjam Força, Destreza e Constituição.'**
  String get onbLoreTraining;

  /// No description provided for @onbLoreMind.
  ///
  /// In pt, this message translates to:
  /// **'Estudo afia a Inteligência; meditação, a Sabedoria.'**
  String get onbLoreMind;

  /// No description provided for @onbLoreClass.
  ///
  /// In pt, this message translates to:
  /// **'Sua classe não é escolhida: ela emerge dos seus hábitos.'**
  String get onbLoreClass;

  /// No description provided for @onbNameTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem é você?'**
  String get onbNameTitle;

  /// No description provided for @onbNameSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'O nome que os bardos cantarão — ou que os corvos esquecerão.'**
  String get onbNameSubtitle;

  /// No description provided for @onbNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome do herói'**
  String get onbNameLabel;

  /// No description provided for @onbFormQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Como o narrador deve se referir a você?'**
  String get onbFormQuestion;

  /// No description provided for @onbOriginTitle.
  ///
  /// In pt, this message translates to:
  /// **'De onde você veio?'**
  String get onbOriginTitle;

  /// No description provided for @onbOriginSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Sua origem é apenas história: ela não muda seus atributos. Quem decide seus números é o seu esforço.'**
  String get onbOriginSubtitle;

  /// No description provided for @onbOathTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu juramento'**
  String get onbOathTitle;

  /// No description provided for @onbOathSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Por que você treina? O narrador lembrará disso nos momentos difíceis. (Opcional)'**
  String get onbOathSubtitle;

  /// No description provided for @onbOathHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Ficar forte o bastante para carregar meus filhos sem dor nas costas.'**
  String get onbOathHint;

  /// No description provided for @onbSummaryLine.
  ///
  /// In pt, this message translates to:
  /// **'{title} · {origin} · Nível 1'**
  String onbSummaryLine(String title, String origin);

  /// No description provided for @onbSummaryNote.
  ///
  /// In pt, this message translates to:
  /// **'Todos os atributos começam em 10. A partir de agora, cada treino, cada página estudada e cada noite bem dormida conta.'**
  String get onbSummaryNote;

  /// No description provided for @onbForgeError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível forjar o herói: {error}'**
  String onbForgeError(String error);

  /// No description provided for @nameErrorEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Todo herói precisa de um nome.'**
  String get nameErrorEmpty;

  /// No description provided for @nameErrorTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Nome muito curto.'**
  String get nameErrorTooShort;

  /// No description provided for @nameErrorTooLong.
  ///
  /// In pt, this message translates to:
  /// **'Máximo de {max} caracteres.'**
  String nameErrorTooLong(int max);

  /// No description provided for @workoutForgeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Forjar o Corpo'**
  String get workoutForgeTitle;

  /// No description provided for @workoutForgeBody.
  ///
  /// In pt, this message translates to:
  /// **'Cada série alimenta Força, Destreza e Constituição. Recordes Pessoais dão XP bônus na hora.'**
  String get workoutForgeBody;

  /// No description provided for @workoutStartEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar treino vazio'**
  String get workoutStartEmpty;

  /// No description provided for @workoutDefaultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Treino Livre'**
  String get workoutDefaultTitle;

  /// No description provided for @activeEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum exercício adicionado ainda.'**
  String get activeEmpty;

  /// No description provided for @addExercise.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar exercício'**
  String get addExercise;

  /// No description provided for @exerciseShort.
  ///
  /// In pt, this message translates to:
  /// **'Exercício'**
  String get exerciseShort;

  /// No description provided for @finishWorkout.
  ///
  /// In pt, this message translates to:
  /// **'Finalizar'**
  String get finishWorkout;

  /// No description provided for @restLabel.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get restLabel;

  /// No description provided for @restSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get restSkip;

  /// No description provided for @colSet.
  ///
  /// In pt, this message translates to:
  /// **'SÉRIE'**
  String get colSet;

  /// No description provided for @colKg.
  ///
  /// In pt, this message translates to:
  /// **'KG'**
  String get colKg;

  /// No description provided for @colReps.
  ///
  /// In pt, this message translates to:
  /// **'REPS'**
  String get colReps;

  /// No description provided for @addSet.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar série'**
  String get addSet;

  /// No description provided for @workoutDoneTitle.
  ///
  /// In pt, this message translates to:
  /// **'Treino Concluído!'**
  String get workoutDoneTitle;

  /// No description provided for @workoutDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração: {duration}'**
  String workoutDuration(String duration);

  /// No description provided for @workoutDoneFlavor.
  ///
  /// In pt, this message translates to:
  /// **'O ferro cede, e você não.'**
  String get workoutDoneFlavor;

  /// No description provided for @workoutDoneButton.
  ///
  /// In pt, this message translates to:
  /// **'Retornar à Forja'**
  String get workoutDoneButton;

  /// No description provided for @pickerSearchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar exercício...'**
  String get pickerSearchHint;

  /// No description provided for @pickerAll.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get pickerAll;

  /// No description provided for @pickerEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum exercício encontrado.'**
  String get pickerEmpty;

  /// No description provided for @activitiesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atividades'**
  String get activitiesTitle;

  /// No description provided for @pomodoroTitle.
  ///
  /// In pt, this message translates to:
  /// **'Foco Pomodoro'**
  String get pomodoroTitle;

  /// No description provided for @pomodoroSubjectHint.
  ///
  /// In pt, this message translates to:
  /// **'O que você está estudando?'**
  String get pomodoroSubjectHint;

  /// No description provided for @pomodoroDefaultSubject.
  ///
  /// In pt, this message translates to:
  /// **'Estudo focado'**
  String get pomodoroDefaultSubject;

  /// No description provided for @timerStart.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar'**
  String get timerStart;

  /// No description provided for @timerPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get timerPause;

  /// No description provided for @timerFinishNow.
  ///
  /// In pt, this message translates to:
  /// **'Concluir agora'**
  String get timerFinishNow;

  /// No description provided for @sleepTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sono Reparador'**
  String get sleepTitle;

  /// No description provided for @hoursValue.
  ///
  /// In pt, this message translates to:
  /// **'{hours} h'**
  String hoursValue(String hours);

  /// No description provided for @sleepLog.
  ///
  /// In pt, this message translates to:
  /// **'Registrar sono de ontem'**
  String get sleepLog;

  /// No description provided for @wisdomSection.
  ///
  /// In pt, this message translates to:
  /// **'Sabedoria & Presença'**
  String get wisdomSection;

  /// No description provided for @meditationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meditação & Diário'**
  String get meditationTitle;

  /// No description provided for @meditationSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Quietude mental e presença'**
  String get meditationSubtitle;

  /// No description provided for @rewardIntTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mente Forjada!'**
  String get rewardIntTitle;

  /// No description provided for @rewardIntMessage.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} minutos de foco registrados.'**
  String rewardIntMessage(int minutes);

  /// No description provided for @rewardConTitle.
  ///
  /// In pt, this message translates to:
  /// **'Corpo Recuperado!'**
  String get rewardConTitle;

  /// No description provided for @rewardConMessage.
  ///
  /// In pt, this message translates to:
  /// **'{hours} horas de descanso registradas.'**
  String rewardConMessage(String hours);

  /// No description provided for @rewardWisTitle.
  ///
  /// In pt, this message translates to:
  /// **'Quietude Interior'**
  String get rewardWisTitle;

  /// No description provided for @rewardWisMessage.
  ///
  /// In pt, this message translates to:
  /// **'{minutes} minutos de presença e reflexão.'**
  String rewardWisMessage(int minutes);

  /// No description provided for @questsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Missões Diárias'**
  String get questsTitle;

  /// No description provided for @questsBanner.
  ///
  /// In pt, this message translates to:
  /// **'Missões fortalecem seus pontos fracos e avançam sozinhas com o que você registra. Cada missão cumprida vale ✦ Inspiração.'**
  String get questsBanner;

  /// No description provided for @questsToday.
  ///
  /// In pt, this message translates to:
  /// **'Objetivos de Hoje'**
  String get questsToday;

  /// No description provided for @questProgress.
  ///
  /// In pt, this message translates to:
  /// **'{current} / {target} {unit}'**
  String questProgress(int current, int target, String unit);

  /// No description provided for @questHintStrength.
  ///
  /// In pt, this message translates to:
  /// **'Avança ao finalizar um treino.'**
  String get questHintStrength;

  /// No description provided for @questHintDexterity.
  ///
  /// In pt, this message translates to:
  /// **'Avança com exercícios de mobilidade no treino.'**
  String get questHintDexterity;

  /// No description provided for @questHintConstitution.
  ///
  /// In pt, this message translates to:
  /// **'Avança com cardio no treino ou 8h+ de sono.'**
  String get questHintConstitution;

  /// No description provided for @questHintIntelligence.
  ///
  /// In pt, this message translates to:
  /// **'Avança com sessões de Pomodoro.'**
  String get questHintIntelligence;

  /// No description provided for @questHintWisdom.
  ///
  /// In pt, this message translates to:
  /// **'Avança registrando meditação.'**
  String get questHintWisdom;

  /// No description provided for @questHintCharisma.
  ///
  /// In pt, this message translates to:
  /// **'Avança com atividades de Carisma em Hábitos.'**
  String get questHintCharisma;

  /// No description provided for @settingsLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In pt, this message translates to:
  /// **'Padrão do aparelho'**
  String get languageSystem;

  /// No description provided for @settingsFont.
  ///
  /// In pt, this message translates to:
  /// **'Estilo da fonte'**
  String get settingsFont;

  /// No description provided for @fontPixel.
  ///
  /// In pt, this message translates to:
  /// **'Pixel'**
  String get fontPixel;

  /// No description provided for @fontClassic.
  ///
  /// In pt, this message translates to:
  /// **'Clássica'**
  String get fontClassic;

  /// No description provided for @fontPreview.
  ///
  /// In pt, this message translates to:
  /// **'Nível 7 · Força 14'**
  String get fontPreview;

  /// No description provided for @settingsAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get settingsAbout;

  /// No description provided for @creditsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Créditos'**
  String get creditsTitle;

  /// No description provided for @creditsSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Quem ajuda a forjar este mundo'**
  String get creditsSubtitle;

  /// No description provided for @creditsIntro.
  ///
  /// In pt, this message translates to:
  /// **'Este jogo existe graças a quem acreditou nele desde a primeira faísca.'**
  String get creditsIntro;

  /// No description provided for @creditsPeople.
  ///
  /// In pt, this message translates to:
  /// **'Companheiros de Forja'**
  String get creditsPeople;

  /// No description provided for @creditRoleSupport.
  ///
  /// In pt, this message translates to:
  /// **'Apoio e ideias'**
  String get creditRoleSupport;

  /// No description provided for @creditsFonts.
  ///
  /// In pt, this message translates to:
  /// **'Fontes'**
  String get creditsFonts;

  /// No description provided for @creditsFontsBody.
  ///
  /// In pt, this message translates to:
  /// **'Jersey 10, Inter e Cinzel — SIL Open Font License.'**
  String get creditsFontsBody;

  /// No description provided for @updateReady.
  ///
  /// In pt, this message translates to:
  /// **'Há uma versão nova do jogo.'**
  String get updateReady;

  /// No description provided for @updateAction.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get updateAction;

  /// No description provided for @appVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String appVersion(String version);

  /// No description provided for @routinesTemplates.
  ///
  /// In pt, this message translates to:
  /// **'Modelos para começar'**
  String get routinesTemplates;

  /// No description provided for @routinesMine.
  ///
  /// In pt, this message translates to:
  /// **'Minhas Rotinas'**
  String get routinesMine;

  /// No description provided for @routinesNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova rotina'**
  String get routinesNew;

  /// No description provided for @routinesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não criou rotinas. Monte a sua com os exercícios do app, ou copie um modelo.'**
  String get routinesEmpty;

  /// No description provided for @routineExerciseCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 exercício} other{{count} exercícios}}'**
  String routineExerciseCount(int count);

  /// No description provided for @routineStart.
  ///
  /// In pt, this message translates to:
  /// **'Iniciar treino'**
  String get routineStart;

  /// No description provided for @routineEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get routineEdit;

  /// No description provided for @routineDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Copiar para minhas rotinas'**
  String get routineDuplicate;

  /// No description provided for @routineCopyName.
  ///
  /// In pt, this message translates to:
  /// **'{name} (cópia)'**
  String routineCopyName(String name);

  /// No description provided for @commonDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get commonDelete;

  /// No description provided for @routineDeleteConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a rotina \"{name}\"?'**
  String routineDeleteConfirm(String name);

  /// No description provided for @editorTitleNew.
  ///
  /// In pt, this message translates to:
  /// **'Nova Rotina'**
  String get editorTitleNew;

  /// No description provided for @editorTitleEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar Rotina'**
  String get editorTitleEdit;

  /// No description provided for @editorNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'Nome da rotina'**
  String get editorNameLabel;

  /// No description provided for @editorNameRequired.
  ///
  /// In pt, this message translates to:
  /// **'Dê um nome à rotina.'**
  String get editorNameRequired;

  /// No description provided for @editorNoExercises.
  ///
  /// In pt, this message translates to:
  /// **'Adicione pelo menos um exercício.'**
  String get editorNoExercises;

  /// No description provided for @editorSave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar rotina'**
  String get editorSave;

  /// No description provided for @editorSets.
  ///
  /// In pt, this message translates to:
  /// **'Séries'**
  String get editorSets;

  /// No description provided for @editorRepsMin.
  ///
  /// In pt, this message translates to:
  /// **'Reps mín.'**
  String get editorRepsMin;

  /// No description provided for @editorRepsMax.
  ///
  /// In pt, this message translates to:
  /// **'Reps máx.'**
  String get editorRepsMax;

  /// No description provided for @editorDuration.
  ///
  /// In pt, this message translates to:
  /// **'Tempo'**
  String get editorDuration;

  /// No description provided for @editorRest.
  ///
  /// In pt, this message translates to:
  /// **'Descanso'**
  String get editorRest;

  /// No description provided for @editorToFailure.
  ///
  /// In pt, this message translates to:
  /// **'Até a falha'**
  String get editorToFailure;

  /// No description provided for @editorRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover'**
  String get editorRemove;

  /// No description provided for @editorReorderHint.
  ///
  /// In pt, this message translates to:
  /// **'Segure e arraste para reordenar.'**
  String get editorReorderHint;

  /// No description provided for @targetReps.
  ///
  /// In pt, this message translates to:
  /// **'{sets} × {min}–{max} reps'**
  String targetReps(int sets, int min, int max);

  /// No description provided for @targetRepsFixed.
  ///
  /// In pt, this message translates to:
  /// **'{sets} × {reps} reps'**
  String targetRepsFixed(int sets, int reps);

  /// No description provided for @targetFailure.
  ///
  /// In pt, this message translates to:
  /// **'{sets} × até a falha'**
  String targetFailure(int sets);

  /// No description provided for @targetDuration.
  ///
  /// In pt, this message translates to:
  /// **'{sets} × {time}'**
  String targetDuration(int sets, String time);

  /// No description provided for @targetSetsOnly.
  ///
  /// In pt, this message translates to:
  /// **'{sets, plural, =1{1 série} other{{sets} séries}}'**
  String targetSetsOnly(int sets);

  /// No description provided for @targetRest.
  ///
  /// In pt, this message translates to:
  /// **'descanso {time}'**
  String targetRest(String time);

  /// No description provided for @colPrevious.
  ///
  /// In pt, this message translates to:
  /// **'ANTERIOR'**
  String get colPrevious;

  /// No description provided for @colTime.
  ///
  /// In pt, this message translates to:
  /// **'TEMPO'**
  String get colTime;

  /// No description provided for @timeHint.
  ///
  /// In pt, this message translates to:
  /// **'m:ss'**
  String get timeHint;

  /// No description provided for @workoutDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar treino'**
  String get workoutDiscard;

  /// No description provided for @workoutDiscardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descartar este treino?'**
  String get workoutDiscardTitle;

  /// No description provided for @workoutDiscardBody.
  ///
  /// In pt, this message translates to:
  /// **'As séries não serão salvas e nenhum XP será concedido.'**
  String get workoutDiscardBody;

  /// No description provided for @workoutKeepGoing.
  ///
  /// In pt, this message translates to:
  /// **'Continuar treinando'**
  String get workoutKeepGoing;

  /// No description provided for @workoutNeedOneSet.
  ///
  /// In pt, this message translates to:
  /// **'Marque pelo menos uma série como concluída para finalizar.'**
  String get workoutNeedOneSet;

  /// No description provided for @workoutRecordsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recordes Pessoais'**
  String get workoutRecordsTitle;

  /// No description provided for @workoutRecordLine.
  ///
  /// In pt, this message translates to:
  /// **'{name}: {weight} kg × {reps}'**
  String workoutRecordLine(String name, String weight, int reps);

  /// No description provided for @workoutBaseline.
  ///
  /// In pt, this message translates to:
  /// **'primeira marca'**
  String get workoutBaseline;

  /// No description provided for @workoutSetsDone.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 série concluída} other{{count} séries concluídas}}'**
  String workoutSetsDone(int count);

  /// No description provided for @exerciseRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover exercício'**
  String get exerciseRemove;

  /// No description provided for @setRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover série'**
  String get setRemove;

  /// No description provided for @onbCustomOriginName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da sua origem'**
  String get onbCustomOriginName;

  /// No description provided for @onbCustomOriginNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Caçador das Montanhas'**
  String get onbCustomOriginNameHint;

  /// No description provided for @onbCustomOriginStory.
  ///
  /// In pt, this message translates to:
  /// **'Sua história (opcional)'**
  String get onbCustomOriginStory;

  /// No description provided for @onbCustomOriginStoryHint.
  ///
  /// In pt, this message translates to:
  /// **'De onde você veio? O que te trouxe até a forja?'**
  String get onbCustomOriginStoryHint;

  /// No description provided for @setComplete.
  ///
  /// In pt, this message translates to:
  /// **'Concluir série'**
  String get setComplete;

  /// No description provided for @rewardsSetsLine.
  ///
  /// In pt, this message translates to:
  /// **'Séries efetivas ({count})'**
  String rewardsSetsLine(int count);

  /// No description provided for @rewardsRecordLine.
  ///
  /// In pt, this message translates to:
  /// **'Recorde Pessoal · {name} {weight} kg'**
  String rewardsRecordLine(String name, String weight);

  /// No description provided for @rewardsQuestLine.
  ///
  /// In pt, this message translates to:
  /// **'Missão: {title}'**
  String rewardsQuestLine(String title);

  /// No description provided for @bonusGoalMet.
  ///
  /// In pt, this message translates to:
  /// **'Meta da semana cumprida ({day}/{goal})'**
  String bonusGoalMet(int day, int goal);

  /// No description provided for @bonusBeyondDuty.
  ///
  /// In pt, this message translates to:
  /// **'Além do Dever · {day}º dia de treino'**
  String bonusBeyondDuty(int day);

  /// No description provided for @bonusFlame.
  ///
  /// In pt, this message translates to:
  /// **'Chama da Constância · {weeks} semanas'**
  String bonusFlame(int weeks);

  /// No description provided for @bonusFlameReason.
  ///
  /// In pt, this message translates to:
  /// **'+{percent}% sobre os bônus da semana'**
  String bonusFlameReason(int percent);

  /// No description provided for @bonusWeekLabel.
  ///
  /// In pt, this message translates to:
  /// **'Semana'**
  String get bonusWeekLabel;

  /// No description provided for @rewardsTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total'**
  String get rewardsTotal;

  /// No description provided for @rewardsLevelUp.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level} alcançado!'**
  String rewardsLevelUp(int level);

  /// No description provided for @rewardsAttributeUp.
  ///
  /// In pt, this message translates to:
  /// **'{attribute} subiu para {score}!'**
  String rewardsAttributeUp(String attribute, int score);

  /// No description provided for @rewardsWeekProgress.
  ///
  /// In pt, this message translates to:
  /// **'{day}/{goal} dias de treino nesta semana'**
  String rewardsWeekProgress(int day, int goal);

  /// No description provided for @rewardsWeekDone.
  ///
  /// In pt, this message translates to:
  /// **'Meta semanal batida!'**
  String get rewardsWeekDone;

  /// No description provided for @rewardsNoWeeklyBonus.
  ///
  /// In pt, this message translates to:
  /// **'Você já treinou hoje: bônus semanais contam um treino por dia.'**
  String get rewardsNoWeeklyBonus;

  /// No description provided for @commonContinueShort.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get commonContinueShort;

  /// No description provided for @streakTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chama da Constância'**
  String get streakTitle;

  /// No description provided for @streakWeeks.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 semanas} =1{1 semana} other{{count} semanas}}'**
  String streakWeeks(int count);

  /// No description provided for @streakWeekStatus.
  ///
  /// In pt, this message translates to:
  /// **'{done}/{goal} nesta semana'**
  String streakWeekStatus(int done, int goal);

  /// No description provided for @streakGoalHit.
  ///
  /// In pt, this message translates to:
  /// **'{done}/{goal} · meta batida!'**
  String streakGoalHit(int done, int goal);

  /// No description provided for @weekdayLetters.
  ///
  /// In pt, this message translates to:
  /// **'S,T,Q,Q,S,S,D'**
  String get weekdayLetters;

  /// No description provided for @historyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get historyTitle;

  /// No description provided for @historyOpen.
  ///
  /// In pt, this message translates to:
  /// **'Histórico & Recordes'**
  String get historyOpen;

  /// No description provided for @historyOpenSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Treinos passados, calendário e evolução de carga'**
  String get historyOpenSubtitle;

  /// No description provided for @historyTabWorkouts.
  ///
  /// In pt, this message translates to:
  /// **'Treinos'**
  String get historyTabWorkouts;

  /// No description provided for @historyTabCalendar.
  ///
  /// In pt, this message translates to:
  /// **'Calendário'**
  String get historyTabCalendar;

  /// No description provided for @historyTabRecords.
  ///
  /// In pt, this message translates to:
  /// **'Recordes'**
  String get historyTabRecords;

  /// No description provided for @historyEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum treino finalizado ainda. A forja espera.'**
  String get historyEmpty;

  /// No description provided for @recordsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum recorde ainda. Termine um treino com carga para registrar suas marcas.'**
  String get recordsEmpty;

  /// No description provided for @historyVolume.
  ///
  /// In pt, this message translates to:
  /// **'{volume} kg'**
  String historyVolume(String volume);

  /// No description provided for @historyRecords.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 recorde} other{{count} recordes}}'**
  String historyRecords(int count);

  /// No description provided for @calendarMonthDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum dia de treino} =1{1 dia de treino} other{{count} dias de treino}}'**
  String calendarMonthDays(int count);

  /// No description provided for @recordBest.
  ///
  /// In pt, this message translates to:
  /// **'Melhor: {weight} kg × {reps}'**
  String recordBest(String weight, int reps);

  /// No description provided for @recordE1rm.
  ///
  /// In pt, this message translates to:
  /// **'1RM estimado: {value} kg'**
  String recordE1rm(String value);

  /// No description provided for @progressTitle.
  ///
  /// In pt, this message translates to:
  /// **'Evolução'**
  String get progressTitle;

  /// No description provided for @progressChartE1rm.
  ///
  /// In pt, this message translates to:
  /// **'1RM estimado por treino (kg)'**
  String get progressChartE1rm;

  /// No description provided for @progressChartDuration.
  ///
  /// In pt, this message translates to:
  /// **'Melhor tempo por treino'**
  String get progressChartDuration;

  /// No description provided for @progressChartReps.
  ///
  /// In pt, this message translates to:
  /// **'Mais repetições por treino'**
  String get progressChartReps;

  /// No description provided for @progressEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados ainda.'**
  String get progressEmpty;

  /// No description provided for @progressSessions.
  ///
  /// In pt, this message translates to:
  /// **'Treinos com este exercício'**
  String get progressSessions;

  /// No description provided for @settingsTraining.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get settingsTraining;

  /// No description provided for @settingsWeeklyGoal.
  ///
  /// In pt, this message translates to:
  /// **'Meta semanal'**
  String get settingsWeeklyGoal;

  /// No description provided for @settingsWeeklyGoalHint.
  ///
  /// In pt, this message translates to:
  /// **'Dias de treino por semana. Bater a meta dá bônus; cada dia acima dela dá ainda mais.'**
  String get settingsWeeklyGoalHint;

  /// No description provided for @settingsWeeklyGoalValue.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 dia} other{{count} dias}}'**
  String settingsWeeklyGoalValue(int count);

  /// No description provided for @settingsWaterGoal.
  ///
  /// In pt, this message translates to:
  /// **'Meta diária de água'**
  String get settingsWaterGoal;

  /// No description provided for @settingsWaterGoalHint.
  ///
  /// In pt, this message translates to:
  /// **'Copos de 250 ml por dia. Cada copo até a meta concede XP de Constituição, com bônus ao atingir a meta.'**
  String get settingsWaterGoalHint;

  /// No description provided for @settingsWaterGoalValue.
  ///
  /// In pt, this message translates to:
  /// **'{cups} copos ({ml} ml)'**
  String settingsWaterGoalValue(int cups, int ml);

  /// No description provided for @hydrationTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hidratação Diária'**
  String get hydrationTitle;

  /// No description provided for @hydrationSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Cada copo (250 ml) até a meta fortalece Constituição.'**
  String get hydrationSubtitle;

  /// No description provided for @hydrationProgress.
  ///
  /// In pt, this message translates to:
  /// **'{cups}/{goal} copos · {ml} ml'**
  String hydrationProgress(int cups, int goal, int ml);

  /// No description provided for @hydrationAddCup.
  ///
  /// In pt, this message translates to:
  /// **'+1 copo (250 ml)'**
  String get hydrationAddCup;

  /// No description provided for @hydrationGoalMetBadge.
  ///
  /// In pt, this message translates to:
  /// **'Meta de água batida hoje!'**
  String get hydrationGoalMetBadge;

  /// No description provided for @hydrationBonusLine.
  ///
  /// In pt, this message translates to:
  /// **'Meta diária de hidratação batida'**
  String get hydrationBonusLine;

  /// No description provided for @dietTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nutrição & Dieta'**
  String get dietTitle;

  /// No description provided for @dietSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Check-in diário de consistência alimentar (sem contagem neurótica).'**
  String get dietSubtitle;

  /// No description provided for @dietOnTrackButton.
  ///
  /// In pt, this message translates to:
  /// **'Plano cumprido'**
  String get dietOnTrackButton;

  /// No description provided for @dietPartialButton.
  ///
  /// In pt, this message translates to:
  /// **'Parcial / Equilibrado'**
  String get dietPartialButton;

  /// No description provided for @dietDoneOnTrack.
  ///
  /// In pt, this message translates to:
  /// **'Check-in de hoje: Plano alimentar cumprido'**
  String get dietDoneOnTrack;

  /// No description provided for @dietDonePartial.
  ///
  /// In pt, this message translates to:
  /// **'Check-in de hoje: Alimentação parcial / equilibrada'**
  String get dietDonePartial;

  /// No description provided for @sleepLoggedToday.
  ///
  /// In pt, this message translates to:
  /// **'Último registro hoje: {hours} h'**
  String sleepLoggedToday(String hours);

  /// No description provided for @activitiesCatalogSection.
  ///
  /// In pt, this message translates to:
  /// **'Catálogo de Hábitos & Práticas'**
  String get activitiesCatalogSection;

  /// No description provided for @activitiesCustomButton.
  ///
  /// In pt, this message translates to:
  /// **'Registrar outra atividade'**
  String get activitiesCustomButton;

  /// No description provided for @customActivityTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova Atividade'**
  String get customActivityTitle;

  /// No description provided for @customActivityNameLabel.
  ///
  /// In pt, this message translates to:
  /// **'O que você praticou?'**
  String get customActivityNameLabel;

  /// No description provided for @customActivityNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: Aula de violão, conversa com amigo, trilha...'**
  String get customActivityNameHint;

  /// No description provided for @customActivityDefaultName.
  ///
  /// In pt, this message translates to:
  /// **'Prática focada'**
  String get customActivityDefaultName;

  /// No description provided for @customActivityAttributeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Atributo trabalhado'**
  String get customActivityAttributeLabel;

  /// No description provided for @customActivityDurationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Duração (minutos)'**
  String get customActivityDurationLabel;

  /// No description provided for @customActivityIntensityLabel.
  ///
  /// In pt, this message translates to:
  /// **'Intensidade'**
  String get customActivityIntensityLabel;

  /// No description provided for @intensityLightLabel.
  ///
  /// In pt, this message translates to:
  /// **'Leve'**
  String get intensityLightLabel;

  /// No description provided for @intensityModerateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Moderada'**
  String get intensityModerateLabel;

  /// No description provided for @intensityHardLabel.
  ///
  /// In pt, this message translates to:
  /// **'Intensa'**
  String get intensityHardLabel;

  /// No description provided for @customActivitySubmit.
  ///
  /// In pt, this message translates to:
  /// **'Concluir e receber XP'**
  String get customActivitySubmit;

  /// No description provided for @activityRewardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Atividade Concluída!'**
  String get activityRewardTitle;

  /// No description provided for @activityRewardBaseLine.
  ///
  /// In pt, this message translates to:
  /// **'{name} ({minutes} min)'**
  String activityRewardBaseLine(String name, int minutes);

  /// No description provided for @exerciseGuideTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Como executar'**
  String get exerciseGuideTooltip;

  /// No description provided for @exerciseGuideTitle.
  ///
  /// In pt, this message translates to:
  /// **'Guia de Execução'**
  String get exerciseGuideTitle;

  /// No description provided for @exerciseGuideStepsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Passo a passo & Postura'**
  String get exerciseGuideStepsTitle;

  /// No description provided for @exerciseGuideSpriteNote.
  ///
  /// In pt, this message translates to:
  /// **'Ilustração em pixel art do movimento em breve.'**
  String get exerciseGuideSpriteNote;

  /// No description provided for @dailyCurveNote.
  ///
  /// In pt, this message translates to:
  /// **'Fôlego do Dia: parte do esforço entrou na curva diária de recuperação deste atributo. Seus recordes, missões e bônus continuam valendo 100%!'**
  String get dailyCurveNote;

  /// No description provided for @arenaBannerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arena da Forja'**
  String get arenaBannerTitle;

  /// No description provided for @arenaBannerSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Desafie campeões NPC para conquistar títulos e cosméticos (sem ganho de XP)'**
  String get arenaBannerSubtitle;

  /// No description provided for @arenaTokensBadge.
  ///
  /// In pt, this message translates to:
  /// **'Fichas hoje: {remaining}/{total}'**
  String arenaTokensBadge(int remaining, int total);

  /// No description provided for @arenaChampionsBadge.
  ///
  /// In pt, this message translates to:
  /// **'Campeões: {defeated}/{total}'**
  String arenaChampionsBadge(int defeated, int total);

  /// No description provided for @heroCustomizeButton.
  ///
  /// In pt, this message translates to:
  /// **'Títulos & Cosméticos'**
  String get heroCustomizeButton;

  /// No description provided for @heroTitlesSection.
  ///
  /// In pt, this message translates to:
  /// **'Títulos de Combate'**
  String get heroTitlesSection;

  /// No description provided for @heroCosmeticsSection.
  ///
  /// In pt, this message translates to:
  /// **'Cosméticos de Herói'**
  String get heroCosmeticsSection;

  /// No description provided for @heroUnequip.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum (desequipar)'**
  String get heroUnequip;

  /// No description provided for @heroLockedHint.
  ///
  /// In pt, this message translates to:
  /// **'Derrote {npc} na Arena para desbloquear'**
  String heroLockedHint(String npc);

  /// No description provided for @arenaScreenTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arena da Forja'**
  String get arenaScreenTitle;

  /// No description provided for @arenaTokensExplain.
  ///
  /// In pt, this message translates to:
  /// **'2 entradas grátis/dia + 1 por treino + 1 por missão diária + 1 por hábito de saúde.'**
  String get arenaTokensExplain;

  /// No description provided for @arenaNoTokens.
  ///
  /// In pt, this message translates to:
  /// **'Sem fichas de Arena disponíveis hoje. Conclua um treino, missão ou meta de saúde para ganhar mais!'**
  String get arenaNoTokens;

  /// No description provided for @arenaRecommendedLevel.
  ///
  /// In pt, this message translates to:
  /// **'Nv. rec. {level}'**
  String arenaRecommendedLevel(int level);

  /// No description provided for @arenaChallengeButton.
  ///
  /// In pt, this message translates to:
  /// **'Desafiar (1 ficha)'**
  String get arenaChallengeButton;

  /// No description provided for @arenaVictoriesCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Ainda não derrotado} =1{1 vitória} other{{count} vitórias}}'**
  String arenaVictoriesCount(int count);

  /// No description provided for @arenaRewardLabel.
  ///
  /// In pt, this message translates to:
  /// **'Recompensa: {title} · {cosmetic}'**
  String arenaRewardLabel(String title, String cosmetic);

  /// No description provided for @combatTurnLabel.
  ///
  /// In pt, this message translates to:
  /// **'Turno {turn}'**
  String combatTurnLabel(int turn);

  /// No description provided for @combatHpLabel.
  ///
  /// In pt, this message translates to:
  /// **'PV'**
  String get combatHpLabel;

  /// No description provided for @combatFocusLabel.
  ///
  /// In pt, this message translates to:
  /// **'FOCO'**
  String get combatFocusLabel;

  /// No description provided for @combatActionBasic.
  ///
  /// In pt, this message translates to:
  /// **'Golpe'**
  String get combatActionBasic;

  /// No description provided for @combatActionDefend.
  ///
  /// In pt, this message translates to:
  /// **'Defender'**
  String get combatActionDefend;

  /// No description provided for @combatActionInspiration.
  ///
  /// In pt, this message translates to:
  /// **'Inspiração ({count})'**
  String combatActionInspiration(int count);

  /// No description provided for @combatLogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Registro de Batalha'**
  String get combatLogTitle;

  /// No description provided for @combatLogHeroBasic.
  ///
  /// In pt, this message translates to:
  /// **'Seu golpe causou {dmg} de dano{crit}.'**
  String combatLogHeroBasic(int dmg, String crit);

  /// No description provided for @combatLogHeroSkill.
  ///
  /// In pt, this message translates to:
  /// **'{skill} causou {dmg} de dano{crit}!'**
  String combatLogHeroSkill(String skill, int dmg, String crit);

  /// No description provided for @combatLogHeroSkillHeal.
  ///
  /// In pt, this message translates to:
  /// **'{skill} causou {dmg} de dano e curou {heal} PV!'**
  String combatLogHeroSkillHeal(String skill, int dmg, int heal);

  /// No description provided for @combatLogHeroDefend.
  ///
  /// In pt, this message translates to:
  /// **'Postura defensiva (+{heal} PV, +Foco).'**
  String combatLogHeroDefend(int heal);

  /// No description provided for @combatLogHeroInspiration.
  ///
  /// In pt, this message translates to:
  /// **'Inspiração Heroica! Crítico devastador de {dmg} de dano!'**
  String combatLogHeroInspiration(int dmg);

  /// No description provided for @combatLogEnemyGuard.
  ///
  /// In pt, this message translates to:
  /// **'O oponente ergueu guarda e recuperou {heal} PV.'**
  String combatLogEnemyGuard(int heal);

  /// No description provided for @combatLogEnemyStunned.
  ///
  /// In pt, this message translates to:
  /// **'O oponente está atordoado e perdeu o turno!'**
  String get combatLogEnemyStunned;

  /// No description provided for @combatLogEnemyDodged.
  ///
  /// In pt, this message translates to:
  /// **'O oponente esquivou do seu ataque!'**
  String get combatLogEnemyDodged;

  /// No description provided for @combatLogHeroDodged.
  ///
  /// In pt, this message translates to:
  /// **'Você esquivou do ataque inimigo!'**
  String get combatLogHeroDodged;

  /// No description provided for @combatVictoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Vitória na Arena!'**
  String get combatVictoryTitle;

  /// No description provided for @combatDefeatTitle.
  ///
  /// In pt, this message translates to:
  /// **'Derrota na Arena'**
  String get combatDefeatTitle;

  /// No description provided for @combatDefeatBody.
  ///
  /// In pt, this message translates to:
  /// **'O oponente prevaleceu desta vez. Fortaleça seus atributos com treinos e hábitos reais e volte mais forte!'**
  String get combatDefeatBody;

  /// No description provided for @combatUnlockedReward.
  ///
  /// In pt, this message translates to:
  /// **'Recompensas Desbloqueadas!'**
  String get combatUnlockedReward;

  /// No description provided for @combatAlreadyUnlocked.
  ///
  /// In pt, this message translates to:
  /// **'Recompensas deste campeão já estão na sua coleção.'**
  String get combatAlreadyUnlocked;

  /// No description provided for @combatEquipNow.
  ///
  /// In pt, this message translates to:
  /// **'Equipar agora'**
  String get combatEquipNow;

  /// No description provided for @combatBackToArena.
  ///
  /// In pt, this message translates to:
  /// **'Voltar à Arena'**
  String get combatBackToArena;

  /// No description provided for @heroClassSection.
  ///
  /// In pt, this message translates to:
  /// **'Classe do Herói'**
  String get heroClassSection;

  /// No description provided for @heroClassAuto.
  ///
  /// In pt, this message translates to:
  /// **'Automática (Emergente: {className})'**
  String heroClassAuto(String className);

  /// No description provided for @heroClassUnlockedHint.
  ///
  /// In pt, this message translates to:
  /// **'Habilidade: {skill}'**
  String heroClassUnlockedHint(String skill);

  /// No description provided for @heroClassLockedHint.
  ///
  /// In pt, this message translates to:
  /// **'Requer {attr1} ≥ {score} e {attr2} ≥ {score}'**
  String heroClassLockedHint(String attr1, String attr2, int score);

  /// No description provided for @heroTournamentLockedHint.
  ///
  /// In pt, this message translates to:
  /// **'Vença o {tournament} para desbloquear'**
  String heroTournamentLockedHint(String tournament);

  /// No description provided for @arenaTabDuels.
  ///
  /// In pt, this message translates to:
  /// **'Duelos 1v1'**
  String get arenaTabDuels;

  /// No description provided for @arenaTabTournaments.
  ///
  /// In pt, this message translates to:
  /// **'Torneios'**
  String get arenaTabTournaments;

  /// No description provided for @tournamentRoundsBadge.
  ///
  /// In pt, this message translates to:
  /// **'{rounds} rodadas'**
  String tournamentRoundsBadge(int rounds);

  /// No description provided for @tournamentRoundProgress.
  ///
  /// In pt, this message translates to:
  /// **'Rodada {current}/{total}'**
  String tournamentRoundProgress(int current, int total);

  /// No description provided for @tournamentEnterButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar no Torneio (1 ficha)'**
  String get tournamentEnterButton;

  /// No description provided for @tournamentNextRoundTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rodada {round} Concluída!'**
  String tournamentNextRoundTitle(int round);

  /// No description provided for @tournamentNextRoundBody.
  ///
  /// In pt, this message translates to:
  /// **'Você recupera +35% de PV e +50% de Foco antes do próximo oponente.'**
  String get tournamentNextRoundBody;

  /// No description provided for @tournamentNextRoundButton.
  ///
  /// In pt, this message translates to:
  /// **'Avançar para a Rodada {next}'**
  String tournamentNextRoundButton(int next);

  /// No description provided for @tournamentVictoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Campeão do Torneio!'**
  String get tournamentVictoryTitle;

  /// No description provided for @navCombat.
  ///
  /// In pt, this message translates to:
  /// **'Combate'**
  String get navCombat;

  /// No description provided for @combatHubTitle.
  ///
  /// In pt, this message translates to:
  /// **'Central de Combate'**
  String get combatHubTitle;

  /// No description provided for @combatHubSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Ponha seus atributos reais à prova em duelos, torneios e masmorras (sem ganho de XP — recompensas de prestígio).'**
  String get combatHubSubtitle;

  /// No description provided for @combatBackToHub.
  ///
  /// In pt, this message translates to:
  /// **'Voltar aos Modos'**
  String get combatBackToHub;

  /// No description provided for @combatModeDuelsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arena de Duelos (1v1)'**
  String get combatModeDuelsTitle;

  /// No description provided for @combatModeDuelsDescription.
  ///
  /// In pt, this message translates to:
  /// **'Duelos táticos 1v1 por turnos contra os campeões da Forja. Role o d20 + seu atributo principal contra a Classe de Armadura (CA) do inimigo, use sua habilidade de classe e conquiste títulos e cosméticos exclusivos.'**
  String get combatModeDuelsDescription;

  /// No description provided for @combatModeDuelsButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar na Arena 1v1'**
  String get combatModeDuelsButton;

  /// No description provided for @combatModeTournamentsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Torneios da Forja (Gauntlet)'**
  String get combatModeTournamentsTitle;

  /// No description provided for @combatModeTournamentsBadge.
  ///
  /// In pt, this message translates to:
  /// **'Torneios: {won}/{total}'**
  String combatModeTournamentsBadge(int won, int total);

  /// No description provided for @combatModeTournamentsDescription.
  ///
  /// In pt, this message translates to:
  /// **'Chaves eliminatórias de múltiplas rodadas em sequência. Os adversários escalam de poder a cada liga e seu herói recupera apenas parte do PV (+35%) e Foco (+50%) entre as lutas.'**
  String get combatModeTournamentsDescription;

  /// No description provided for @combatModeTournamentsButton.
  ///
  /// In pt, this message translates to:
  /// **'Ver Chaves de Torneio'**
  String get combatModeTournamentsButton;

  /// No description provided for @combatModeDungeonsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Masmorras Profundas (Dungeons)'**
  String get combatModeDungeonsTitle;

  /// No description provided for @combatModeDungeonsBadge.
  ///
  /// In pt, this message translates to:
  /// **'Masmorras: {completed}/{total}'**
  String combatModeDungeonsBadge(int completed, int total);

  /// No description provided for @combatModeDungeonsDescription.
  ///
  /// In pt, this message translates to:
  /// **'Explore salas perigosas com armadilhas, enigmas arcanos e provações que testam seus 6 atributos no d20 antes de enfrentar o Chefe da masmorra.'**
  String get combatModeDungeonsDescription;

  /// No description provided for @combatModeDungeonsButton.
  ///
  /// In pt, this message translates to:
  /// **'Explorar Masmorras'**
  String get combatModeDungeonsButton;

  /// No description provided for @combatArmorClassLabel.
  ///
  /// In pt, this message translates to:
  /// **'CA {ac}'**
  String combatArmorClassLabel(int ac);

  /// No description provided for @combatD20CritTitle.
  ///
  /// In pt, this message translates to:
  /// **'20 NATURAL! ACERTO CRÍTICO (2× DANO)!'**
  String get combatD20CritTitle;

  /// No description provided for @combatD20FumbleTitle.
  ///
  /// In pt, this message translates to:
  /// **'1 NATURAL! FALHA ABSURDA!'**
  String get combatD20FumbleTitle;

  /// No description provided for @combatD20HitTitle.
  ///
  /// In pt, this message translates to:
  /// **'ACERTOU! (Total {total} vs CA {ac})'**
  String combatD20HitTitle(int total, int ac);

  /// No description provided for @combatD20MissTitle.
  ///
  /// In pt, this message translates to:
  /// **'ERROU! (Total {total} vs CA {ac})'**
  String combatD20MissTitle(int total, int ac);

  /// No description provided for @combatD20Formula.
  ///
  /// In pt, this message translates to:
  /// **'d20 ({roll}) + {attr} ({mod}) + Prof (+{prof}) = {total} vs {targetLabel} {target}'**
  String combatD20Formula(
    int roll,
    String attr,
    String mod,
    int prof,
    int total,
    String targetLabel,
    int target,
  );

  /// No description provided for @combatLogHeroFumble.
  ///
  /// In pt, this message translates to:
  /// **'FALHA ABSURDA (1 no d20)! Você abriu a guarda e sofreu {dmg} de dano!'**
  String combatLogHeroFumble(int dmg);

  /// No description provided for @dungeonEnterButton.
  ///
  /// In pt, this message translates to:
  /// **'Explorar Masmorra (1 ficha)'**
  String get dungeonEnterButton;

  /// No description provided for @dungeonRoomsBadge.
  ///
  /// In pt, this message translates to:
  /// **'{rooms} salas + Chefe'**
  String dungeonRoomsBadge(int rooms);

  /// No description provided for @dungeonRoomProgress.
  ///
  /// In pt, this message translates to:
  /// **'Sala {current}/{total}'**
  String dungeonRoomProgress(int current, int total);

  /// No description provided for @dungeonDifficultyLabel.
  ///
  /// In pt, this message translates to:
  /// **'CD {dc}'**
  String dungeonDifficultyLabel(int dc);

  /// No description provided for @dungeonRoomCheckButton.
  ///
  /// In pt, this message translates to:
  /// **'Rolar d20 + {attr} (CD {dc})'**
  String dungeonRoomCheckButton(String attr, int dc);

  /// No description provided for @dungeonRoomBypassButton.
  ///
  /// In pt, this message translates to:
  /// **'Contornar com Cautela (-5% PV, -3 Foco)'**
  String get dungeonRoomBypassButton;

  /// No description provided for @dungeonRoomBlessingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Provação Superada!'**
  String get dungeonRoomBlessingTitle;

  /// No description provided for @dungeonRoomBlessingBody.
  ///
  /// In pt, this message translates to:
  /// **'Seu domínio de {attr} abriu caminho! Você recuperou +{hp} PV, +Foco e ganhou +1 Benção para o Chefe.'**
  String dungeonRoomBlessingBody(String attr, int hp);

  /// No description provided for @dungeonRoomTrapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Armadilha Acionada!'**
  String get dungeonRoomTrapTitle;

  /// No description provided for @dungeonRoomTrapBody.
  ///
  /// In pt, this message translates to:
  /// **'A provação cobrou seu preço: você sofreu {dmg} de dano ao atravessar a sala.'**
  String dungeonRoomTrapBody(int dmg);

  /// No description provided for @dungeonRoomBypassTitle.
  ///
  /// In pt, this message translates to:
  /// **'Passagem Cautelosa'**
  String get dungeonRoomBypassTitle;

  /// No description provided for @dungeonRoomBypassBody.
  ///
  /// In pt, this message translates to:
  /// **'Você contornou o perigo pelo caminho longo, gastando {dmg} PV e 3 de Foco.'**
  String dungeonRoomBypassBody(int dmg);

  /// No description provided for @dungeonNextRoomButton.
  ///
  /// In pt, this message translates to:
  /// **'Avançar para a Sala {next}'**
  String dungeonNextRoomButton(int next);

  /// No description provided for @dungeonEnterBossButton.
  ///
  /// In pt, this message translates to:
  /// **'Enfrentar o Chefe da Masmorra'**
  String get dungeonEnterBossButton;

  /// No description provided for @dungeonVictoryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Masmorra Conquistada!'**
  String get dungeonVictoryTitle;

  /// No description provided for @heroDungeonLockedHint.
  ///
  /// In pt, this message translates to:
  /// **'Conquiste {dungeon} para desbloquear'**
  String heroDungeonLockedHint(String dungeon);

  /// No description provided for @testerButtonLabel.
  ///
  /// In pt, this message translates to:
  /// **'Modo Tester'**
  String get testerButtonLabel;

  /// No description provided for @testerActiveBadge.
  ///
  /// In pt, this message translates to:
  /// **'TESTER ATIVO'**
  String get testerActiveBadge;

  /// No description provided for @testerSheetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Painel de Tester (Sandbox)'**
  String get testerSheetTitle;

  /// No description provided for @testerSheetSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Edite atributos, fichas e o dado d20 em memória para testar combates e classes sem alterar seu histórico real de XP.'**
  String get testerSheetSubtitle;

  /// No description provided for @testerEnableSwitch.
  ///
  /// In pt, this message translates to:
  /// **'Ativar atributos de Tester'**
  String get testerEnableSwitch;

  /// No description provided for @testerInfiniteTokens.
  ///
  /// In pt, this message translates to:
  /// **'Fichas de Combate Infinitas'**
  String get testerInfiniteTokens;

  /// No description provided for @testerInspirationLabel.
  ///
  /// In pt, this message translates to:
  /// **'Inspiração Heroica'**
  String get testerInspirationLabel;

  /// No description provided for @testerDiceModeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Rolagem do Dado d20'**
  String get testerDiceModeTitle;

  /// No description provided for @testerDiceRandom.
  ///
  /// In pt, this message translates to:
  /// **'Aleatório (1d20)'**
  String get testerDiceRandom;

  /// No description provided for @testerDiceForce20.
  ///
  /// In pt, this message translates to:
  /// **'Forçar 20 (Crítico)'**
  String get testerDiceForce20;

  /// No description provided for @testerDiceForce1.
  ///
  /// In pt, this message translates to:
  /// **'Forçar 1 (Falha Absurda)'**
  String get testerDiceForce1;

  /// No description provided for @testerPresetNovice.
  ///
  /// In pt, this message translates to:
  /// **'Iniciante (10)'**
  String get testerPresetNovice;

  /// No description provided for @testerPresetBalanced.
  ///
  /// In pt, this message translates to:
  /// **'Veterano (16)'**
  String get testerPresetBalanced;

  /// No description provided for @testerPresetLegend.
  ///
  /// In pt, this message translates to:
  /// **'Lenda (22)'**
  String get testerPresetLegend;

  /// No description provided for @testerResetButton.
  ///
  /// In pt, this message translates to:
  /// **'Voltar aos Atributos Reais'**
  String get testerResetButton;

  /// No description provided for @appearanceTabLook.
  ///
  /// In pt, this message translates to:
  /// **'Aparência (Visual)'**
  String get appearanceTabLook;

  /// No description provided for @appearanceTabHonors.
  ///
  /// In pt, this message translates to:
  /// **'Classe & Títulos'**
  String get appearanceTabHonors;

  /// No description provided for @appearancePresetsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Arquétipos Pré-Prontos'**
  String get appearancePresetsTitle;

  /// No description provided for @appearanceSkinTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tom de Pele'**
  String get appearanceSkinTitle;

  /// No description provided for @appearanceEyesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Olhos & Cicatriz'**
  String get appearanceEyesTitle;

  /// No description provided for @appearanceEyeColorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cor dos Olhos'**
  String get appearanceEyeColorTitle;

  /// No description provided for @appearanceHairTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cabelo / Elmo'**
  String get appearanceHairTitle;

  /// No description provided for @appearanceHairColorTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cor do Cabelo'**
  String get appearanceHairColorTitle;

  /// No description provided for @appearanceBeardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Barba'**
  String get appearanceBeardTitle;

  /// No description provided for @appearanceTorsoTitle.
  ///
  /// In pt, this message translates to:
  /// **'Camisa / Peitoral'**
  String get appearanceTorsoTitle;

  /// No description provided for @appearanceLegsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Calças / Grevas'**
  String get appearanceLegsTitle;

  /// No description provided for @appearanceBootsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Calçado / Botas'**
  String get appearanceBootsTitle;

  /// No description provided for @appearanceBackTitle.
  ///
  /// In pt, this message translates to:
  /// **'Capa & Arma nas Costas'**
  String get appearanceBackTitle;

  /// No description provided for @appearanceTintTitle.
  ///
  /// In pt, this message translates to:
  /// **'Paleta da Armadura / Roupa'**
  String get appearanceTintTitle;

  /// No description provided for @appearanceCustomizeButton.
  ///
  /// In pt, this message translates to:
  /// **'Editar Aparência do Herói'**
  String get appearanceCustomizeButton;

  /// No description provided for @settingsSound.
  ///
  /// In pt, this message translates to:
  /// **'Áudio & Efeitos'**
  String get settingsSound;

  /// No description provided for @settingsSoundEffects.
  ///
  /// In pt, this message translates to:
  /// **'Efeitos Sonoros (Retro SFX)'**
  String get settingsSoundEffects;

  /// No description provided for @settingsSoundHint.
  ///
  /// In pt, this message translates to:
  /// **'Dado, golpes, descobertas, botões e treinos.'**
  String get settingsSoundHint;

  /// No description provided for @settingsMusic.
  ///
  /// In pt, this message translates to:
  /// **'Música'**
  String get settingsMusic;

  /// No description provided for @settingsMusicHint.
  ///
  /// In pt, this message translates to:
  /// **'Toca na História e no Combate. Nas outras abas fica em silêncio, para não atrapalhar o seu treino.'**
  String get settingsMusicHint;

  /// No description provided for @d20DialogTapToRoll.
  ///
  /// In pt, this message translates to:
  /// **'TOQUE NO DADO PARA ROLAR'**
  String get d20DialogTapToRoll;

  /// No description provided for @d20DialogRolling.
  ///
  /// In pt, this message translates to:
  /// **'Rolando na mesa de pedra...'**
  String get d20DialogRolling;

  /// No description provided for @d20DialogTapToContinue.
  ///
  /// In pt, this message translates to:
  /// **'Toque para executar o golpe!'**
  String get d20DialogTapToContinue;

  /// No description provided for @d20DialogInspiredBanner.
  ///
  /// In pt, this message translates to:
  /// **'INSPIRAÇÃO HEROICA! CRÍTICO GARANTIDO (20)'**
  String get d20DialogInspiredBanner;

  /// No description provided for @settingsBackup.
  ///
  /// In pt, this message translates to:
  /// **'Backup & Dados'**
  String get settingsBackup;

  /// No description provided for @settingsBackupExportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exportar Backup (JSON)'**
  String get settingsBackupExportTitle;

  /// No description provided for @settingsBackupExportHint.
  ///
  /// In pt, this message translates to:
  /// **'Salva treinos, herói, rotinas e XP em arquivo/área de transferência para proteger seus dados no PWA.'**
  String get settingsBackupExportHint;

  /// No description provided for @settingsBackupExportSuccessClipboard.
  ///
  /// In pt, this message translates to:
  /// **'Backup copiado para a área de transferência!'**
  String get settingsBackupExportSuccessClipboard;

  /// No description provided for @settingsBackupExportSuccessDownload.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo .json baixado e copiado para a área de transferência!'**
  String get settingsBackupExportSuccessDownload;

  /// No description provided for @settingsBackupRestoreTitle.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar Backup (JSON)'**
  String get settingsBackupRestoreTitle;

  /// No description provided for @settingsBackupRestoreHint.
  ///
  /// In pt, this message translates to:
  /// **'Importa um snapshot JSON exportado anteriormente, substituindo o estado atual.'**
  String get settingsBackupRestoreHint;

  /// No description provided for @settingsBackupPasteLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cole aqui o conteúdo do backup (.json)'**
  String get settingsBackupPasteLabel;

  /// No description provided for @settingsBackupPasteFromClipboard.
  ///
  /// In pt, this message translates to:
  /// **'Colar da Área de Transferência'**
  String get settingsBackupPasteFromClipboard;

  /// No description provided for @settingsBackupPreviewSummary.
  ///
  /// In pt, this message translates to:
  /// **'Herói: {hero} · Treinos: {workouts} · Registros XP: {xpCount}'**
  String settingsBackupPreviewSummary(String hero, int workouts, int xpCount);

  /// No description provided for @settingsBackupConfirmButton.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar e Substituir Dados'**
  String get settingsBackupConfirmButton;

  /// No description provided for @settingsBackupRestoreSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Backup restaurado com sucesso!'**
  String get settingsBackupRestoreSuccess;

  /// No description provided for @settingsBackupInvalidError.
  ///
  /// In pt, this message translates to:
  /// **'JSON de backup inválido ou incompatível.'**
  String get settingsBackupInvalidError;

  /// No description provided for @combatLogLegendaryCounter.
  ///
  /// In pt, this message translates to:
  /// **'Contra-golpe relâmpago! Você sofreu {dmg} de dano.'**
  String combatLogLegendaryCounter(int dmg);

  /// No description provided for @combatLogLegendaryBleedTick.
  ///
  /// In pt, this message translates to:
  /// **'Cortes amaldiçoados sangram ({dmg} de dano).'**
  String combatLogLegendaryBleedTick(int dmg);

  /// No description provided for @combatLogLegendaryPhaseShift.
  ///
  /// In pt, this message translates to:
  /// **'Despertar Lendário! O chefe muda de forma e recupera +{heal} PV.'**
  String combatLogLegendaryPhaseShift(int heal);

  /// No description provided for @combatLogLegendaryPlateBroken.
  ///
  /// In pt, this message translates to:
  /// **'Placa de armadura rachada!'**
  String get combatLogLegendaryPlateBroken;

  /// No description provided for @combatLogLegendaryBarrierPierced.
  ///
  /// In pt, this message translates to:
  /// **'O véu protetor foi rompido!'**
  String get combatLogLegendaryBarrierPierced;

  /// No description provided for @combatLogLegendaryFocusDrain.
  ///
  /// In pt, this message translates to:
  /// **'Pressão sombria drenou {dmg} de Foco!'**
  String combatLogLegendaryFocusDrain(int dmg);

  /// No description provided for @combatLogLegendarySurge.
  ///
  /// In pt, this message translates to:
  /// **'Surto Lendário! O chefe desencadeou {dmg} de dano massivo!'**
  String combatLogLegendarySurge(int dmg);

  /// No description provided for @combatModeLegendaryTitle.
  ///
  /// In pt, this message translates to:
  /// **'Chefes Semanais Lendários (18)'**
  String get combatModeLegendaryTitle;

  /// No description provided for @combatModeLegendaryBadge.
  ///
  /// In pt, this message translates to:
  /// **'18 CHEFES · 0 XP'**
  String get combatModeLegendaryBadge;

  /// No description provided for @combatModeLegendaryDescription.
  ///
  /// In pt, this message translates to:
  /// **'Enfrente o Soberano Lendário desta semana com mecânicas únicas de D&D 5e. Seus treinos e hábitos reais enfraquecem o chefe. Ative o Modo Tester para desafiar todos os 18!'**
  String get combatModeLegendaryDescription;

  /// No description provided for @combatModeLegendaryEnterButton.
  ///
  /// In pt, this message translates to:
  /// **'Ver Chefes Lendários'**
  String get combatModeLegendaryEnterButton;

  /// No description provided for @storyWeaknessSealsLabel.
  ///
  /// In pt, this message translates to:
  /// **'Selos de Enfraquecimento: {seals}/7'**
  String storyWeaknessSealsLabel(int seals);

  /// No description provided for @storyChronicleEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma cena registrada ainda. Escolha um caminho ou escreva sua ação!'**
  String get storyChronicleEmpty;

  /// No description provided for @storyInputHint.
  ///
  /// In pt, this message translates to:
  /// **'O que seu herói faz agora? (texto livre...)'**
  String get storyInputHint;

  /// No description provided for @storySendAction.
  ///
  /// In pt, this message translates to:
  /// **'Agir'**
  String get storySendAction;

  /// No description provided for @storyRerollInspiration.
  ///
  /// In pt, this message translates to:
  /// **'Gastar 1 Inspiração para Re-rolar d20 ({count} disp.)'**
  String storyRerollInspiration(int count);

  /// No description provided for @legendaryThisWeekBadge.
  ///
  /// In pt, this message translates to:
  /// **'CHEFE DESTA SEMANA'**
  String get legendaryThisWeekBadge;

  /// No description provided for @legendaryTesterAllBadge.
  ///
  /// In pt, this message translates to:
  /// **'TODOS OS 18 LENDÁRIOS (TESTER)'**
  String get legendaryTesterAllBadge;

  /// No description provided for @legendaryLockedTesterHint.
  ///
  /// In pt, this message translates to:
  /// **'Ative o Modo Tester para treinar contra outros chefes fora da rotação da semana.'**
  String get legendaryLockedTesterHint;

  /// No description provided for @legendaryFightButton.
  ///
  /// In pt, this message translates to:
  /// **'Enfrentar Lendário'**
  String get legendaryFightButton;

  /// No description provided for @workoutResumeBadge.
  ///
  /// In pt, this message translates to:
  /// **'TREINO EM ANDAMENTO'**
  String get workoutResumeBadge;

  /// No description provided for @workoutResumeHint.
  ///
  /// In pt, this message translates to:
  /// **'Seu progresso está salvo automaticamente. Continue de onde parou a qualquer momento.'**
  String get workoutResumeHint;

  /// No description provided for @workoutResumeButton.
  ///
  /// In pt, this message translates to:
  /// **'Retomar Treino'**
  String get workoutResumeButton;

  /// No description provided for @workoutMinimizeTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Minimizar treino (mantém tudo salvo)'**
  String get workoutMinimizeTooltip;

  /// No description provided for @workoutActiveExistsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Treino já em andamento'**
  String get workoutActiveExistsTitle;

  /// No description provided for @workoutActiveExistsBody.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem \"{title}\" aberto. Deseja retomá-lo ou descartá-lo para iniciar um novo?'**
  String workoutActiveExistsBody(String title);

  /// No description provided for @workoutDiscardAndStart.
  ///
  /// In pt, this message translates to:
  /// **'Descartar e Iniciar Novo'**
  String get workoutDiscardAndStart;

  /// No description provided for @settingsAiTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mestre de Jogo (IA · BYOK)'**
  String get settingsAiTitle;

  /// No description provided for @settingsAiHint.
  ///
  /// In pt, this message translates to:
  /// **'Cole sua chave da API Gemini (salva apenas neste aparelho) para ativar narração livre por IA no Modo História. Sem chave ou sem sinal, o app usa o Narrador Offline.'**
  String get settingsAiHint;

  /// No description provided for @settingsAiKeyLabel.
  ///
  /// In pt, this message translates to:
  /// **'Chave da API Gemini'**
  String get settingsAiKeyLabel;

  /// No description provided for @settingsAiModelLabel.
  ///
  /// In pt, this message translates to:
  /// **'Modelo Gemini'**
  String get settingsAiModelLabel;

  /// No description provided for @settingsAiSaveButton.
  ///
  /// In pt, this message translates to:
  /// **'Salvar Chave'**
  String get settingsAiSaveButton;

  /// No description provided for @settingsAiClearButton.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get settingsAiClearButton;

  /// No description provided for @settingsAiSavedToast.
  ///
  /// In pt, this message translates to:
  /// **'Configuração da IA salva neste aparelho!'**
  String get settingsAiSavedToast;

  /// No description provided for @settingsAiStatusActive.
  ///
  /// In pt, this message translates to:
  /// **'IA ATIVA'**
  String get settingsAiStatusActive;

  /// No description provided for @settingsAiStatusOffline.
  ///
  /// In pt, this message translates to:
  /// **'MODO OFFLINE'**
  String get settingsAiStatusOffline;

  /// No description provided for @settingsAiTestButton.
  ///
  /// In pt, this message translates to:
  /// **'Testar'**
  String get settingsAiTestButton;

  /// No description provided for @settingsAiTesting.
  ///
  /// In pt, this message translates to:
  /// **'Testando...'**
  String get settingsAiTesting;

  /// No description provided for @settingsAiTestSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Conectado! Mestre IA pronto para narrar.'**
  String get settingsAiTestSuccess;

  /// No description provided for @settingsAiTestFailed.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao conectar: {reason}'**
  String settingsAiTestFailed(String reason);

  /// No description provided for @storyModeAiBadge.
  ///
  /// In pt, this message translates to:
  /// **'MESTRE IA'**
  String get storyModeAiBadge;

  /// No description provided for @storyModeOfflineBadge.
  ///
  /// In pt, this message translates to:
  /// **'OFFLINE'**
  String get storyModeOfflineBadge;

  /// No description provided for @storyAiOffline.
  ///
  /// In pt, this message translates to:
  /// **'A IA não narrou esta cena.'**
  String get storyAiOffline;

  /// No description provided for @storyAiStillOffline.
  ///
  /// In pt, this message translates to:
  /// **'Tentamos agora e a IA ainda não respondeu.'**
  String get storyAiStillOffline;

  /// No description provided for @storyAiRetryButton.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para online'**
  String get storyAiRetryButton;

  /// No description provided for @aiFailLimit.
  ///
  /// In pt, this message translates to:
  /// **'A chave chegou ao limite de uso do Google. O limite por minuto volta logo; o do dia, só no dia seguinte.'**
  String get aiFailLimit;

  /// No description provided for @aiFailKey.
  ///
  /// In pt, this message translates to:
  /// **'O Google recusou a chave. Confira em Configurações.'**
  String get aiFailKey;

  /// No description provided for @aiFailBusy.
  ///
  /// In pt, this message translates to:
  /// **'O servidor do Google está cheio ou demorou demais.'**
  String get aiFailBusy;

  /// No description provided for @aiFailNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Parece que falta conexão com a internet.'**
  String get aiFailNetwork;

  /// No description provided for @aiFailOther.
  ///
  /// In pt, this message translates to:
  /// **'A resposta veio com defeito.'**
  String get aiFailOther;

  /// No description provided for @survivalDay.
  ///
  /// In pt, this message translates to:
  /// **'Dia {day} · {period}'**
  String survivalDay(int day, String period);

  /// No description provided for @survivalTitle.
  ///
  /// In pt, this message translates to:
  /// **'Dia e bolsa'**
  String get survivalTitle;

  /// No description provided for @survivalDayHelp.
  ///
  /// In pt, this message translates to:
  /// **'O dia passa sozinho com as cenas. Viagens e ações demoradas gastam mais tempo. Virar a noite sem dormir cansa.'**
  String get survivalDayHelp;

  /// No description provided for @survivalCoins.
  ///
  /// In pt, this message translates to:
  /// **'Moedas'**
  String get survivalCoins;

  /// No description provided for @survivalCoinsHelp.
  ///
  /// In pt, this message translates to:
  /// **'Você ganha em lutas, trabalhos e na história. Gasta em comida, estalagem e subornos.'**
  String get survivalCoinsHelp;

  /// No description provided for @survivalProvisions.
  ///
  /// In pt, this message translates to:
  /// **'Provisões'**
  String get survivalProvisions;

  /// No description provided for @survivalProvisionsHelp.
  ///
  /// In pt, this message translates to:
  /// **'Cada uma é uma refeição, com água. Você come uma sozinho antes de dormir, se tiver.'**
  String get survivalProvisionsHelp;

  /// No description provided for @survivalHunger.
  ///
  /// In pt, this message translates to:
  /// **'Fome'**
  String get survivalHunger;

  /// No description provided for @survivalHungerHelp.
  ///
  /// In pt, this message translates to:
  /// **'Uma refeição por dia basta.'**
  String get survivalHungerHelp;

  /// No description provided for @survivalHungerNotice.
  ///
  /// In pt, this message translates to:
  /// **'{level}: as lutas da história começam com −{health}% de vida, e seu dano cai {power}%'**
  String survivalHungerNotice(String level, int health, int power);

  /// No description provided for @survivalEat.
  ///
  /// In pt, this message translates to:
  /// **'Comer'**
  String get survivalEat;

  /// No description provided for @survivalBuy.
  ///
  /// In pt, this message translates to:
  /// **'Comprar comida ({price} moedas)'**
  String survivalBuy(int price);

  /// No description provided for @survivalWork.
  ///
  /// In pt, this message translates to:
  /// **'Trabalhar (+{pay} moedas)'**
  String survivalWork(int pay);

  /// No description provided for @survivalNoShop.
  ///
  /// In pt, this message translates to:
  /// **'Não há onde comprar ou trabalhar aqui. Procure uma rua, um mercado ou uma taverna.'**
  String get survivalNoShop;

  /// No description provided for @survivalWorkHelp.
  ///
  /// In pt, this message translates to:
  /// **'Uma vez por dia, enquanto há luz. Leva algumas horas.'**
  String get survivalWorkHelp;

  /// No description provided for @storyChangeDay.
  ///
  /// In pt, this message translates to:
  /// **'Amanhece o dia {day}'**
  String storyChangeDay(int day);

  /// No description provided for @storyChangeHunger.
  ///
  /// In pt, this message translates to:
  /// **'Fome: {level}'**
  String storyChangeHunger(String level);

  /// No description provided for @storyChangeCoins.
  ///
  /// In pt, this message translates to:
  /// **'{amount} {count, plural, one{moeda} other{moedas}}'**
  String storyChangeCoins(String amount, int count);

  /// No description provided for @storyChangeProvisions.
  ///
  /// In pt, this message translates to:
  /// **'{amount} {count, plural, one{provisão} other{provisões}}'**
  String storyChangeProvisions(String amount, int count);

  /// No description provided for @fatigueTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cansaço'**
  String get fatigueTitle;

  /// No description provided for @fatigueNotice.
  ///
  /// In pt, this message translates to:
  /// **'{level}: as lutas da história começam com −{health}% de vida, e seu dano cai {power}%'**
  String fatigueNotice(String level, int health, int power);

  /// No description provided for @fatigueEffect.
  ///
  /// In pt, this message translates to:
  /// **'As lutas da história começam com −{health}% de vida, e seu dano cai {power}%.'**
  String fatigueEffect(int health, int power);

  /// No description provided for @fatigueHelp.
  ///
  /// In pt, this message translates to:
  /// **'Cada luta cansa, e uma luta difícil cansa mais. O fôlego volta com cenas sem luta, com as horas, dormindo na história ou registrando seu sono de verdade no app.'**
  String get fatigueHelp;

  /// No description provided for @storyChangeSetback.
  ///
  /// In pt, this message translates to:
  /// **'Consequência: {setback}'**
  String storyChangeSetback(String setback);

  /// No description provided for @storyChangeFatigue.
  ///
  /// In pt, this message translates to:
  /// **'Seu corpo: {level}'**
  String storyChangeFatigue(String level);

  /// No description provided for @navStory.
  ///
  /// In pt, this message translates to:
  /// **'História'**
  String get navStory;

  /// No description provided for @storyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Crônicas da Forja'**
  String get storyTitle;

  /// No description provided for @storyCombatContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar a história'**
  String get storyCombatContinue;

  /// No description provided for @activitySectionTraining.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get activitySectionTraining;

  /// No description provided for @activitySectionHealth.
  ///
  /// In pt, this message translates to:
  /// **'Saúde'**
  String get activitySectionHealth;

  /// No description provided for @activitySectionFocus.
  ///
  /// In pt, this message translates to:
  /// **'Foco'**
  String get activitySectionFocus;

  /// No description provided for @activitySectionHabits.
  ///
  /// In pt, this message translates to:
  /// **'Hábitos'**
  String get activitySectionHabits;

  /// No description provided for @aiRefusedCommandTitle.
  ///
  /// In pt, this message translates to:
  /// **'A IA recusou este comando'**
  String get aiRefusedCommandTitle;

  /// No description provided for @aiRefusedCommandBody.
  ///
  /// In pt, this message translates to:
  /// **'O narrador não aceitou continuar com essa ação. Nada mudou na história e nenhum dado foi rolado. Escreva de outro jeito ou escolha outra ação.'**
  String get aiRefusedCommandBody;

  /// No description provided for @aiRefusedSceneTitle.
  ///
  /// In pt, this message translates to:
  /// **'A IA recusou esta cena'**
  String get aiRefusedSceneTitle;

  /// No description provided for @aiRefusedSceneBody.
  ///
  /// In pt, this message translates to:
  /// **'A IA não quis narrar este trecho. O resultado do dado ou da luta continua valendo, e o narrador offline contou a cena no lugar dela.'**
  String get aiRefusedSceneBody;

  /// No description provided for @aiRefusedConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get aiRefusedConfirm;

  /// No description provided for @storyGradeDisaster.
  ///
  /// In pt, this message translates to:
  /// **'1 NATURAL! DESASTRE'**
  String get storyGradeDisaster;

  /// No description provided for @storyGradeFailure.
  ///
  /// In pt, this message translates to:
  /// **'Falha'**
  String get storyGradeFailure;

  /// No description provided for @storyGradeCostlySuccess.
  ///
  /// In pt, this message translates to:
  /// **'Sucesso, com um preço'**
  String get storyGradeCostlySuccess;

  /// No description provided for @storyGradeSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Sucesso'**
  String get storyGradeSuccess;

  /// No description provided for @storyGradeTriumph.
  ///
  /// In pt, this message translates to:
  /// **'20 NATURAL! TRIUNFO'**
  String get storyGradeTriumph;

  /// No description provided for @storyCheckMark.
  ///
  /// In pt, this message translates to:
  /// **'Marca'**
  String get storyCheckMark;

  /// No description provided for @storyCheckOtherDie.
  ///
  /// In pt, this message translates to:
  /// **'o outro dado deu {roll}'**
  String storyCheckOtherDie(int roll);

  /// No description provided for @storyCheckAdvantage.
  ///
  /// In pt, this message translates to:
  /// **'VANTAGEM: sua fama ajuda (2 dados, vale o maior)'**
  String get storyCheckAdvantage;

  /// No description provided for @storyCheckDisadvantage.
  ///
  /// In pt, this message translates to:
  /// **'DESVANTAGEM: sua fama pesa (2 dados, vale o menor)'**
  String get storyCheckDisadvantage;

  /// No description provided for @storyCheckContinue.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver o que acontece'**
  String get storyCheckContinue;

  /// No description provided for @storyCheckAccept.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar o resultado'**
  String get storyCheckAccept;

  /// No description provided for @storyFightButton.
  ///
  /// In pt, this message translates to:
  /// **'Entrar na luta'**
  String get storyFightButton;

  /// No description provided for @storyChangeMark.
  ///
  /// In pt, this message translates to:
  /// **'Nova Marca: {name}'**
  String storyChangeMark(String name);

  /// No description provided for @appearanceNew.
  ///
  /// In pt, this message translates to:
  /// **'Quem apareceu'**
  String get appearanceNew;

  /// No description provided for @appearanceBack.
  ///
  /// In pt, this message translates to:
  /// **'De volta'**
  String get appearanceBack;

  /// No description provided for @appearanceOpponent.
  ///
  /// In pt, this message translates to:
  /// **'Quem você enfrenta'**
  String get appearanceOpponent;

  /// No description provided for @storyChangeMood.
  ///
  /// In pt, this message translates to:
  /// **'{name} {mood}'**
  String storyChangeMood(String name, String mood);

  /// No description provided for @storyChangeDied.
  ///
  /// In pt, this message translates to:
  /// **'{name} morreu'**
  String storyChangeDied(String name);

  /// No description provided for @storyChangeSecret.
  ///
  /// In pt, this message translates to:
  /// **'Descobriram um segredo seu: {note}'**
  String storyChangeSecret(String note);

  /// No description provided for @storyChangeRegion.
  ///
  /// In pt, this message translates to:
  /// **'{region}: {status}'**
  String storyChangeRegion(String region, String status);

  /// No description provided for @storyChangeWound.
  ///
  /// In pt, this message translates to:
  /// **'Ferida: −{penalty} em {attribute} até você se recuperar'**
  String storyChangeWound(int penalty, String attribute);

  /// No description provided for @settingsIntensity.
  ///
  /// In pt, this message translates to:
  /// **'Intensidade da história'**
  String get settingsIntensity;

  /// No description provided for @settingsIntensityHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale para as cenas narradas pela IA. O sexo nunca é explícito.'**
  String get settingsIntensityHint;

  /// No description provided for @intensityGrim.
  ///
  /// In pt, this message translates to:
  /// **'Sombrio: a crueldade existe, mas é só sugerida'**
  String get intensityGrim;

  /// No description provided for @intensityBrutal.
  ///
  /// In pt, this message translates to:
  /// **'Brutal: violência e horror descritos sem filtro'**
  String get intensityBrutal;

  /// No description provided for @storySectionScene.
  ///
  /// In pt, this message translates to:
  /// **'Cena'**
  String get storySectionScene;

  /// No description provided for @storySectionMarks.
  ///
  /// In pt, this message translates to:
  /// **'Marcas'**
  String get storySectionMarks;

  /// No description provided for @storySectionPeople.
  ///
  /// In pt, this message translates to:
  /// **'Pessoas'**
  String get storySectionPeople;

  /// No description provided for @storySectionRealm.
  ///
  /// In pt, this message translates to:
  /// **'Mapa'**
  String get storySectionRealm;

  /// No description provided for @storySectionChronicle.
  ///
  /// In pt, this message translates to:
  /// **'Crônica'**
  String get storySectionChronicle;

  /// No description provided for @marksIntro.
  ///
  /// In pt, this message translates to:
  /// **'Suas ações na história escrevem isto. O tempo não apaga uma Marca, só atos contrários.'**
  String get marksIntro;

  /// No description provided for @marksNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem Marca'**
  String get marksNone;

  /// No description provided for @marksNext.
  ///
  /// In pt, this message translates to:
  /// **'{points} pts para {name}'**
  String marksNext(int points, String name);

  /// No description provided for @marksSecret.
  ///
  /// In pt, this message translates to:
  /// **'SEGREDO'**
  String get marksSecret;

  /// No description provided for @marksSecretHint.
  ///
  /// In pt, this message translates to:
  /// **'A parte apagada da barra só você sabe. Ela não muda os testes.'**
  String get marksSecretHint;

  /// No description provided for @marksEffect.
  ///
  /// In pt, this message translates to:
  /// **'{intent}: {effect}'**
  String marksEffect(String intent, String effect);

  /// No description provided for @checkAdvantageShort.
  ///
  /// In pt, this message translates to:
  /// **'vantagem'**
  String get checkAdvantageShort;

  /// No description provided for @checkDisadvantageShort.
  ///
  /// In pt, this message translates to:
  /// **'desvantagem'**
  String get checkDisadvantageShort;

  /// No description provided for @woundsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Feridas e cicatrizes'**
  String get woundsTitle;

  /// No description provided for @woundsNone.
  ///
  /// In pt, this message translates to:
  /// **'Seu corpo ainda não guarda nada desta história.'**
  String get woundsNone;

  /// No description provided for @woundOpen.
  ///
  /// In pt, this message translates to:
  /// **'Ferida: −{penalty} em {attribute}'**
  String woundOpen(int penalty, String attribute);

  /// No description provided for @woundHealing.
  ///
  /// In pt, this message translates to:
  /// **'Cura com {done}/{total} atividades de {attribute}, ou sozinha em {date}'**
  String woundHealing(int done, int total, String attribute, String date);

  /// No description provided for @woundCause.
  ///
  /// In pt, this message translates to:
  /// **'Causada por {name}'**
  String woundCause(String name);

  /// No description provided for @scarTitle.
  ///
  /// In pt, this message translates to:
  /// **'Cicatriz: {attribute}'**
  String scarTitle(String attribute);

  /// No description provided for @attributeWounded.
  ///
  /// In pt, this message translates to:
  /// **'{score} ferido'**
  String attributeWounded(int score);

  /// No description provided for @secretsTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que ninguém sabe'**
  String get secretsTitle;

  /// No description provided for @peopleHere.
  ///
  /// In pt, this message translates to:
  /// **'Por perto'**
  String get peopleHere;

  /// No description provided for @peopleAway.
  ///
  /// In pt, this message translates to:
  /// **'Longe daqui'**
  String get peopleAway;

  /// No description provided for @peopleDead.
  ///
  /// In pt, this message translates to:
  /// **'Mortos'**
  String get peopleDead;

  /// No description provided for @peopleEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém cruzou o seu caminho ainda. As pessoas da história aparecem aqui.'**
  String get peopleEmpty;

  /// No description provided for @peopleRemembers.
  ///
  /// In pt, this message translates to:
  /// **'Lembra de você'**
  String get peopleRemembers;

  /// No description provided for @peopleNoMemory.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não viu nada que você fez.'**
  String get peopleNoMemory;

  /// No description provided for @bondHeroPromised.
  ///
  /// In pt, this message translates to:
  /// **'Você prometeu: {note}'**
  String bondHeroPromised(String note);

  /// No description provided for @bondHeroOwes.
  ///
  /// In pt, this message translates to:
  /// **'Você deve: {note}'**
  String bondHeroOwes(String note);

  /// No description provided for @bondNpcOwes.
  ///
  /// In pt, this message translates to:
  /// **'Deve a você: {note}'**
  String bondNpcOwes(String note);

  /// No description provided for @realmRegions.
  ///
  /// In pt, this message translates to:
  /// **'Regiões'**
  String get realmRegions;

  /// No description provided for @realmPowers.
  ///
  /// In pt, this message translates to:
  /// **'Poderes'**
  String get realmPowers;

  /// No description provided for @realmFacts.
  ///
  /// In pt, this message translates to:
  /// **'O que todos sabem'**
  String get realmFacts;

  /// No description provided for @realmYouAreHere.
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ ESTÁ AQUI'**
  String get realmYouAreHere;

  /// No description provided for @realmHolder.
  ///
  /// In pt, this message translates to:
  /// **'Domínio: {name}'**
  String realmHolder(String name);

  /// No description provided for @realmNoHolder.
  ///
  /// In pt, this message translates to:
  /// **'Sem dono'**
  String get realmNoHolder;

  /// No description provided for @realmHeldBy.
  ///
  /// In pt, this message translates to:
  /// **'Nas mãos de {name}'**
  String realmHeldBy(String name);

  /// No description provided for @chronicleWeek.
  ///
  /// In pt, this message translates to:
  /// **'Semana {week} de {year}'**
  String chronicleWeek(String week, String year);

  /// No description provided for @chronicleMore.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar mais antigas'**
  String get chronicleMore;

  /// No description provided for @marksKnownAs.
  ///
  /// In pt, this message translates to:
  /// **'Para os outros: {name}'**
  String marksKnownAs(String name);

  /// No description provided for @storyEventBadge.
  ///
  /// In pt, this message translates to:
  /// **'Imprevisto'**
  String get storyEventBadge;

  /// No description provided for @secretTitle.
  ///
  /// In pt, this message translates to:
  /// **'O segredo das Fornalhas'**
  String get secretTitle;

  /// No description provided for @secretNone.
  ///
  /// In pt, this message translates to:
  /// **'Algo nas Fornalhas não fecha. Preste atenção ao que as pessoas evitam dizer.'**
  String get secretNone;

  /// No description provided for @secretProgress.
  ///
  /// In pt, this message translates to:
  /// **'{found} de {total} pistas'**
  String secretProgress(int found, int total);

  /// No description provided for @realmPlaces.
  ///
  /// In pt, this message translates to:
  /// **'Lugares: {places}'**
  String realmPlaces(String places);

  /// No description provided for @storyChangeClue.
  ///
  /// In pt, this message translates to:
  /// **'Você descobriu: {clue}'**
  String storyChangeClue(String clue);

  /// No description provided for @mapProgressPlaces.
  ///
  /// In pt, this message translates to:
  /// **'Lugares descobertos: {count} de {total}'**
  String mapProgressPlaces(int count, int total);

  /// No description provided for @mapProgressFurnaces.
  ///
  /// In pt, this message translates to:
  /// **'Fornalhas acesas: {count} de {total}'**
  String mapProgressFurnaces(int count, int total);

  /// No description provided for @mapHint.
  ///
  /// In pt, this message translates to:
  /// **'Arraste para explorar. Toque num lugar para ver mais.'**
  String get mapHint;

  /// No description provided for @mapTravel.
  ///
  /// In pt, this message translates to:
  /// **'Viajar · {scenes, plural, =1{1 cena} other{{scenes} cenas}}'**
  String mapTravel(int scenes);

  /// No description provided for @mapTravelBusy.
  ///
  /// In pt, this message translates to:
  /// **'Resolva primeiro o que espera por você na Cena.'**
  String get mapTravelBusy;

  /// No description provided for @mapTravelFar.
  ///
  /// In pt, this message translates to:
  /// **'Não há caminho direto daqui. Vá por um lugar vizinho.'**
  String get mapTravelFar;

  /// No description provided for @mapTravelClosed.
  ///
  /// In pt, this message translates to:
  /// **'Passagem fechada: só abre para quem {name} vê com bons olhos.'**
  String mapTravelClosed(String name);

  /// No description provided for @mapOnRoad.
  ///
  /// In pt, this message translates to:
  /// **'Na estrada para {place}: {scenes, plural, =0{você chega na próxima cena} =1{falta 1 cena até chegar} other{faltam {scenes} cenas até chegar}}.'**
  String mapOnRoad(String place, int scenes);

  /// No description provided for @mapFurnaces.
  ///
  /// In pt, this message translates to:
  /// **'Fornalhas'**
  String get mapFurnaces;

  /// No description provided for @mapFurnaceOf.
  ///
  /// In pt, this message translates to:
  /// **'Fornalha de {name}'**
  String mapFurnaceOf(String name);

  /// No description provided for @mapFurnaceDark.
  ///
  /// In pt, this message translates to:
  /// **'apagada'**
  String get mapFurnaceDark;

  /// No description provided for @mapFurnaceOwn.
  ///
  /// In pt, this message translates to:
  /// **'acesa com a sua Brasa'**
  String get mapFurnaceOwn;

  /// No description provided for @mapFurnaceWeak.
  ///
  /// In pt, this message translates to:
  /// **'enfraquecendo: mais uma semana abaixo da meta e ela apaga'**
  String get mapFurnaceWeak;

  /// No description provided for @mapFurnaceBurned.
  ///
  /// In pt, this message translates to:
  /// **'apagou nas suas mãos'**
  String get mapFurnaceBurned;

  /// No description provided for @mapFurnaceKept.
  ///
  /// In pt, this message translates to:
  /// **'acesa por: {name}'**
  String mapFurnaceKept(String name);

  /// No description provided for @mapFurnaceLeft.
  ///
  /// In pt, this message translates to:
  /// **'apagada pela Vigília Muda'**
  String get mapFurnaceLeft;

  /// No description provided for @mapFurnaceDecide.
  ///
  /// In pt, this message translates to:
  /// **'Decidir'**
  String get mapFurnaceDecide;

  /// No description provided for @mapFurnaceRelease.
  ///
  /// In pt, this message translates to:
  /// **'Abrir mão'**
  String get mapFurnaceRelease;

  /// No description provided for @furnaceDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que será da Fornalha de {name}?'**
  String furnaceDialogTitle(String name);

  /// No description provided for @furnaceDialogLater.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get furnaceDialogLater;

  /// No description provided for @furnaceDialogFull.
  ///
  /// In pt, this message translates to:
  /// **'Você já mantém {max} Fornalhas. Abra mão de uma primeiro.'**
  String furnaceDialogFull(int max);

  /// No description provided for @furnaceWaiting.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha de {name} espera a sua decisão'**
  String furnaceWaiting(String name);

  /// No description provided for @emberTitle.
  ///
  /// In pt, this message translates to:
  /// **'A sua Brasa no mundo'**
  String get emberTitle;

  /// No description provided for @emberCount.
  ///
  /// In pt, this message translates to:
  /// **'Fornalhas que você mantém: {count} de {max}'**
  String emberCount(int count, int max);

  /// No description provided for @emberCost.
  ///
  /// In pt, this message translates to:
  /// **'Vida nas lutas da história: −{percent}%'**
  String emberCost(String percent);

  /// No description provided for @emberWeek.
  ///
  /// In pt, this message translates to:
  /// **'Treinos nesta semana: {days} de {goal}. Bater a meta mantém todas acesas.'**
  String emberWeek(int days, int goal);

  /// No description provided for @emberPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausa por lesão, doença ou viagem'**
  String get emberPause;

  /// No description provided for @emberPauseHint.
  ///
  /// In pt, this message translates to:
  /// **'As Fornalhas esperam por você. As semanas da pausa não contam.'**
  String get emberPauseHint;

  /// No description provided for @onbTownTitle.
  ///
  /// In pt, this message translates to:
  /// **'Onde a sua história começa?'**
  String get onbTownTitle;

  /// No description provided for @storyChangeArrived.
  ///
  /// In pt, this message translates to:
  /// **'Você chegou: {place}'**
  String storyChangeArrived(String place);

  /// No description provided for @storyChangePlace.
  ///
  /// In pt, this message translates to:
  /// **'Novo lugar no mapa: {place}'**
  String storyChangePlace(String place);

  /// No description provided for @storyChangeFurnaceOwn.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha de {name} arde com a sua Brasa'**
  String storyChangeFurnaceOwn(String name);

  /// No description provided for @storyChangeFurnaceDark.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha de {name} ficou apagada'**
  String storyChangeFurnaceDark(String name);

  /// No description provided for @storyChangeFurnaceKept.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha de {name} passou para: {keeper}'**
  String storyChangeFurnaceKept(String name, String keeper);

  /// No description provided for @storyChangeFurnaceBurned.
  ///
  /// In pt, this message translates to:
  /// **'A Fornalha de {name} apagou: faltou treino por duas semanas'**
  String storyChangeFurnaceBurned(String name);

  /// No description provided for @campaignTitle.
  ///
  /// In pt, this message translates to:
  /// **'Flagelos daqui'**
  String get campaignTitle;

  /// No description provided for @campaignTargetTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você se prepara para enfrentar'**
  String get campaignTargetTitle;

  /// No description provided for @campaignNoTarget.
  ///
  /// In pt, this message translates to:
  /// **'Toque num lugar do mapa e escolha um Flagelo para enfrentar. Cada dia de treino passa a contar para essa luta.'**
  String get campaignNoTarget;

  /// No description provided for @campaignStars.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 estrela} other{{count} estrelas}} de 5'**
  String campaignStars(int count);

  /// No description provided for @campaignStatusFree.
  ///
  /// In pt, this message translates to:
  /// **'Você o deixou ir'**
  String get campaignStatusFree;

  /// No description provided for @campaignStatusAllied.
  ///
  /// In pt, this message translates to:
  /// **'Seu aliado'**
  String get campaignStatusAllied;

  /// No description provided for @campaignStatusSubdued.
  ///
  /// In pt, this message translates to:
  /// **'Obedece a você'**
  String get campaignStatusSubdued;

  /// No description provided for @campaignStatusDead.
  ///
  /// In pt, this message translates to:
  /// **'Morto'**
  String get campaignStatusDead;

  /// No description provided for @campaignStatusPending.
  ///
  /// In pt, this message translates to:
  /// **'Caído. Espera a sua decisão'**
  String get campaignStatusPending;

  /// No description provided for @campaignStatusTarget.
  ///
  /// In pt, this message translates to:
  /// **'Preparo: {points} de {needed}'**
  String campaignStatusTarget(int points, int needed);

  /// No description provided for @campaignStatusLoose.
  ///
  /// In pt, this message translates to:
  /// **'Ainda solto'**
  String get campaignStatusLoose;

  /// No description provided for @campaignUnwritten.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém sabe ainda como chegar até ele.'**
  String get campaignUnwritten;

  /// No description provided for @campaignOpenSheet.
  ///
  /// In pt, this message translates to:
  /// **'Ver a ficha de {name}'**
  String campaignOpenSheet(String name);

  /// No description provided for @bossSheetPrepare.
  ///
  /// In pt, this message translates to:
  /// **'Preparo'**
  String get bossSheetPrepare;

  /// No description provided for @bossSheetPrepareHint.
  ///
  /// In pt, this message translates to:
  /// **'Cada dia de treino vale 1 ponto, até a sua meta da semana. Descansar nunca tira pontos.'**
  String get bossSheetPrepareHint;

  /// No description provided for @bossSheetTrain.
  ///
  /// In pt, this message translates to:
  /// **'Treine {attribute} enquanto se prepara e comece a luta com vantagem.'**
  String bossSheetTrain(String attribute);

  /// No description provided for @bossSheetTrained.
  ///
  /// In pt, this message translates to:
  /// **'Você treinou {attribute}: vai começar a luta com vantagem.'**
  String bossSheetTrained(String attribute);

  /// No description provided for @bossSheetChoose.
  ///
  /// In pt, this message translates to:
  /// **'Me preparar para ele'**
  String get bossSheetChoose;

  /// No description provided for @bossSheetChosen.
  ///
  /// In pt, this message translates to:
  /// **'Seus treinos contam para esta luta'**
  String get bossSheetChosen;

  /// No description provided for @bossSheetSwitch.
  ///
  /// In pt, this message translates to:
  /// **'Você está se preparando para {name}. Os pontos de lá ficam guardados.'**
  String bossSheetSwitch(String name);

  /// No description provided for @bossSheetStudy.
  ///
  /// In pt, this message translates to:
  /// **'Estudo'**
  String get bossSheetStudy;

  /// No description provided for @bossSheetStudyHint.
  ///
  /// In pt, this message translates to:
  /// **'Descubra na história. Quem luta sem saber nada costuma perder.'**
  String get bossSheetStudyHint;

  /// No description provided for @discoveryBlow.
  ///
  /// In pt, this message translates to:
  /// **'Golpe'**
  String get discoveryBlow;

  /// No description provided for @discoveryWeakness.
  ///
  /// In pt, this message translates to:
  /// **'Fraqueza'**
  String get discoveryWeakness;

  /// No description provided for @discoveryTerritory.
  ///
  /// In pt, this message translates to:
  /// **'Território'**
  String get discoveryTerritory;

  /// No description provided for @discoveryMotive.
  ///
  /// In pt, this message translates to:
  /// **'Motivo'**
  String get discoveryMotive;

  /// No description provided for @discoveryRumor.
  ///
  /// In pt, this message translates to:
  /// **'Só um boato por enquanto. Falta confirmar.'**
  String get discoveryRumor;

  /// No description provided for @bossSheetGoals.
  ///
  /// In pt, this message translates to:
  /// **'O que fazer agora'**
  String get bossSheetGoals;

  /// No description provided for @bossSheetHelp.
  ///
  /// In pt, this message translates to:
  /// **'O que você tem a favor'**
  String get bossSheetHelp;

  /// No description provided for @bossSheetAlly.
  ///
  /// In pt, this message translates to:
  /// **'{name} vai lutar ao seu lado'**
  String bossSheetAlly(String name);

  /// No description provided for @bossSheetContracts.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 contrato quebrado} other{{count} contratos quebrados}}: ele tem menos vida'**
  String bossSheetContracts(int count);

  /// No description provided for @bossSheetHonestDice.
  ///
  /// In pt, this message translates to:
  /// **'Os dados dele já não são viciados'**
  String get bossSheetHonestDice;

  /// No description provided for @bossSheetRelic.
  ///
  /// In pt, this message translates to:
  /// **'Relíquia levada para a luta'**
  String get bossSheetRelic;

  /// No description provided for @bossSheetRelicNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma'**
  String get bossSheetRelicNone;

  /// No description provided for @bossSheetFace.
  ///
  /// In pt, this message translates to:
  /// **'Confronto'**
  String get bossSheetFace;

  /// No description provided for @bossSheetNotReady.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Falta 1 dia de treino} other{Faltam {count} dias de treino}} para você estar pronto.'**
  String bossSheetNotReady(int count);

  /// No description provided for @bossSheetFar.
  ///
  /// In pt, this message translates to:
  /// **'Você está pronto, mas longe. Viaje até: {place}.'**
  String bossSheetFar(String place);

  /// No description provided for @bossSheetWarnBlind.
  ///
  /// In pt, this message translates to:
  /// **'Você sabe pouco sobre ele. A luta vai ser bem mais difícil.'**
  String get bossSheetWarnBlind;

  /// No description provided for @bossSheetWarnLock.
  ///
  /// In pt, this message translates to:
  /// **'A defesa dele continua de pé. Quase nada vai feri-lo.'**
  String get bossSheetWarnLock;

  /// No description provided for @bossSheetLoss.
  ///
  /// In pt, this message translates to:
  /// **'Perder custa metade do Preparo e uma Ferida.'**
  String get bossSheetLoss;

  /// No description provided for @wayFight.
  ///
  /// In pt, this message translates to:
  /// **'Lutar'**
  String get wayFight;

  /// No description provided for @wayParley.
  ///
  /// In pt, this message translates to:
  /// **'Conversar'**
  String get wayParley;

  /// No description provided for @wayDice.
  ///
  /// In pt, this message translates to:
  /// **'Jogar dados'**
  String get wayDice;

  /// No description provided for @wayReunion.
  ///
  /// In pt, this message translates to:
  /// **'Levar Alda até ele'**
  String get wayReunion;

  /// No description provided for @destinyTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que será de {name}?'**
  String destinyTitle(String name);

  /// No description provided for @fateTitle.
  ///
  /// In pt, this message translates to:
  /// **'{name} está à sua mercê'**
  String fateTitle(String name);

  /// No description provided for @fateNote.
  ///
  /// In pt, this message translates to:
  /// **'A luta acabou. O que você faz agora o mundo vai lembrar.'**
  String get fateNote;

  /// No description provided for @fateSpare.
  ///
  /// In pt, this message translates to:
  /// **'Poupar'**
  String get fateSpare;

  /// No description provided for @fateSpareHint.
  ///
  /// In pt, this message translates to:
  /// **'Deixa viver. Pode voltar grato, ou voltar armado.'**
  String get fateSpareHint;

  /// No description provided for @fateExecute.
  ///
  /// In pt, this message translates to:
  /// **'Executar'**
  String get fateExecute;

  /// No description provided for @fateExecuteHint.
  ///
  /// In pt, this message translates to:
  /// **'Termina ali. Mete medo, e alguém pode querer vingança.'**
  String get fateExecuteHint;

  /// No description provided for @fateHumiliate.
  ///
  /// In pt, this message translates to:
  /// **'Humilhar'**
  String get fateHumiliate;

  /// No description provided for @fateHumiliateHint.
  ///
  /// In pt, this message translates to:
  /// **'Vive, mas na vergonha. As pessoas veem, e a pessoa não esquece.'**
  String get fateHumiliateHint;

  /// No description provided for @fateLeave.
  ///
  /// In pt, this message translates to:
  /// **'Ir embora'**
  String get fateLeave;

  /// No description provided for @fateLeaveHint.
  ///
  /// In pt, this message translates to:
  /// **'Dá as costas e deixa como está.'**
  String get fateLeaveHint;

  /// No description provided for @fateWriteHint.
  ///
  /// In pt, this message translates to:
  /// **'Ou escreva o que você faz...'**
  String get fateWriteHint;

  /// No description provided for @fateWriteButton.
  ///
  /// In pt, this message translates to:
  /// **'Fazer'**
  String get fateWriteButton;

  /// No description provided for @destinyForever.
  ///
  /// In pt, this message translates to:
  /// **'Esta escolha é para sempre.'**
  String get destinyForever;

  /// No description provided for @destinyButton.
  ///
  /// In pt, this message translates to:
  /// **'Decidir o destino de {name}'**
  String destinyButton(String name);

  /// No description provided for @destinyAllied.
  ///
  /// In pt, this message translates to:
  /// **'Aliança'**
  String get destinyAllied;

  /// No description provided for @destinyAlliedHint.
  ///
  /// In pt, this message translates to:
  /// **'Você sabe por que ele faz o que faz, e pode oferecer outra coisa.'**
  String get destinyAlliedHint;

  /// No description provided for @destinySubdued.
  ///
  /// In pt, this message translates to:
  /// **'Submissão'**
  String get destinySubdued;

  /// No description provided for @destinySubduedHint.
  ///
  /// In pt, this message translates to:
  /// **'Ele obedece, sem querer. Ninguém esquece quem mandou.'**
  String get destinySubduedHint;

  /// No description provided for @destinyDead.
  ///
  /// In pt, this message translates to:
  /// **'Morte'**
  String get destinyDead;

  /// No description provided for @destinyDeadHint.
  ///
  /// In pt, this message translates to:
  /// **'Acaba aqui. Ele nunca mais volta.'**
  String get destinyDeadHint;

  /// No description provided for @destinyFree.
  ///
  /// In pt, this message translates to:
  /// **'Liberdade'**
  String get destinyFree;

  /// No description provided for @destinyFreeHint.
  ///
  /// In pt, this message translates to:
  /// **'Ele vai embora vivo. O que fizer depois é com ele.'**
  String get destinyFreeHint;

  /// No description provided for @bookButton.
  ///
  /// In pt, this message translates to:
  /// **'Decidir o que fazer com o livro'**
  String get bookButton;

  /// No description provided for @bookTitle.
  ///
  /// In pt, this message translates to:
  /// **'O livro dos contratos'**
  String get bookTitle;

  /// No description provided for @bookBurn.
  ///
  /// In pt, this message translates to:
  /// **'Queimar'**
  String get bookBurn;

  /// No description provided for @bookBurnHint.
  ///
  /// In pt, this message translates to:
  /// **'Todos que assinaram ficam livres, na mesma hora.'**
  String get bookBurnHint;

  /// No description provided for @bookKeep.
  ///
  /// In pt, this message translates to:
  /// **'Ficar com ele'**
  String get bookKeep;

  /// No description provided for @bookKeepHint.
  ///
  /// In pt, this message translates to:
  /// **'+{percent}% de vida nas lutas da história. Essa vida sai de quem assinou.'**
  String bookKeepHint(int percent);

  /// No description provided for @decisionLater.
  ///
  /// In pt, this message translates to:
  /// **'Pensar mais um pouco'**
  String get decisionLater;

  /// No description provided for @tableButton.
  ///
  /// In pt, this message translates to:
  /// **'Ir para a mesa de dados'**
  String get tableButton;

  /// No description provided for @tableTitle.
  ///
  /// In pt, this message translates to:
  /// **'A mesa de {name}'**
  String tableTitle(String name);

  /// No description provided for @tableRules.
  ///
  /// In pt, this message translates to:
  /// **'Vence quem ganhar {rounds} rodadas primeiro. Some mais que a casa: empate é dela. Toque nos dados que quer rolar de novo.'**
  String tableRules(int rounds);

  /// No description provided for @tableLoaded.
  ///
  /// In pt, this message translates to:
  /// **'Os dados dele caem no 6 mais do que deviam.'**
  String get tableLoaded;

  /// No description provided for @tableHonest.
  ///
  /// In pt, this message translates to:
  /// **'Os dados na mão dele são os de Olavo: honestos.'**
  String get tableHonest;

  /// No description provided for @tableHouse.
  ///
  /// In pt, this message translates to:
  /// **'Casa'**
  String get tableHouse;

  /// No description provided for @tableYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get tableYou;

  /// No description provided for @tableTotal.
  ///
  /// In pt, this message translates to:
  /// **'Total: {total}'**
  String tableTotal(int total);

  /// No description provided for @tableRounds.
  ///
  /// In pt, this message translates to:
  /// **'Rodadas: {mine} a {theirs}'**
  String tableRounds(int mine, int theirs);

  /// No description provided for @tableExtra.
  ///
  /// In pt, this message translates to:
  /// **'Rolagens extras: {count}'**
  String tableExtra(int count);

  /// No description provided for @tableMatchChance.
  ///
  /// In pt, this message translates to:
  /// **'Chance de vencer o jogo, jogando bem: {percent}%'**
  String tableMatchChance(int percent);

  /// No description provided for @tableRoundChance.
  ///
  /// In pt, this message translates to:
  /// **'Rolando estes dados, você passa a casa em {percent}% das vezes.'**
  String tableRoundChance(int percent);

  /// No description provided for @tableRoll.
  ///
  /// In pt, this message translates to:
  /// **'Rolar de novo os escolhidos'**
  String get tableRoll;

  /// No description provided for @tableNoRolls.
  ///
  /// In pt, this message translates to:
  /// **'Você já rolou de novo nesta rodada.'**
  String get tableNoRolls;

  /// No description provided for @tableSettle.
  ///
  /// In pt, this message translates to:
  /// **'Parar assim'**
  String get tableSettle;

  /// No description provided for @tableNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima rodada'**
  String get tableNext;

  /// No description provided for @tableRoundWon.
  ///
  /// In pt, this message translates to:
  /// **'Rodada sua.'**
  String get tableRoundWon;

  /// No description provided for @tableRoundLost.
  ///
  /// In pt, this message translates to:
  /// **'Rodada da casa.'**
  String get tableRoundLost;

  /// No description provided for @tableWon.
  ///
  /// In pt, this message translates to:
  /// **'Você venceu a casa.'**
  String get tableWon;

  /// No description provided for @tableLost.
  ///
  /// In pt, this message translates to:
  /// **'A casa venceu.'**
  String get tableLost;

  /// No description provided for @tableFlip.
  ///
  /// In pt, this message translates to:
  /// **'Virar a mesa e lutar'**
  String get tableFlip;

  /// No description provided for @tableFlipHint.
  ///
  /// In pt, this message translates to:
  /// **'Ele vai estar esperando: lutará com os dados viciados.'**
  String get tableFlipHint;

  /// No description provided for @tableDie.
  ///
  /// In pt, this message translates to:
  /// **'Dado {index}: {value}'**
  String tableDie(int index, int value);

  /// No description provided for @tableDieChosen.
  ///
  /// In pt, this message translates to:
  /// **'Dado {index}: {value}, escolhido'**
  String tableDieChosen(int index, int value);

  /// No description provided for @tableLeave.
  ///
  /// In pt, this message translates to:
  /// **'Levantar e voltar depois'**
  String get tableLeave;

  /// No description provided for @combatLockNoticed.
  ///
  /// In pt, this message translates to:
  /// **'Seus golpes quase não o ferem. Só um 20 natural atravessa.'**
  String get combatLockNoticed;

  /// No description provided for @combatRetreat.
  ///
  /// In pt, this message translates to:
  /// **'Recuar'**
  String get combatRetreat;

  /// No description provided for @combatRetreatHint.
  ///
  /// In pt, this message translates to:
  /// **'Recuar custa metade do Preparo e não deixa Ferida.'**
  String get combatRetreatHint;

  /// No description provided for @combatRetreatTitle.
  ///
  /// In pt, this message translates to:
  /// **'Você recuou'**
  String get combatRetreatTitle;

  /// No description provided for @combatRetreatBody.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu inteiro. Ainda falta descobrir como atravessar a defesa dele.'**
  String get combatRetreatBody;

  /// No description provided for @combatAllyUp.
  ///
  /// In pt, this message translates to:
  /// **'{name} luta ao seu lado'**
  String combatAllyUp(String name);

  /// No description provided for @combatAllyHurt.
  ///
  /// In pt, this message translates to:
  /// **'{name} está ferida'**
  String combatAllyHurt(String name);

  /// No description provided for @combatAllyDown.
  ///
  /// In pt, this message translates to:
  /// **'{name} está fora da luta'**
  String combatAllyDown(String name);

  /// No description provided for @combatHouseDie.
  ///
  /// In pt, this message translates to:
  /// **'Dado da casa: {value}'**
  String combatHouseDie(int value);

  /// No description provided for @combatHouseDieLow.
  ///
  /// In pt, this message translates to:
  /// **'A sorte está com você: seus golpes ferem mais.'**
  String get combatHouseDieLow;

  /// No description provided for @combatHouseDieMid.
  ///
  /// In pt, this message translates to:
  /// **'Nada acontece nesta rodada.'**
  String get combatHouseDieMid;

  /// No description provided for @combatHouseDieFive.
  ///
  /// In pt, this message translates to:
  /// **'Ele vai recuperar vida no fim da rodada.'**
  String get combatHouseDieFive;

  /// No description provided for @combatHouseDieSix.
  ///
  /// In pt, this message translates to:
  /// **'Ele vai bater duas vezes. Defender ajuda.'**
  String get combatHouseDieSix;

  /// No description provided for @combatLogAllyStrike.
  ///
  /// In pt, this message translates to:
  /// **'{name} acerta ({damage} de dano)'**
  String combatLogAllyStrike(String name, int damage);

  /// No description provided for @combatLogAllyMissed.
  ///
  /// In pt, this message translates to:
  /// **'{name} erra o golpe'**
  String combatLogAllyMissed(String name);

  /// No description provided for @combatLogAllyBlocks.
  ///
  /// In pt, this message translates to:
  /// **'{name} segura o golpe pesado no seu lugar'**
  String combatLogAllyBlocks(String name);

  /// No description provided for @combatLogAllySteals.
  ///
  /// In pt, this message translates to:
  /// **'{name} aparece onde ele não olhava, e ele perde a vez'**
  String combatLogAllySteals(String name);

  /// No description provided for @combatLogAllyHurt.
  ///
  /// In pt, this message translates to:
  /// **'{name} é ferida'**
  String combatLogAllyHurt(String name);

  /// No description provided for @combatLogAllyFell.
  ///
  /// In pt, this message translates to:
  /// **'{name} cai e sai da luta'**
  String combatLogAllyFell(String name);

  /// No description provided for @combatLogLockHeld.
  ///
  /// In pt, this message translates to:
  /// **'A defesa dele segura quase todo o golpe'**
  String get combatLogLockHeld;

  /// No description provided for @combatLogHouseLuck.
  ///
  /// In pt, this message translates to:
  /// **'O dado da casa ajudou você'**
  String get combatLogHouseLuck;

  /// No description provided for @combatLogHouseHeal.
  ///
  /// In pt, this message translates to:
  /// **'O dado dá 5, e ele recupera {heal} de vida'**
  String combatLogHouseHeal(int heal);

  /// No description provided for @combatLogHouseBlow.
  ///
  /// In pt, this message translates to:
  /// **'O dado dá 6, e ele bate de novo ({damage} de dano)'**
  String combatLogHouseBlow(int damage);

  /// No description provided for @combatLogRetreat.
  ///
  /// In pt, this message translates to:
  /// **'Você recua'**
  String get combatLogRetreat;

  /// No description provided for @combatBeastWonBody.
  ///
  /// In pt, this message translates to:
  /// **'A fera caiu. O que ela carregava agora é seu.'**
  String get combatBeastWonBody;

  /// No description provided for @changeBossSettled.
  ///
  /// In pt, this message translates to:
  /// **'{name}: {destiny}'**
  String changeBossSettled(String name, String destiny);

  /// No description provided for @changeRelic.
  ///
  /// In pt, this message translates to:
  /// **'Relíquia: {name}'**
  String changeRelic(String name);

  /// No description provided for @changeDiscovery.
  ///
  /// In pt, this message translates to:
  /// **'Descoberta ({discovery}) sobre {name}: {text}'**
  String changeDiscovery(String discovery, String name, String text);

  /// No description provided for @changeDiscoveryRumor.
  ///
  /// In pt, this message translates to:
  /// **'Boato ({discovery}) sobre {name}. Falta confirmar'**
  String changeDiscoveryRumor(String discovery, String name);

  /// No description provided for @changeKey.
  ///
  /// In pt, this message translates to:
  /// **'A defesa de {name} já pode ser vencida'**
  String changeKey(String name);

  /// No description provided for @changeAlly.
  ///
  /// In pt, this message translates to:
  /// **'{ally} vai enfrentar {name} com você'**
  String changeAlly(String ally, String name);

  /// No description provided for @changeContract.
  ///
  /// In pt, this message translates to:
  /// **'Contrato quebrado: {name} perdeu parte da força'**
  String changeContract(String name);

  /// No description provided for @changeGoal.
  ///
  /// In pt, this message translates to:
  /// **'Objetivo: {text}'**
  String changeGoal(String text);

  /// No description provided for @changePreparationLost.
  ///
  /// In pt, this message translates to:
  /// **'Seu Preparo contra {name} caiu para {points} de {needed}'**
  String changePreparationLost(String name, int points, int needed);

  /// No description provided for @changeRumor.
  ///
  /// In pt, this message translates to:
  /// **'Você ouviu falar de: {name}'**
  String changeRumor(String name);

  /// No description provided for @changeBookBurned.
  ///
  /// In pt, this message translates to:
  /// **'O livro dos contratos virou cinza'**
  String get changeBookBurned;

  /// No description provided for @changeBookKept.
  ///
  /// In pt, this message translates to:
  /// **'O livro dos contratos está com você'**
  String get changeBookKept;

  /// No description provided for @storyMustDecide.
  ///
  /// In pt, this message translates to:
  /// **'A história espera a sua decisão.'**
  String get storyMustDecide;

  /// No description provided for @storyStageLabel.
  ///
  /// In pt, this message translates to:
  /// **'Cenário: {place}'**
  String storyStageLabel(String place);

  /// No description provided for @combatPoiseLabel.
  ///
  /// In pt, this message translates to:
  /// **'POSTURA'**
  String get combatPoiseLabel;

  /// No description provided for @combatSectionAttack.
  ///
  /// In pt, this message translates to:
  /// **'Atacar'**
  String get combatSectionAttack;

  /// No description provided for @combatSectionTechniques.
  ///
  /// In pt, this message translates to:
  /// **'Técnicas'**
  String get combatSectionTechniques;

  /// No description provided for @combatSectionReact.
  ///
  /// In pt, this message translates to:
  /// **'Reagir'**
  String get combatSectionReact;

  /// No description provided for @combatActionHeavy.
  ///
  /// In pt, this message translates to:
  /// **'Golpe Pesado'**
  String get combatActionHeavy;

  /// No description provided for @combatActionDodge.
  ///
  /// In pt, this message translates to:
  /// **'Esquivar'**
  String get combatActionDodge;

  /// No description provided for @combatActionParry.
  ///
  /// In pt, this message translates to:
  /// **'Aparar'**
  String get combatActionParry;

  /// No description provided for @combatActionFinisher.
  ///
  /// In pt, this message translates to:
  /// **'Golpe Final'**
  String get combatActionFinisher;

  /// No description provided for @combatCaptionGain.
  ///
  /// In pt, this message translates to:
  /// **'+{focus} Foco'**
  String combatCaptionGain(int focus);

  /// No description provided for @combatCaptionCost.
  ///
  /// In pt, this message translates to:
  /// **'{focus} de Foco'**
  String combatCaptionCost(int focus);

  /// No description provided for @combatCaptionHeavy.
  ///
  /// In pt, this message translates to:
  /// **'{focus} de Foco · abre guarda'**
  String combatCaptionHeavy(int focus);

  /// No description provided for @combatCaptionCooldown.
  ///
  /// In pt, this message translates to:
  /// **'Volta em {turns}t'**
  String combatCaptionCooldown(int turns);

  /// No description provided for @combatCaptionLevel.
  ///
  /// In pt, this message translates to:
  /// **'Nível {level}'**
  String combatCaptionLevel(int level);

  /// No description provided for @combatCaptionInspiration.
  ///
  /// In pt, this message translates to:
  /// **'Crítico garantido'**
  String get combatCaptionInspiration;

  /// No description provided for @combatCaptionFinisher.
  ///
  /// In pt, this message translates to:
  /// **'Não erra e ignora armadura'**
  String get combatCaptionFinisher;

  /// No description provided for @combatTellHidden.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não sabe ler este inimigo. Cada golpe que ele mostrar, você aprende.'**
  String get combatTellHidden;

  /// No description provided for @combatTellNew.
  ///
  /// In pt, this message translates to:
  /// **'Golpe novo'**
  String get combatTellNew;

  /// No description provided for @combatTellFeint.
  ///
  /// In pt, this message translates to:
  /// **'Pode ser finta'**
  String get combatTellFeint;

  /// No description provided for @combatStaggeredHint.
  ///
  /// In pt, this message translates to:
  /// **'Ele perdeu o equilíbrio! Este turno é todo seu.'**
  String get combatStaggeredHint;

  /// No description provided for @combatStunnedHint.
  ///
  /// In pt, this message translates to:
  /// **'Ele está atordoado e vai perder a vez.'**
  String get combatStunnedHint;

  /// No description provided for @combatOpeningHint.
  ///
  /// In pt, this message translates to:
  /// **'Abertura: seu próximo ataque dói mais.'**
  String get combatOpeningHint;

  /// No description provided for @combatKindQuick.
  ///
  /// In pt, this message translates to:
  /// **'Golpe rápido'**
  String get combatKindQuick;

  /// No description provided for @combatKindHeavy.
  ///
  /// In pt, this message translates to:
  /// **'Golpe brutal'**
  String get combatKindHeavy;

  /// No description provided for @combatKindSweep.
  ///
  /// In pt, this message translates to:
  /// **'Varredura'**
  String get combatKindSweep;

  /// No description provided for @combatKindGrab.
  ///
  /// In pt, this message translates to:
  /// **'Agarrão'**
  String get combatKindGrab;

  /// No description provided for @combatKindCharge.
  ///
  /// In pt, this message translates to:
  /// **'Preparação'**
  String get combatKindCharge;

  /// No description provided for @combatKindGuard.
  ///
  /// In pt, this message translates to:
  /// **'Guarda fechada'**
  String get combatKindGuard;

  /// No description provided for @combatKindCounter.
  ///
  /// In pt, this message translates to:
  /// **'Contragolpe'**
  String get combatKindCounter;

  /// No description provided for @combatConditionBleed.
  ///
  /// In pt, this message translates to:
  /// **'Sangramento'**
  String get combatConditionBleed;

  /// No description provided for @combatConditionBurn.
  ///
  /// In pt, this message translates to:
  /// **'Queimadura'**
  String get combatConditionBurn;

  /// No description provided for @combatConditionFear.
  ///
  /// In pt, this message translates to:
  /// **'Medo'**
  String get combatConditionFear;

  /// No description provided for @combatConditionSunder.
  ///
  /// In pt, this message translates to:
  /// **'Armadura rachada'**
  String get combatConditionSunder;

  /// No description provided for @combatConditionSlow.
  ///
  /// In pt, this message translates to:
  /// **'Lentidão'**
  String get combatConditionSlow;

  /// No description provided for @combatConditionTurns.
  ///
  /// In pt, this message translates to:
  /// **'{name} · {turns}'**
  String combatConditionTurns(String name, int turns);

  /// No description provided for @combatStatusStrong.
  ///
  /// In pt, this message translates to:
  /// **'Fortalecido · {turns}'**
  String combatStatusStrong(int turns);

  /// No description provided for @combatStatusWeak.
  ///
  /// In pt, this message translates to:
  /// **'Enfraquecido · {turns}'**
  String combatStatusWeak(int turns);

  /// No description provided for @combatStatusYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get combatStatusYou;

  /// No description provided for @combatStatusFoe.
  ///
  /// In pt, this message translates to:
  /// **'Inimigo'**
  String get combatStatusFoe;

  /// No description provided for @combatStatusStunned.
  ///
  /// In pt, this message translates to:
  /// **'Atordoado'**
  String get combatStatusStunned;

  /// No description provided for @combatHelpTitle.
  ///
  /// In pt, this message translates to:
  /// **'Como lutar'**
  String get combatHelpTitle;

  /// No description provided for @combatHelpIntro.
  ///
  /// In pt, this message translates to:
  /// **'O inimigo sempre avisa o que vai fazer. Leia o aviso, descubra que tipo de golpe é e responda.'**
  String get combatHelpIntro;

  /// No description provided for @combatHelpKindsTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que ele faz, o que você faz'**
  String get combatHelpKindsTitle;

  /// No description provided for @combatHelpAnswers.
  ///
  /// In pt, this message translates to:
  /// **'Responda com: {actions}'**
  String combatHelpAnswers(String actions);

  /// No description provided for @combatHelpQuick.
  ///
  /// In pt, this message translates to:
  /// **'Movimento curto, sem aviso longo.'**
  String get combatHelpQuick;

  /// No description provided for @combatHelpHeavy.
  ///
  /// In pt, this message translates to:
  /// **'A arma sobe devagar, com o corpo todo atrás. Aparar não segura.'**
  String get combatHelpHeavy;

  /// No description provided for @combatHelpSweep.
  ///
  /// In pt, this message translates to:
  /// **'O corpo gira e o golpe toma o chão inteiro. Não há para onde esquivar.'**
  String get combatHelpSweep;

  /// No description provided for @combatHelpGrab.
  ///
  /// In pt, this message translates to:
  /// **'Mãos abertas, vem para cima de você. Passa pela defesa.'**
  String get combatHelpGrab;

  /// No description provided for @combatHelpCharge.
  ///
  /// In pt, this message translates to:
  /// **'Junta força para um golpe enorme no turno seguinte. Interrompa.'**
  String get combatHelpCharge;

  /// No description provided for @combatHelpGuard.
  ///
  /// In pt, this message translates to:
  /// **'Se fecha e recupera vida. Golpes comuns quase não entram.'**
  String get combatHelpGuard;

  /// No description provided for @combatHelpCounter.
  ///
  /// In pt, this message translates to:
  /// **'Parado, esperando você atacar. Magia passa.'**
  String get combatHelpCounter;

  /// No description provided for @combatHelpMoreTitle.
  ///
  /// In pt, this message translates to:
  /// **'Para vencer'**
  String get combatHelpMoreTitle;

  /// No description provided for @combatHelpPoise.
  ///
  /// In pt, this message translates to:
  /// **'A barra de Postura enche com golpes fortes e boas respostas. Cheia, ele cai: use o Golpe Final.'**
  String get combatHelpPoise;

  /// No description provided for @combatHelpOpening.
  ///
  /// In pt, this message translates to:
  /// **'Acertar a resposta em cheio cria uma Abertura: o próximo ataque dói mais.'**
  String get combatHelpOpening;

  /// No description provided for @combatHelpHabits.
  ///
  /// In pt, this message translates to:
  /// **'Ele também aprende. Se você repetir sempre a mesma coisa, ele vai punir.'**
  String get combatHelpHabits;

  /// No description provided for @combatHelpFeints.
  ///
  /// In pt, this message translates to:
  /// **'Alguns golpes começam iguais a outros. Depois de cair numa finta, você passa a desconfiar.'**
  String get combatHelpFeints;

  /// No description provided for @combatHelpTension.
  ///
  /// In pt, this message translates to:
  /// **'Lutas longas cansam os dois: do turno {turn} em diante, todo golpe dói mais.'**
  String combatHelpTension(int turn);

  /// No description provided for @combatTechniqueLocked.
  ///
  /// In pt, this message translates to:
  /// **'Você aprende esta técnica no nível {level}.'**
  String combatTechniqueLocked(int level);

  /// No description provided for @combatLastTurnTitle.
  ///
  /// In pt, this message translates to:
  /// **'O que aconteceu'**
  String get combatLastTurnTitle;

  /// No description provided for @combatLogTurn.
  ///
  /// In pt, this message translates to:
  /// **'Turno {turn}'**
  String combatLogTurn(int turn);

  /// No description provided for @combatLogHeroHeavy.
  ///
  /// In pt, this message translates to:
  /// **'Golpe Pesado: {dmg} de dano{crit}!'**
  String combatLogHeroHeavy(int dmg, String crit);

  /// No description provided for @combatLogHeroFinisher.
  ///
  /// In pt, this message translates to:
  /// **'Golpe Final! {dmg} de dano!'**
  String combatLogHeroFinisher(int dmg);

  /// No description provided for @combatLogHeroTechnique.
  ///
  /// In pt, this message translates to:
  /// **'Você usa {skill}.'**
  String combatLogHeroTechnique(String skill);

  /// No description provided for @combatLogHeroTechniqueHeal.
  ///
  /// In pt, this message translates to:
  /// **'Você usa {skill} e recupera {heal} de vida.'**
  String combatLogHeroTechniqueHeal(String skill, int heal);

  /// No description provided for @combatLogHeroParry.
  ///
  /// In pt, this message translates to:
  /// **'Aparou na hora certa: {move}.'**
  String combatLogHeroParry(String move);

  /// No description provided for @combatLogHeroParryLate.
  ///
  /// In pt, this message translates to:
  /// **'Tarde demais para aparar: {move}.'**
  String combatLogHeroParryLate(String move);

  /// No description provided for @combatLogHeroParryWrong.
  ///
  /// In pt, this message translates to:
  /// **'Isto não se apara: {move}.'**
  String combatLogHeroParryWrong(String move);

  /// No description provided for @combatLogHeroEvade.
  ///
  /// In pt, this message translates to:
  /// **'Você saiu da frente: {move}.'**
  String combatLogHeroEvade(String move);

  /// No description provided for @combatLogHeroEvadeLate.
  ///
  /// In pt, this message translates to:
  /// **'Tarde demais para esquivar: {move}.'**
  String combatLogHeroEvadeLate(String move);

  /// No description provided for @combatLogHeroEvadeWrong.
  ///
  /// In pt, this message translates to:
  /// **'Disto não se esquiva: {move}.'**
  String combatLogHeroEvadeWrong(String move);

  /// No description provided for @combatLogHeroWaited.
  ///
  /// In pt, this message translates to:
  /// **'O golpe que você esperava não veio (+Foco).'**
  String get combatLogHeroWaited;

  /// No description provided for @combatLogHeroCondition.
  ///
  /// In pt, this message translates to:
  /// **'Efeito em você: {condition}.'**
  String combatLogHeroCondition(String condition);

  /// No description provided for @combatLogEnemyCondition.
  ///
  /// In pt, this message translates to:
  /// **'Efeito no inimigo: {condition}.'**
  String combatLogEnemyCondition(String condition);

  /// No description provided for @combatLogHeroTick.
  ///
  /// In pt, this message translates to:
  /// **'{condition}: você perde {dmg} de vida.'**
  String combatLogHeroTick(String condition, int dmg);

  /// No description provided for @combatLogEnemyTick.
  ///
  /// In pt, this message translates to:
  /// **'{condition}: o inimigo perde {dmg} de vida.'**
  String combatLogEnemyTick(String condition, int dmg);

  /// No description provided for @combatLogEnemyMove.
  ///
  /// In pt, this message translates to:
  /// **'{move}: {dmg} de dano em você.'**
  String combatLogEnemyMove(String move, int dmg);

  /// No description provided for @combatLogEnemyMoveHeavy.
  ///
  /// In pt, this message translates to:
  /// **'{move} em cheio! {dmg} de dano em você.'**
  String combatLogEnemyMoveHeavy(String move, int dmg);

  /// No description provided for @combatLogEnemyCharge.
  ///
  /// In pt, this message translates to:
  /// **'{move}: o inimigo junta força. O próximo golpe vai ser enorme!'**
  String combatLogEnemyCharge(String move);

  /// No description provided for @combatLogEnemyCounter.
  ///
  /// In pt, this message translates to:
  /// **'{move}: ele esperava o seu ataque. {dmg} de dano em você!'**
  String combatLogEnemyCounter(String move, int dmg);

  /// No description provided for @combatLogEnemyWaited.
  ///
  /// In pt, this message translates to:
  /// **'{move}: ele esperou um ataque que não veio.'**
  String combatLogEnemyWaited(String move);

  /// No description provided for @combatLogEnemyFeeds.
  ///
  /// In pt, this message translates to:
  /// **'O inimigo recupera {heal} de vida com o golpe.'**
  String combatLogEnemyFeeds(int heal);

  /// No description provided for @combatLogEnemyInterrupted.
  ///
  /// In pt, this message translates to:
  /// **'Você interrompeu o golpe dele: {move}!'**
  String combatLogEnemyInterrupted(String move);

  /// No description provided for @combatLogGuardBroken.
  ///
  /// In pt, this message translates to:
  /// **'Guarda quebrada!'**
  String get combatLogGuardBroken;

  /// No description provided for @combatLogEnemyStaggered.
  ///
  /// In pt, this message translates to:
  /// **'O inimigo perdeu o equilíbrio! É a hora do Golpe Final.'**
  String get combatLogEnemyStaggered;

  /// No description provided for @combatPopupParry.
  ///
  /// In pt, this message translates to:
  /// **'APAROU!'**
  String get combatPopupParry;

  /// No description provided for @combatPopupDodge.
  ///
  /// In pt, this message translates to:
  /// **'ESQUIVOU!'**
  String get combatPopupDodge;

  /// No description provided for @combatPopupMiss.
  ///
  /// In pt, this message translates to:
  /// **'ERROU!'**
  String get combatPopupMiss;

  /// No description provided for @combatPopupFumble.
  ///
  /// In pt, this message translates to:
  /// **'FALHA! -{dmg}'**
  String combatPopupFumble(int dmg);

  /// No description provided for @combatPopupCrit.
  ///
  /// In pt, this message translates to:
  /// **'CRÍTICO! -{dmg}'**
  String combatPopupCrit(int dmg);

  /// No description provided for @combatPopupHeal.
  ///
  /// In pt, this message translates to:
  /// **'+{heal} PV'**
  String combatPopupHeal(int heal);

  /// No description provided for @combatPopupStunned.
  ///
  /// In pt, this message translates to:
  /// **'ATORDOADO!'**
  String get combatPopupStunned;

  /// No description provided for @combatPopupStaggered.
  ///
  /// In pt, this message translates to:
  /// **'CAIU!'**
  String get combatPopupStaggered;

  /// No description provided for @combatPopupInterrupted.
  ///
  /// In pt, this message translates to:
  /// **'INTERROMPEU!'**
  String get combatPopupInterrupted;

  /// No description provided for @combatPopupGuardBroken.
  ///
  /// In pt, this message translates to:
  /// **'GUARDA ABERTA!'**
  String get combatPopupGuardBroken;

  /// No description provided for @combatPopupCharge.
  ///
  /// In pt, this message translates to:
  /// **'PREPARANDO...'**
  String get combatPopupCharge;

  /// No description provided for @combatPopupBlocked.
  ///
  /// In pt, this message translates to:
  /// **'BLOQUEOU'**
  String get combatPopupBlocked;

  /// No description provided for @combatPhaseChip.
  ///
  /// In pt, this message translates to:
  /// **'FASE {phase}'**
  String combatPhaseChip(int phase);

  /// No description provided for @combatPlatesChip.
  ///
  /// In pt, this message translates to:
  /// **'ARMADURA {count}'**
  String combatPlatesChip(int count);

  /// No description provided for @combatBarrierChip.
  ///
  /// In pt, this message translates to:
  /// **'VÉU {turns}'**
  String combatBarrierChip(int turns);

  /// No description provided for @d20DialogTapToReact.
  ///
  /// In pt, this message translates to:
  /// **'Toque para reagir!'**
  String get d20DialogTapToReact;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
