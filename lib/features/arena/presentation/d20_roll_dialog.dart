import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_button.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../core/audio/sound_service.dart';
import '../../../core/game/attributes.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/story.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../l10n/l10n.dart';
import 'd20_roller_widget.dart';

enum _RollPhase { waiting, rolling, revealed }

/// Opens the d20 table for an attack or dungeon check. The player taps the die
/// and the natural number shown is the one the engine must use.
///
/// Returns `null` if dismissed before rolling.
Future<int?> showInteractiveD20RollDialog({
  required BuildContext context,
  required String actionTitle,
  required Attribute attribute,
  required int attributeModifier,
  required int proficiencyBonus,
  required int targetNumber,
  required SoundService soundService,
  bool isDifficultyClass = false,
  int? forcedD20,
  bool guaranteedNatural20 = false,
  String? continueHint,
}) async {
  D20Reading read(BuildContext context, List<int> rolls) {
    final natural = rolls.single;
    final isHit = natural + attributeModifier + proficiencyBonus >= targetNumber;
    return D20Reading.of(
      context,
      D20RollResult(
        naturalRoll: natural,
        attribute: attribute,
        attributeModifier: attributeModifier,
        proficiencyBonus: proficiencyBonus,
        targetNumber: targetNumber,
        outcome: switch (natural) {
          20 => D20Outcome.criticalHit,
          1 => D20Outcome.criticalFumble,
          _ => isHit ? D20Outcome.hit : D20Outcome.miss,
        },
      ),
      isDifficultyClass: isDifficultyClass,
    );
  }

  final l10n = context.l10n;
  final rolled = await _show(
    context,
    _D20RollDialogBody(
      actionTitle: actionTitle,
      targetLabel: isDifficultyClass
          ? l10n.dungeonDifficultyLabel(targetNumber)
          : l10n.combatArmorClassLabel(targetNumber),
      formula: _formula(context, attribute, attributeModifier, proficiencyBonus),
      tag: guaranteedNatural20 ? l10n.d20DialogInspiredBanner : null,
      continueHint: continueHint ?? l10n.d20DialogTapToContinue,
      read: read,
      soundService: soundService,
      forcedD20: guaranteedNatural20 ? 20 : forcedD20,
    ),
  );
  return rolled?.rolls.single;
}

/// Opens the d20 table for a Story check: Marks may add a bonus or a second
/// die, and a failure can be rolled again with [inspiration].
///
/// Returns `null` if the player backs off before rolling.
Future<({StoryCheckResult result, bool usedInspiration})?> showStoryCheckDialog({
  required BuildContext context,
  required String actionTitle,
  required CombatStats hero,
  required StorySkillCheckSpec check,
  required CheckModifier modifier,
  required int inspiration,
  required SoundService soundService,
  String? lead,
  int? forcedD20,
}) async {
  final l10n = context.l10n;
  StoryCheckResult resolve(List<int> rolls) => WorldEngine.resolveCheck(
        hero: hero,
        attribute: check.attribute,
        target: check.difficultyClass,
        modifier: modifier,
        rolls: rolls,
      );

  final rolled = await _show(
    context,
    _D20RollDialogBody(
      actionTitle: actionTitle,
      targetLabel: l10n.dungeonDifficultyLabel(check.difficultyClass),
      lead: lead,
      formula: [
        _formula(
          context,
          check.attribute,
          hero.attackModifierFor(check.attribute),
          hero.proficiencyBonus,
        ),
        if (modifier.bonus != 0)
          '${l10n.storyCheckMark} (${D20Reading.signed(modifier.bonus)})',
      ].join(' + '),
      tag: switch (modifier.mode) {
        RollMode.normal => null,
        RollMode.advantage => l10n.storyCheckAdvantage,
        RollMode.disadvantage => l10n.storyCheckDisadvantage,
      },
      continueHint: l10n.storyCheckContinue,
      diceCount: modifier.mode == RollMode.normal ? 1 : 2,
      read: (context, rolls) => D20Reading.story(context, resolve(rolls)),
      canReroll: (rolls) => inspiration > 0 && !resolve(rolls).grade.isSuccess,
      rerollLabel: l10n.storyRerollInspiration(inspiration),
      soundService: soundService,
      forcedD20: forcedD20,
    ),
  );
  if (rolled == null) return null;
  return (result: resolve(rolled.rolls), usedInspiration: rolled.rerolled);
}

