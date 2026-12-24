import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/pixel_button.dart';
import '../../../../app/ui/pixel_frame.dart';
import '../../../../app/ui/pixel_tag.dart';
import '../../../../app/ui/segmented_bar.dart';
import '../../../../core/game/attributes.dart';
import '../../../../core/game/combat.dart';
import '../../../../core/game/hero_appearance.dart';
import '../../../../l10n/l10n.dart';
import '../combat_stage_widget.dart';
import '../d20_roller_widget.dart';
import '../stage_backdrop.dart';
import 'fight_actions.dart';
import 'fight_help_sheet.dart';
import 'fight_tell.dart';
import 'fight_text.dart';

/// A fight being played, from the first blow to the way it ends.
class ActiveCombatView extends StatelessWidget {
  const ActiveCombatView({
    super.key,
    required this.encounter,
    required this.tournamentRun,
    required this.dungeonRun,
    required this.heroName,
    required this.heroAppearance,
    required this.equippedCosmeticId,
    required this.firstUnlock,
    required this.rollSeed,
    required this.busy,
    required this.onAction,
    required this.onNextTournamentRound,
    required this.onEquipReward,
    required this.onBackToRoster,
    required this.onRetreat,
    required this.isStory,
    required this.scenery,
    required this.backLabel,
  });

  final CombatEncounter encounter;
  final TournamentRun? tournamentRun;
  final DungeonRun? dungeonRun;
  final String heroName;
  final HeroAppearance heroAppearance;
  final String? equippedCosmeticId;
  final bool firstUnlock;
  final int rollSeed;
  final bool busy;
  final FightCommand onAction;
  final VoidCallback onNextTournamentRound;
  final VoidCallback onEquipReward;
  final VoidCallback onBackToRoster;

  final VoidCallback onRetreat;

  /// Losing or retreating has consequences told by the story.
  final bool isStory;

  /// Backdrop of a fight of the story.
  final String? scenery;

  /// Text of the button that leaves a finished fight.
  final String backLabel;

