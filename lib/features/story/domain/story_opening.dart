import '../../../core/game/attributes.dart';
import '../../../core/game/hero_profile.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/scene_places.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_events.dart';
import '../../../core/game/world/world_proposal.dart';
import '../../../core/game/world/world_state.dart';
import '../../../l10n/game_text.dart';
import 'story_narrator.dart';

/// A choice of an authored scene. Without an attribute it needs no roll.
typedef AuthoredChoice = ({
  String id,
  Attribute? attribute,
  StoryCheckDifficulty difficulty,
  CheckIntent intent,
});

/// Somebody the hero already knows when the story begins.
typedef AuthoredPerson = ({String id, String name, NpcTemper temper, Faction? faction});

/// How the story begins for one origin.
final class StoryStart {
  const StoryStart({
    required this.town,
    required this.people,
    required this.choices,
    this.place,
    this.setting = SceneSetting.street,
    this.leads = const [],
  });

  /// Town of the origin; a custom origin may begin in any other.
  final WorldRegion town;

  /// Places the hero has a reason to look for from the first day.
  final List<WorldRegion> leads;
  final SceneSetting setting;

  /// Scenery of the first scene; by default, the street of the town.
  final ScenePlace? place;
  final List<AuthoredPerson> people;
  final List<AuthoredChoice> choices;
}

/// First scenes of the campaign, written by hand so that they are the same
/// with or without AI.
///
/// Every origin begins in its own town, with somebody known and a problem, and
/// ends the same way: the Counting reads the hero's Ember and they have to
/// leave.
abstract final class StoryOpening {
  static const AuthoredChoice _run = (
    id: 'run',
    attribute: Attribute.dexterity,
    difficulty: StoryCheckDifficulty.medium,
    intent: CheckIntent.dare,
  );

  static const Map<HeroOrigin, StoryStart> starts = {
    HeroOrigin.soldier: StoryStart(
      town: WorldRegion.crookedWatch,
      place: ScenePlace.crookedWall,
      leads: [WorldRegion.obsidianGate],
      people: [
        (id: 'tome', name: 'Tomé', temper: NpcTemper.stern, faction: Faction.ironCrown),
        (id: 'livia', name: 'Lívia', temper: NpcTemper.kind, faction: null),
      ],
      choices: [
        (id: 'claimLivia', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.deceive),
        (id: 'turnStaff', attribute: Attribute.strength, difficulty: StoryCheckDifficulty.hard, intent: CheckIntent.dare),
        (id: 'holdLine', attribute: null, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.other),
        _run,
      ],
    ),
    HeroOrigin.scholar: StoryStart(
      town: WorldRegion.brokenQuill,
      place: ScenePlace.copyistWorkshop,
      leads: [WorldRegion.runedSanctum],
      setting: SceneSetting.hall,
      people: [(id: 'celeste', name: 'Celeste', temper: NpcTemper.kind, faction: null)],
      choices: [
        (id: 'askCeleste', attribute: Attribute.wisdom, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.appeal),
        (id: 'stealList', attribute: Attribute.dexterity, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.sneak),
        (id: 'burnShop', attribute: Attribute.dexterity, difficulty: StoryCheckDifficulty.hard, intent: CheckIntent.dare),
        _run,
      ],
    ),
    HeroOrigin.wanderer: StoryStart(
      town: WorldRegion.lastKindling,
      place: ScenePlace.bertaInn,
      leads: [WorldRegion.slagBridge],
      setting: SceneSetting.tavern,
      people: [(id: 'berta', name: 'Berta', temper: NpcTemper.greedy, faction: null)],
      choices: [
        (id: 'readBody', attribute: Attribute.intelligence, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.other),
        (id: 'payBerta', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.appeal),
        (id: 'blameGuest', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.deceive),
        _run,
      ],
    ),
    HeroOrigin.acolyte: StoryStart(
      town: WorldRegion.sunkenBell,
      place: ScenePlace.templeHall,
      leads: [WorldRegion.sunkenCrypt],
      setting: SceneSetting.temple,
      people: [(id: 'pia', name: 'Pia', temper: NpcTemper.kind, faction: null)],
      choices: [
        (id: 'endLauro', attribute: Attribute.strength, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.dare),
        (id: 'prayLauro', attribute: Attribute.wisdom, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.other),
        (id: 'freeLauro', attribute: Attribute.dexterity, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.deceive),
        _run,
      ],
    ),
    HeroOrigin.smith: StoryStart(
      town: WorldRegion.coldAnvil,
      place: ScenePlace.olgaForge,
      leads: [WorldRegion.obsidianGate],
      setting: SceneSetting.hall,
      people: [(id: 'olga', name: 'Olga', temper: NpcTemper.stern, faction: null)],
      choices: [
        (id: 'pressOlga', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.intimidate),
        (id: 'spoilGrate', attribute: Attribute.dexterity, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.sneak),
        (id: 'finishGrate', attribute: null, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.other),
        _run,
      ],
    ),
    HeroOrigin.fallenHeir: StoryStart(
      town: WorldRegion.highCrest,
      place: ScenePlace.crestHouse,
      leads: [WorldRegion.ashenCamp],
      setting: SceneSetting.hall,
      people: [(id: 'amalia', name: 'Amália', temper: NpcTemper.kind, faction: null)],
      choices: [
        (id: 'hushAmalia', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.deceive),
        (id: 'claimHouse', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.hard, intent: CheckIntent.intimidate),
        (id: 'stealSeal', attribute: Attribute.dexterity, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.sneak),
        _run,
      ],
    ),
    HeroOrigin.custom: StoryStart(
      town: WorldRegion.lastKindling,
      people: [(id: 'ramiro', name: 'Ramiro', temper: NpcTemper.kind, faction: null)],
      choices: [
        (id: 'standFor', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.appeal),
        (id: 'swapPlace', attribute: Attribute.dexterity, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.sneak),
        (id: 'takeKey', attribute: null, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.other),
        _run,
      ],
    ),
  };

