import 'dart:math' as math;

import 'world/campaign/campaign_catalog.dart';
import 'xp_rules.dart';

/// What the campaign brings to a boss fight: what the hero found out, who is
/// beside them and the lock still closed. Weekly bosses never have one.
///
/// Immutable: `CombatEngine` replaces it as the fight goes on.
final class StoryFight {
  const StoryFight({
    required this.bossId,
    this.seesBlow = false,
    this.knowsWeakness = false,
    this.dropsShield = false,
    this.weakTo,
    this.attack = AttackType.slash,
    this.lock,
    this.isLockOpen = false,
    this.relic,
    this.ally,
    this.allyHits = 0,
    this.isMomentUsed = false,
    this.isOpeningUsed = false,
    this.hasNoticedLock = false,
    this.fullPlates = 0,
    this.houseDie,
    this.isDieLoaded = false,
  });

  final String bossId;

  /// Shows the coming blow of the boss.
  final bool seesBlow;
  final bool knowsWeakness;
  final bool dropsShield;
  final AttackType? weakTo;
  final AttackType attack;

  final BossLock? lock;

  /// The key was found, by people or by a relic.
  final bool isLockOpen;
  final Relic? relic;

  final StoryAlly? ally;

  /// Blows the ally took. With [XpRules.allyMaxHits] they are out.
  final int allyHits;
  final bool isMomentUsed;

  /// The advantage of the dropped shield happens once.
  final bool isOpeningUsed;

  /// The hero already saw that blows do nothing, and may retreat.
  final bool hasNoticedLock;

  /// Plates of the wall when whole.
  final int fullPlates;

  /// Die Lúdrigo shows this turn; `null` in the other fights.
  final int? houseDie;
  final bool isDieLoaded;

  bool get isLocked => lock != null && !isLockOpen;

  bool get isAllyUp => ally != null && allyHits < XpRules.allyMaxHits;

  bool get hitsWeakness => knowsWeakness && weakTo != null && weakTo == attack;

  StoryFight copyWith({
    int? allyHits,
    bool? isMomentUsed,
    bool? isOpeningUsed,
    bool? hasNoticedLock,
    int? fullPlates,
    int? houseDie,
  }) =>
      StoryFight(
        bossId: bossId,
        seesBlow: seesBlow,
        knowsWeakness: knowsWeakness,
        dropsShield: dropsShield,
        weakTo: weakTo,
        attack: attack,
        lock: lock,
        isLockOpen: isLockOpen,
        relic: relic,
        ally: ally,
        allyHits: allyHits ?? this.allyHits,
        isMomentUsed: isMomentUsed ?? this.isMomentUsed,
        isOpeningUsed: isOpeningUsed ?? this.isOpeningUsed,
        hasNoticedLock: hasNoticedLock ?? this.hasNoticedLock,
        fullPlates: fullPlates ?? this.fullPlates,
        houseDie: houseDie ?? this.houseDie,
        isDieLoaded: isDieLoaded,
      );
}

/// The dice of the house. In the loaded ones the six comes up five times more.
abstract final class HouseDice {
  static const int _loadedSix = 5;

  /// Chance of each face, from 1 to 6.
  static List<double> chances({required bool loaded}) {
    final six = loaded ? _loadedSix : 1;
    return [for (var f = 1; f <= 6; f++) (f == 6 ? six : 1) / (5 + six)];
  }

  static int roll(math.Random random, {required bool loaded}) {
    if (!loaded) return random.nextInt(6) + 1;
    final face = random.nextInt(5 + _loadedSix) + 1;
    return math.min(face, 6);
  }
}
