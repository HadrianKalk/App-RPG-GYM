import 'app_updater.dart';

AppUpdater createAppUpdater(String build) => const StoreUpdater();

/// Installed apps: whoever installed them also updates them.
class StoreUpdater implements AppUpdater {
  const StoreUpdater();

  @override
  Stream<bool> get isOutdated => const Stream.empty();

  @override
  void update() {}
}
