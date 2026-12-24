import '../../../core/game/attributes.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../core/game/world/world_map.dart';
import '../../../core/game/world/world_proposal.dart';
import '../../../l10n/game_text.dart';
import 'story_narrator.dart';
import 'story_opening.dart';

/// Offline-first Game Master implementing [StoryNarrator] with localized
/// Dark Fantasy templates and full [StoryEngine] trigger support (`narrative`,
/// `skillCheck`, `combatTrigger`).
class TemplateStoryNarrator implements StoryNarrator {
  const TemplateStoryNarrator();

  bool _isPt(String code) => code.toLowerCase().startsWith('pt');

  @override
  Future<StorySceneResponse> advanceScene(StoryNarrationContext context) async {
    if (context.decision case final decision?) return _tellDecision(context, decision);
    if (context.truth case final truth?) return _tellTruth(context, truth);
    final scene = _advance(context);
    // A roll or a fight comes first; the journey is told with its outcome.
    if (scene.triggerType != StoryTriggerType.narrative) return scene;
    final told = _onJourney(context, scene, keepText: false);
    return context.rumor == null || context.world.trip != null
        ? told
        : told.withRumor(GameText(context.languageCode).rumor(context.rumor!));
  }

  /// What the game wrote is told as it is.
  StorySceneResponse _tellTruth(
    StoryNarrationContext context,
    String truth, {
    StoryTriggerType triggerType = StoryTriggerType.narrative,
    String? summary,
  }) =>
      StorySceneResponse(
        narration: truth,
        locationName: GameText(context.languageCode).regionName(context.world.currentRegion),
        triggerType: triggerType,
        choices: _defaultChoices(_isPt(context.languageCode)),
        memorySummary: summary,
      );

  StorySceneResponse _tellDecision(StoryNarrationContext context, FurnaceDecision decision) {
    final game = GameText(context.languageCode);
    return StorySceneResponse(
      narration: game.t(furnaceTextKey('furnaceTold', decision.fate, decision.keeper)),
      locationName: game.regionName(WorldMap.regionOf(decision.bossId)),
      triggerType: StoryTriggerType.narrative,
      choices: _defaultChoices(_isPt(context.languageCode)),
    );
  }

  /// Tells where the journey stands, instead of [scene] or after it.
  StorySceneResponse _onJourney(
    StoryNarrationContext context,
    StorySceneResponse scene, {
    bool keepText = true,
  }) {
    final trip = context.world.trip;
    if (trip == null) return scene;
    final game = GameText(context.languageCode);
    final name = game.regionName(trip.to);
    if (trip.arrivesNext && StoryOpening.isFirstGate(context.world)) {
      final gate = StoryOpening.gateArrival(context.heroProfile, context.languageCode);
      return keepText ? gate.withNarration('${scene.narration}\n\n${gate.narration}') : gate;
    }
    final path = WorldMap.between(context.world.currentRegion, trip.to);
    final text = (trip.arrivesNext
            ? game.t('travel.arrive').replaceFirst('{lore}', game.regionLore(trip.to))
            : game.t('travel.road.${(path?.kind ?? PathKind.crownRoad).name}'))
        .replaceFirst('{place}', name);
    return scene.withNarration(
      keepText ? '${scene.narration}\n\n$text' : text,
      locationName: trip.arrivesNext ? name : game.t('travel.roadName').replaceFirst('{place}', name),
    );
  }