  /// What the campaign brings to this turn: the die of the house, the lock
  /// and whoever fights beside the hero.
  List<Widget> _storyLines(BuildContext context) {
    final l10n = context.l10n;
    final story = encounter.story;
    if (story == null) return const [];
    Widget line(String text, Color color, {Key? key}) => Padding(
      key: key,
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
    final name = allyName(context, encounter);
    return [
      if (story.houseDie case final die?)
        line(
          '${l10n.combatHouseDie(die)}. ${switch (die) {
            <= 2 => l10n.combatHouseDieLow,
            5 => l10n.combatHouseDieFive,
            6 => l10n.combatHouseDieSix,
            _ => l10n.combatHouseDieMid,
          }}',
          die >= 5 ? AppTheme.dangerRed : AppTheme.emberGoldLight,
          key: const Key('combat_house_die'),
        ),
      if (story.isLocked && story.hasNoticedLock)
        line(l10n.combatLockNoticed, AppTheme.dangerRed, key: const Key('combat_lock')),
      if (story.ally != null)
        line(
          !story.isAllyUp
              ? l10n.combatAllyDown(name)
              : story.allyHits > 0
              ? l10n.combatAllyHurt(name)
              : l10n.combatAllyUp(name),
          story.isAllyUp ? AppTheme.emberGold : AppTheme.dullSilver,
          key: const Key('combat_ally'),
        ),
    ];
  }

  /// Whoever is on the stage and how they are: stays in sight while the
  /// player chooses.
  List<Widget> _stage(BuildContext context) => [
    _EnemyPanel(encounter: encounter, tournamentRun: tournamentRun),
    const SizedBox(height: 6),
    CombatStageWidget(
      encounter: encounter,
      heroAppearance: heroAppearance,
      equippedCosmeticId: equippedCosmeticId,
      animationSeed: rollSeed,
      scenery: scenery,
      setting: dungeonRun != null
          ? BattleSetting.dungeon
          : tournamentRun != null
          ? BattleSetting.tournament
          : BattleSetting.duel,
    ),
    const SizedBox(height: 6),
    _HeroPanel(encounter: encounter, heroName: heroName),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Short screens scroll everything together.
      final isPinned = box.maxHeight >= _pinnedFrom;
      return Column(
        children: [
          if (isPinned)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _stage(context),
              ),
            ),
          Expanded(
            child: ListView(
              key: const Key('fight_scroll'),
              scrollCacheExtent: const ScrollCacheExtent.pixels(1500),
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
              children: [
                if (!isPinned) ...[..._stage(context), const SizedBox(height: 10)],
                FightReport(encounter: encounter),
                ..._choices(context),
              ],
            ),
          ),
        ],
      );
    },
  );

  /// What the player may do now, or how the fight ended.
  List<Widget> _choices(BuildContext context) {
    final l10n = context.l10n;
    final game = context.game;
    final display = DisplayFont.from(context);
    final npc = encounter.opponent;
    final hasReward = npc.reward.titleId.isNotEmpty;
    final ongoing = encounter.status == CombatStatus.ongoing;
    final isRoundVictory = tournamentRun != null && tournamentRun!.isRoundVictory;

    return [
      if (ongoing) ...[
        // Outside the panels: with many of them, the stage would lose its place.
        _Statuses(
          label: l10n.combatStatusFoe,
          conditions: encounter.enemyConditions,
          extra: [
            if (encounter.enemyStunned) (l10n.combatStatusStunned, AppTheme.emberGoldLight),
            if (encounter.enemyWeakenTurns > 0)
              (l10n.combatStatusWeak(encounter.enemyWeakenTurns), AppTheme.dullSilver),
          ],
        ),
        _Statuses(
          label: l10n.combatStatusYou,
          conditions: {
            if (encounter.heroBleedStacks > 0) CombatCondition.bleed: encounter.heroBleedStacks,
            ...encounter.heroConditions,
          },
          extra: [
            if (encounter.heroBuffTurns > 0)
              (l10n.combatStatusStrong(encounter.heroBuffTurns), AppTheme.emberGoldLight),
          ],
        ),
        FightTell(encounter: encounter, onHelp: () => showFightHelp(context)),
        ..._storyLines(context),
        FightActions(encounter: encounter, busy: busy, onAction: onAction),
        if (encounter.canRetreat) ...[
          const SizedBox(height: 14),
          Text(
            l10n.combatRetreatHint,
            style: const TextStyle(color: AppTheme.dullSilver, fontSize: 12),
          ),
          const SizedBox(height: 6),
          PixelButton(
            key: const Key('combat_retreat_btn'),
            label: l10n.combatRetreat,
            variant: PixelButtonVariant.secondary,
            onPressed: busy ? null : onRetreat,
          ),
        ],
      ] else if (isRoundVictory) ...[
        PixelFrame(
          highlight: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tournamentNextRoundTitle(tournamentRun!.currentRoundNumber),
                style: display.style(28, color: AppTheme.emberGold),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.tournamentNextRoundBody,
                style: const TextStyle(color: AppTheme.ashWhite, fontSize: 12),
              ),
              const SizedBox(height: 12),
              PixelButton(
                key: const Key('tournament_next_round_btn'),
                label: l10n.tournamentNextRoundButton(tournamentRun!.currentRoundNumber + 1),
                onPressed: busy ? null : onNextTournamentRound,
              ),
            ],
          ),
        ),
      ] else if (encounter.status == CombatStatus.victory) ...[
        PixelFrame(
          highlight: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dungeonRun != null
                    ? l10n.dungeonVictoryTitle
                    : (tournamentRun != null
                          ? l10n.tournamentVictoryTitle
                          : l10n.combatVictoryTitle),
                style: display.style(30, color: AppTheme.emberGold),
              ),
              const SizedBox(height: 4),
              Text(
                !hasReward
                    ? l10n.combatBeastWonBody
                    : firstUnlock
                    ? l10n.combatUnlockedReward
                    : l10n.combatAlreadyUnlocked,
                style: const TextStyle(color: AppTheme.dullSilver, fontSize: 12),
              ),
              if (hasReward) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    PixelTag(text: game.combatTitle(npc.reward.titleId), color: AppTheme.emberGold),
                    PixelTag(
                      text: game.combatCosmetic(npc.reward.cosmeticId),
                      color: AppTheme.attributeColor(Attribute.charisma),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PixelButton(
                  key: const Key('combat_equip_reward_btn'),
                  label: l10n.combatEquipNow,
                  onPressed: busy ? null : onEquipReward,
                ),
              ],
              const SizedBox(height: 8),
              PixelButton(
                key: const Key('combat_back_to_arena_btn'),
                label: backLabel,
                variant: hasReward ? PixelButtonVariant.secondary : PixelButtonVariant.primary,
                onPressed: busy ? null : onBackToRoster,
              ),
            ],
          ),
        ),
      ] else ...[
        PixelFrame(
          color: AppTheme.darkBlood,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                encounter.status == CombatStatus.retreat
                    ? l10n.combatRetreatTitle
                    : l10n.combatDefeatTitle,
                style: display.style(28, color: AppTheme.emberGold),
              ),
              const SizedBox(height: 6),
              Text(
                encounter.status == CombatStatus.retreat
                    ? l10n.combatRetreatBody
                    : l10n.combatDefeatBody,
                style: const TextStyle(color: AppTheme.ashWhite, fontSize: 12),
              ),
              const SizedBox(height: 12),
              PixelButton(
                key: const Key('combat_back_to_arena_btn'),
                label: backLabel,
                onPressed: busy ? null : onBackToRoster,
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 12),

      // --- Latest roll and battle log -------------------------------------
      if (encounter.lastRoll case final roll?) ...[
        D20RollerBanner(
          reading: D20Reading.of(
            context,
            roll,
            isDifficultyClass:
                encounter.lastHeroAction == CombatAction.parry ||
                encounter.lastHeroAction == CombatAction.dodge,
          ),
          animationSeed: 'combat_${encounter.turn}_$rollSeed',
        ),
        const SizedBox(height: 10),
      ],
      if (encounter.log.isNotEmpty) _FightLog(encounter: encounter),
    ];
  }
}

