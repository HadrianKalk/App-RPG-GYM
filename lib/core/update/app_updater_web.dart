import 'dart:async';
import 'dart:js_interop';

import 'app_updater.dart';

AppUpdater createAppUpdater(String build) => WebUpdater(build);

/// Site and installed web app. The work is done by `appUpdate`, in
/// `web/index.html`, which also runs before the app starts.
class WebUpdater implements AppUpdater {
  WebUpdater(this.build);

  /// Build this code was compiled as. Empty while developing.
  final String build;

  @override
  Stream<bool> get isOutdated {
    late final StreamController<bool> found;
    Future<void> check() async {
      if (_document.hidden) return;
      final latest = (await _appUpdate?.latest().toDart)?.toDart;
      if (!found.isClosed) found.add(latest != null && latest != build);
    }

    // An installed web app sleeps for days without reloading, so it looks
    // again each time the player comes back to it.
    final onShown = ((JSAny? _) => unawaited(check())).toJS;
    found = StreamController(
      onListen: () {
        if (build.isEmpty) return;
        _document.addEventListener('visibilitychange', onShown);
        unawaited(check());
      },
      onCancel: () => _document.removeEventListener('visibilitychange', onShown),
    );
    return found.stream;
  }

  @override
  void update() => _appUpdate?.apply();
}

// --- Browser API ------------------------------------------------------------
@JS('appUpdate')
external _AppUpdate? get _appUpdate;

@JS('document')
external _Document get _document;

extension type _AppUpdate(JSObject _) implements JSObject {
  external JSPromise<JSString?> latest();
  external void apply();
}

extension type _Document(JSObject _) implements JSObject {
  external bool get hidden;
  external void addEventListener(String type, JSFunction listener);
  external void removeEventListener(String type, JSFunction listener);
}
