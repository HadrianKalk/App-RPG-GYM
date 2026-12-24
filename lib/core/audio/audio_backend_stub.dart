import 'dart:typed_data';

import 'audio_backend.dart';
import 'music_track.dart';

AudioBackend createAudioBackend() => const SilentAudioBackend();

/// Platforms with no player of their own.
class SilentAudioBackend implements AudioBackend {
  const SilentAudioBackend();

  @override
  bool get hasMusic => false;

  @override
  Future<void> playEffect(String id, Uint8List wavBytes) async {}

  @override
  Future<void> playMusic(MusicTrack track, Future<Uint8List> Function() load) async {}

  @override
  void stopMusic() {}
}
