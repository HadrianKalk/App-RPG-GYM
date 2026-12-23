import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_icon.dart';
import '../../../app/ui/pixel_sprite.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../app/ui/segmented_bar.dart';
import '../../../core/audio/sound_service.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/hero_profile.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/world_change.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../data/repositories/character_repository.dart';
import '../../../data/repositories/providers.dart';
import '../../../l10n/l10n.dart';
import '../../arena/presentation/d20_roll_dialog.dart';
import '../../arena/presentation/d20_roller_widget.dart';
import '../application/story_turn_service.dart';
import '../domain/gemini_story_narrator.dart';
import '../domain/story_narrator.dart';
import 'ai_refusal_dialog.dart';
import 'world_changes_list.dart';

/// Shows the campaign and collects what the player does. Each turn is conducted
/// by [StoryTurnService].
class StoryModeView extends ConsumerStatefulWidget {
  const StoryModeView({
    super.key,
    required this.char,
    required this.hero,
    required this.testerEnabled,
    required this.onStoryCombat,
  });

  final CharacterState char;
  final HeroProfile hero;
  final bool testerEnabled;

  /// Plays the fight and returns it decided, or `null` if it was not finished.
  final Future<CombatEncounter?> Function(
    StoryCombatSpec spec,
    CombatStats fighter,
  ) onStoryCombat;

  @override
  ConsumerState<StoryModeView> createState() => _StoryModeViewState();
}

class _StoryModeViewState extends ConsumerState<StoryModeView> {
  final _inputController = TextEditingController();
  StorySceneResponse? _scene;
  List<WorldChange> _changes = const [];
  StoryCheckResult? _lastCheck;
  int _rollSeed = 0;
  bool _loading = false;
  bool _initialized = false;
  String? _sceneSourceFingerprint;

  String _narratorFingerprint(StoryNarrator narrator) => switch (narrator) {
        GeminiStoryNarrator g => 'gemini:${g.model}:${g.apiKey.hashCode}',
        _ => 'offline:${narrator.runtimeType}',
      };