/// From this height on, the stage stays in sight above the buttons.
const double _pinnedFrom = 620;

class _EnemyPanel extends StatelessWidget {
  const _EnemyPanel({required this.encounter, required this.tournamentRun});

  final CombatEncounter encounter;
  final TournamentRun? tournamentRun;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = DisplayFont.from(context);
    final npc = encounter.opponent;
    return PixelFrame(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    context.game.arenaNpcName(npc.id),
                    style: display.style(24, color: AppTheme.emberGold, height: 1.1),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              if (tournamentRun case final run?) ...[
                PixelTag(
                  text: l10n.tournamentRoundProgress(run.currentRoundNumber, run.totalRounds),
                  color: AppTheme.emberGold,
                ),
                const SizedBox(width: 6),
              ],
              PixelTag(
                text: l10n.combatArmorClassLabel(encounter.effectiveArmorClass),
                color: AppTheme.emberGold,
              ),
              const SizedBox(width: 6),
              PixelTag(text: l10n.combatTurnLabel(encounter.turn), color: AppTheme.dullSilver),
            ],
          ),
          const SizedBox(height: 4),
          _Gauge(
            label: l10n.combatHpLabel,
            value: encounter.enemyHp,
            limit: npc.maxHp,
            color: AppTheme.bloodCrimson,
            ink: AppTheme.dangerRed,
          ),
          const SizedBox(height: 3),
          _Gauge(
            key: const Key('fight_poise'),
            label: l10n.combatPoiseLabel,
            value: encounter.enemyPoise.clamp(0, encounter.poiseLimit),
            limit: encounter.poiseLimit,
            color: AppTheme.emberGoldLight,
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.encounter, required this.heroName});

  final CombatEncounter encounter;
  final String heroName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = DisplayFont.from(context);
    final hero = encounter.hero;
    return PixelFrame(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: heroName,
                    style: display.style(20, height: 1.1),
                    children: [
                      TextSpan(
                        text:
                            '  ${context.game.className(hero.characterClass)} · ${l10n.characterLevel(hero.level)}',
                        style: const TextStyle(
                          color: AppTheme.dullSilver,
                          fontSize: 12,
                          fontFamily: AppTheme.bodyFont,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PixelTag(
                text: l10n.combatArmorClassLabel(hero.armorClass),
                color: AppTheme.dullSilver,
              ),
            ],
          ),
          const SizedBox(height: 4),
          _Gauge(
            label: l10n.combatHpLabel,
            value: encounter.heroHp,
            limit: hero.maxHp,
            color: AppTheme.attributeColor(Attribute.constitution),
          ),
          const SizedBox(height: 3),
          _Gauge(
            label: l10n.combatFocusLabel,
            value: encounter.heroFocus,
            limit: hero.maxFocus,
            color: AppTheme.attributeColor(Attribute.intelligence),
          ),
        ],
      ),
    );
  }
}