  StorySceneResponse _advance(StoryNarrationContext context) {
    final pt = _isPt(context.languageCode);
    final game = GameText(context.languageCode);
    final className = game.className(context.effectiveClass);
    final trainedToday = context.habits.trainedAttributesToday;

    // 1. If the player tapped a preset option with an explicit trigger, honor it.
    final choice = context.selectedChoice;
    if (choice != null) {
      if (choice.triggerType == StoryTriggerType.combatTrigger) {
        final tier = choice.combatTier ?? StoryCombatTier.normal;
        final opponentId = choice.opponentId ?? 'npc_ash_recruit';
        return StorySceneResponse(
          narration: pt
              ? '${context.heroProfile.name} avança sem hesitar. A neblina da Forja se rompe e o aço canta — o confronto é inevitável!'
              : '${context.heroProfile.name} steps forward without hesitation. The Forge mist parts and steel sings — combat is inevitable!',
          locationName: pt ? 'Arena das Cinzas' : 'Ashen Crossing',
          triggerType: StoryTriggerType.combatTrigger,
          combatTrigger: StoryCombatSpec(
            tier: tier,
            opponentId: opponentId,
            reason: choice.label,
          ),
          choices: _defaultChoices(pt),
          placeVisited: pt ? 'Arena das Cinzas' : 'Ashen Crossing',
          memorySummary: pt
              ? 'Entrou em combate (${choice.label}).'
              : 'Entered combat (${choice.label}).',
        );
      }
    }

    // 2. Interpret free-text action typed by the player.
    final input = (context.playerInput ?? '').trim().toLowerCase();
    if (input.isNotEmpty) {
      if (_matchesAny(input, const [
        'atacar',
        'lutar',
        'espada',
        'golpear',
        'attack',
        'fight',
        'strike',
        'slash',
      ])) {
        return StorySceneResponse(
          narration: pt
              ? 'Um vigia corrompido emerge da fumaça tentando barrar sua passagem. Sua lâmina responde em reflexo!'
              : 'A corrupted sentinel steps out of the smoke to block your path. Your weapon answers by instinct!',
          locationName: pt ? 'Ponte de Escória' : 'Slag Bridge',
          triggerType: StoryTriggerType.combatTrigger,
          combatTrigger: StoryCombatSpec(
            tier: StoryCombatTier.normal,
            opponentId: _pickNormalOpponent(context.heroLevel),
            reason: pt ? 'Emboscada na Ponte' : 'Bridge Ambush',
          ),
          choices: _defaultChoices(pt),
        );
      }

      final detectedAttr = _inferAttributeFromText(input);
      if (detectedAttr != null) {
        final dc = StoryEngine.computeDifficultyClass(
          context.heroLevel,
          StoryCheckDifficulty.medium,
        );
        return StorySceneResponse(
          narration: pt
              ? 'Sua iniciativa exige precisão sob a névoa de Grindheim. Role 1d20 + ${game.attributeCode(detectedAttr)} contra CD $dc!'
              : 'Your bold move demands precision under the mist. Roll 1d20 + ${game.attributeCode(detectedAttr)} against DC $dc!',
          locationName: pt ? 'Ruínas da Bigorna' : 'Anvil Ruins',
          triggerType: StoryTriggerType.skillCheck,
          skillCheck: StorySkillCheckSpec(
            attribute: detectedAttr,
            difficulty: StoryCheckDifficulty.medium,
            difficultyClass: dc,
            reason: context.playerInput!.trim(),
          ),
          choices: _defaultChoices(pt),
        );
      }

      // Free-form exploration beat advancing campaign memory.
      return StorySceneResponse(
        narration: pt
            ? 'Entre as brasas apagadas, um ferreiro conserta uma lâmina que ninguém vai buscar. Ele fala baixo, sem parar o martelo: quem treina todo dia acaba com a mão mais firme do que quem tem raiva.'
            : 'Among dying embers, a smith mends a blade nobody will come back for. He speaks low, without stopping the hammer: whoever trains every day ends up with a steadier hand than whoever is angry.',
        locationName: pt ? 'Acampamento dos Cinzentos' : 'Ashen Camp',
        triggerType: StoryTriggerType.narrative,
        choices: _defaultChoices(pt),
        placeVisited: pt ? 'Acampamento dos Cinzentos' : 'Ashen Camp',
        world: WorldProposal(
          npcs: [
            ProposedNpc(
              id: 'npc_smith_eldon',
              name: pt ? 'Eldon, Ferreiro das Cinzas' : 'Eldon, Ashen Smith',
              faction: Faction.ashen,
              note: pt ? 'Conversou com o herói enquanto trabalhava.' : 'Talked to the hero while working.',
            ),
          ],
        ),
        memorySummary: pt
            ? 'Conversou com um ferreiro entre as brasas.'
            : 'Talked to a smith among the embers.',
      );
    }

    // 3. Opening scene reacting to the hero's real-world habits today.
    final habitLinePt = trainedToday.isNotEmpty
        ? 'O vapor do seu treino de hoje (${trainedToday.map(game.attributeCode).join(", ")}) ainda pulsa em sua armadura.'
        : 'A fornalha desperta em silêncio. Cada treino ou hábito registrado hoje fortalece o seu caminho.';
    final habitLineEn = trainedToday.isNotEmpty
        ? 'Heat from today\'s training (${trainedToday.map(game.attributeCode).join(", ")}) still surges through your armor.'
        : 'The furnace wakes in silence. Every workout or habit logged today sharpens your edge.';

    final place = game.regionName(context.world.currentRegion);
    return StorySceneResponse(
      narration: pt
          ? '${context.heroProfile.name} ($className · Nv ${context.heroLevel}) acorda em $place, sob chuva de cinzas. $habitLinePt'
          : '${context.heroProfile.name} ($className · Lv ${context.heroLevel}) wakes in $place, beneath falling ash. $habitLineEn',
      locationName: place,
      triggerType: StoryTriggerType.narrative,
      choices: _defaultChoices(pt),
      placeVisited: place,
    );
  }

