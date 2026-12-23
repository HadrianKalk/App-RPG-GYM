import 'package:flutter/foundation.dart';

import '../../../core/game/story.dart';
import '../application/story_turn_service.dart';

/// Whether the scene can take a fight that did not come from it.
enum StorySceneStatus { busy, fightPending, free }

/// A step of the story asked from outside the scene.
typedef StorySceneTurn = Future<StoryStep> Function(StoryTurnService turns, StoryHero hero);

/// Link between the scene and the other groups of the Story tab: a fight, a
/// journey or a decision started elsewhere is still played and narrated by the
/// scene.
class StorySceneController extends ChangeNotifier {
  Future<void> Function(StoryCombatSpec spec)? _playFight;
  Future<void> Function(StorySceneTurn turn)? _playTurn;
  StorySceneStatus _status = StorySceneStatus.busy;

  StorySceneStatus get status => _status;

  set status(StorySceneStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }

  void attach({
    required Future<void> Function(StoryCombatSpec spec) playFight,
    required Future<void> Function(StorySceneTurn turn) playTurn,
  }) {
    _playFight = playFight;
    _playTurn = playTurn;
  }

  void detach() {
    _playFight = null;
    _playTurn = null;
  }

  /// Plays [spec] if the scene is free.
  Future<void> playFight(StoryCombatSpec spec) async {
    if (_status == StorySceneStatus.free) await _playFight?.call(spec);
  }

  /// Plays [turn] if the scene is free.
  Future<void> playTurn(StorySceneTurn turn) async {
    if (_status == StorySceneStatus.free) await _playTurn?.call(turn);
  }
}