typedef _Rolled = ({List<int> rolls, bool rerolled});

String _formula(BuildContext context, Attribute attribute, int modifier, int proficiency) =>
    '1d20 + ${context.game.attributeCode(attribute)} (${D20Reading.signed(modifier)}) + Prof (+$proficiency)';

Future<_Rolled?> _show(BuildContext context, _D20RollDialogBody body) => showDialog<_Rolled>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: body,
      ),
    );

class _D20RollDialogBody extends StatefulWidget {
  const _D20RollDialogBody({
    required this.actionTitle,
    required this.targetLabel,
    required this.formula,
    required this.continueHint,
    required this.read,
    required this.soundService,
    this.lead,
    this.tag,
    this.diceCount = 1,
    this.canReroll,
    this.rerollLabel = '',
    this.forcedD20,
  });

  final String actionTitle;
  final String targetLabel;
  final String formula;
  final String continueHint;

  /// Story text that leads to the roll.
  final String? lead;

  /// Highlighted reason why this roll is special.
  final String? tag;
  final int diceCount;
  final D20Reading Function(BuildContext context, List<int> rolls) read;

  /// Whether Inspiration may be spent on these dice. Offered once.
  final bool Function(List<int> rolls)? canReroll;
  final String rerollLabel;
  final SoundService soundService;
  final int? forcedD20;

  @override
  State<_D20RollDialogBody> createState() => _D20RollDialogBodyState();
}

