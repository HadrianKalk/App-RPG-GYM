import '../core/game/attributes.dart';
import '../core/game/class_resolver.dart';
import '../core/game/exercise_taxonomy.dart';
import '../core/game/hero_appearance.dart';
import '../core/game/hero_profile.dart';
import '../core/game/routine.dart';
import '../core/game/world/fatigue.dart';
import '../core/game/world/setbacks.dart';
import '../core/game/world/survival.dart';
import '../core/game/world/aftermath.dart';
import '../core/game/world/campaign/campaign_catalog.dart';
import '../core/game/world/scene_places.dart';
import '../core/game/world/world_catalog.dart';
import '../core/game/world/world_events.dart';
import '../core/game/world/world_state.dart';
import 'content/game_content_en.dart';
import 'content/game_content_pt.dart';

/// Resolves localized *game content* (attributes, classes, origins, quests,
/// exercises...) from the stable keys exposed by the engine.
///
/// UI chrome (buttons, titles, hints) lives in the ARB files instead
/// (`lib/l10n/arb/`). Game content is kept in plain Dart maps because it is
/// catalog data that grows with the game.
///
/// To add a language: create `content/game_content_<code>.dart` with the
/// same keys and register it in [_tables].
class GameText {
  GameText(this.languageCode)
      : _table = _tables[languageCode] ?? _tables[fallbackLanguage]!;

  /// Language used when a code is unknown or a key is missing.
  static const String fallbackLanguage = 'pt';

  static const Map<String, Map<String, String>> _tables = {
    'pt': gameContentPt,
    'en': gameContentEn,
  };

  /// Language codes that have game content.
  static Iterable<String> get supportedLanguages => _tables.keys;

  final String languageCode;
  final Map<String, String> _table;

  /// Looks up [key]; falls back to Portuguese, then to [fallback] or the key.
  String t(String key, {String? fallback}) =>
      _table[key] ?? _tables[fallbackLanguage]![key] ?? fallback ?? key;

  /// True when [key] exists in this language (no fallback).
  bool has(String key) => _table.containsKey(key);

  // --- Attributes -----------------------------------------------------------
  String attributeName(Attribute a) => t('attribute.${a.name}.name');
  String attributeCode(Attribute a) => t('attribute.${a.name}.code');
  String attributeDescription(Attribute a) => t('attribute.${a.name}.description');

  // --- Classes ------------------------------------------------------------
  String className(CharacterClass c) => t('class.${c.name}.title');
  String classLore(CharacterClass c) => t('class.${c.name}.lore');

  // --- Hero ---------------------------------------------------------------
  String heroFormLabel(HeroForm f) => t('heroForm.${f.name}.label');
  String heroFormTitle(HeroForm f) => t('heroForm.${f.name}.title');
  String originName(HeroOrigin o) => t('origin.${o.name}.name');
  String originDescription(HeroOrigin o) => t('origin.${o.name}.description');

  /// Origin label of a concrete hero: the typed name for custom origins.
  String heroOriginName(HeroProfile hero) =>
      hero.origin == HeroOrigin.custom && (hero.customOriginName?.isNotEmpty ?? false)
          ? hero.customOriginName!
          : originName(hero.origin);

  // --- Routines -----------------------------------------------------------
  /// Template routines are translated; custom ones show the typed name.
  String routineName(Routine r) => r.isTemplate ? t('routine.${r.id}.name') : (r.customName ?? '');
  String routineDescription(Routine r) => r.isTemplate ? t('routine.${r.id}.description') : '';

  // --- Exercises ------------------------------------------------------------
  /// Catalog exercises are translated by id; custom ones keep [storedName].
  String exerciseName(String id, String storedName) =>
      t('exercise.$id', fallback: storedName);
  String muscle(MuscleGroup m) => t('muscle.${m.name}');
  String equipment(Equipment e) => t('equipment.${e.name}');

  /// Step-by-step execution cues for a catalog exercise (`exercise.<id>.guide`).
  List<String> exerciseSteps(String id) {
    final raw = t('exercise.$id.guide', fallback: '');
    if (raw.isEmpty) return const [];
    return raw
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }

