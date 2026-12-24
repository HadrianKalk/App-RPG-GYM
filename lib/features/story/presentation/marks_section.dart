import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../app/ui/pixel_frame.dart';
import '../../../app/ui/pixel_tag.dart';
import '../../../app/ui/segmented_bar.dart';
import '../../../core/game/world/fatigue.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_engine.dart';
import '../../../core/game/world/world_state.dart';
import '../../../core/game/xp_rules.dart';
import '../../../l10n/l10n.dart';
import 'world_section_view.dart';

/// Who the hero became: Marks, wounds, scars and secrets.
class MarksSection extends StatelessWidget {
  const MarksSection({super.key});

  @override
  Widget build(BuildContext context) => WorldSectionView(
        builder: (context, view) {
          final l10n = context.l10n;
          final world = view.world;
          final secrets = [
            for (final d in world.deeds.reversed)
              if (d.isSecret) d,
          ];
          final hasSecretMark = MarkAxis.values.any((a) => _known(world, a) != (world.marks[a] ?? 0).abs());
          return [
            WorldText(l10n.marksIntro, color: AppTheme.dullSilver),
            const SizedBox(height: 10),
            for (final axis in MarkAxis.values) _AxisCard(axis: axis, world: world),
            if (hasSecretMark) WorldText(l10n.marksSecretHint, color: AppTheme.dullSilver),
            WorldSectionTitle(l10n.fatigueTitle),
            _FatigueCard(world.fatigue),
            WorldSectionTitle(l10n.woundsTitle),
            if (world.wounds.isEmpty)
              WorldText(l10n.woundsNone, color: AppTheme.dullSilver),
            for (final w in world.activeWounds)
              _WoundCard(wound: w, activitiesDone: view.healing[w.id] ?? 0),
            for (final w in world.scars.reversed) _WoundCard(wound: w),
            if (secrets.isNotEmpty) ...[
              WorldSectionTitle(l10n.secretsTitle),
              PixelFrame(
                key: const Key('marks_secrets'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final d in secrets) DeedLine(d)],
                ),
              ),
            ],
          ];
        },
      );
}

/// How tired the hero is, what it costs in a fight and what brings them back.
class _FatigueCard extends StatelessWidget {
  const _FatigueCard(this.fatigue);

  final int fatigue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final level = FatigueLevel.of(fatigue);
    final isRested = level == FatigueLevel.rested;
    return PixelFrame(
      key: const Key('marks_fatigue'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.game.fatigueName(level),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isRested ? AppTheme.emberGold : AppTheme.dangerRed,
                ),
          ),
          const SizedBox(height: 6),
          SegmentedBar(
            value: fatigue / XpRules.fatigueMax,
            color: isRested ? AppTheme.emberGold : AppTheme.dangerRed,
          ),
          const SizedBox(height: 8),
          if (!isRested) ...[
            WorldText(l10n.fatigueEffect(level.healthLoss, level.powerLoss)),
            const SizedBox(height: 4),
          ],
          WorldText(l10n.fatigueHelp, color: AppTheme.dullSilver),
        ],
      ),
    );
  }
}

/// How much of the real score on [axis] people know about.
int _known(WorldState world, MarkAxis axis) {
  final real = world.marks[axis] ?? 0;
  final fame = world.fame[axis] ?? 0;
  if (real.sign != fame.sign) return 0;
  return fame.abs() < real.abs() ? fame.abs() : real.abs();
}

class _AxisCard extends StatelessWidget {
  const _AxisCard({required this.axis, required this.world});

  final MarkAxis axis;
  final WorldState world;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final display = DisplayFont.from(context);
    final score = world.marks[axis] ?? 0;
    final grade = WorldState.gradeOf(score);
    final trait = MarkTrait.of(axis, positive: score >= 0);
    final known = world.knownMarks.where((m) => m.trait.axis == axis).firstOrNull;
    final knownGrade = known?.trait == trait ? known!.grade : 0;

