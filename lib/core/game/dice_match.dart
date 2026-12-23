import 'dart:math' as math;

import 'story_fight.dart';
import 'xp_rules.dart';

enum DiceMatchStatus {
  /// The hero may roll again some dice, or settle.
  rolling,

  /// The round is over; the next one waits.
  settled,
  won,
  lost,
}

/// A game against Lúdrigo: whoever takes [XpRules.diceRoundsToWin] rounds
/// first. He rolls in the open, the hero answers and may roll some dice again.
/// A tie goes to the house. Nothing but the story is at stake.
final class DiceMatch {
  const DiceMatch._({
    required this.isLoaded,
    required this.extraRolls,
    required this.house,
    required this.hero,
    this.heroRounds = 0,
    this.houseRounds = 0,
    this.hasRolledAgain = false,
    this.status = DiceMatchStatus.rolling,
  });

  /// Sits at the table. Each of the [help] found while studying is worth one
  /// more roll, to be used in any round.
  factory DiceMatch.start({
    required bool isLoaded,
    required int help,
    required math.Random random,
  }) =>
      DiceMatch._(
        isLoaded: isLoaded,
        extraRolls: help,
        house: _houseRoll(random, isLoaded),
        hero: _heroRoll(random),
      );

  factory DiceMatch.fromJson(Map<Object?, Object?> json) => DiceMatch._(
        isLoaded: json['isLoaded'] == true,
        extraRolls: json['extraRolls'] as int,
        house: (json['house'] as List).cast<int>(),
        hero: (json['hero'] as List).cast<int>(),
        heroRounds: json['heroRounds'] as int,
        houseRounds: json['houseRounds'] as int,
        hasRolledAgain: json['hasRolledAgain'] == true,
        status: DiceMatchStatus.values.byName(json['status'] as String),
      );

  Map<String, Object> toJson() => {
        'isLoaded': isLoaded,
        'extraRolls': extraRolls,
        'house': house,
        'hero': hero,
        'heroRounds': heroRounds,
        'houseRounds': houseRounds,
        'hasRolledAgain': hasRolledAgain,
        'status': status.name,
      };

  final bool isLoaded;
  final int extraRolls;
  final List<int> house;
  final List<int> hero;
  final int heroRounds;
  final int houseRounds;

  /// The free second roll of this round was used.
  final bool hasRolledAgain;
  final DiceMatchStatus status;

  int get houseTotal => house.fold(0, (a, b) => a + b);
  int get heroTotal => hero.fold(0, (a, b) => a + b);

  bool get isWinningRound => heroTotal > houseTotal;

  bool get canRollAgain =>
      status == DiceMatchStatus.rolling && (!hasRolledAgain || extraRolls > 0);

  bool get isOver => status == DiceMatchStatus.won || status == DiceMatchStatus.lost;

  /// Rolls again the dice at [picked] (0 to 2).
  DiceMatch rollAgain(Set<int> picked, math.Random random) {
    if (!canRollAgain || picked.isEmpty) return this;
    return _copy(
      hero: [
        for (final (i, die) in hero.indexed)
          picked.contains(i) ? random.nextInt(6) + 1 : die,
      ],
      extraRolls: hasRolledAgain ? extraRolls - 1 : extraRolls,
      hasRolledAgain: true,
    );
  }

  /// Closes the round with the dice on the table.
  DiceMatch settle() {
    if (status != DiceMatchStatus.rolling) return this;
    final mine = heroRounds + (isWinningRound ? 1 : 0);
    final theirs = houseRounds + (isWinningRound ? 0 : 1);
    return _copy(
      heroRounds: mine,
      houseRounds: theirs,
      status: mine >= XpRules.diceRoundsToWin
          ? DiceMatchStatus.won
          : theirs >= XpRules.diceRoundsToWin
              ? DiceMatchStatus.lost
              : DiceMatchStatus.settled,
    );
  }

