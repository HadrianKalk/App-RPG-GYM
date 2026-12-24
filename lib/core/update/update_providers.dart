import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/brand.dart';
import 'app_updater.dart';
import 'app_updater_stub.dart' if (dart.library.js_interop) 'app_updater_web.dart';

final appUpdaterProvider = Provider<AppUpdater>((ref) => createAppUpdater(AppBrand.build));

/// Whether a newer build is waiting for the player.
final isOutdatedProvider = StreamProvider<bool>((ref) => ref.watch(appUpdaterProvider).isOutdated);
