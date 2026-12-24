import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'audio_backend.dart';
import 'music_track.dart';

AudioBackend createAudioBackend() => WebAudioBackend();

/// Browser and installed web app, through the Web Audio API.
///
/// Browsers keep audio locked until the player touches the page, so the
/// context is opened (and reopened after a call or a locked screen) by any
/// touch. It sleeps while the page is hidden.
class WebAudioBackend implements AudioBackend {
  WebAudioBackend() {
    try {
      // Mixes with the player's own music instead of stopping it.
      _navigator.audioSession?.type = 'ambient';
    } catch (_) {
      // Only some browsers have it.
    }
    final wake = ((JSAny? _) => _wake()).toJS;
    for (final event in ['pointerup', 'touchend', 'click', 'keydown']) {
      _document.addEventListener(event, wake, true.toJS);
    }
    _document.addEventListener(
      'visibilitychange',
      ((JSAny? _) => _document.hidden ? _sleep() : _wake()).toJS,
      true.toJS,
    );
  }

  static const double _musicVolume = 0.8;
  static const double _effectVolume = 0.9;
  static const double _fadeSeconds = 1.2;

  _AudioContext? _context;
  final Map<String, _AudioBuffer> _effects = {};
  final Map<MusicTrack, _AudioBuffer> _music = {};
  ({_BufferSource source, _GainNode gain})? _playing;

  /// The last track asked for: decoding may end after the player moved on.
  MusicTrack? _wanted;

  @override
  bool get hasMusic => true;

  _AudioContext get _ctx => _context ??= _AudioContext();

  void _wake() {
    final ctx = _ctx;
    if (ctx.state != 'running' && !_document.hidden) unawaited(_quiet(ctx.resume()));
  }

  void _sleep() {
    if (_context case final ctx? when ctx.state == 'running') unawaited(_quiet(ctx.suspend()));
  }

  /// A browser may refuse to change state; the next touch tries again.
  Future<void> _quiet(JSPromise<JSAny?> change) async {
    try {
      await change.toDart;
    } catch (_) {}
  }

  Future<_AudioBuffer> _decode(Uint8List bytes) {
    // The browser takes the buffer away, so it gets a copy.
    final copy = Uint8List.fromList(bytes);
    return _ctx.decodeAudioData(copy.buffer.toJS).toDart;
  }

  @override
  Future<void> playEffect(String id, Uint8List wavBytes) async {
    try {
      final buffer = _effects[id] ??= await _decode(wavBytes);
      // While locked, sounds would pile up and all play at the first touch.
      if (_ctx.state != 'running') return;
      final gain = _ctx.createGain();
      gain.gain.value = _effectVolume;
      gain.connect(_ctx.destination);
      final source = _ctx.createBufferSource()..buffer = buffer;
      source.connect(gain);
      source.start(0);
    } catch (_) {
      // Sound is never worth an error on screen.
    }
  }

  @override
  Future<void> playMusic(MusicTrack track, Future<Uint8List> Function() load) async {
    if (_wanted == track) return;
    _wanted = track;
    try {
      final buffer = _music[track] ??= await _decode(await load());
      if (_wanted != track) return;
      _fadeOut();
      final now = _ctx.currentTime;
      final gain = _ctx.createGain();
      gain.gain
        ..setValueAtTime(0.0001, now)
        ..linearRampToValueAtTime(_musicVolume, now + _fadeSeconds);
      gain.connect(_ctx.destination);
      final source = _ctx.createBufferSource()
        ..buffer = buffer
        ..loop = true
        ..loopStart = track.loopStart
        ..loopEnd = track.loopEnd;
      source.connect(gain);
      source.start(0, track.loopStart);
      _playing = (source: source, gain: gain);
    } catch (_) {
      // Offline before the first download: another visit tries again.
      if (_wanted == track) _wanted = null;
    }
  }

  @override
  void stopMusic() {
    _wanted = null;
    _fadeOut();
  }

  void _fadeOut() {
    final old = _playing;
    if (old == null) return;
    _playing = null;
    final now = _ctx.currentTime;
    old.gain.gain
      ..cancelScheduledValues(now)
      ..setValueAtTime(old.gain.gain.value, now)
      ..linearRampToValueAtTime(0.0001, now + _fadeSeconds);
    old.source.stop(now + _fadeSeconds);
  }
}

// --- Browser API ------------------------------------------------------------
@JS('document')
external _Document get _document;

@JS('navigator')
external _Navigator get _navigator;

extension type _Document(JSObject _) implements JSObject {
  external bool get hidden;
  external void addEventListener(String type, JSFunction listener, JSAny options);
}

extension type _Navigator(JSObject _) implements JSObject {
  external _AudioSession? get audioSession;
}

extension type _AudioSession(JSObject _) implements JSObject {
  external set type(String value);
}

@JS('AudioContext')
extension type _AudioContext._(JSObject _) implements JSObject {
  external _AudioContext();
  external String get state;
  external double get currentTime;
  external _AudioNode get destination;
  external JSPromise<JSAny?> resume();
  external JSPromise<JSAny?> suspend();
  external JSPromise<_AudioBuffer> decodeAudioData(JSArrayBuffer data);
  external _GainNode createGain();
  external _BufferSource createBufferSource();
}

extension type _AudioBuffer(JSObject _) implements JSObject {}

extension type _AudioNode(JSObject _) implements JSObject {
  external JSAny? connect(_AudioNode target);
}

extension type _GainNode(JSObject _) implements _AudioNode {
  external _AudioParam get gain;
}

extension type _AudioParam(JSObject _) implements JSObject {
  external double get value;
  external set value(double v);
  external void setValueAtTime(double v, double time);
  external void linearRampToValueAtTime(double v, double time);
  external void cancelScheduledValues(double time);
}

extension type _BufferSource(JSObject _) implements _AudioNode {
  external set buffer(_AudioBuffer? value);
  external set loop(bool value);
  external set loopStart(double seconds);
  external set loopEnd(double seconds);
  external void start(double when, [double offset]);
  external void stop(double when);
}