  DiceMatch nextRound(math.Random random) => status != DiceMatchStatus.settled
      ? this
      : _copy(
          house: _houseRoll(random, isLoaded),
          hero: _heroRoll(random),
          hasRolledAgain: false,
          status: DiceMatchStatus.rolling,
        );

  // --- Odds ------------------------------------------------------------------

  /// Chance of taking this round by rolling again the dice at [picked] and
  /// stopping there.
  double roundChance(Set<int> picked) {
    final kept = [
      for (final (i, die) in hero.indexed)
        if (!picked.contains(i)) die,
    ].fold(0, (a, b) => a + b);
    return _above(houseTotal - kept, picked.length);
  }

  /// Dice worth rolling again now: empty when stopping is best.
  Set<int> get bestPick {
    var best = const <int>{};
    var chance = isWinningRound ? 1.0 : 0.0;
    for (final picked in _subsets) {
      final value = roundChance(picked);
      if (value > chance) {
        chance = value;
        best = picked;
      }
    }
    return best;
  }

  /// Chance of winning the whole game from here, always choosing well.
  double get matchChance {
    if (status == DiceMatchStatus.won) return 1;
    if (status == DiceMatchStatus.lost) return 0;
    final odds = _odds[isLoaded] ??= _MatchOdds(isLoaded);
    return status == DiceMatchStatus.settled
        ? odds.fromNewRound((heroRounds, houseRounds, extraRolls))
        : odds.fromDice(
            (heroRounds, houseRounds, extraRolls),
            houseTotal,
            _codeOf(hero),
            hasRolledAgain: hasRolledAgain,
          );
  }

  static final Map<bool, _MatchOdds> _odds = {};

  // --- Dice ------------------------------------------------------------------

  /// He rolls again, once, whatever came up low.
  static List<int> _houseRoll(math.Random random, bool loaded) => [
        for (var i = 0; i < 3; i++)
          switch (HouseDice.roll(random, loaded: loaded)) {
            <= XpRules.diceHouseRerollMax => HouseDice.roll(random, loaded: loaded),
            final die => die,
          },
      ];

  static List<int> _heroRoll(math.Random random) =>
      [for (var i = 0; i < 3; i++) random.nextInt(6) + 1];

  DiceMatch _copy({
    List<int>? house,
    List<int>? hero,
    int? extraRolls,
    int? heroRounds,
    int? houseRounds,
    bool? hasRolledAgain,
    DiceMatchStatus? status,
  }) =>
      DiceMatch._(
        isLoaded: isLoaded,
        extraRolls: extraRolls ?? this.extraRolls,
        house: house ?? this.house,
        hero: hero ?? this.hero,
        heroRounds: heroRounds ?? this.heroRounds,
        houseRounds: houseRounds ?? this.houseRounds,
        hasRolledAgain: hasRolledAgain ?? this.hasRolledAgain,
        status: status ?? this.status,
      );
}

const List<Set<int>> _subsets = [
  {0}, {1}, {2}, {0, 1}, {0, 2}, {1, 2}, {0, 1, 2}, //
];

/// How many of the 6^n rolls of n dice add up to each total.
final List<Map<int, int>> _sums = () {
  final all = [
    {0: 1},
  ];
  for (var n = 1; n <= 3; n++) {
    final next = <int, int>{};
    for (final e in all.last.entries) {
      for (var f = 1; f <= 6; f++) {
        next[e.key + f] = (next[e.key + f] ?? 0) + e.value;
      }
    }
    all.add(next);
  }
  return all;
}();

/// Chance of [count] honest dice adding up to more than [target].
double _above(int target, int count) {
  var ways = 0;
  for (final e in _sums[count].entries) {
    if (e.key > target) ways += e.value;
  }
  return ways / math.pow(6, count);
}

/// The three dice in order, as one number.
int _codeOf(List<int> dice) {
  final [a, b, c] = [...dice]..sort();
  return a * 100 + b * 10 + c;
}