  @override
  Future<StorySceneResponse> narrateSkillCheckOutcome({
    required StoryNarrationContext context,
    required StorySkillCheckSpec check,
    required StoryCheckResult result,
    required bool usedInspirationReroll,
  }) async =>
      _onJourney(
        context,
        _checkOutcome(context, check, result, usedInspirationReroll: usedInspirationReroll),
      );

  StorySceneResponse _checkOutcome(
    StoryNarrationContext context,
    StorySkillCheckSpec check,
    StoryCheckResult result, {
    required bool usedInspirationReroll,
  }) {
    final pt = _isPt(context.languageCode);
    final game = GameText(context.languageCode);
    if (context.truth case final truth?) {
      return _tellTruth(
        context,
        result.grade == CheckGrade.costlySuccess ? '$truth\n\n${game.t('leadCost')}' : truth,
        summary: check.reason,
      );
    }
    if (context.lead != null) {
      final which = result.grade == CheckGrade.disaster ? 'disaster' : '${context.world.sceneCount % 3}';
      return _tellTruth(context, game.t('leadFail.$which'));
    }
    final rerollNotePt = usedInspirationReroll ? ' (com Inspiração Heroica!) ' : ' ';
    final rerollNoteEn = usedInspirationReroll ? ' (with Heroic Inspiration!) ' : ' ';

    if (result.grade == CheckGrade.triumph) {
      return StorySceneResponse(
        narration: pt
            ? 'CRÍTICO NATURAL (20)$rerollNotePt— ${check.reason}! Um brilho dourado corta a névoa: você domina a situação com perfeição, e quem viu não vai esquecer.'
            : 'NATURAL 20$rerollNoteEn— ${check.reason}! Golden light cleaves the mist: you seize complete control, and whoever saw it will not forget.',
        locationName: pt ? 'Santuário Oculto' : 'Hidden Sanctum',
        triggerType: StoryTriggerType.narrative,
        choices: _defaultChoices(pt),
        memorySummary: pt
            ? 'Sucesso crítico em ${game.attributeCode(check.attribute)}.'
            : 'Critical success on ${game.attributeCode(check.attribute)}.',
      );
    }

    if (result.grade == CheckGrade.success) {
      return StorySceneResponse(
        narration: pt
            ? 'Sucesso (${result.total} vs CD ${result.target})$rerollNotePt— você supera a provação com firmeza e abre caminho pelas sombras.'
            : 'Success (${result.total} vs DC ${result.target})$rerollNoteEn— you overcome the trial cleanly and carve a path through the dark.',
        locationName: pt ? 'Corredor das Runas' : 'Runed Corridor',
        triggerType: StoryTriggerType.narrative,
        choices: _defaultChoices(pt),
      );
    }

    if (result.grade == CheckGrade.costlySuccess) {
      return StorySceneResponse(
        narration: pt
            ? 'Por um fio (${result.total} vs CD ${result.target})$rerollNotePt— você consegue, mas paga por isso: sangue nas pedras, um rastro que qualquer um seguiria e olhos novos nas suas costas.'
            : 'By a thread (${result.total} vs DC ${result.target})$rerollNoteEn— you make it, and you pay for it: blood on the stones, a trail anyone could follow, and new eyes on your back.',
        locationName: pt ? 'Corredor das Runas' : 'Runed Corridor',
        triggerType: StoryTriggerType.narrative,
        choices: _defaultChoices(pt),
      );
    }

    if (result.grade == CheckGrade.disaster) {
      return StorySceneResponse(
        narration: pt
            ? 'FALHA CRÍTICA (1) — A sorte vira as costas e o estrondo ecoa pelas pedras, atraindo um guardião hostil direto para você!'
            : 'CRITICAL FUMBLE (1) — Fortune turns cold and echoes ring off the stone, drawing a hostile guardian straight to you!',
        locationName: pt ? 'Fosso das Cinzas' : 'Ashen Pit',
        triggerType: StoryTriggerType.combatTrigger,
        combatTrigger: StoryCombatSpec(
          tier: StoryCombatTier.normal,
          opponentId: _pickNormalOpponent(context.heroLevel),
          reason: pt ? 'Consequência da Falha Crítica' : 'Critical Fumble Ambush',
        ),
        choices: _defaultChoices(pt),
      );
    }

    return StorySceneResponse(
      narration: pt
          ? 'Falha (${result.total} vs CD ${result.target}) — O obstáculo resiste ao seu avanço, obrigando um recuo tático para encontrar outra brecha.'
          : 'Failed (${result.total} vs DC ${result.target}) — The obstacle holds firm, forcing a tactical step back to seek another angle.',
      locationName: pt ? 'Pátio da Forja' : 'Forge Courtyard',
      triggerType: StoryTriggerType.narrative,
      choices: _defaultChoices(pt),
    );
  }

