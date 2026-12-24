import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_button.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../app/ui/pixel_sprite.dart';
import '../../../../core/audio/sound_service.dart';
import '../../../../core/game/dice_match.dart';
import '../../../../core/game/world/campaign/campaign_state.dart';
import '../../../../core/game/xp_rules.dart';
import '../../../../l10n/l10n.dart';
import '../world_section_view.dart';

/// How the player left the table: with the game decided, or flipping it.
enum TableExit { finished, flipped }

/// The game of dice against a boss. Nothing but the story is at stake.
///
/// Every roll is saved by [onChanged] before it is shown, so closing the app
/// never gives a second chance.
class DiceTableScreen extends StatefulWidget {
  const DiceTableScreen({
    super.key,
    required this.table,
    required this.onChanged,
    this.sound,
    this.random,
  });

  final OpenTable table;
  final Future<void> Function(DiceMatch match) onChanged;

  final SoundService? sound;

  /// Fixed in tests.
  final math.Random? random;

  @override
  State<DiceTableScreen> createState() => _DiceTableScreenState();
}

class _DiceTableScreenState extends State<DiceTableScreen> {
  late DiceMatch _match = widget.table.match;
  late final math.Random _random = widget.random ?? math.Random();
  Set<int> _picked = {};
  bool _isBusy = false;

  Future<void> _play(DiceMatch next) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    await widget.onChanged(next);
    if (!mounted) return;
    unawaited(widget.sound?.play(_soundOf(next)));
    setState(() {
      _match = next;
      _picked = {};
      _isBusy = false;
    });
  }

  /// The dice rolling, or the round and the game being decided.
  GameSfx _soundOf(DiceMatch next) => switch (next) {
        _ when next.isOver =>
          next.heroRounds > next.houseRounds ? GameSfx.victory : GameSfx.defeat,
        _ when next.heroRounds > _match.heroRounds => GameSfx.diceReveal,
        _ when next.houseRounds > _match.houseRounds => GameSfx.criticalFumble,
        _ => GameSfx.diceRoll,
      };

  void _toggle(int i) => setState(
        () => _picked = _picked.contains(i) ? ({..._picked}..remove(i)) : {..._picked, i},
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bossId = widget.table.bossId;
    final name = context.game.bossShortName(bossId);
    final isRolling = _match.status == DiceMatchStatus.rolling;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tableTitle(name))),
      body: ListView(
        key: const Key('dice_table'),
        padding: const EdgeInsets.all(12),
        children: [
          PixelFrame(
            color: AppTheme.darkBlood,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OpponentPortrait(opponentId: bossId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.tableRounds(_match.heroRounds, _match.houseRounds),
                        key: const Key('dice_rounds'),
                        style: DisplayFont.from(context).style(20, height: 1.1, color: AppTheme.emberGold),
                      ),
                      const SizedBox(height: 4),
                      WorldText(l10n.tableRules(XpRules.diceRoundsToWin)),
                      WorldText(
                        _match.isLoaded ? l10n.tableLoaded : l10n.tableHonest,
                        color: _match.isLoaded ? AppTheme.emberGoldLight : AppTheme.emberGold,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Hand(title: l10n.tableHouse, dice: _match.house, total: _match.houseTotal),
          const SizedBox(height: 10),
          _Hand(
            title: l10n.tableYou,
            dice: _match.hero,
            total: _match.heroTotal,
            picked: _picked,
            onTap: _match.canRollAgain && !_isBusy ? _toggle : null,
            isWinning: _match.isWinningRound,
          ),
          const SizedBox(height: 10),
          _odds(l10n, isRolling),
          const SizedBox(height: 12),
          ..._actions(l10n, isRolling),
        ],
      ),
    );
  }

  Widget _odds(AppLocalizations l10n, bool isRolling) => PixelFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorldText(l10n.tableExtra(_match.extraRolls)),
            if (isRolling && !_match.canRollAgain)
              WorldText(l10n.tableNoRolls, color: AppTheme.dullSilver),
            if (_picked.isNotEmpty)
              WorldText(
                l10n.tableRoundChance((_match.roundChance(_picked) * 100).round()),
                color: AppTheme.emberGoldLight,
              ),
            if (!_match.isOver)
              WorldText(
                l10n.tableMatchChance((_match.matchChance * 100).round()),
                color: AppTheme.emberGold,
              )
            else
              Text(
                _match.status == DiceMatchStatus.won ? l10n.tableWon : l10n.tableLost,
                key: const Key('dice_result'),
                style: DisplayFont.from(context).style(24, height: 1.1, color: AppTheme.emberGold),
              ),
            if (_match.status == DiceMatchStatus.settled)
              WorldText(_match.isWinningRound ? l10n.tableRoundWon : l10n.tableRoundLost),
          ],
        ),
      );

  List<Widget> _actions(AppLocalizations l10n, bool isRolling) {
    const gap = SizedBox(height: 8);
    if (_match.isOver) {
      return [
        PixelButton(
          key: const Key('dice_continue_btn'),
          label: l10n.storyCombatContinue,
          onPressed: () => Navigator.of(context).pop(TableExit.finished),
        ),
      ];
    }
    return [
      if (isRolling) ...[
        PixelButton(
          key: const Key('dice_roll_btn'),
          label: l10n.tableRoll,
          onPressed: _match.canRollAgain && _picked.isNotEmpty && !_isBusy
              ? () => _play(_match.rollAgain(_picked, _random))
              : null,
        ),
        gap,
        PixelButton(
          key: const Key('dice_settle_btn'),
          label: l10n.tableSettle,
          variant: PixelButtonVariant.secondary,
          onPressed: _isBusy ? null : () => _play(_match.settle()),
        ),
      ] else
        PixelButton(
          key: const Key('dice_next_btn'),
          label: l10n.tableNext,
          onPressed: _isBusy ? null : () => _play(_match.nextRound(_random)),
        ),
      const SizedBox(height: 20),
      WorldText(l10n.tableFlipHint, color: AppTheme.dullSilver),
      const SizedBox(height: 6),
      PixelButton(
        key: const Key('dice_flip_btn'),
        label: l10n.tableFlip,
        variant: PixelButtonVariant.secondary,
        onPressed: _isBusy ? null : () => Navigator.of(context).pop(TableExit.flipped),
      ),
      gap,
      PixelButton(
        key: const Key('dice_leave_btn'),
        label: l10n.tableLeave,
        variant: PixelButtonVariant.secondary,
        onPressed: _isBusy ? null : () => Navigator.of(context).pop(),
      ),
    ];
  }
}