  // --- Activities -----------------------------------------------------------
  /// Catalog activities are translated by id (`activity.<id>.name` / `.description`).
  String activityName(String id, {String? fallback}) =>
      t('activity.$id.name', fallback: fallback ?? id);
  String activityDescription(String id) =>
      t('activity.$id.description', fallback: '');

  // --- Quests -------------------------------------------------------------
  /// Quest rows store keys (`quest.slot.<slot>` / `quest.task.<attr>`).
  /// Rows created before localization stored final Portuguese texts, which
  /// are shown as-is.
  String questTitle(String titleKey, String descriptionKey) {
    if (!titleKey.startsWith('quest.')) return titleKey;
    return '${t(titleKey)}: ${t('$descriptionKey.title')}';
  }

  String questDescription(String descriptionKey) {
    if (!descriptionKey.startsWith('quest.')) return descriptionKey;
    return t('$descriptionKey.description');
  }

  String questUnit(String unit) => t('questUnit.$unit', fallback: unit);

  // --- Combat (Skills, Arena NPCs, Titles & Cosmetics) ----------------------
  String skillName(String skillId) => t('skill.$skillId.name');
  String skillDescription(String skillId) => t('skill.$skillId.description');
  String arenaNpcName(String npcId) =>
      npcId.startsWith('boss_') && !has('arenaNpc.$npcId.name')
          ? legendaryBossName(npcId)
          : t('arenaNpc.$npcId.name');
  String arenaNpcLore(String npcId) =>
      npcId.startsWith('boss_') && !has('arenaNpc.$npcId.lore')
          ? legendaryBossLore(npcId)
          : t('arenaNpc.$npcId.lore');
  String tournamentName(String tournamentId) => t('tournament.$tournamentId.name');
  String tournamentLore(String tournamentId) => t('tournament.$tournamentId.lore');
  String dungeonName(String dungeonId) => t('dungeon.$dungeonId.name');
  String dungeonLore(String dungeonId) => t('dungeon.$dungeonId.lore');
  String dungeonRoomName(String roomId) => t('dungeonRoom.$roomId.name');
  String dungeonRoomDescription(String roomId) =>
      t('dungeonRoom.$roomId.description');
  String combatTitle(String titleId) => t('combatTitle.$titleId');
  String combatCosmetic(String cosmeticId) => t('combatCosmetic.$cosmeticId');

  // --- Legendary Weekly Bosses ----------------------------------------------
  String legendaryBossName(String bossId) => t('legendary.$bossId.name');
  String legendaryBossClass(String bossId) => t('legendary.$bossId.dndClass');
  String legendaryBossLore(String bossId) => t('legendary.$bossId.lore');

  // --- Bosses of the campaign -------------------------------------------------
  /// The name without the title: "Brannoc".
  /// What the hero does with who they beat, in their own words.
  String fateAction(VictoryFate fate, String name) =>
      t('fate.${fate.name}.action').replaceAll('{name}', name);

  String setbackName(StorySetback s) => t('setback.${s.name}.name');
  String setbackTold(StorySetback s) => t('setback.${s.name}.told');
  String fatigueName(FatigueLevel level) => t('fatigue.${level.name}');
  String hungerName(HungerLevel level) => t('hunger.${level.name}');
  String periodName(DayPeriod period) => t('period.${period.name}');

  String fateTold(VictoryFate fate) => t('fate.${fate.name}.told');

  String bossShortName(String bossId) => legendaryBossName(bossId).split(',').first;
  String bossAbout(String bossId) => t('campaign.$bossId.about');

  /// What was found out about the boss.
  String studyKnown(String bossId, Discovery d) => t('study.$bossId.${d.name}.known');

  /// Where to look for it.
  String studyWhere(String bossId, Discovery d) => t('study.$bossId.${d.name}.where');

  String leadLabel(String id) => t('lead.$id.label');
  String leadAction(String id) => t('lead.$id.action');

  /// What the hero learns when the lead works.
  String leadTruth(String id) => t('lead.$id.truth');

  /// Something out of place that gives the lead away.
  String leadSign(String id) => t('lead.$id.sign');
  String leadGoal(String id) => t('lead.$id.goal');