class _D20RollDialogBodyState extends State<_D20RollDialogBody>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _rollController;

  _RollPhase _phase = _RollPhase.waiting;
  List<int> _rolls = const [10];
  bool _rerolled = false;
  int _displayFace = 20;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _rollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

    _rollController.addListener(_onRollTick);
    _rollController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _revealResult();
      }
    });
  }

  void _onRollTick() {
    if (_phase != _RollPhase.rolling) return;
    final step = (_rollController.value * 14).floor();
    final face = ((step * 7 + _rolls.first) % 20) + 1;
    if (face != _displayFace) {
      setState(() => _displayFace = face);
    }
  }

  void _startRoll() {
    if (_phase != _RollPhase.waiting) {
      if (_phase == _RollPhase.revealed) {
        _closeWithResult();
      }
      return;
    }

    _roll();
  }

  void _reroll() {
    _rerolled = true;
    _roll();
  }

  void _roll() {
    final rng = math.Random();
    setState(() {
      _rolls = [
        for (var i = 0; i < widget.diceCount; i++)
          widget.forcedD20?.clamp(1, 20) ?? rng.nextInt(20) + 1,
      ];
      _phase = _RollPhase.rolling;
    });

    unawaited(widget.soundService.play(GameSfx.diceRoll));
    _rollController.forward(from: 0);
  }

  void _revealResult() {
    final natural = widget.read(context, _rolls).natural;
    setState(() {
      _displayFace = natural;
      _phase = _RollPhase.revealed;
    });

    if (natural == 20) {
      unawaited(widget.soundService.play(GameSfx.criticalHit));
    } else if (natural == 1) {
      unawaited(widget.soundService.play(GameSfx.criticalFumble));
    } else {
      unawaited(widget.soundService.play(GameSfx.diceReveal));
    }
  }

  void _closeWithResult() {
    if (mounted) {
      Navigator.of(context).pop((rolls: _rolls, rerolled: _rerolled));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = DisplayFont.from(context);
    final reading =
        _phase == _RollPhase.revealed ? widget.read(context, _rolls) : null;
    final accentColor = reading?.accent ?? AppTheme.emberGold;
    final offersReroll =
        reading != null && !_rerolled && (widget.canReroll?.call(_rolls) ?? false);

    // Once the die is thrown there is no backing off from its result.
    return PopScope(
      canPop: _phase == _RollPhase.waiting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _phase == _RollPhase.revealed) _closeWithResult();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: reading != null && !offersReroll ? _closeWithResult : null,
          child: PixelFrame(
          key: const Key('d20_interactive_dialog'),
          highlight: true,
          color: reading?.frame ?? AppTheme.castIron,
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
            children: [
              // --- Header -----------------------------------------------------
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.actionTitle,
                      style: display.style(24, color: AppTheme.emberGold),
                    ),
                  ),
                  PixelTag(
                    text: 'vs ${widget.targetLabel}',
                    color: AppTheme.emberGold,
                  ),
                  if (_phase == _RollPhase.waiting) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      key: const Key('d20_dialog_close_btn'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      onPressed: () => Navigator.of(context).pop(null),
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppTheme.dullSilver,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),

              if (widget.lead case final lead? when _phase == _RollPhase.waiting) ...[
                Text(
                  lead,
                  style: const TextStyle(
                    color: AppTheme.ashWhite,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (widget.tag case final tag?) ...[
                PixelTag(text: tag, color: AppTheme.emberGold),
                const SizedBox(height: 6),
              ],
              Text(
                widget.formula,
                style: const TextStyle(color: AppTheme.dullSilver, fontSize: 12),
              ),
              const SizedBox(height: 8),

              // --- Interactive Drop & Tumble Die Stage ------------------------
              GestureDetector(
                key: const Key('d20_dialog_tap_area'),
                onTap: _startRoll,
                child: Container(
                  width: double.infinity,
                  height: 148,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.obsidianBlack,
                    border: Border.all(color: accentColor, width: 2),
                  ),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([
                      _pulseController,
                      _rollController,
                    ]),
                    builder: (context, _) {
                      var offsetY = 0.0;
                      var angle = 0.0;
                      var scale = 1.0;

                      if (_phase == _RollPhase.waiting) {
                        scale = 1.0 + 0.06 * _pulseController.value;
                      } else if (_phase == _RollPhase.rolling) {
                        final bounce = Curves.bounceOut.transform(
                          _rollController.value,
                        );
                        offsetY = -58.0 * (1.0 - bounce);
                        angle = _rollController.value * math.pi * 5.0;
                        scale = 0.85 + 0.25 * _rollController.value;
                      } else if (_phase == _RollPhase.revealed) {
                        scale = _displayFace == 20 ? 1.16 : 1.05;
                      }

                      return Transform.translate(
                        offset: Offset(0, offsetY),
                        child: Transform.rotate(
                          angle: angle,
                          child: Transform.scale(
                            scale: scale,
                            child: SizedBox(
                              width: 88,
                              height: 88,
                              child: CustomPaint(
                                painter: D20FacetPainter(
                                  borderColor: accentColor,
                                  fillColor: switch (reading) {
                                    D20Reading(isExtreme: true, natural: 20) =>
                                      const Color(0xFF423015),
                                    final r? => r.frame,
                                    null => AppTheme.castIron,
                                  },
                                ),
                                child: Center(
                                  child: Text(
                                    _phase == _RollPhase.waiting
                                        ? 'd20'
                                        : '$_displayFace',
                                    key: const Key('d20_dialog_face_text'),
                                    style: display.style(
                                      _phase == _RollPhase.waiting ? 26 : 36,
                                      color: accentColor,
                                      height: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // --- Status / Result Footer -------------------------------------
              if (_phase == _RollPhase.waiting)
                Text(
                  l10n.d20DialogTapToRoll,
                  textAlign: TextAlign.center,
                  style: display.style(22, color: AppTheme.emberGold),
                )
              else if (_phase == _RollPhase.rolling)
                Text(
                  l10n.d20DialogRolling,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.dullSilver, fontSize: 13),
                )
              else ...[
                Text(
                  reading!.headline,
                  textAlign: TextAlign.center,
                  style: display.style(22, color: accentColor, height: 1.1),
                ),
                const SizedBox(height: 4),
                Text(
                  reading.formula,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.ashWhite, fontSize: 12),
                ),
                const SizedBox(height: 8),
                if (offersReroll) ...[
                  PixelButton(
                    key: const Key('story_reroll_inspiration_btn'),
                    label: widget.rerollLabel,
                    onPressed: _reroll,
                  ),
                  const SizedBox(height: 10),
                ],
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _closeWithResult,
                  child: Text(
                    offersReroll ? l10n.storyCheckAccept : widget.continueHint,
                    key: const Key('d20_dialog_continue_hint'),
                    style: display.style(18, color: AppTheme.emberGold),
                  ),
                ),
              ],
            ],
          ),
          ),
          ),
      ),
    ),
    );
  }
}
