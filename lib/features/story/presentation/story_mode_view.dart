import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/music_zone.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_icon.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../core/audio/music_track.dart';
import '../../../core/audio/sound_service.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/hero_profile.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/fatigue.dart';
import '../../../core/game/world/aftermath.dart';
import '../../../core/game/world/campaign/campaign_state.dart';
import '../../../core/game/world/scene_places.dart';
import '../../../core/game/world/survival.dart';
import '../../../core/game/world/world_change.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../core/game/world/world_state.dart';
import '../../../data/repositories/character_repository.dart';
import '../../../data/repositories/providers.dart';
import '../../../l10n/l10n.dart';
import '../../arena/presentation/d20_roll_dialog.dart';
import '../../arena/presentation/d20_roller_widget.dart';
import '../application/story_turn_service.dart';
import '../domain/gemini_story_narrator.dart';
import '../domain/story_narrator.dart';
import 'ai_failure_text.dart';
import 'ai_refusal_dialog.dart';
import 'appearance_card.dart';
import 'campaign/boss_sheet.dart';
import 'campaign/campaign_dialogs.dart';
import 'campaign/dice_table_screen.dart';
import 'scene_stage.dart';
import 'story_scene_controller.dart';
import 'story_section.dart';
import 'story_sounds.dart';
import 'survival_bag.dart';
import 'victory_fate_dialog.dart';
import 'world_changes_list.dart';
import 'world_section_view.dart';

/// Shows the campaign and collects what the player does. Each turn is conducted
/// by [StoryTurnService].
class StoryModeView extends ConsumerStatefulWidget {
  const StoryModeView({
    super.key,
    required this.char,
    required this.hero,
    required this.testerEnabled,
    required this.onStoryFight,
    required this.onOpenSection,
    required this.controller,
  });

  final CharacterState char;
  final HeroProfile hero;
  final bool testerEnabled;

  /// Plays the fight and returns it decided, or `null` if it was not finished.
  final Future<CombatEncounter?> Function(CombatEncounter fight, ScenePlace place)
      onStoryFight;

  /// Opens the group that explains a change of the world.
  final ValueChanged<StorySection> onOpenSection;

  /// Lets the other groups play a step here.
  final StorySceneController controller;

  @override
  ConsumerState<StoryModeView> createState() => _StoryModeViewState();
}

class _StoryModeViewState extends ConsumerState<StoryModeView> {
  final _inputController = TextEditingController();
  StorySceneResponse? _scene;
  WorldState? _world;
  List<WorldChange> _changes = const [];
  StoryCheckResult? _lastCheck;
  int _rollSeed = 0;
  bool _loading = false;
  bool _initialized = false;
  String? _sceneSourceFingerprint;

  /// The last try to reach the AI again did not work.
  bool _isStillOffline = false;

  String _narratorFingerprint(StoryNarrator narrator) => switch (narrator) {
        GeminiStoryNarrator g => 'gemini:${g.model}:${g.apiKey.hashCode}',
        _ => 'offline:${narrator.runtimeType}',
      };

  @override
  void initState() {
    super.initState();
    widget.controller.attach(_playTurn);
  }

  @override
  void dispose() {
    widget.controller.detach();
    _inputController.dispose();
    super.dispose();
  }

  StoryTurnService get _turns => ref.read(storyTurnServiceProvider);

  StoryHero _hero() => StoryHero(
        profile: widget.hero,
        level: widget.char.levelInfo.level,
        characterClass: widget.char.characterClass,
        scores: {
          for (final entry in widget.char.attributeProgressions.entries)
            entry.key: entry.value.score,
        },
        languageCode: Localizations.localeOf(context).languageCode,
      );