  @override
  Future<StorySceneResponse> narrateCombatOutcome({
    required StoryNarrationContext context,
    required StoryCombatSpec combat,
    required CombatEncounter finishedEncounter,
  }) async =>
      _onJourney(context, _fightOutcome(context, finishedEncounter));

  StorySceneResponse _fightOutcome(
    StoryNarrationContext context,
    CombatEncounter finishedEncounter,
  ) {
    if (context.truth case final truth?) {
      return _tellTruth(context, truth, triggerType: StoryTriggerType.chapterComplete);
    }
    final pt = _isPt(context.languageCode);
    final game = GameText(context.languageCode);
    final won = finishedEncounter.status == CombatStatus.victory;
    final enemyName = finishedEncounter.isLegendary
        ? game.legendaryBossName(finishedEncounter.opponent.id)
        : game.arenaNpcName(finishedEncounter.opponent.id);

    if (context.fate case final decision? when won) {
      return _tellTruth(
        context,
        game.fateTold(decision.fate),
        triggerType: StoryTriggerType.chapterComplete,
      );
    }

    if (won) {
      return StorySceneResponse(
        narration: pt
            ? 'Vitória em ${finishedEncounter.turn} turnos! $enemyName cai de joelhos diante de ${context.heroProfile.name} (PV restante: ${finishedEncounter.heroHp}/${finishedEncounter.hero.maxHp}). As cinzas se assentam e um novo capítulo da crônica se abre.'
            : 'Victory in ${finishedEncounter.turn} turns! $enemyName falls to one knee before ${context.heroProfile.name} (HP remaining: ${finishedEncounter.heroHp}/${finishedEncounter.hero.maxHp}). The ash settles as a new road opens.',
        locationName: pt ? 'Campo Conquistado' : 'Conquered Ground',
        triggerType: StoryTriggerType.chapterComplete,
        choices: _defaultChoices(pt),
        memorySummary: pt
            ? 'Derrotou $enemyName em combate real (${finishedEncounter.turn} turnos).'
            : 'Defeated $enemyName in live combat (${finishedEncounter.turn} turns).',
      );
    }

    return StorySceneResponse(
      narration: pt
          ? '$enemyName prevaleceu desta vez, mas você escapa pela neblina antes do golpe final. Retorne mais forte com seus treinos reais e desafie novamente quando estiver pronto.'
          : '$enemyName prevailed this time, yet you slip into the mist before the final blow. Return stronger from real-world training and strike back when ready.',
      locationName: pt ? 'Refúgio da Fogueira' : 'Bonfire Refuge',
      triggerType: StoryTriggerType.narrative,
      choices: _defaultChoices(pt),
      memorySummary: pt
          ? 'Recuou taticamente após enfrentar $enemyName.'
          : 'Retreated tactically after facing $enemyName.',
    );
  }