    return PixelFrame(
      key: Key('mark_axis_${axis.name}'),
      margin: const EdgeInsets.only(bottom: 8),
      highlight: grade > 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  grade == 0
                      ? l10n.marksNone
                      : game.markName((trait: trait, grade: grade)),
                  style: display.style(
                    24,
                    height: 1.1,
                    color: grade == 0 ? AppTheme.dullSilver : AppTheme.emberGold,
                  ),
                ),
              ),
              if (grade > knownGrade) ...[
                PixelTag(text: l10n.marksSecret, color: AppTheme.dullSilver),
                const SizedBox(width: 6),
              ],
              PixelTag(text: game.markAxis(axis), color: AppTheme.dullSilver),
            ],
          ),
          const SizedBox(height: 8),
          _AxisBar(score: score, known: _known(world, axis)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final positive in [false, true])
                Text(
                  game.markTrait(MarkTrait.of(axis, positive: positive)),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: score != 0 && positive == score > 0
                        ? AppTheme.ashWhite
                        : AppTheme.dullSilver,
                  ),
                ),
            ],
          ),
          if (score != 0 && grade < XpRules.markGradeThresholds.length) ...[
            const SizedBox(height: 6),
            WorldText(
              l10n.marksNext(
                XpRules.markGradeThresholds[grade] - score.abs(),
                game.markName((trait: trait, grade: grade + 1)),
              ),
              color: AppTheme.dullSilver,
            ),
          ],
          // Only what people know changes the dice.
          if (known != null) ...[
            const SizedBox(height: 6),
            if (known != (trait: trait, grade: grade))
              WorldText(l10n.marksKnownAs(game.markName(known))),
            for (final helps in [true, false])
              Text(
                l10n.marksEffect(
                  game.checkIntent(helps ? known.trait.helps : known.trait.hinders),
                  _effect(l10n, known.grade, helps: helps),
                ),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: helps ? AppTheme.emberGold : AppTheme.dangerRed,
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _effect(AppLocalizations l10n, int grade, {required bool helps}) {
    final (:bonus, :extraDie) = WorldEngine.markWeight(grade);
    return [
      if (extraDie) helps ? l10n.checkAdvantageShort : l10n.checkDisadvantageShort,
      if (bonus > 0) '${helps ? '+' : '−'}$bonus',
    ].join(', ');
  }
}

/// Bar that grows from the middle to the side the hero leans to. The part
/// people do not know about is faded.
class _AxisBar extends StatelessWidget {
  const _AxisBar({required this.score, required this.known});

  static const int _perSide = 10;
  static const int _pointsPerCell = XpRules.worldScaleMax ~/ _perSide;

  final int score;
  final int known;

  static int _cells(int points) =>
      points == 0 ? 0 : (points / _pointsPerCell).round().clamp(1, _perSide);

  Widget _cell(int distance, {required bool isPositive}) {
    final isOnSide = score != 0 && isPositive == score > 0;
    final isFilled = isOnSide && distance <= _cells(score.abs());
    final isKnown = isFilled && distance <= _cells(known);
    // A lit border shows where each grade starts.
    final isGrade = XpRules.markGradeThresholds.contains(distance * _pointsPerCell);
    return Expanded(
      child: Container(
        height: isGrade ? 14 : 10,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: isKnown
              ? AppTheme.emberGold
              : isFilled
                  ? AppTheme.emberGoldDark.withValues(alpha: 0.45)
                  : AppTheme.obsidianBlack,
          border: Border.all(
            color: isGrade ? AppTheme.emberGoldDark : AppTheme.forgedSteel,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          children: [
            for (var i = _perSide; i > 0; i--) _cell(i, isPositive: false),
            Container(width: 3, height: 18, color: AppTheme.dullSilver),
            for (var i = 1; i <= _perSide; i++) _cell(i, isPositive: true),
          ],
        ),
      );
}

class _WoundCard extends StatelessWidget {
  const _WoundCard({required this.wound, this.activitiesDone = 0});

  final HeroWound wound;
  final int activitiesDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final attribute = game.attributeName(wound.attribute);
    return PixelFrame(
      key: Key('wound_${wound.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      borderColor: wound.isScar ? null : AppTheme.bloodCrimson,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            wound.isScar
                ? l10n.scarTitle(attribute)
                : l10n.woundOpen(XpRules.woundAttributePenalty, attribute),
            style: DisplayFont.from(context).style(
              20,
              color: wound.isScar ? AppTheme.dullSilver : AppTheme.dangerRed,
            ),
          ),
          WorldText(l10n.woundCause(game.arenaNpcName(wound.cause))),
          if (!wound.isScar)
            WorldText(
              l10n.woundHealing(
                activitiesDone,
                XpRules.woundActivitiesToHeal,
                attribute,
                DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag())
                    .format(wound.healsBy),
              ),
              color: AppTheme.dullSilver,
            ),
        ],
      ),
    );
  }
}
