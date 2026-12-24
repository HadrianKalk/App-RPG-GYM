import 'dart:io';
import 'dart:typed_data';

import 'package:app/app/ui/music_zone.dart';
import 'package:app/core/audio/audio_backend.dart';
import 'package:app/core/audio/music_controller.dart';
import 'package:app/core/audio/music_track.dart';
import 'package:app/core/audio/sound_service.dart';
import 'package:app/features/settings/data/settings_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Writes down what would be heard.
class _Recorder implements AudioBackend {
  final List<String> heard = [];

  @override
  bool get hasMusic => true;

  @override
  Future<void> playEffect(String id, Uint8List wavBytes) async => heard.add(id);

  @override
  Future<void> playMusic(MusicTrack track, Future<Uint8List> Function() load) async =>
      heard.add(track.name);

  @override
  void stopMusic() => heard.add('silence');
}

void main() {
  test('every track has its file, longer than the loop inside it', () {
    for (final track in MusicTrack.values) {
      final bytes = File(track.asset).lengthSync();
      // 96 kbit/s, constant.
      expect(bytes / 12000, greaterThanOrEqualTo(track.loopSeconds + 2 * MusicTrack.pad - 0.1));
      expect(track.loopStart, greaterThan(0));
      expect(track.loopEnd, lessThan(track.loopSeconds + 2 * MusicTrack.pad));
    }
  });

  test('the last zone wins, and what did not change is not restarted', () async {
    final out = _Recorder();
    final music = MusicController(out)..enabled = true;
    music.enter('tab', MusicTrack.realm);
    await pumpEventQueue();
    music.enter('fight', MusicTrack.battle);
    await pumpEventQueue();
    music.leave('fight');
    await pumpEventQueue();
    // Another screen of the same place.
    music
      ..leave('tab')
      ..enter('sheet', MusicTrack.realm);
    await pumpEventQueue();
    music.enter('training', null);
    await pumpEventQueue();
    expect(out.heard, ['realm', 'battle', 'realm', 'silence']);
  });

  testWidgets('follows the visible screen and the settings', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final out = _Recorder();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        audioBackendProvider.overrideWithValue(out),
      ],
    );
    addTearDown(container.dispose);
    Widget app({required bool visible}) => UncontrolledProviderScope(
          container: container,
          child: TickerMode(
            enabled: visible,
            child: const MusicZone(track: MusicTrack.realm, child: SizedBox()),
          ),
        );

    await tester.pumpWidget(app(visible: true));
    await tester.pump();
    await tester.pumpWidget(app(visible: false));
    await tester.pump();
    await tester.pumpWidget(app(visible: true));
    await tester.pump();
    await container.read(settingsProvider.notifier).setMusicEnabled(false);
    await tester.pump();
    expect(out.heard, ['realm', 'silence', 'realm', 'silence']);

    // Effects have a switch of their own.
    await container.read(soundServiceProvider).play(GameSfx.tap);
    expect(out.heard.last, 'tap');
    await container.read(settingsProvider.notifier).setSoundEnabled(false);
    await container.read(soundServiceProvider).play(GameSfx.relic);
    expect(out.heard.last, 'tap');
  });
}