  /// Runs one step of the story with the scene marked as loading.
  Future<void> _busy(Future<void> Function() step) async {
    if (_loading || !mounted) return;
    setState(() => _loading = true);
    widget.controller.status = StorySceneStatus.busy;
    try {
      await step();
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        widget.controller.status = switch (_scene) {
          null => StorySceneStatus.busy,
          final scene when _isWaiting(scene) => StorySceneStatus.waiting,
          _ => StorySceneStatus.free,
        };
      }
    }
  }

  /// Something has to be settled before the story goes on.
  bool _isWaiting(StorySceneResponse scene) {
    final c = _world?.campaign;
    return scene.pendingFight != null ||
        (c != null && (c.table != null || c.pending != null || c.isBookPending));
  }

  /// Puts [turn] on screen and warns the player if the AI refused to tell it.
  Future<void> _show(StoryTurn turn, {StoryCheckResult? check}) async {
    if (!mounted) return;
    // The first scene is only being reopened: nothing happened yet.
    if (_scene != null) {
      unawaited(ref.read(soundServiceProvider).play(sceneSound(turn.scene, turn.changes)));
    }
    setState(() {
      _scene = turn.scene;
      _world = turn.world;
      _changes = turn.changes;
      _lastCheck = check;
      _isStillOffline = false;
      _rollSeed++;
      _loading = false;
    });
    if (turn.scene.aiRefused) await showAiRefusalDialog(context, isCommand: false);
  }

  Future<void> _ensureOpeningScene() async {
    final narrator = ref.read(storyNarratorProvider);
    // The AI was just configured: let it take over an offline scene.
    final shouldAutoUpgradeToAi = _scene != null &&
        !_scene!.isAiGenerated &&
        !_scene!.isAuthored &&
        _scene!.pendingFight == null &&
        narrator is GeminiStoryNarrator &&
        _sceneSourceFingerprint != _narratorFingerprint(narrator);
    if (_initialized && !shouldAutoUpgradeToAi) return;
    await _loadOpeningScene(refresh: shouldAutoUpgradeToAi);
  }

  Future<void> _loadOpeningScene({required bool refresh}) => _busy(() async {
        _initialized = true;
        _sceneSourceFingerprint = _narratorFingerprint(ref.read(storyNarratorProvider));
        await _show(await _turns.resume(_hero(), refresh: refresh));
      });

  /// Plays [spec] and has the narrator tell its aftermath.
  Future<void> _playFight(StoryCombatSpec spec) => _busy(() async {
        final started = await _turns.startFight(
          _hero(),
          spec,
          availableInspiration: widget.char.inspirationCount,
        );
        if (!mounted) return;
        final fight = await widget.onStoryFight(started, _place);
        if (fight == null || !mounted) return;
        if (AftermathRules.isAsked(fight)) return _decideFate(spec, fight);
        await _show(await _turns.resolveFight(_hero(), spec, fight));
      });

  /// Asks what becomes of who lost, again if the AI refuses what was written.
  Future<void> _decideFate(StoryCombatSpec spec, CombatEncounter fight) async {
    var written = '';
    while (true) {
      if (!mounted) return;
      unawaited(ref.read(soundServiceProvider).play(GameSfx.omen));
      final decision = await showVictoryFateDialog(
        context,
        opponentId: fight.opponent.id,
        written: written,
      );
      if (!mounted) return;
      final step = await _turns.decideFate(_hero(), spec, fight, decision);
      if (step case final StoryTurn turn) return _show(turn);
      if (!mounted) return;
      await showAiRefusalDialog(context, isCommand: true);
      written = decision.text;
    }
  }

  /// Where the hero is standing.
  ScenePlace get _place => SceneStage.placeOf(_scene?.place, _world);

  Future<void> _submitAction({String? freeText, StoryChoiceOption? choice}) =>
      _busy(() async {
        final text = freeText?.trim();
        if (choice == null && (text ?? '').isEmpty) return;
        await _take(await _turns.act(_hero(), text: text, choice: choice));
      });

  /// Opens the bag. Eating and buying take no turn; working does.
  Future<void> _openBag() => showSurvivalSheet(
        context,
        world: _world!,
        isBusy: _scene == null || _isWaiting(_scene!) || _scene!.event != null,
        onEat: () => _useBag(_turns.eat),
        onBuy: () => _useBag(_turns.buyFood),
        onWork: () => _playTurn((turns, hero) => turns.spend(hero, StoryRoutine.work)),
      );

  Future<WorldState> _useBag(Future<WorldState> Function() use) async {
    final next = await use();
    if (mounted) setState(() => _world = next);
    return next;
  }

  /// Plays a step asked by another group (a journey, a decision).
  Future<void> _playTurn(StorySceneTurn turn) =>
      _busy(() async => _take(await turn(_turns, _hero())));

  /// Asks the AI again for the turn it failed to tell.
  Future<void> _retryOnline() => _busy(() async => _take(await _turns.retryOnline(_hero())));

  /// Goes back to the dice, and tells how the game ended.
  Future<void> _playTable(OpenTable table) => _busy(() async {
        var match = table.match;
        final exit = await Navigator.of(context, rootNavigator: true).push<TableExit>(
          MaterialPageRoute(
            builder: (_) => MusicZone(
              track: MusicTrack.realm,
              child: DiceTableScreen(
                table: table,
                sound: ref.read(soundServiceProvider),
                onChanged: (next) async {
                  match = next;
                  await _turns.keepTable(table.bossId, next);
                },
              ),
            ),
          ),
        );
        if (!mounted) return;
        final played = (bossId: table.bossId, match: match);
        await _take(switch (exit) {
          TableExit.finished => await _turns.resolveTable(_hero(), played),
          TableExit.flipped => await _turns.flipTable(_hero(), table.bossId),
          null => await _turns.resume(_hero()),
        });
      });

  Future<void> _decideDestiny(WorldState world) async {
    unawaited(ref.read(soundServiceProvider).play(GameSfx.omen));
    final destiny = await showDestinyDialog(context, world);
    if (destiny != null) await _playTurn((turns, hero) => turns.decideDestiny(hero, destiny));
  }

  Future<void> _decideBook() async {
    final fate = await showBookDialog(context);
    if (fate != null) await _playTurn((turns, hero) => turns.decideBook(hero, fate));
  }

  /// A choice plays a turn, except the door of a boss: it opens their sheet.
  Future<void> _choose(StoryChoiceOption choice) async {
    final bossId = choice.bossId;
    if (bossId == null) return _submitAction(choice: choice);
    final way = await openBossSheet(context, bossId: bossId, scene: widget.controller);
    if (way != null) await _playTurn((turns, hero) => turns.confront(hero, bossId, way));
  }

  /// The button that settles what the story waits for, if anything.
  Widget? _waitingButton(AppLocalizations l10n) {
    if (_scene!.pendingFight case final fight?) {
      return PixelButton(
        key: const Key('story_fight_btn'),
        label: l10n.storyFightButton,
        onPressed: () => _playFight(fight),
      );
    }
    final world = _world;
    if (world == null) return null;
    final (:label, :key, :onPressed) = switch (world.campaign) {
      CampaignState(:final table?) => (
          label: l10n.tableButton,
          key: 'story_table_btn',
          onPressed: () => _playTable(table),
        ),
      CampaignState(:final pending?) => (
          label: l10n.destinyButton(context.game.bossShortName(pending.bossId)),
          key: 'story_destiny_btn',
          onPressed: () => _decideDestiny(world),
        ),
      CampaignState(isBookPending: true) => (
          label: l10n.bookButton,
          key: 'story_book_btn',
          onPressed: _decideBook,
        ),
      _ => (label: '', key: '', onPressed: null),
    };
    if (onPressed == null) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (world.campaign.table == null) ...[
          WorldText(l10n.storyMustDecide, color: AppTheme.emberGoldLight),
          const SizedBox(height: 8),
        ],
        PixelButton(key: Key(key), label: label, onPressed: onPressed),
      ],
    );
  }

  Future<void> _take(StoryStep step) async {
    if (!mounted) return;
    switch (step) {
      case StoryRefused():
        // Nothing happens in the story, and the text stays to be rewritten.
        setState(() => _loading = false);
        await showAiRefusalDialog(context, isCommand: true);
      case StoryStillOffline(:final reason):
        setState(() {
          _scene = _scene?.withFallbackReason(reason ?? '');
          _isStillOffline = true;
        });
      case StoryTurn():
        _inputController.clear();
        await _show(step);
      case StoryCheckNeeded():
        await _rollCheck(step);
    }
  }

  Future<void> _rollCheck(StoryCheckNeeded step) async {
    final rolled = await showStoryCheckDialog(
      context: context,
      actionTitle: step.label,
      lead: step.lead,
      hero: step.context.heroStats,
      check: step.check,
      modifier: step.modifier,
      inspiration: widget.char.inspirationCount,
      soundService: ref.read(soundServiceProvider),
      forcedD20: ref.read(testerModeProvider).forcedD20,
    );
    if (rolled == null || !mounted) return;
    _inputController.clear();
    if (rolled.usedInspiration && !widget.testerEnabled) {
      await ref
          .read(storyRepositoryProvider)
          .spendInspirationForReroll(step.check.attribute);
    }
    final turn = await _turns.resolveCheck(
      step,
      rolled.result,
      usedInspiration: rolled.usedInspiration,
    );
    await _show(turn, check: rolled.result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final narrator = ref.watch(storyNarratorProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureOpeningScene();
    });

    return ListView(
          scrollCacheExtent: const ScrollCacheExtent.pixels(1800),
          padding: const EdgeInsets.all(12),
          children: [
            // --- The hero, where the story is -------------------------------
            if (_scene case final scene?) ...[
              SceneStage(
                place: _place,
                title: scene.locationName,
                heroAppearance: widget.hero.appearance,
                equippedCosmeticId: widget.hero.equippedCosmeticId,
                isDeserted: SceneStage.isDesertedIn(_world),
                badge: scene.isAuthored
                    ? null
                    : PixelTag(
                        key: const Key('story_narrator_source_tag'),
                        text: scene.isAiGenerated
                            ? l10n.storyModeAiBadge
                            : l10n.storyModeOfflineBadge,
                        color: scene.isAiGenerated
                            ? AppTheme.emberGold
                            : AppTheme.dullSilver,
                      ),
              ),
              const SizedBox(height: 12),
            ],

            // --- Day, money and food ----------------------------------------
            if (_world case final world?) ...[
              SurvivalBar(survival: world.survival, onTap: _loading ? null : _openBag),
              const SizedBox(height: 12),
            ],

            // --- Latest Story D20 Check -------------------------------------
            if (_lastCheck case final check?) ...[
              D20RollerBanner(
                reading: D20Reading.story(context, check),
                animationSeed: _rollSeed,
              ),
              const SizedBox(height: 12),
            ],

            // --- Current Game Master Scene & Interactive Choices ------------
            PixelFrame(
              key: const Key('story_scene_card'),
              child: _loading || _scene == null
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!_scene!.isAiGenerated &&
                            !_scene!.isAuthored &&
                            narrator is GeminiStoryNarrator &&
                            !_isWaiting(_scene!)) ...[
                          _OfflineNotice(
                            reason: _scene!.fallbackReason,
                            isStillOffline: _isStillOffline,
                            onRetry: _retryOnline,
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (_scene!.event != null) ...[
                          const SizedBox(height: 8),
                          PixelTag(
                            key: const Key('story_event_tag'),
                            text: l10n.storyEventBadge,
                            color: AppTheme.dangerRed,
                            leading: const PixelIcon(
                              PixelIcons.flame,
                              size: 14,
                              color: AppTheme.dangerRed,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          _scene!.narration,
                          key: const Key('story_narration_text'),
                          style: const TextStyle(
                            color: AppTheme.ashWhite,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                        if (FatigueLevel.of(_world?.fatigue ?? 0) case final level
                            when level != FatigueLevel.rested) ...[
                          const SizedBox(height: 10),
                          _MapNotice(
                            key: const Key('story_fatigue_notice'),
                            icon: PixelIcons.heart,
                            text: l10n.fatigueNotice(
                              context.game.fatigueName(level),
                              level.healthLoss,
                              level.powerLoss,
                            ),
                            onTap: () => widget.onOpenSection(StorySection.marks),
                          ),
                        ],
                        if (_world?.survival.hungerLevel case final level?
                            when level != HungerLevel.fed) ...[
                          const SizedBox(height: 10),
                          _MapNotice(
                            key: const Key('story_hunger_notice'),
                            icon: PixelIcons.provisions,
                            text: hungerNotice(context, level),
                            onTap: _openBag,
                          ),
                        ],
                        if (_world?.trip case final trip?) ...[
                          const SizedBox(height: 10),
                          _MapNotice(
                            key: const Key('story_trip_notice'),
                            icon: PixelIcons.map,
                            text: l10n.mapOnRoad(context.game.regionName(trip.to), trip.scenesLeft),
                            onTap: () => widget.onOpenSection(StorySection.realm),
                          ),
                        ],
                        // The Furnace comes after what becomes of its owner.
                        for (final id in _world?.campaign.pending != null
                            ? const <String>[]
                            : _world?.pendingFurnaces ?? const <String>[]) ...[
                          const SizedBox(height: 10),
                          _MapNotice(
                            key: Key('story_furnace_notice_$id'),
                            icon: PixelIcons.flame,
                            text: l10n.furnaceWaiting(context.game.legendaryBossName(id)),
                            onTap: () => widget.onOpenSection(StorySection.realm),
                          ),
                        ],
                        if (_changes.where((c) => c is! FurnaceWaiting).isNotEmpty) ...[
                          const SizedBox(height: 12),
                          WorldChangesList(
                            // The notice above already asks for the decision.
                            changes: [..._changes.where((c) => c is! FurnaceWaiting)],
                            onTap: (c) => switch (StorySection.forChange(c)) {
                              // Days, food and money are explained in the bag.
                              StorySection.scene => _openBag(),
                              final section => widget.onOpenSection(section),
                            },
                          ),
                        ],
                        if (_scene!.pendingFight case final fight?) ...[
                          const SizedBox(height: 12),
                          AppearanceCard.opponent(fight.opponentId),
                        ],
                        const SizedBox(height: 14),
                        if (_waitingButton(l10n) case final button?)
                          button
                        else ...[
                          for (final opt in _scene!.choices) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: PixelFrame(
                                key: Key('story_choice_${opt.id}'),
                                color: AppTheme.obsidianBlack,
                                onTap: () => _choose(opt),
                                child: Row(
                                  children: [
                                    // What moves the campaign stands out.
                                    if (opt.bossId != null || opt.leadId != null) ...[
                                      PixelIcon(
                                        opt.bossId != null ? PixelIcons.skull : PixelIcons.scroll,
                                        size: 16,
                                        color: opt.bossId != null
                                            ? AppTheme.dangerRed
                                            : AppTheme.emberGoldLight,
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    Expanded(
                                      child: Text(
                                        opt.label,
                                        style: const TextStyle(
                                          color: AppTheme.emberGold,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: AppTheme.dullSilver,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: const Key('story_free_input'),
                                  controller: _inputController,
                                  style: const TextStyle(
                                    color: AppTheme.ashWhite,
                                    fontSize: 13,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: l10n.storyInputHint,
                                    isDense: true,
                                    border: const OutlineInputBorder(),
                                  ),
                                  onSubmitted: (txt) => _submitAction(freeText: txt),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 78,
                                child: PixelButton(
                                  key: const Key('story_send_action_btn'),
                                  label: l10n.storySendAction,
                                  onPressed: () =>
                                      _submitAction(freeText: _inputController.text),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        );
  }
}

/// The AI did not tell this scene: says why and lets the player call it back.
class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice({
    required this.reason,
    required this.isStillOffline,
    required this.onRetry,
  });

  final String? reason;
  final bool isStillOffline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = reason?.trim() ?? '';
    return PixelFrame(
      key: const Key('story_ai_fallback_banner'),
      color: AppTheme.darkBlood,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [
              if (isStillOffline) l10n.storyAiStillOffline else l10n.storyAiOffline,
              if (note.isNotEmpty) aiFailureText(l10n, note),
            ].join(' '),
            style: const TextStyle(color: AppTheme.ashWhite, fontSize: 13, height: 1.35),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.dullSilver, fontSize: 11),
            ),
          ],
          const SizedBox(height: 8),
          PixelButton(
            key: const Key('story_ai_retry_btn'),
            label: l10n.storyAiRetryButton,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/// Something outside the text that concerns this scene; opens where it is.
class _MapNotice extends StatelessWidget {
  const _MapNotice({super.key, required this.icon, required this.text, required this.onTap});

  final PixelIconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PixelFrame(
        color: AppTheme.darkBlood,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        onTap: onTap,
        child: Row(
          children: [
            PixelIcon(icon, size: 16, color: AppTheme.emberGold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: AppTheme.emberGoldLight, fontSize: 12, height: 1.3),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.dullSilver, size: 16),
          ],
        ),
      );
}