/// Every different roll of three dice, with how likely it is.
final Map<int, double> _rolls = () {
  final all = <int, double>{};
  for (var a = 1; a <= 6; a++) {
    for (var b = 1; b <= 6; b++) {
      for (var c = 1; c <= 6; c++) {
        final code = _codeOf([a, b, c]);
        all[code] = (all[code] ?? 0) + 1 / 216;
      }
    }
  }
  return all;
}();

/// What each roll can become by rolling again some of its dice.
final Map<int, List<Map<int, double>>> _again = {};

List<Map<int, double>> _becoming(int code) => _again[code] ??= [
      for (final picked in _subsets)
        () {
          final dice = [code ~/ 100, code ~/ 10 % 10, code % 10];
          final kept = [for (var i = 0; i < 3; i++) if (!picked.contains(i)) dice[i]];
          final outcomes = math.pow(6, picked.length).toInt();
          final result = <int, double>{};
          for (var n = 0; n < outcomes; n++) {
            var rest = n;
            final next = [...kept];
            for (var i = 0; i < picked.length; i++) {
              next.add(rest % 6 + 1);
              rest ~/= 6;
            }
            final to = _codeOf(next);
            result[to] = (result[to] ?? 0) + 1 / outcomes;
          }
          return result;
        }(),
    ];

/// Rounds of the hero, rounds of the house and extra rolls left.
typedef _Score = (int, int, int);

/// Exact odds of the whole game, remembered as they are asked for.
class _MatchOdds {
  _MatchOdds(bool loaded) {
    final face = HouseDice.chances(loaded: loaded);
    // One die of the house, after rolling the low ones again.
    final die = List.filled(7, 0.0);
    for (var f = 1; f <= 6; f++) {
      if (f > XpRules.diceHouseRerollMax) {
        die[f] += face[f - 1];
      } else {
        for (var g = 1; g <= 6; g++) {
          die[g] += face[f - 1] * face[g - 1];
        }
      }
    }
    for (var a = 1; a <= 6; a++) {
      for (var b = 1; b <= 6; b++) {
        for (var c = 1; c <= 6; c++) {
          _house[a + b + c] = (_house[a + b + c] ?? 0) + die[a] * die[b] * die[c];
        }
      }
    }
  }

  /// Chance of each total of the house.
  final Map<int, double> _house = {};
  final Map<_Score, double> _rounds = {};
  final Map<(_Score, int, int, bool), double> _dice = {};

  double fromNewRound(_Score score) {
    final (mine, theirs, _) = score;
    if (mine >= XpRules.diceRoundsToWin) return 1;
    if (theirs >= XpRules.diceRoundsToWin) return 0;
    return _rounds[score] ??= () {
      var sum = 0.0;
      for (final MapEntry(key: target, value: likely) in _house.entries) {
        for (final roll in _rolls.entries) {
          sum += likely * roll.value * fromDice(score, target, roll.key, hasRolledAgain: false);
        }
      }
      return sum;
    }();
  }

  double fromDice(_Score score, int target, int code, {required bool hasRolledAgain}) {
    final (mine, theirs, extra) = score;
    // Ahead, there is no reason to touch the dice.
    if (code ~/ 100 + code ~/ 10 % 10 + code % 10 > target) {
      return fromNewRound((mine + 1, theirs, extra));
    }
    return _dice[(score, target, code, hasRolledAgain)] ??= () {
      var best = fromNewRound((mine, theirs + 1, extra));
      if (hasRolledAgain && extra == 0) return best;
      final left = (mine, theirs, hasRolledAgain ? extra - 1 : extra);
      for (final outcomes in _becoming(code)) {
        var sum = 0.0;
        for (final o in outcomes.entries) {
          sum += o.value * fromDice(left, target, o.key, hasRolledAgain: true);
        }
        best = math.max(best, sum);
      }
      return best;
    }();
  }
}
