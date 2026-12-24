import '../../../core/audio/sound_service.dart';
import '../../../core/game/world/world_change.dart';
import '../domain/story_narrator.dart';

/// The one sound a new scene makes: what threatens the hero first, then what
/// was lost, won or found. Otherwise, a page turning.
GameSfx sceneSound(StorySceneResponse scene, List<WorldChange> changes) {
  if (scene.pendingFight != null || scene.event != null) return GameSfx.omen;
  final sounds = {for (final change in changes) ?_changeSound(change)};
  return const [
        GameSfx.loss,
        GameSfx.relic,
        GameSfx.discovery,
        GameSfx.footsteps,
      ].where(sounds.contains).firstOrNull ??
      GameSfx.pageTurn;
}

GameSfx? _changeSound(WorldChange change) => switch (change) {
      WoundTaken() || NpcDied() || PreparationLost() || SetbackSuffered() => GameSfx.loss,
      RelicGained() || AllyJoined() || BossSettled() => GameSfx.relic,
      DiscoveryMade() ||
      KeyFound() ||
      RumorHeard() ||
      ClueFound() ||
      SecretRevealed() ||
      PlaceFound() ||
      ContractBroken() =>
        GameSfx.discovery,
      HeroArrived() => GameSfx.footsteps,
      _ => null,
    };
