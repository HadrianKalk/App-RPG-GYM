import 'package:app/core/game/activity_catalog.dart';
import 'package:app/core/game/attributes.dart';
import 'package:app/core/game/class_resolver.dart';
import 'package:app/core/game/combat.dart';
import 'package:app/core/game/exercise_taxonomy.dart';
import 'package:app/core/game/hero_profile.dart';
import 'package:app/core/game/legendary_bosses.dart';
import 'package:app/core/game/quest_generator.dart';
import 'package:app/core/game/world/fatigue.dart';
import 'package:app/core/game/world/setbacks.dart';
import 'package:app/core/game/world/survival.dart';
import 'package:app/core/game/world/aftermath.dart';
import 'package:app/core/game/world/campaign/campaign_catalog.dart';
import 'package:app/core/game/world/campaign/campaign_state.dart';
import 'package:app/core/game/world/scene_places.dart';
import 'package:app/core/game/world/world_catalog.dart';
import 'package:app/core/game/world/world_events.dart';
import 'package:app/core/game/world/world_state.dart';
import 'package:app/core/game/xp_rules.dart';
import 'package:app/data/seed/exercise_seed.dart';
import 'package:app/core/game/world/world_map.dart';
import 'package:app/features/story/domain/story_opening.dart';
import 'package:app/l10n/content/game_content_en.dart';
import 'package:app/l10n/content/game_content_pt.dart';
import 'package:app/l10n/game_text.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the "every visible text is translated" rule for game content.
void main() {
  test('pt and en have exactly the same keys', () {
    expect(gameContentEn.keys.toSet(), gameContentPt.keys.toSet());
  });

  test('every engine/catalog identifier has a text in every language', () {
    final required = <String>[
      for (final a in Attribute.values) ...['attribute.${a.name}.name', 'attribute.${a.name}.code', 'attribute.${a.name}.description'],
      for (final c in CharacterClass.values) ...['class.${c.name}.title', 'class.${c.name}.lore'],
      for (final f in HeroForm.values) ...['heroForm.${f.name}.label', 'heroForm.${f.name}.title'],
      for (final o in HeroOrigin.values) ...['origin.${o.name}.name', 'origin.${o.name}.description'],
      for (final s in QuestSlot.values) 'quest.slot.${s.name}',
      for (final a in QuestCatalog.templates.keys) ...['quest.task.${a.name}.title', 'quest.task.${a.name}.description'],
      for (final t in QuestCatalog.templates.values) 'questUnit.${t.unit}',
      for (final m in MuscleGroup.values) 'muscle.${m.name}',
      for (final e in Equipment.values) 'equipment.${e.name}',
      for (final e in ExerciseSeed.defaultExercises) ...['exercise.${e.id}', 'exercise.${e.id}.guide'],
      for (final a in ActivityCatalog.entries) ...['activity.${a.id}.name', 'activity.${a.id}.description'],
      for (final s in ClassSkillCatalog.byClass.values.expand((list) => list))
        ...['skill.${s.id}.name', 'skill.${s.id}.description'],
      for (final MapEntry(key: enemy, value: repertoire) in {
        'common': EnemyRepertoires.common,
        ...EnemyRepertoires.byEnemy,
      }.entries) ...[
        'foePhase.$enemy',
        for (final m in repertoire.moves) ...['foe.${m.id}.name', 'foe.${m.id}.tell'],
      ],
      for (final npc in ArenaCatalog.opponents) ...[
        'arenaNpc.${npc.id}.name',
        'arenaNpc.${npc.id}.lore',
        'combatTitle.${npc.reward.titleId}',
        'combatCosmetic.${npc.reward.cosmeticId}',
      ],
      for (final m in DungeonMonsterCatalog.monsters) ...[
        'arenaNpc.${m.id}.name',
        'arenaNpc.${m.id}.lore',
      ],
      for (final t in TournamentCatalog.tournaments) ...[
        'tournament.${t.id}.name',
        'tournament.${t.id}.lore',
        'combatTitle.${t.reward.titleId}',
        'combatCosmetic.${t.reward.cosmeticId}',
      ],
      for (final d in DungeonCatalog.dungeons) ...[
        'dungeon.${d.id}.name',
        'dungeon.${d.id}.lore',
        'combatTitle.${d.reward.titleId}',
        'combatCosmetic.${d.reward.cosmeticId}',
        for (final r in d.rooms) ...[
          'dungeonRoom.${r.id}.name',
          'dungeonRoom.${r.id}.description',
        ],
      ],
      for (final b in LegendaryBossCatalog.bosses) ...[
        'legendary.${b.id}.name',
        'legendary.${b.id}.dndClass',
        'legendary.${b.id}.lore',
        'combatTitle.${b.reward.titleId}',
        'combatCosmetic.${b.reward.cosmeticId}',
      ],
      for (final t in MarkTrait.values)
        for (var grade = 1; grade <= XpRules.markGradeThresholds.length; grade++)
          'mark.${t.name}.$grade',
      for (final r in WorldRegion.values) ...['region.${r.name}.name', 'region.${r.name}.lore'],
      for (final f in Faction.values) ...['faction.${f.name}.name', 'faction.${f.name}.creed'],
      for (final s in RegionStatus.values) 'regionStatus.${s.name}',
      for (final d in NpcDisposition.values) 'npcMood.${d.name}',
      for (final a in MarkAxis.values) 'markAxis.${a.name}',
      for (final p in ScenePlace.values) 'place.${p.name}',
      for (final r in WorldRegion.values) 'region.${r.name}.places',
      for (final c in CastMember.values) ...['cast.${c.name}.name', 'cast.${c.name}.role', 'look.${c.name}'],
      for (final b in CampaignCatalog.bosses) ...[
        if (b.lock != null) 'lock.${b.lock!.name}',
        if (b.chapter case final chapter?) ...[
          'campaign.${b.id}.about',
          'rumor.${b.id}',
          'confront.${b.id}',
          for (final d in Discovery.values) ...['study.${b.id}.${d.name}.known', 'study.${b.id}.${d.name}.where'],
          for (final d in BossDestiny.values) 'destiny.${b.id}.${d.name}',
          if (b.lock != null) ...['lock.${b.id}.closed', 'lock.${b.id}.open'],
          if (chapter.ways.contains(VictoryWay.parley)) 'confront.${b.id}.parley',
          if (chapter.ways.contains(VictoryWay.reunion)) 'confront.${b.id}.reunion',
        ],
      ],
      for (final l in CampaignCatalog.leads) ...[
        'lead.${l.id}.label',
        'lead.${l.id}.action',
        'lead.${l.id}.truth',
        if (l.hasSign) 'lead.${l.id}.sign',
        if (l.goalUntil != null) 'lead.${l.id}.goal',
      ],
      for (final b in LegendaryBeast.values)
        if (b.isWritten) ...[
          'rumor.${b.name}',
          'arenaNpc.${b.opponentId}.name',
          'arenaNpc.${b.opponentId}.lore',
          'relic.${b.relic.name}.name',
          'relic.${b.relic.name}.text',
        ],
      for (final w in VictoryWay.values) 'confront.${w.name}.action',
      for (final d in BossDestiny.values) 'destiny.${d.name}.action',
      for (final f in VictoryFate.values) ...[
        if (f != VictoryFate.other) 'fate.${f.name}.action',
        'fate.${f.name}.told',
      ],
      for (final f in BookFate.values) ...['book.${f.name}.action', 'book.${f.name}.told'],
      for (final k in ['open', 'won', 'lost', 'retreat', 'parley.failed', 'dice.told', 'dice.flip', 'dice.won', 'dice.lost'])
        'confront.$k',
      for (final k in ['0', '1', '2', 'disaster']) 'leadFail.$k',
      'leadCost',
      for (final s in StorySetback.values) ...['setback.${s.name}.name', 'setback.${s.name}.told'],
      'setback.disaster',
      for (final f in FatigueLevel.values) 'fatigue.${f.name}',
      for (final h in HungerLevel.values) 'hunger.${h.name}',
      for (final p in DayPeriod.values) 'period.${p.name}',
      for (final r in StoryRoutine.values)
        for (final k in ['label', 'action', 'told']) '${r.name}.$k',
      for (final c in SecretClue.values) 'clue.${c.name}',
      for (final o in HeroOrigin.values) 'opening.origin.${o.name}',
      for (final c in StoryOpening.gateChoices) ...['opening.choice.${c.id}.label', 'opening.choice.${c.id}.action'],
      'start.oath',
      'start.closing',
      for (final MapEntry(key: origin, value: start) in StoryOpening.starts.entries) ...[
        'start.${origin.name}.text',
        // A custom origin uses the name of its town.
        if (origin != HeroOrigin.custom) 'start.${origin.name}.place',
        for (final c in start.choices) ...['start.choice.${c.id}.label', 'start.choice.${c.id}.action'],
        for (final p in start.people) ...['start.note.${p.id}', 'look.${p.id}'],
      ],
      'look.bento',
      'look.nara',
      for (final id in [
        ...ArenaCatalog.opponents.map((o) => o.id),
        ...DungeonMonsterCatalog.monsters.map((m) => m.id),
        ...LegendaryBossCatalog.bosses.map((b) => b.id),
      ])
        'look.$id',
      for (final b in LegendaryBeast.values) 'look.${b.opponentId}',
      'travel.action',
      'travel.arrive',
      'travel.roadName',
      for (final k in PathKind.values) 'travel.road.${k.name}',
      for (final fate in ['ownEmber', 'dark', for (final f in Faction.values) f.name]) ...[
        'furnaceChoice.$fate.name',
        'furnaceChoice.$fate.text',
        'furnaceAction.$fate',
        'furnaceTold.$fate',
      ],
      for (final t in MarkTrait.values) 'markTrait.${t.name}',
      for (final i in CheckIntent.values) 'checkIntent.${i.name}',
      for (final n in NpcTemper.values) 'npcTemper.${n.name}',
      for (final s in FactionStanding.values) 'factionStanding.${s.name}',
      for (final d in DeedKind.values) 'deed.${d.name}',
    ];
    for (final lang in GameText.supportedLanguages) {
      final text = GameText(lang);
      final missing = required.where((k) => !text.has(k)).toList();
      expect(missing, isEmpty, reason: 'missing in "$lang"');
    }
  });

  test('quest rows created before localization keep their stored text', () {
    final text = GameText('en');
    expect(text.questTitle('Superação: O Peso do Ferro', 'Conclua 6 séries'), 'Superação: O Peso do Ferro');
    expect(text.questTitle('quest.slot.overcome', 'quest.task.strength'), 'Overcome: The Weight of Iron');
  });

  test('unknown language falls back to Portuguese', () {
    expect(GameText('xx').attributeName(Attribute.strength), 'Força');
  });
}
