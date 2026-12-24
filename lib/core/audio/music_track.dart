/// Looping music of the game. Composed by `tool/audio/build_music.py`.
///
/// [loopSeconds] is the length of the piece itself. The file repeats [pad]
/// seconds of it on each side, so the player can loop the middle with no seam
/// whatever silence the format adds.
enum MusicTrack {
  /// The story: a slow, heavy march.
  realm(loopSeconds: 51.891882),

  /// Every fight.
  battle(loopSeconds: 35.555556);

  const MusicTrack({required this.loopSeconds});

  final double loopSeconds;

  /// Seconds repeated on each side of the loop (`PAD` in the generator).
  static const double pad = 0.5;

  String get asset => 'assets/music/$name.mp3';

  /// Where the loop begins and ends inside the file, away from both edges.
  double get loopStart => pad / 2;
  double get loopEnd => loopStart + loopSeconds;
}