  static List<WorldRegion> leadsOf(HeroOrigin origin) => starts[origin]!.leads;

  /// Where the story of [hero] begins. Whoever wrote their own origin chose the
  /// town at creation, and is already there.
  static WorldRegion townOf(HeroProfile hero, WorldState world) =>
      hero.origin == HeroOrigin.custom && world.currentRegion.isTown
          ? world.currentRegion
          : starts[hero.origin]!.town;

  static StorySceneResponse scene(HeroProfile hero, String languageCode, WorldRegion town) {
    final game = GameText(languageCode);
    final start = starts[hero.origin]!;
    final key = 'start.${hero.origin.name}';
    final oath = hero.oath?.trim() ?? '';
    return StorySceneResponse(
      narration: [
        game
            .t('$key.text')
            .replaceFirst('{town}', game.regionName(town))
            .replaceFirst('{origin}', game.heroOriginName(hero)),
        if (oath.isNotEmpty) game.t('start.oath').replaceFirst('{oath}', oath),
        game.t('start.closing'),
      ].join('\n\n'),
      locationName: hero.origin == HeroOrigin.custom
          ? game.regionName(town)
          : game.t('$key.place'),
      place: start.place,
      triggerType: StoryTriggerType.narrative,
      isAuthored: true,
      choices: _choices(game, 'start', start.choices),
      world: WorldProposal(
        setting: start.setting,
        npcs: [
          for (final p in start.people)
            ProposedNpc(
              id: p.id,
              name: p.name,
              temper: p.temper,
              faction: p.faction,
              look: game.look(p.id),
              note: game.t('start.note.${p.id}'),
            ),
        ],
      ),
    );
  }

  static List<StoryChoiceOption> _choices(
    GameText game,
    String group,
    List<AuthoredChoice> choices,
  ) =>
      [
        for (final c in choices)
          StoryChoiceOption(
            id: c.id,
            label: game.t('$group.choice.${c.id}.label'),
            actionPrompt: game.t('$group.choice.${c.id}.action'),
            triggerType: c.attribute == null
                ? StoryTriggerType.narrative
                : StoryTriggerType.skillCheck,
            attribute: c.attribute,
            difficulty: c.difficulty,
            intent: c.intent,
          ),
      ];

  // --- First arrival at the Obsidian Gate ------------------------------------

  /// Whether the hero is about to reach the Gate for the first time.
  static bool isFirstGate(WorldState world) =>
      world.trip?.to == WorldRegion.obsidianGate && !world.npcs.containsKey('bento');

  /// The line at the Gate, as told without AI.
  static StorySceneResponse gateArrival(HeroProfile hero, String languageCode) {
    final game = GameText(languageCode);
    return StorySceneResponse(
      narration: game
          .t('opening.text')
          .replaceFirst('{origin}', game.t('opening.origin.${hero.origin.name}')),
      locationName: game.t('opening.place'),
      place: ScenePlace.countingYard,
      triggerType: StoryTriggerType.narrative,
      isAuthored: true,
      choices: _choices(game, 'opening', gateChoices),
      world: WorldProposal(
        setting: SceneSetting.street,
        npcs: [
          ProposedNpc(
            id: CastMember.ilva.id,
            name: game.castName(CastMember.ilva),
            note: game.t('opening.note.ilva'),
          ),
          ProposedNpc(
            id: 'bento',
            name: 'Bento',
            look: game.look('bento'),
            note: game.t('opening.note.bento'),
          ),
          ProposedNpc(
            id: 'nara',
            name: 'Nara',
            temper: NpcTemper.outcast,
            look: game.look('nara'),
            note: game.t('opening.note.nara'),
          ),
        ],
      ),
    );
  }

  static const List<AuthoredChoice> gateChoices = [
    (id: 'claimFamily', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.medium, intent: CheckIntent.appeal),
    (id: 'falseName', attribute: Attribute.charisma, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.deceive),
    (id: 'breakRod', attribute: Attribute.strength, difficulty: StoryCheckDifficulty.hard, intent: CheckIntent.dare),
    (id: 'letGo', attribute: null, difficulty: StoryCheckDifficulty.easy, intent: CheckIntent.other),
  ];
}