  /// What people say about a boss, or about a beast by its name.
  String rumor(String id) => t('rumor.$id');
  String lockWarning(BossLock lock) => t('lock.${lock.name}');
  String relicName(Relic r) => t('relic.${r.name}.name');
  String relicText(Relic r) => t('relic.${r.name}.text');
  String beastName(LegendaryBeast b) => t('arenaNpc.${b.opponentId}.name');

  // --- Player's world --------------------------------------------------------
  String markName(Mark mark) => t('mark.${mark.trait.name}.${mark.grade}');
  String regionName(WorldRegion r) => t('region.${r.name}.name');
  String regionLore(WorldRegion r) => t('region.${r.name}.lore');
  String regionStatus(RegionStatus s) => t('regionStatus.${s.name}');
  String factionName(Faction f) => t('faction.${f.name}.name');
  /// Named places of a region, separated by commas.
  String regionPlaces(WorldRegion r) => t('region.${r.name}.places');
  /// A blow of an enemy, how it is announced, and the line of the second half
  /// of the fight.
  String foeMove(String? id) => t('foe.$id.name');
  String foeTell(String id) => t('foe.$id.tell');
  String foePhase(String enemyId) => t('foePhase.$enemyId');

  String placeName(ScenePlace p) => t('place.${p.name}');

  /// The place whose name appears in [title], the longest one first.
  ScenePlace? placeNamed(String title, WorldRegion region) {
    final text = title.toLowerCase();
    ScenePlace? found;
    for (final p in ScenePlaces.of(region)) {
      final name = placeName(p);
      if (text.contains(name.toLowerCase()) &&
          (found == null || name.length > placeName(found).length)) {
        found = p;
      }
    }
    return found;
  }

  String castName(CastMember c) => t('cast.${c.name}.name');
  String castRole(CastMember c) => t('cast.${c.name}.role');

  /// How somebody the game wrote looks: a [CastMember] name, a person of the
  /// first scenes or an opponent. Empty for anyone else.
  String look(String id) => t('look.$id', fallback: '');

  /// How [npc] looks, or empty if nobody described them yet.
  String npcLook(WorldNpc npc) => switch (CastMember.byId(npc.id)) {
        final cast? => look(cast.name),
        null => npc.look,
      };

  /// What the hero learned about the Furnaces.
  String clue(SecretClue c) => t('clue.${c.name}');
  String markAxis(MarkAxis a) => t('markAxis.${a.name}');
  String markTrait(MarkTrait trait) => t('markTrait.${trait.name}');
  String checkIntent(CheckIntent i) => t('checkIntent.${i.name}');
  String npcTemper(NpcTemper n) => t('npcTemper.${n.name}');
  String deedName(DeedKind d) => t('deed.${d.name}');

  /// How a faction sees the hero.
  String factionStanding(FactionStanding s) => t('factionStanding.${s.name}');
  String factionCreed(Faction f) => t('faction.${f.name}.creed');

  /// Completes "NAME ..." with how they treat the hero.
  String npcMood(NpcDisposition d) => t('npcMood.${d.name}');

  // --- Hero Paper-Doll Appearance -------------------------------------------
  String appearancePreset(HeroAppearancePreset p) =>
      t('appearance.preset.${p.name}');
  String skinTone(SkinTone s) => t('appearance.skin.${s.name}');
  String eyeStyle(EyeStyle e) => t('appearance.eye.${e.name}');
  String eyeColor(EyeColor c) => t('appearance.eyeColor.${c.name}');
  String hairStyle(HairStyle h) => t('appearance.hair.${h.name}');
  String hairColor(HairColor c) => t('appearance.hairColor.${c.name}');
  String beardStyle(BeardStyle b) => t('appearance.beard.${b.name}');
  String torsoStyle(TorsoStyle s) => t('appearance.torso.${s.name}');
  String legsStyle(LegsStyle s) => t('appearance.legs.${s.name}');
  String bootsStyle(BootsStyle s) => t('appearance.boots.${s.name}');
  String backStyle(BackStyle s) => t('appearance.back.${s.name}');
  String outfitTint(OutfitTint o) => t('appearance.tint.${o.name}');
}
