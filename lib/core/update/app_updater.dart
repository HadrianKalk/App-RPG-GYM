/// Knows whether a newer build of the app was published, and how to get it.
abstract interface class AppUpdater {
  /// Emits true when a newer build is waiting. Stays quiet where the store
  /// takes care of updates.
  Stream<bool> get isOutdated;

  /// Leaves this build for the newest one. The app restarts.
  void update();
}
