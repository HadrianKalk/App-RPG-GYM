import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/data/settings_providers.dart';
import 'audio_backend.dart';
import 'music_track.dart';
import 'sound_service.dart';

/// Decides which music plays. Screens only say what they want to hear, through
/// `MusicZone`; the last one to ask wins, and its silence counts too.
class MusicController {
  MusicController(this._backend, {Future<Uint8List> Function(String asset)? load})
      : _load = load ?? _fromBundle;

  final AudioBackend _backend;
  final Future<Uint8List> Function(String asset) _load;

  /// In the order they asked.
  final Map<Object, MusicTrack?> _zones = {};
  bool _enabled = false;
  bool _isScheduled = false;
  MusicTrack? _playing;

  /// Turned on and off in the settings.
  set enabled(bool value) {
    _enabled = value;
    _schedule();
  }

  /// [zone] is on screen and wants [track] (`null` = silence).
  void enter(Object zone, MusicTrack? track) {
    _zones[zone] = track;
    _schedule();
  }

  void leave(Object zone) {
    _zones.remove(zone);
    _schedule();
  }

  /// Waits for the frame to settle: switching screens leaves one zone and
  /// enters another, and the music in between must not be heard.
  void _schedule() {
    if (_isScheduled || !_backend.hasMusic) return;
    _isScheduled = true;
    scheduleMicrotask(() {
      _isScheduled = false;
      final wanted = _enabled ? _zones.values.lastOrNull : null;
      if (wanted == _playing) return;
      _playing = wanted;
      if (wanted == null) {
        _backend.stopMusic();
      } else {
        unawaited(_backend.playMusic(wanted, () => _load(wanted.asset)));
      }
    });
  }

  static Future<Uint8List> _fromBundle(String asset) async {
    final data = await rootBundle.load(asset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}

final musicControllerProvider = Provider<MusicController>((ref) {
  final controller = MusicController(ref.watch(audioBackendProvider));
  try {
    ref.listen(
      settingsProvider.select((s) => s.musicEnabled),
      (_, enabled) => controller.enabled = enabled,
      fireImmediately: true,
    );
  } catch (_) {
    // Widget tests may leave the preferences out: they stay silent.
  }
  return controller;
});
