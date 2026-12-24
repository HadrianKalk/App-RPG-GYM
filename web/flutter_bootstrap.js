{{flutter_js}}
{{flutter_build_config}}

// No service worker: the one Flutter generates only removes itself, and doing
// so reloaded the page while the player was already touching it.
_flutter.loader.load();
