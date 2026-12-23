import '../../../core/game/attributes.dart';
import '../../../core/game/hero_profile.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_proposal.dart';
import '../../../l10n/game_text.dart';
import 'story_narrator.dart';

/// First scene of every campaign: the Counting at the Obsidian Gate.
///
/// Written by hand, so every hero starts from the same question, with or
/// without AI. Only one paragraph changes with the origin.
abstract final class StoryOpening {
  static StorySceneResponse scene(HeroProfile hero, String languageCode) {
    final game = GameText(languageCode);
    return StorySceneResponse(
      narration: game
          .t('opening.text')
          .replaceFirst('{origin}', game.t('opening.origin.${hero.origin.name}')),
      locationName: game.t('opening.place'),
      triggerType: StoryTriggerType.narrative,
      isAuthored: true,
      choices: [
        for (final c in _choices)
          StoryChoiceOption(
            id: c.id,
            label: game.t('opening.choice.${c.id}.label'),
            actionPrompt: game.t('opening.choice.${c.id}.action'),
            triggerType: c.attribute == null
                ? StoryTriggerType.narrative
                : StoryTriggerType.skillCheck,
            attribute: c.attribute,
            difficulty: c.difficulty,
            intent: c.intent,
          ),
      ],
      world: WorldProposal(
        region: WorldRegion.obsidianGate,
        setting: SceneSetting.street,
        npcs: [
          ProposedNpc(
            id: CastMember.ilva.id,
            name: game.castName(CastMember.ilva),
            note: game.t('opening.note.ilva'),
          ),
          ProposedNpc(id: 'bento', name: 'Bento', note: game.t('opening.note.bento')),
          ProposedNpc(
            id: 'nara',
            name: 'Nara',
            temper: NpcTemper.outcast,
            note: game.t('opening.note.nara'),
          ),
        ],
      ),
    );
  }

  /// Ids of the choices, for the localization guard test.
  static Iterable<String> get choiceIds => _choices.map((c) => c.id);

  static const List<
      ({
        String id,
        Attribute? attribute,
        StoryCheckDifficulty difficulty,
        CheckIntent intent,
      })> _choices = [
    (
      id: 'claimFamily',
      attribute: Attribute.charisma,
      difficulty: StoryCheckDifficulty.medium,
      intent: CheckIntent.appeal,
    ),
    (
      id: 'falseName',
      attribute: Attribute.charisma,
      difficulty: StoryCheckDifficulty.easy,
      intent: CheckIntent.deceive,
    ),
    (
      id: 'breakRod',
      attribute: Attribute.strength,
      difficulty: StoryCheckDifficulty.hard,
      intent: CheckIntent.dare,
    ),
    (
      id: 'letGo',
      attribute: null,
      difficulty: StoryCheckDifficulty.easy,
      intent: CheckIntent.other,
    ),
  ];
}
