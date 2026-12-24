import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/hero_profile.dart';
import 'package:app/core/game/story.dart';
import 'package:app/core/game/world/setbacks.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_engine.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_proposal.dart';
import 'package:app/features/story/application/story_turn_service.dart';
import 'package:app/features/story/domain/story_narrator.dart';

/// Hero of the turns played in tests.
final storyHero = StoryHero(
  profile: HeroProfile(
    name: 'Kaelen',
    form: HeroForm.masculine,
    origin: HeroOrigin.scholar,
    createdAt: DateTime(2026),
  ),
  level: 5,
  characterClass: CharacterClass.paladin,
  scores: {for (final a in Attribute.values) a: 12},
  languageCode: 'pt',
);

/// A roll that works.
final checkResult = WorldEngine.resolveCheck(
  hero: CombatStats.fromHero(
    level: 5,
    characterClass: CharacterClass.paladin,
    attributeScores: {for (final a in Attribute.values) a: 12},
  ),
  attribute: Attribute.charisma,
  target: 10,
  rolls: const [15],
);

/// A roll that does not.
final failedResult = WorldEngine.resolveCheck(
  hero: CombatStats.fromHero(
    level: 5,
    characterClass: CharacterClass.paladin,
    attributeScores: {for (final a in Attribute.values) a: 12},
  ),
  attribute: Attribute.charisma,
  target: 20,
  rolls: const [2],
);

/// A scene of the narrator, with only what a test needs.
StorySceneResponse scriptedScene({
  WorldProposal world = const WorldProposal(),
  bool check = false,
  bool fight = false,
  bool isAi = true,
  StoryEventKind? event,
  String? leadId,
  bool risksFight = false,
  bool isRested = false,
  StorySetback? setback,
  String? setbackNpcId,
  String? fallbackReason,
  List<StoryChoiceOption> choices = const [],
  String narration = 'cena',
}) =>
    StorySceneResponse(
      narration: narration,
      locationName: 'lugar',
      triggerType: check
          ? StoryTriggerType.skillCheck
          : fight
              ? StoryTriggerType.combatTrigger
              : StoryTriggerType.narrative,
      choices: choices,
      world: world,
      isAiGenerated: isAi,
      event: event,
      leadId: leadId,
      setback: setback,
      isRested: isRested,
      setbackNpcId: setbackNpcId,
      fallbackReason: fallbackReason,
      skillCheck: check
          ? StorySkillCheckSpec(
              attribute: Attribute.charisma,
              difficulty: StoryCheckDifficulty.medium,
              difficultyClass: 13,
              intent: CheckIntent.intimidate,
              reason: 'risco',
              risksFight: risksFight,
            )
          : null,
      combatTrigger: fight
          ? const StoryCombatSpec(
              tier: StoryCombatTier.normal,
              opponentId: 'npc_ash_recruit',
                      reason: 'briga',
            )
          : null,
    );

/// Answers with [next] and remembers the last context it was given.
class ScriptedNarrator implements StoryNarrator {
  StorySceneResponse next = scriptedScene();
  StoryNarrationContext? last;

  Future<StorySceneResponse> _answer(StoryNarrationContext context) async {
    last = context;
    return next;
  }

  @override
  Future<StorySceneResponse> advanceScene(StoryNarrationContext context) => _answer(context);

  @override
  Future<StorySceneResponse> narrateSkillCheckOutcome({
    required StoryNarrationContext context,
    required StorySkillCheckSpec check,
    required StoryCheckResult result,
    required bool usedInspirationReroll,
  }) =>
      _answer(context);

  @override
  Future<StorySceneResponse> narrateCombatOutcome({
    required StoryNarrationContext context,
    required StoryCombatSpec combat,
    required CombatEncounter finishedEncounter,
  }) =>
      _answer(context);
}
