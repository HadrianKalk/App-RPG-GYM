import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_icon.dart';
import '../../../app/ui/pixel_sprite.dart';
import '../../../app/ui/scene_backdrop.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/hero_appearance.dart';
import '../../../core/game/story_fight.dart';
import '../../../l10n/l10n.dart';
import 'fight/fight_text.dart';
import 'stage_backdrop.dart';

/// Visual 16-bit side-view Battle Stage displaying the Hero (left) and the
/// Opponent (right, facing left) on a dark-fantasy stone floor, with
/// weapon-specific attack poses, projectile/slash/spell VFX, hit flash/shake,
/// and floating damage/crit/heal indicators.
class CombatStageWidget extends StatefulWidget {
  const CombatStageWidget({
    super.key,
    required this.encounter,
    required this.heroAppearance,
    required this.animationSeed,
    this.equippedCosmeticId,
    this.setting = BattleSetting.duel,
    this.scenery,
  });

  final CombatEncounter encounter;
  final HeroAppearance heroAppearance;
  final String? equippedCosmeticId;
  final int animationSeed;

  /// Chooses the scenery (weekly bosses always bring their own).
  final BattleSetting setting;

  /// Backdrop of the place where a fight of the story happens.
  final String? scenery;

  @override
  State<CombatStageWidget> createState() => _CombatStageWidgetState();
}

// Stage geometry, in logical pixels.
const double _stageHeight = 200;

/// The scenery is this wide; larger screens centre the stage.
const double _maxStageWidth = 480;
const double _spritePixel = 2.0;
const double _sideMargin = 8;

/// Soles sit a little below the floor edge so fighters stand on the stones.
const double _feetBottom = 16;

/// How far ahead and behind the ally stands.
const double _allyStep = 58;
const double _allyDepth = 14;

/// Height of the fighters' torso, where hits land.
const double _hitHeight = 78;

/// Popups float over the heads but stay under the status chips at the top.
const double _popupBottom = 120;

/// Share of an attack phase during which the target flashes when hit.
const double _flashLength = 0.2;

/// Moment of an attack phase (0..1) at which the blow reaches its target.
double _impactOf(AttackAnimationKind kind) => switch (kind) {
  AttackAnimationKind.staffArcaneCast ||
  AttackAnimationKind.bowPiercingShot ||
  AttackAnimationKind.primalSongWave => 0.68,
  _ => 0.32,
};