/// Label, bar and numbers in a single line.
class _Gauge extends StatelessWidget {
  const _Gauge({
    super.key,
    required this.label,
    required this.value,
    required this.limit,
    required this.color,
    this.ink,
  });

  final String label;
  final int value;
  final int limit;
  final Color color;

  /// Colour of the numbers, when the one of the bar is too dark to read.
  final Color? ink;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 62,
        child: Text(
          label,
          maxLines: 1,
          style: const TextStyle(color: AppTheme.dullSilver, fontSize: 12, height: 1.1),
        ),
      ),
      Expanded(
        child: SegmentedBar(value: limit > 0 ? value / limit : 0, segments: 18, color: color),
      ),
      SizedBox(
        width: 68,
        child: Text(
          '$value/$limit',
          textAlign: TextAlign.right,
          style: DisplayFont.from(context).style(17, color: ink ?? color, height: 1),
        ),
      ),
    ],
  );
}

/// Lasting effects, with the turns they still have.
class _Statuses extends StatelessWidget {
  const _Statuses({required this.label, required this.conditions, required this.extra});

  /// Whose they are.
  final String label;
  final Map<CombatCondition, int> conditions;
  final List<(String, Color)> extra;

  @override
  Widget build(BuildContext context) {
    final tags = [
      ...extra,
      for (final MapEntry(key: condition, value: turns) in conditions.entries)
        (context.l10n.combatConditionTurns(condition.label(context), turns), condition.color),
    ];
    if (tags.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.dullSilver, fontSize: 12)),
          for (final (text, color) in tags) PixelTag(text: text, color: color, fontSize: 14),
        ],
      ),
    );
  }
}

/// The last turns, newest first.
class _FightLog extends StatelessWidget {
  const _FightLog({required this.encounter});

  static const int _turns = 6;

  final CombatEncounter encounter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final display = DisplayFont.from(context);
    final byTurn = <int, List<CombatLogEntry>>{};
    for (final entry in encounter.log) {
      (byTurn[entry.turn] ??= []).add(entry);
    }
    return PixelFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.combatLogTitle, style: display.style(20, color: AppTheme.emberGold)),
          for (final MapEntry(key: turn, value: entries) in byTurn.entries.toList().reversed.take(
            _turns,
          )) ...[
            const SizedBox(height: 6),
            Text(
              l10n.combatLogTurn(turn),
              style: display.style(16, color: AppTheme.ashWhite, height: 1.1),
            ),
            for (final entry in entries)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  fightLine(context, encounter, entry),
                  style: TextStyle(color: fightLineColor(entry.kind), fontSize: 12, height: 1.3),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
