import 'package:flutter/foundation.dart';

import '../../../core/game/story.dart';

/// Whether the scene can take a fight that did not come from it.
enum StorySceneStatus { busy, fightPending, free }

/// Link between the scene and the other groups of the Story tab: a fight
/// started elsewhere is still played and narrated by the scene.
class StorySceneController extends ChangeNotifier {
  Future<void> Function(StoryCombatSpec spec)? _playFight;
  StorySceneStatus _status = StorySceneStatus.busy;

  StorySceneStatus get status => _status;

  set status(StorySceneStatus value) {
    if (_status == value) return;
    _status = value;
    notifyListeners();
  }

  void attach(Future<void> Function(StoryCombatSpec spec) playFight) => _playFight = playFight;

  void detach() => _playFight = null;

  /// Plays [spec] if the scene is free.
  Future<void> playFight(StoryCombatSpec spec) async {
    if (_status == StorySceneStatus.free) await _playFight?.call(spec);
  }
}