class _CombatStageWidgetState extends State<CombatStageWidget>
    with TickerProviderStateMixin {
  late final AnimationController _idleController;
  late final AnimationController _actionController;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _actionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void didUpdateWidget(covariant CombatStageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationSeed != widget.animationSeed &&
        widget.encounter.turn > 1) {
      _actionController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idleController.dispose();
    _actionController.dispose();
    super.dispose();
  }

  AttackAnimationKind _heroAttackKind(_TurnPicture turn) =>
      widget.heroAppearance.resolveAttackAnimation(
        characterClass: widget.encounter.hero.characterClass,
        isClassSkill: turn.isTechnique,
        isDefend: turn.isGuarding,
      );

  @override
  Widget build(BuildContext context) {
    final display = DisplayFont.from(context);
    final encounter = widget.encounter;
    final turn = _TurnPicture.of(context, encounter);
    final heroAttackKind = _heroAttackKind(turn);
    final enemyId = encounter.opponent.id;
    final enemyAttackKind = OpponentSprites.attackKindFor(enemyId);
    final isOngoing = encounter.status == CombatStatus.ongoing;
    // A reaction has no blow of the hero to show: the enemy goes first.
    final split = turn.isReaction ? 0.10 : 0.55;

    final backdrop = StageBackdrops.resolve(
      encounter,
      widget.setting,
      scenery: widget.scenery,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxStageWidth),
        child: PixelFrame(
          key: const Key('combat_stage_widget'),
          padding: EdgeInsets.zero,
          color: AppTheme.obsidianBlack,
          child: SizedBox(
            height: _stageHeight,
            child: AnimatedBuilder(
              animation: Listenable.merge([_idleController, _actionController]),
              builder: (context, _) {
                final t = _actionController.value;
                final isAnimating =
                    _actionController.isAnimating || (t > 0.0 && t < 1.0);
                final idleBob = math.sin(_idleController.value * math.pi) * 2.0;

                // First the hero acts, then the enemy.
                final inHeroPhase = isAnimating && t <= split;
                final heroPhaseT = inHeroPhase ? t / split : 0.0;
                final inEnemyPhase = isAnimating && t > split && turn.enemyKind != null;
                final enemyPhaseT =
                    inEnemyPhase ? ((t - split) / (1 - split)).clamp(0.0, 1.0) : 0.0;

                // Determine Hero Pose & Offset
                var heroPose = HeroPose.idle;
                var heroDx = 0.0;
                var heroDy = -idleBob;
                Color? heroFlash;
                final heroImpact = _impactOf(heroAttackKind);
                final enemyImpact = _enemyImpact(enemyAttackKind, turn.enemyKind);

                if (encounter.status == CombatStatus.victory) {
                  heroPose = HeroPose.flex;
                } else if (inHeroPhase && !turn.isReaction) {
                  heroPose = HeroPose.forAttack(heroAttackKind);
                  final lungeCurve = math.sin(heroPhaseT * math.pi);
                  heroDx = switch (heroAttackKind) {
                    AttackAnimationKind.daggerShadowFlurry => 92.0 * lungeCurve,
                    AttackAnimationKind.greatswordCleave ||
                    AttackAnimationKind.martialKiStrike ||
                    AttackAnimationKind.holyRadiantSmite ||
                    AttackAnimationKind.eldritchRunicSlash => 54.0 * lungeCurve,
                    AttackAnimationKind.staffArcaneCast ||
                    AttackAnimationKind.primalSongWave => 14.0 * lungeCurve,
                    AttackAnimationKind.bowPiercingShot ||
                    AttackAnimationKind.defensiveGuard => 4.0 * lungeCurve,
                  };
                  if (turn.isFumble && heroPhaseT > 0.35) {
                    heroFlash = AppTheme.bloodCrimson;
                    heroDx = math.sin(heroPhaseT * math.pi * 10) * 6.0;
                  }
                } else if (inEnemyPhase) {
                  if (turn.isGuarding || turn.isParry) heroPose = HeroPose.guard;
                  if (turn.isParry && enemyPhaseT > enemyImpact && enemyPhaseT < 0.9) {
                    // The blade goes up to meet the other one.
                    heroPose = HeroPose.forAttack(heroAttackKind);
                    heroDx = 10;
                    heroFlash = enemyPhaseT < enemyImpact + _flashLength
                        ? AppTheme.emberGold
                        : null;
                  } else if (turn.isEvaded) {
                    // Out of the way a moment before the blow arrives.
                    final leap = math.sin(
                      ((enemyPhaseT - enemyImpact + 0.22) / 0.6).clamp(0.0, 1.0) * math.pi,
                    );
                    heroDx = -34.0 * leap;
                    heroDy -= 14.0 * leap;
                  } else if (turn.damageToHero > 0 &&
                      enemyPhaseT > enemyImpact &&
                      enemyPhaseT < 0.95) {
                    if (enemyPhaseT < enemyImpact + _flashLength) {
                      heroFlash = AppTheme.bloodCrimson;
                    }
                    heroDx = math.sin(enemyPhaseT * math.pi * 12) * (turn.isHeavyHit ? 9 : 5);
                  }
                }

                // Determine Enemy Pose & Offset
                var enemyPose = HeroPose.idle;
                var enemyDx = 0.0;
                var enemyDy = -idleBob;
                Color? enemyFlash;

                if (inHeroPhase && heroPhaseT > heroImpact && heroPhaseT < 0.95) {
                  if (turn.isMiss) {
                    enemyDx = 18.0 * math.sin(heroPhaseT * math.pi);
                  } else if (turn.damageToEnemy > 0) {
                    if (heroPhaseT < heroImpact + _flashLength) {
                      enemyFlash = turn.isCritical || turn.isFinisher
                          ? AppTheme.emberGold
                          : AppTheme.ashWhite;
                    }
                    enemyDx = math.sin(heroPhaseT * math.pi * 14) * (turn.isFinisher ? 12 : 6);
                  }
                } else if (inEnemyPhase) {
                  if (turn.enemyKind case BlowKind.guard || BlowKind.charge) {
                    enemyPose = HeroPose.guard;
                  } else {
                    enemyPose = HeroPose.forAttack(enemyAttackKind);
                  }
                  enemyDx = _enemyStep(turn.enemyKind!, enemyPhaseT, enemyImpact);
                }
                // On the floor until the hero takes the chance.
                final isDown = (isOngoing &&
                        encounter.isEnemyStaggered &&
                        (!isAnimating || t > split + 0.3)) ||
                    (inHeroPhase && turn.isFinisher);
                final isGathering =
                    isOngoing && turn.enemyKind == BlowKind.charge && !encounter.isEnemyStaggered;
                // The whole ground feels a heavy blow.
                final isQuaking = (inEnemyPhase &&
                        turn.isHeavyHit &&
                        enemyPhaseT > enemyImpact &&
                        enemyPhaseT < enemyImpact + 0.3) ||
                    (inHeroPhase && turn.isFinisher && heroPhaseT > heroImpact);
                final quake = isQuaking ? math.sin(t * math.pi * 46) * 4 : 0.0;

                return Transform.translate(
                  offset: Offset(quake, quake.abs() / 2),
                  child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    // 1. Dark Fantasy Arena / Dungeon Backdrop & Stone Floor
                    Positioned.fill(
                      child: SceneBackdrop(
                        name: backdrop,
                        phase: (_idleController.value * backdropPhases)
                            .floor()
                            .clamp(0, backdropPhases - 1),
                        pixelSize: _spritePixel,
                      ),
                    ),

                    // 1b. Whoever fights beside the hero, a step behind
                    if (encounter.story case StoryFight(:final ally?))
                      Positioned(
                        left: _sideMargin + _allyStep,
                        bottom: _feetBottom + _allyDepth + idleBob,
                        child: Opacity(
                          opacity: encounter.story!.isAllyUp ? 1 : 0.35,
                          child: OpponentAvatar(
                            key: const Key('stage_ally_avatar'),
                            opponentId: OpponentSprites.allyId(ally.name),
                            pixelSize: _spritePixel,
                          ),
                        ),
                      ),

                    // 2. Hero Sprite (Left side)
                    Positioned(
                      left: _sideMargin + heroDx,
                      bottom: _feetBottom - heroDy,
                      child: HeroAvatar(
                        key: const Key('stage_hero_avatar'),
                        appearance: widget.heroAppearance,
                        equippedCosmeticId: widget.equippedCosmeticId,
                        pose: heroPose,
                        pixelSize: _spritePixel,
                        hitFlashColor: heroFlash,
                      ),
                    ),

                    // 3. Opponent Sprite (Right side, flipped horizontally to face Hero)
                    Positioned(
                      right: _sideMargin - enemyDx + (isDown ? 22 : 0),
                      bottom: _feetBottom - enemyDy,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (encounter.legendaryPhase >= 2)
                            Container(
                              width: 134,
                              height: 134,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    (encounter.legendaryPhase >= 3
                                            ? AppTheme.ashWhite
                                            : AppTheme.emberGold)
                                        .withValues(alpha: 0.16),
                                border: Border.all(
                                  color: encounter.legendaryPhase >= 3
                                      ? AppTheme.ashWhite
                                      : AppTheme.emberGold,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          if (isGathering)
                            _GatheringGlow(pulse: _idleController.value),
                          Opacity(
                            opacity: encounter.enemyHp <= 0 ? 0.35 : 1.0,
                            child: Transform.rotate(
                              angle: isDown ? 0.34 : 0,
                              alignment: Alignment.bottomCenter,
                              child: OpponentAvatar(
                              key: const Key('stage_opponent_avatar'),
                              opponentId: enemyId,
                              pose: enemyPose,
                              pixelSize: _spritePixel,
                              flipHorizontal: true,
                              hitFlashColor: enemyFlash,
                            ),
                            ),
                          ),
                          if (encounter.legendaryBarrierTurns > 0)
                            Container(
                              width: 134,
                              height: 134,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFF7B61FF),
                                  width: 2,
                                ),
                                color: const Color(0xFF7B61FF)
                                    .withValues(alpha: 0.14),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // 3b. Active Legendary / Bleed status badges at top corners
                    if (encounter.isLegendary)
                      Positioned(
                        right: 8,
                        top: 6,
                        child: Wrap(
                          spacing: 4,
                          children: [
                            if (encounter.legendaryBarrierTurns > 0)
                              _StageStatusChip(
                                text:
                                    context.l10n.combatBarrierChip(encounter.legendaryBarrierTurns),
                                color: const Color(0xFF7B61FF),
                              ),
                            if (encounter.legendaryPlateStacks > 0)
                              _StageStatusChip(
                                text:
                                    context.l10n.combatPlatesChip(encounter.legendaryPlateStacks),
                                color: AppTheme.emberGold,
                              ),
                            if (encounter.legendaryPhase >= 2)
                              _StageStatusChip(
                                text: context.l10n.combatPhaseChip(encounter.legendaryPhase),
                                color: encounter.legendaryPhase >= 3
                                    ? AppTheme.ashWhite
                                    : AppTheme.emberGold,
                              ),
                          ],
                        ),
                      ),
                    // 3c. What the enemy is about to do, if the hero can tell
                    if (isOngoing && !isAnimating && !isDown && !encounter.enemyStunned)
                      Positioned(
                        right: _sideMargin + 48,
                        bottom: _feetBottom + 134 + idleBob,
                        child: PixelIcon(
                          key: const Key('stage_intent'),
                          encounter.knowsBlow
                              ? encounter.announced.kind.icon
                              : PixelIcons.blowCounter,
                          size: 26,
                          muted: !encounter.knowsBlow,
                        ),
                      ),

                    // 4. Weapon & Magic VFX Layer (Slashes, Staff Beams, Arrows, Ki, Holy Pillar, Ward)
                    if (inHeroPhase && !turn.isReaction && !turn.isQuiet)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _WeaponVfxPainter(
                            kind: heroAttackKind,
                            progress: heroPhaseT,
                            fromLeftToRight: true,
                            isCritical: turn.isCritical || turn.isFinisher || turn.isHeavyStrike,
                          ),
                        ),
                      ),
                    if (inEnemyPhase && turn.showsEnemyWeapon)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _WeaponVfxPainter(
                            kind: enemyAttackKind,
                            progress: enemyPhaseT,
                            fromLeftToRight: false,
                            isCritical: turn.isHeavyHit || turn.enemyKind == BlowKind.sweep,
                          ),
                        ),
                      ),

                    // 5. Floating numbers and words
                    if (inHeroPhase && heroPhaseT > heroImpact)
                      for (final (i, word) in turn.heroWords.indexed)
                        _popup(word, i, heroPhaseT, display),
                    if (inEnemyPhase && enemyPhaseT > enemyImpact)
                      for (final (i, word) in turn.enemyWords.indexed)
                        _popup(word, i, enemyPhaseT, display),
                  ],
                ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Several words over the same head are stacked.
  Widget _popup(_StageWord word, int index, double t, DisplayFont display) =>
      _FloatingBattlePopup(
        left: word.isOverHero ? 18 : null,
        right: word.isOverHero ? null : 18,
        bottom: _popupBottom - index * 30 + 24 * t,
        text: word.text,
        color: word.color,
        display: display,
        fontSize: word.isBig ? 26 : 21,
      );
}

/// Moment of the attack of the enemy when it reaches the hero.
double _enemyImpact(AttackAnimationKind weapon, BlowKind? kind) {
  final reach = _impactOf(weapon);
  if (reach > 0.5) return reach;
  return switch (kind) {
    BlowKind.quick => 0.26,
    BlowKind.heavy => 0.56,
    BlowKind.sweep || BlowKind.grab => 0.42,
    _ => reach,
  };
}

/// Where the enemy is during its blow, from its place: each kind moves in its
/// own way, so the player also learns them by sight.
double _enemyStep(BlowKind kind, double t, double impact) {
  double ease(double x) => Curves.easeInOut.transform(x.clamp(0.0, 1.0));
  final back = 1 - ease((t - impact) / (1 - impact));
  return switch (kind) {
    // In and out.
    BlowKind.quick => -66 * (t < impact ? ease(t / impact) : back),
    // Leans back, then comes with everything.
    BlowKind.heavy => t < impact * 0.7
        ? 18 * ease(t / (impact * 0.7))
        : t < impact
            ? 18 - 100 * ease((t - impact * 0.7) / (impact * 0.3))
            : -82 * back,
    BlowKind.sweep => -52 * math.sin(t * math.pi),
    // Holds on to the hero for a moment.
    BlowKind.grab => -108 * (t < impact ? ease(t / impact) : t < 0.7 ? 1 : 1 - ease((t - 0.7) / 0.3)),
    BlowKind.counter => t < impact * 0.8 ? 0 : -78 * math.sin((t - impact * 0.8) / (1 - impact * 0.8) * math.pi),
    BlowKind.charge || BlowKind.guard => 6 * math.sin(t * math.pi),
  };
}

/// Words that jump from a fighter.
typedef _StageWord = ({String text, Color color, bool isOverHero, bool isBig});

/// What the stage shows of the last turn, read from its log.
final class _TurnPicture {
  const _TurnPicture({
    required this.kinds,
    required this.enemyKind,
    required this.damageToEnemy,
    required this.damageToHero,
    required this.isCritical,
    required this.heroWords,
    required this.enemyWords,
  });

  factory _TurnPicture.of(BuildContext context, CombatEncounter encounter) {
    final l10n = context.l10n;
    final heroWords = <_StageWord>[];
    final enemyWords = <_StageWord>[];
    BlowKind? enemyKind;
    var damageToEnemy = 0;
    var damageToHero = 0;
    var isCritical = false;

    void overEnemy(String text, Color color, {bool isBig = false}) =>
        heroWords.add((text: text, color: color, isOverHero: false, isBig: isBig));
    void overHero(String text, Color color, {bool isEnemyTurn = true}) =>
        (isEnemyTurn ? enemyWords : heroWords)
            .add((text: text, color: color, isOverHero: true, isBig: false));
    BlowKind? kindOf(CombatLogEntry e) => encounter.repertoire.move(e.moveId)?.kind;

    for (final e in encounter.log.isEmpty ? const <CombatLogEntry>[] : encounter.lastTurn) {
      switch (e.kind) {
        case CombatLogKind.heroBasicStrike ||
              CombatLogKind.heroHeavyStrike ||
              CombatLogKind.heroFinisher ||
              CombatLogKind.heroClassSkill ||
              CombatLogKind.heroInspirationStrike:
          damageToEnemy = e.damage;
          isCritical = e.isCritical && e.kind != CombatLogKind.heroFinisher;
          overEnemy(
            isCritical ? l10n.combatPopupCrit(e.damage) : '-${e.damage}',
            isCritical ? AppTheme.emberGold : AppTheme.dangerRed,
            isBig: isCritical || e.kind == CombatLogKind.heroFinisher,
          );
          if (e.heal > 0) overHero(l10n.combatPopupHeal(e.heal), _healColor, isEnemyTurn: false);
        case CombatLogKind.heroDefend || CombatLogKind.heroTechnique when e.heal > 0:
          overHero(l10n.combatPopupHeal(e.heal), _healColor, isEnemyTurn: false);
        case CombatLogKind.heroCriticalFumble:
          overHero(l10n.combatPopupFumble(e.damage), AppTheme.dangerRed, isEnemyTurn: false);
        case CombatLogKind.enemyDodged:
          overEnemy(l10n.combatPopupMiss, AppTheme.dullSilver);
        case CombatLogKind.enemyStunned:
          overEnemy(l10n.combatPopupStunned, AppTheme.emberGold);
        case CombatLogKind.enemyInterrupted:
          overEnemy(l10n.combatPopupInterrupted, AppTheme.emberGoldLight);
        case CombatLogKind.guardBroken:
          overEnemy(l10n.combatPopupGuardBroken, AppTheme.emberGoldLight);
        case CombatLogKind.enemyStaggered:
          (enemyKind == null ? heroWords : enemyWords).add((
            text: l10n.combatPopupStaggered,
            color: AppTheme.emberGold,
            isOverHero: false,
            isBig: true,
          ));
        case CombatLogKind.heroParry:
          enemyKind = kindOf(e);
          overHero(l10n.combatPopupParry, AppTheme.emberGold);
        case CombatLogKind.heroEvade || CombatLogKind.heroDodged:
          enemyKind = kindOf(e) ?? BlowKind.quick;
          overHero(l10n.combatPopupDodge, AppTheme.emberGold);
        case CombatLogKind.enemyStrike ||
              CombatLogKind.enemyHeavyBlow ||
              CombatLogKind.enemyCounter ||
              CombatLogKind.legendarySurge:
          enemyKind = kindOf(e) ?? BlowKind.quick;
          damageToHero = e.damage;
          overHero('-${e.damage}', AppTheme.dangerRed);
        case CombatLogKind.enemyCharge:
          enemyKind = BlowKind.charge;
          enemyWords.add((
            text: l10n.combatPopupCharge,
            color: BlowKind.charge.color,
            isOverHero: false,
            isBig: false,
          ));
        case CombatLogKind.enemyGuard:
          enemyKind = BlowKind.guard;
          enemyWords.add((
            text: l10n.combatPopupHeal(e.heal),
            color: _healColor,
            isOverHero: false,
            isBig: false,
          ));
        default:
          break;
      }
    }
    return _TurnPicture(
      kinds: {
        for (final e in encounter.log.isEmpty ? const <CombatLogEntry>[] : encounter.lastTurn)
          e.kind,
      },
      enemyKind: enemyKind,
      damageToEnemy: damageToEnemy,
      damageToHero: damageToHero,
      isCritical: isCritical,
      heroWords: heroWords,
      enemyWords: enemyWords,
    );
  }

  final Set<CombatLogKind> kinds;

  /// The blow the enemy shows, or `null` when it does nothing.
  final BlowKind? enemyKind;
  final int damageToEnemy;
  final int damageToHero;
  final bool isCritical;

  /// Words of the half of the hero, and of the half of the enemy.
  final List<_StageWord> heroWords;
  final List<_StageWord> enemyWords;

  bool get isTechnique => kinds.contains(CombatLogKind.heroClassSkill);
  bool get isHeavyStrike => kinds.contains(CombatLogKind.heroHeavyStrike);
  bool get isFinisher => kinds.contains(CombatLogKind.heroFinisher);
  bool get isMiss => kinds.contains(CombatLogKind.enemyDodged);
  bool get isFumble => kinds.contains(CombatLogKind.heroCriticalFumble);
  bool get isParry => kinds.contains(CombatLogKind.heroParry);
  bool get isEvaded =>
      kinds.contains(CombatLogKind.heroEvade) || kinds.contains(CombatLogKind.heroDodged);

  /// Behind the guard, or using a technique that does not strike.
  bool get isGuarding =>
      kinds.contains(CombatLogKind.heroDefend) || kinds.contains(CombatLogKind.heroTechnique);
  bool get isReaction =>
      isParry ||
      kinds.contains(CombatLogKind.heroEvade) ||
      kinds.contains(CombatLogKind.heroParryFailed) ||
      kinds.contains(CombatLogKind.heroEvadeFailed);
  bool get isQuiet => kinds.isEmpty || kinds.contains(CombatLogKind.heroWaited);
  bool get isHeavyHit =>
      damageToHero > 0 &&
      (kinds.contains(CombatLogKind.enemyHeavyBlow) ||
          kinds.contains(CombatLogKind.legendarySurge));
  bool get showsEnemyWeapon => switch (enemyKind) {
        null || BlowKind.grab || BlowKind.charge || BlowKind.guard => false,
        _ => true,
      };
}

const Color _healColor = Color(0xFF4CE08D);

/// Strength piling up around whoever prepares a huge blow.
class _GatheringGlow extends StatelessWidget {
  const _GatheringGlow({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    final size = 118 + 26 * pulse;
    return Container(
      key: const Key('stage_gathering'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            BlowKind.charge.color.withValues(alpha: 0.6 + 0.3 * pulse),
            BlowKind.charge.color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

class _FloatingBattlePopup extends StatelessWidget {
  const _FloatingBattlePopup({
    required this.text,
    required this.color,
    required this.display,
    this.left,
    this.right,
    required this.bottom,
    this.fontSize = 20,
  });

  final String text;
  final Color color;
  final DisplayFont display;
  final double? left;
  final double? right;
  final double bottom;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppTheme.obsidianBlack.withValues(alpha: 0.88),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Text(
          text,
          style: display.style(fontSize, color: color, height: 1),
        ),
      ),
    );
  }
}

/// Paints weapon-specific and class-specific pixel-art VFX across the stage:
/// - Greatsword crescent slash arc
/// - Staff arcane orb + beam + runic explosion
/// - Twin dagger X-slash + shadow trail
/// - Hunter bow piercing arrow + wind rings
/// - Monk Ki shockwave rings + palm bursts
/// - Paladin/Cleric vertical pillar of radiant golden light
/// - Eldritch Knight sword slash + crackling lightning bolts
/// - Druid/Bard resonance waves + erupting thorns
/// - Defensive hexagonal shield ward
class _WeaponVfxPainter extends CustomPainter {
  _WeaponVfxPainter({
    required this.kind,
    required this.progress,
    required this.fromLeftToRight,
    required this.isCritical,
  });

  final AttackAnimationKind kind;
  final double progress;
  final bool fromLeftToRight;
  final bool isCritical;

  @override
  void paint(Canvas canvas, Size size) {
    final startX = fromLeftToRight ? 104.0 : size.width - 104.0;
    final endX = fromLeftToRight ? size.width - 72.0 : 72.0;
    final currentX = startX + (endX - startX) * progress.clamp(0.0, 1.0);
    final centerY = size.height - _hitHeight;

    switch (kind) {
      case AttackAnimationKind.greatswordCleave:
        _paintGreatswordSlash(canvas, endX, centerY);
      case AttackAnimationKind.staffArcaneCast:
        _paintStaffArcaneCast(canvas, startX, currentX, endX, centerY);
      case AttackAnimationKind.daggerShadowFlurry:
        _paintDaggerXSlash(canvas, startX, endX, centerY);
      case AttackAnimationKind.bowPiercingShot:
        _paintBowArrowShot(canvas, startX, currentX, endX, centerY);
      case AttackAnimationKind.martialKiStrike:
        _paintMartialKiStrike(canvas, endX, centerY);
      case AttackAnimationKind.holyRadiantSmite:
        _paintHolyRadiantSmite(canvas, endX, size.height);
      case AttackAnimationKind.eldritchRunicSlash:
        _paintEldritchLightningSlash(canvas, startX, endX, centerY);
      case AttackAnimationKind.primalSongWave:
        _paintPrimalSongWave(
          canvas,
          startX,
          currentX,
          endX,
          centerY,
          size.height,
        );
      case AttackAnimationKind.defensiveGuard:
        _paintDefensiveWard(canvas, startX, centerY);
    }
  }

  void _paintGreatswordSlash(Canvas canvas, double targetX, double centerY) {
    if (progress < 0.20 || progress > 0.90) return;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isCritical ? 6.0 : 4.5
      ..color = isCritical ? AppTheme.emberGold : AppTheme.bloodCrimson;

    final dir = fromLeftToRight ? 1.0 : -1.0;
    final rect = Rect.fromCenter(
      center: Offset(targetX - 10 * dir, centerY),
      width: 76,
      height: 104,
    );
    canvas.drawArc(
      rect,
      fromLeftToRight ? -1.1 : 2.0,
      2.2 * ((progress - 0.20) / 0.70).clamp(0.2, 1.0),
      false,
      p,
    );

    // Inner bright steel edge
    p
      ..strokeWidth = 2.0
      ..color = AppTheme.ashWhite;
    canvas.drawArc(
      rect.deflate(4),
      fromLeftToRight ? -1.0 : 2.1,
      1.9,
      false,
      p,
    );
  }

  void _paintStaffArcaneCast(
    Canvas canvas,
    double startX,
    double currentX,
    double endX,
    double centerY,
  ) {
    final paint = Paint();
    final primaryColor = isCritical
        ? AppTheme.emberGold
        : const Color(0xFF6CD4FF);
    final coreColor = AppTheme.ashWhite;

    // 1. Casting rune circle near the staff tip
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = primaryColor.withValues(
        alpha: (1.0 - progress * 0.5).clamp(0.2, 1.0),
      );
    canvas.drawCircle(Offset(startX, centerY - 10), 12 + 4 * progress, paint);

    // 2. Travelling arcane spell bolt + glowing trail
    paint
      ..style = PaintingStyle.fill
      ..color = primaryColor.withValues(alpha: 0.45);
    final beamLeft = math.min(startX, currentX);
    final beamWidth = (currentX - startX).abs().clamp(8.0, 90.0);
    canvas.drawRect(Rect.fromLTWH(beamLeft, centerY - 12, beamWidth, 6), paint);

    // Pixelated arcane orb head
    paint.color = primaryColor;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(currentX, centerY - 9),
        width: 16,
        height: 16,
      ),
      paint,
    );
    paint.color = coreColor;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(currentX, centerY - 9),
        width: 8,
        height: 8,
      ),
      paint,
    );

    // 3. Arcane burst on target impact
    if (progress > 0.65) {
      final burstR = (progress - 0.65) * 75.0;
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = primaryColor;
      canvas.drawCircle(Offset(endX, centerY - 6), burstR, paint);
    }
  }

  void _paintDaggerXSlash(
    Canvas canvas,
    double startX,
    double endX,
    double centerY,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    // Shadow dash afterimage lines
    paint.color = const Color(0xFF4CE08D).withValues(alpha: 0.55);
    canvas.drawLine(
      Offset(startX, centerY + 6),
      Offset(endX, centerY + 6),
      paint,
    );

    if (progress > 0.25) {
      // Twin X-shaped blade slashes on target
      paint
        ..strokeWidth = 4.0
        ..color = isCritical ? AppTheme.emberGold : const Color(0xFF4CE08D);
      canvas.drawLine(
        Offset(endX - 22, centerY - 24),
        Offset(endX + 22, centerY + 20),
        paint,
      );
      paint.color = AppTheme.ashWhite;
      canvas.drawLine(
        Offset(endX - 22, centerY + 20),
        Offset(endX + 22, centerY - 24),
        paint,
      );
    }
  }

  void _paintBowArrowShot(
    Canvas canvas,
    double startX,
    double currentX,
    double endX,
    double centerY,
  ) {
    final dir = fromLeftToRight ? 1.0 : -1.0;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = AppTheme.emberGold;

    // Arrow shaft + wind trail
    canvas.drawLine(
      Offset(currentX - 28 * dir, centerY - 6),
      Offset(currentX, centerY - 6),
      paint,
    );

    // Glowing arrowhead
    paint
      ..style = PaintingStyle.fill
      ..color = AppTheme.ashWhite;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(currentX, centerY - 6),
        width: 8,
        height: 6,
      ),
      paint,
    );

    // Wind rings along trajectory
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = const Color(0xFF7CE8B0).withValues(alpha: 0.7);
    final midX = (startX + currentX) / 2;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(midX, centerY - 6), width: 8, height: 22),
      paint,
    );
  }

  void _paintMartialKiStrike(Canvas canvas, double targetX, double centerY) {
    if (progress < 0.20) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = AppTheme.emberGold;

    final r1 = ((progress - 0.20) * 52.0).clamp(4.0, 42.0);
    canvas.drawCircle(Offset(targetX, centerY - 4), r1, paint);

    paint.color = const Color(0xFF7CE8B0);
    final r2 = ((progress - 0.30) * 38.0).clamp(2.0, 28.0);
    canvas.drawCircle(Offset(targetX, centerY - 4), r2, paint);
  }

  void _paintHolyRadiantSmite(
    Canvas canvas,
    double targetX,
    double stageHeight,
  ) {
    final paint = Paint()..style = PaintingStyle.fill;
    final alpha = math.sin(progress * math.pi).clamp(0.15, 0.85);

    // Vertical pillar of golden divine light descending from heaven
    paint.color = AppTheme.emberGold.withValues(alpha: alpha * 0.55);
    canvas.drawRect(
      Rect.fromLTWH(targetX - 18, 0, 36, stageHeight - 22),
      paint,
    );

    paint.color = AppTheme.ashWhite.withValues(alpha: alpha * 0.85);
    canvas.drawRect(Rect.fromLTWH(targetX - 6, 0, 12, stageHeight - 22), paint);

    // Radiant cross sigil at impact height
    paint.color = AppTheme.emberGold;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(targetX, stageHeight - 68),
        width: 44,
        height: 6,
      ),
      paint,
    );
  }

  void _paintEldritchLightningSlash(
    Canvas canvas,
    double startX,
    double endX,
    double centerY,
  ) {
    _paintGreatswordSlash(canvas, endX, centerY);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF6CD4FF);

    final path = Path()
      ..moveTo(startX + 20, centerY - 18)
      ..lineTo((startX + endX) * 0.45, centerY - 30)
      ..lineTo((startX + endX) * 0.60, centerY - 4)
      ..lineTo(endX, centerY - 12);
    canvas.drawPath(path, paint);
  }

  void _paintPrimalSongWave(
    Canvas canvas,
    double startX,
    double currentX,
    double endX,
    double centerY,
    double stageHeight,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = const Color(0xFF4CE08D);

    // Expanding sonic/nature wave rings
    for (var i = 0; i < 3; i++) {
      final wx = startX + (currentX - startX) * ((i + 1) / 3);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(wx, centerY - 6),
          width: 10,
          height: 18 + i * 10.0,
        ),
        paint,
      );
    }

    // Erupting primal thorns under enemy
    if (progress > 0.45) {
      paint
        ..style = PaintingStyle.fill
        ..color = const Color(0xFF38A36D);
      final h = ((progress - 0.45) * 65.0).clamp(6.0, 36.0);
      canvas.drawRect(
        Rect.fromLTWH(endX - 14, stageHeight - 22 - h, 6, h),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH(endX + 6, stageHeight - 22 - h * 0.8, 6, h * 0.8),
        paint,
      );
    }
  }

  void _paintDefensiveWard(Canvas canvas, double heroX, double centerY) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = AppTheme.emberGold.withValues(alpha: 0.85);

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(heroX - 6, centerY),
        width: 60,
        height: 112,
      ),
      -1.3,
      2.6,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _WeaponVfxPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.kind != kind ||
      oldDelegate.isCritical != isCritical;
}

class _StageStatusChip extends StatelessWidget {
  const _StageStatusChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.obsidianBlack.withValues(alpha: 0.85),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
