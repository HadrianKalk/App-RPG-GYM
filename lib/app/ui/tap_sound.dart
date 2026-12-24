import 'package:flutter/widgets.dart';

/// Gives the buttons below it something to play when touched, so the pixel kit
/// does not depend on the sound system.
class TapSound extends InheritedWidget {
  const TapSound({super.key, required this.play, required super.child});

  final VoidCallback play;

  /// Wraps [action] with the sound. Without a [TapSound] above, only [action].
  static VoidCallback? wrap(BuildContext context, VoidCallback? action) {
    if (action == null) return null;
    final play = context.dependOnInheritedWidgetOfExactType<TapSound>()?.play;
    if (play == null) return action;
    return () {
      play();
      action();
    };
  }

  @override
  bool updateShouldNotify(TapSound oldWidget) => play != oldWidget.play;
}
