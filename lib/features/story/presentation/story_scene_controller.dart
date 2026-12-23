import 'package:flutter/foundation.dart';

import '../application/story_turn_service.dart';

/// Whether the scene can take a step that did not come from it.
enum StorySceneStatus {
  busy,

  /// A fight, a game or a decision waits in the scene and comes first.
  waiting,
  free,
}

/// A step of the story asked from outside the scene.
typedef StorySceneTurn = Future<StoryStep> Function(StoryTurnService turns, StoryHero hero);

/// Link between the scene and the other groups of the Story tab: a journey, a
/// confrontation or a decision started elsewhere is still played and narrated
/// by the scene.
class StorySceneController extends ChangeNotifier {
  Future<void> Function(StorySceneTurn turn)? _playTurn;
  StorySceneStatus _status = StorySceneStatus.busy;

  StorySceneStatus get status => _status;

  set status(StorySceneStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }

  void attach(Future<void> Function(StorySceneTurn turn) playTurn) => _playTurn = playTurn;

  void detach() => _playTurn = null;

  /// Plays [turn] if the scene is free.
  Future<void> playTurn(StorySceneTurn turn) async {
    if (_status == StorySceneStatus.free) await _playTurn?.call(turn);
  }
}