  List<StoryChoiceOption> _defaultChoices(bool pt) {
    return [
      StoryChoiceOption(
        id: 'choice_investigate',
        label: pt ? 'Decifrar glifos antigos (INT)' : 'Decipher ancient glyphs (INT)',
        actionPrompt: pt
            ? 'Examino os glifos na pedra para achar fraquezas ocultas.'
            : 'I inspect the carved glyphs to uncover hidden weaknesses.',
        triggerType: StoryTriggerType.skillCheck,
        attribute: Attribute.intelligence,
        difficulty: StoryCheckDifficulty.medium,
      ),
      StoryChoiceOption(
        id: 'choice_persuade',
        label: pt ? 'Impor respeito ao vigia (CAR)' : 'Command the watchman (CHA)',
        actionPrompt: pt
            ? 'Uso minha presença para dobrar a guarda e arrancar informações.'
            : 'I press my presence to bend the watchman and extract secrets.',
        triggerType: StoryTriggerType.skillCheck,
        attribute: Attribute.charisma,
        difficulty: StoryCheckDifficulty.medium,
        intent: CheckIntent.intimidate,
      ),
      StoryChoiceOption(
        id: 'choice_ambush',
        label: pt ? 'Enfrentar patrulha da Forja' : 'Engage Forge patrol',
        actionPrompt: pt
            ? 'Avanço contra a patrulha inimiga!'
            : 'I charge into the enemy patrol!',
        triggerType: StoryTriggerType.combatTrigger,
        combatTier: StoryCombatTier.normal,
      ),
      StoryChoiceOption(
        id: 'choice_listen',
        label: pt ? 'Ouvir as conversas ao redor (SAB)' : 'Listen to the talk around (WIS)',
        actionPrompt: pt
            ? 'Fico quieto e presto atenção no que dizem à minha volta.'
            : 'I keep quiet and pay attention to what people say around me.',
        triggerType: StoryTriggerType.skillCheck,
        attribute: Attribute.wisdom,
        difficulty: StoryCheckDifficulty.easy,
      ),
    ];
  }

  bool _matchesAny(String text, List<String> keywords) =>
      keywords.any(text.contains);

  Attribute? _inferAttributeFromText(String text) {
    if (_matchesAny(text, const [
      'empurrar',
      'arrombar',
      'força',
      'forca',
      'escalar',
      'break',
      'push',
      'climb',
      'force',
    ])) {
      return Attribute.strength;
    }
    if (_matchesAny(text, const [
      'furtiv',
      'esconder',
      'saltar',
      'pular',
      'desviar',
      'sneak',
      'dodge',
      'leap',
      'stealth',
    ])) {
      return Attribute.dexterity;
    }
    if (_matchesAny(text, const [
      'resistir',
      'veneno',
      'frio',
      'aguentar',
      'endure',
      'resist',
      'poison',
    ])) {
      return Attribute.constitution;
    }
    if (_matchesAny(text, const [
      'ler',
      'decifrar',
      'investigar',
      'runa',
      'estudar',
      'inspect',
      'decipher',
      'rune',
      'investigate',
    ])) {
      return Attribute.intelligence;
    }
    if (_matchesAny(text, const [
      'sentir',
      'perceber',
      'meditar',
      'ouvir',
      'sense',
      'perceive',
      'listen',
      'focus',
    ])) {
      return Attribute.wisdom;
    }
    if (_matchesAny(text, const [
      'persuadir',
      'convencer',
      'intimidar',
      'negociar',
      'blefar',
      'falar',
      'persuade',
      'intimidate',
      'negotiate',
      'talk',
    ])) {
      return Attribute.charisma;
    }
    return null;
  }

  String _pickNormalOpponent(int heroLevel) {
    final eligible = ArenaCatalog.opponents
        .where((o) => o.recommendedLevel <= heroLevel + 2)
        .toList();
    return (eligible.isNotEmpty ? eligible.last : ArenaCatalog.opponents.first)
        .id;
  }
}
