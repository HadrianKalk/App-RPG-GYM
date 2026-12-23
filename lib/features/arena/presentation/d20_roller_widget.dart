import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../core/game/attributes.dart';
import '../../../core/game/combat.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../l10n/l10n.dart';

/// How a finished roll is shown, whatever rule produced it.
final class D20Reading {
  const D20Reading({
    required this.natural,
    required this.headline,
    required this.formula,
    required this.accent,
    required this.frame,
    this.isExtreme = false,
  });

  /// Attack or dungeon check. [isDifficultyClass] names the target DC, not AC.
  factory D20Reading.of(
    BuildContext context,
    D20RollResult roll, {
    bool isDifficultyClass = false,
  }) {
    final l10n = context.l10n;
    final (accent, frame, headline) = switch (roll.outcome) {
      D20Outcome.criticalHit => (AppTheme.emberGold, _triumphFrame, l10n.combatD20CritTitle),
      D20Outcome.criticalFumble => (
          AppTheme.bloodCrimson,
          AppTheme.darkBlood,
          l10n.combatD20FumbleTitle,
        ),
      D20Outcome.hit => (
          AppTheme.attributeColor(Attribute.constitution),
          AppTheme.castIron,
          l10n.combatD20HitTitle(roll.totalRoll, roll.targetNumber),
        ),
      D20Outcome.miss => (
          AppTheme.dullSilver,
          AppTheme.castIron,
          l10n.combatD20MissTitle(roll.totalRoll, roll.targetNumber),
        ),
    };
    return D20Reading(
      natural: roll.naturalRoll,
      headline: headline,
      formula: l10n.combatD20Formula(
        roll.naturalRoll,
        context.game.attributeCode(roll.attribute),
        signed(roll.attributeModifier),
        roll.proficiencyBonus,
        roll.totalRoll,
        isDifficultyClass ? 'CD/DC' : 'CA/AC',
        roll.targetNumber,
      ),
      accent: accent,
      frame: frame,
      isExtreme: roll.isCriticalHit || roll.isCriticalFumble,
    );
  }

  /// Story check, with its five outcomes.
  factory D20Reading.story(BuildContext context, StoryCheckResult result) {
    final l10n = context.l10n;
    final success = AppTheme.attributeColor(Attribute.constitution);
    final (accent, frame, headline) = switch (result.grade) {
      CheckGrade.triumph => (AppTheme.emberGold, _triumphFrame, l10n.storyGradeTriumph),
      CheckGrade.success => (success, AppTheme.castIron, l10n.storyGradeSuccess),
      CheckGrade.costlySuccess => (
          AppTheme.emberGold,
          AppTheme.castIron,
          l10n.storyGradeCostlySuccess,
        ),
      CheckGrade.failure => (AppTheme.dullSilver, AppTheme.castIron, l10n.storyGradeFailure),
      CheckGrade.disaster => (
          AppTheme.bloodCrimson,
          AppTheme.darkBlood,
          l10n.storyGradeDisaster,
        ),
    };
    final formula = [
      'd20 (${result.natural})',
      '${context.game.attributeCode(result.attribute)} (${signed(result.attributeModifier)})',
      'Prof (+${result.proficiencyBonus})',
      if (result.markBonus != 0) '${l10n.storyCheckMark} (${signed(result.markBonus)})',
    ].join(' + ');
    final otherDie = switch (result.discarded) {
      final roll? => ' · ${l10n.storyCheckOtherDie(roll)}',
      null => '',
    };
    return D20Reading(
      natural: result.natural,
      headline: headline,
      formula: '$formula = ${result.total} vs CD/DC ${result.target}$otherDie',
      accent: accent,
      frame: frame,
      isExtreme:
          result.grade == CheckGrade.triumph || result.grade == CheckGrade.disaster,
    );
  }

  static const Color _triumphFrame = Color(0xFF2B2212);

  final int natural;
  final String headline;
  final String formula;
  final Color accent;
  final Color frame;

  /// Natural 1 or 20.
  final bool isExtreme;

  static String signed(int value) => value >= 0 ? '+$value' : '$value';
}

/// Animated D20 roll banner displayed in combat and attribute checks.
///
/// Plays a finite 350ms tumbling animation whenever [animationSeed] changes,
/// then settles on the natural roll with the full formula.
class D20RollerBanner extends StatelessWidget {
  const D20RollerBanner({
    super.key,
    required this.reading,
    required this.animationSeed,
  });

  final D20Reading reading;
  final Object animationSeed;

  @override
  Widget build(BuildContext context) {
    final display = DisplayFont.from(context);

    return TweenAnimationBuilder<double>(
      key: ValueKey(animationSeed),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutBack,
      builder: (context, t, _) {
        final clampedT = t.clamp(0.0, 1.0);
        final isRolling = clampedT < 0.82;
        final displayedNumber = isRolling
            ? ((clampedT * 37).floor() % 20) + 1
            : reading.natural;
        final angle = isRolling ? (1.0 - clampedT) * math.pi * 2.0 : 0.0;
        final scale = 0.85 + 0.15 * clampedT;

        return PixelFrame(
          key: const Key('d20_roller_banner'),
          highlight: reading.isExtreme,
          color: reading.frame,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Transform.scale(
                scale: scale,
                child: Transform.rotate(
                  angle: angle,
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: CustomPaint(
                      painter: D20FacetPainter(
                        borderColor: reading.accent,
                        fillColor: AppTheme.obsidianBlack,
                      ),
                      child: Center(
                        child: Text(
                          '$displayedNumber',
                          key: const Key('d20_natural_value'),
                          style: display.style(
                            30,
                            color: reading.accent,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reading.headline,
                      key: const Key('d20_outcome_headline'),
                      style: display.style(20, color: reading.accent, height: 1.1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reading.formula,
                      key: const Key('d20_formula_text'),
                      style: const TextStyle(
                        color: AppTheme.ashWhite,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class D20FacetPainter extends CustomPainter {
  const D20FacetPainter({
    required this.borderColor,
    required this.fillColor,
  });

  final Color borderColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final r = math.min(w, h) * 0.46;

    // Outer hexagonal icosahedron silhouette.
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = -math.pi / 2 + i * (math.pi / 3);
      final x = cx + r * math.cos(a);
      final y = cy + r * math.sin(a);
      if (i == 0) {
        hex.moveTo(x, y);
      } else {
        hex.lineTo(x, y);
      }
    }
    hex.close();

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    final facetPaint = Paint()
      ..color = borderColor.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawPath(hex, fillPaint);

    // Inner triangle facet lines of a d20.
    final innerR = r * 0.58;
    final tri = Path();
    for (var i = 0; i < 3; i++) {
      final a = -math.pi / 2 + i * (2 * math.pi / 3);
      final x = cx + innerR * math.cos(a);
      final y = cy + innerR * math.sin(a);
      if (i == 0) {
        tri.moveTo(x, y);
      } else {
        tri.lineTo(x, y);
      }
    }
    tri.close();
    canvas.drawPath(tri, facetPaint);
    canvas.drawPath(hex, borderPaint);
  }

  @override
  bool shouldRepaint(D20FacetPainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.fillColor != fillColor;
}
