import 'dart:async';

import '../../../core/audio/sound_service.dart';
import '../../../core/game/combat.dart';

/// How long the blow of the hero takes before the opponent is heard.
const Duration _answerDelay = Duration(milliseconds: 420);

/// Plays what the turn brought after the blow of the hero: at most one sound,
/// the most important one.
Future<void> playFightAnswer(
  SoundService sound, {
  required CombatEncounter before,
  required CombatEncounter after,
}) async {
  final sfx = fightAnswer(before: before, after: after);
  if (sfx == null) return;
  await Future<void>.delayed(_answerDelay);
  await sound.play(sfx);
}

/// The sound of [playFightAnswer], or `null` for a turn with nothing to hear.
GameSfx? fightAnswer({required CombatEncounter before, required CombatEncounter after}) {
  if (after.status == CombatStatus.victory) return GameSfx.victory;
  if (after.status == CombatStatus.defeat) return GameSfx.defeat;
  final kinds = {
    for (final entry in after.log.where((l) => l.turn == before.turn)) entry.kind,
  };
  const sounds = [
    (GameSfx.finisher, {CombatLogKind.heroFinisher}),
    (GameSfx.stagger, {CombatLogKind.enemyStaggered}),
    (GameSfx.enemyHeavyHit, {CombatLogKind.enemyHeavyBlow, CombatLogKind.houseBlow, CombatLogKind.legendarySurge, CombatLogKind.enemyCounter}),
    (GameSfx.omen, {CombatLogKind.legendaryPhaseShift, CombatLogKind.enemyPhase, CombatLogKind.allyFell}),
    (GameSfx.parry, {CombatLogKind.heroParry}),
    (GameSfx.blocked, {
      CombatLogKind.guardBroken,
      CombatLogKind.enemyInterrupted,
      CombatLogKind.lockHeld,
      CombatLogKind.legendaryPlateBroken,
    }),
    (GameSfx.dodge, {CombatLogKind.heroEvade, CombatLogKind.heroDodged}),
    (GameSfx.charge, {CombatLogKind.enemyCharge}),
    (GameSfx.enemyHit, {CombatLogKind.enemyStrike, CombatLogKind.legendaryCounter, CombatLogKind.legendaryBleedTick}),
    (GameSfx.shieldGuard, {CombatLogKind.enemyGuard}),
  ];
  for (final (sfx, causes) in sounds) {
    if (kinds.any(causes.contains)) return sfx;
  }
  return null;
}
