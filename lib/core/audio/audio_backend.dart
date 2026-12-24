import 'dart:typed_data';

import 'music_track.dart';

/// What each platform must be able to do to be heard.
abstract interface class AudioBackend {
  /// Whether [playMusic] does anything here.
  bool get hasMusic;

  /// Plays one short WAV. [id] names it, so its decoded form can be kept.
  Future<void> playEffect(String id, Uint8List wavBytes);

  /// Fades into [track], replacing what was playing. [load] is called only the
  /// first time the track is needed.
  Future<void> playMusic(MusicTrack track, Future<Uint8List> Function() load);

  /// Fades the music out.
  void stopMusic();
}
