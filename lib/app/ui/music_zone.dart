import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/music_controller.dart';
import '../../core/audio/music_track.dart';

/// Asks for [track] while [child] is on screen; `null` asks for silence.
///
/// Tabs stay alive when hidden, so a zone in a hidden tab does not count. With
/// [isActive] off it leaves the choice to whatever is around it.
class MusicZone extends ConsumerStatefulWidget {
  const MusicZone({super.key, required this.track, this.isActive = true, required this.child});

  final MusicTrack? track;
  final bool isActive;
  final Widget child;

  @override
  ConsumerState<MusicZone> createState() => _MusicZoneState();
}

class _MusicZoneState extends ConsumerState<MusicZone> {
  late final MusicController _music = ref.read(musicControllerProvider);
  bool _isIn = false;

  void _sync() {
    final isIn = widget.isActive && TickerMode.valuesOf(context).enabled;
    if (isIn) {
      _music.enter(this, widget.track);
    } else if (_isIn) {
      _music.leave(this);
    }
    _isIn = isIn;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(MusicZone oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    if (_isIn) _music.leave(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