  @override
  void dispose() {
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
    try {
      await step();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Puts [turn] on screen and warns the player if the AI refused to tell it.
  Future<void> _show(StoryTurn turn, {StoryCheckResult? check}) async {
    if (!mounted) return;
    setState(() {
      _scene = turn.scene;
      _changes = turn.changes;
      _lastCheck = check;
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
        final fighter = await _turns.fightStats(_hero());
        if (!mounted) return;
        final fight = await widget.onStoryCombat(spec, fighter);
        if (fight == null || !mounted) return;
        await _show(await _turns.resolveFight(_hero(), spec, fight));
      });

  Future<void> _submitAction({String? freeText, StoryChoiceOption? choice}) =>
      _busy(() async {
        final text = freeText?.trim();
        if (choice == null && (text ?? '').isEmpty) return;
        final step = await _turns.act(_hero(), text: text, choice: choice);
        if (!mounted) return;
        switch (step) {
          case StoryRefused():
            // Nothing happens in the story, and the text stays to be rewritten.
            setState(() => _loading = false);
            await showAiRefusalDialog(context, isCommand: true);
          case StoryTurn():
            _inputController.clear();
            await _show(step);
          case StoryCheckNeeded():
            await _rollCheck(step);
        }
      });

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

  void _openChronicleSheet(BuildContext context, String weekKey) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.castIron,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          minChildSize: 0.4,
          expand: false,
          builder: (_, scrollCtrl) {
            return Consumer(
              builder: (context, ref, _) {
                final chaptersAsync =
                    ref.watch(weeklyStoryChaptersProvider(weekKey));
                final l10n = context.l10n;
                final display = DisplayFont.from(context);
                return Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.storyChronicleTitle} · $weekKey',
                        style: display.style(24, color: AppTheme.emberGold),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: chaptersAsync.when(
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Text('$e'),
                          data: (chapters) {
                            if (chapters.isEmpty) {
                              return Center(
                                child: Text(
                                  l10n.storyChronicleEmpty,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppTheme.dullSilver,
                                  ),
                                ),
                              );
                            }
                            return ListView.separated(
                              controller: scrollCtrl,
                              itemCount: chapters.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final c = chapters[i];
                                return PixelFrame(
                                  color: AppTheme.obsidianBlack,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      PixelTag(
                                        text: c.locationName,
                                        color: AppTheme.emberGold,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '▶ ${c.playerAction}',
                                        style: const TextStyle(
                                          color: AppTheme.dullSilver,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        c.narration,
                                        style: const TextStyle(
                                          color: AppTheme.ashWhite,
                                          fontSize: 12,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final display = DisplayFont.from(context);
    final arcAsync = ref.watch(weeklyStoryArcProvider);
    final bundle = arcAsync.value;
    if (arcAsync.hasError && bundle == null) {
      return Center(child: Text('${arcAsync.error}'));
    }
    if (bundle == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final arc = bundle.arc;
    final narrator = ref.watch(storyNarratorProvider);
    final chaptersCount =
        ref.watch(weeklyStoryChaptersProvider(arc.weekKey)).value?.length ??
            0;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureOpeningScene();
    });

    final boss = arc.weeklyBoss;
    return ListView(
          scrollCacheExtent: const ScrollCacheExtent.pixels(1800),
          padding: const EdgeInsets.all(12),
          children: [
            // --- Top Navigation & Chronicle Log -----------------------------
            Row(
              children: [
                const Spacer(),
                PixelFrame(
                  key: const Key('story_chronicle_btn'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  onTap: () => _openChronicleSheet(context, arc.weekKey),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PixelIcon(
                        PixelIcons.scroll,
                        size: 16,
                        color: AppTheme.emberGold,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.storyChronicleButton(chaptersCount),
                        style: display.style(16, color: AppTheme.emberGold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // --- Weekly Legendary Boss & Weakness Seals Card ----------------
            PixelFrame(
              color: AppTheme.darkBlood,
              highlight: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OpponentPortrait(opponentId: boss.id),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PixelTag(
                              text: l10n.storyWeeklyBossHeader(arc.weekKey),
                              color: AppTheme.emberGold,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              game.legendaryBossName(boss.id),
                              style: display.style(22, color: AppTheme.emberGold),
                            ),
                            Text(
                              game.legendaryBossClass(boss.id),
                              style: const TextStyle(
                                color: AppTheme.dullSilver,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    game.legendaryBossLore(boss.id),
                    style: const TextStyle(
                      color: AppTheme.ashWhite,
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.storyWeaknessSealsLabel(arc.weaknessStacks),
                        style: display.style(16, color: AppTheme.emberGold),
                      ),
                      if (arc.bossDefeated)
                        PixelTag(
                          text: l10n.storyBossDefeatedBadge,
                          color: AppTheme.emberGold,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SegmentedBar(
                    value: arc.weaknessStacks / 7.0,
                    color: AppTheme.emberGold,
                    segments: 7,
                    height: 8,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.storyWeaknessSealsHint,
                    style: const TextStyle(
                      color: AppTheme.darkAsh,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PixelButton(
                    key: const Key('story_challenge_boss_btn'),
                    label: l10n.storyChallengeWeeklyBoss,
                    onPressed: _loading || _scene?.pendingFight != null
                        ? null
                        : () => _playFight(
                              StoryCombatSpec(
                                tier: StoryCombatTier.legendary,
                                opponentId: boss.id,
                                weaknessStacks: arc.weaknessStacks,
                                reason: l10n.storyChallengeWeeklyBoss,
                              ),
                            ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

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
                        Row(
                          children: [
                            PixelTag(
                              text: _scene!.locationName,
                              color: AppTheme.emberGold,
                            ),
                            const Spacer(),
                            PixelTag(
                              key: const Key('story_narrator_source_tag'),
                              text: _scene!.isAiGenerated
                                  ? l10n.storyModeAiBadge
                                  : l10n.storyModeOfflineBadge,
                              color: _scene!.isAiGenerated
                                  ? AppTheme.emberGold
                                  : AppTheme.dullSilver,
                            ),
                          ],
                        ),
                        if (!_scene!.isAiGenerated &&
                            narrator is GeminiStoryNarrator &&
                            _scene!.pendingFight == null &&
                            _scene!.fallbackReason != null) ...[
                          const SizedBox(height: 8),
                          PixelFrame(
                            key: const Key('story_ai_fallback_banner'),
                            color: AppTheme.darkBlood,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.storyAiFallbackHint(
                                      _scene!.fallbackReason!,
                                    ),
                                    style: const TextStyle(
                                      color: AppTheme.emberGoldLight,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  key: const Key('story_ai_retry_btn'),
                                  onPressed: () =>
                                      _loadOpeningScene(refresh: true),
                                  child: Text(
                                    l10n.storyAiRetryButton,
                                    style: const TextStyle(
                                      color: AppTheme.emberGold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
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
                        if (_changes.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          WorldChangesList(changes: _changes),
                        ],
                        const SizedBox(height: 14),
                        if (_scene!.pendingFight case final fight?)
                          PixelButton(
                            key: const Key('story_fight_btn'),
                            label: l10n.storyFightButton,
                            onPressed: () => _playFight(fight),
                          )
                        else ...[
                          for (final opt in _scene!.choices) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: PixelFrame(
                                key: Key('story_choice_${opt.id}'),
                                color: AppTheme.obsidianBlack,
                                onTap: () => _submitAction(choice: opt),
                                child: Row(
                                  children: [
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