/// The three dice of one side and what they add up to.
class _Hand extends StatelessWidget {
  const _Hand({
    required this.title,
    required this.dice,
    required this.total,
    this.picked = const {},
    this.onTap,
    this.isWinning = false,
  });

  final String title;
  final List<int> dice;
  final int total;
  final Set<int> picked;
  final ValueChanged<int>? onTap;
  final bool isWinning;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = DisplayFont.from(context);
    return PixelFrame(
      highlight: isWinning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: display.style(20, height: 1.1))),
              Text(l10n.tableTotal(total), style: display.style(20, height: 1.1, color: AppTheme.emberGold)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, value) in dice.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Semantics(
                    button: onTap != null,
                    selected: picked.contains(i),
                    label: picked.contains(i)
                        ? l10n.tableDieChosen(i + 1, value)
                        : l10n.tableDie(i + 1, value),
                    child: GestureDetector(
                      key: onTap == null ? null : Key('dice_pick_$i'),
                      onTap: onTap == null ? null : () => onTap!(i),
                      child: CustomPaint(
                        size: const Size.square(64),
                        painter: _DiePainter(value, isPicked: picked.contains(i)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A bone die drawn on a 16x16 grid.
class _DiePainter extends CustomPainter {
  _DiePainter(this.value, {required this.isPicked});

  final int value;
  final bool isPicked;

  static const _pips = <int, List<(int, int)>>{
    1: [(1, 1)],
    2: [(0, 0), (2, 2)],
    3: [(0, 0), (1, 1), (2, 2)],
    4: [(0, 0), (2, 0), (0, 2), (2, 2)],
    5: [(0, 0), (2, 0), (1, 1), (0, 2), (2, 2)],
    6: [(0, 0), (2, 0), (0, 1), (2, 1), (0, 2), (2, 2)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final px = size.width / 16;
    final paint = Paint()..isAntiAlias = false;
    void rect(int x, int y, int w, int h, Color c) =>
        canvas.drawRect(Rect.fromLTWH(x * px, y * px, w * px, h * px), paint..color = c);
    final edge = isPicked ? AppTheme.emberGold : const Color(0xFF14131A);
    // Outline with cut corners, bone, light on top and shade below.
    rect(1, 0, 14, 16, edge);
    rect(0, 1, 16, 14, edge);
    rect(1, 1, 14, 14, const Color(0xFFD9CCA6));
    rect(1, 1, 14, 1, const Color(0xFFF4ECD2));
    rect(1, 13, 14, 2, const Color(0xFFA8946C));
    rect(14, 1, 1, 14, const Color(0xFFA8946C));
    for (final (x, y) in _pips[value]!) {
      rect(3 + x * 4, 3 + y * 4, 2, 2, const Color(0xFF3F1118));
    }
  }

  @override
  bool shouldRepaint(_DiePainter old) => old.value != value || old.isPicked != isPicked;
}
