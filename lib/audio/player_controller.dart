import 'dart:async';

import 'package:flutter/foundation.dart';

import '../audio/player_handler.dart';
import '../models.dart';

/// The single object the UI talks to for playback state.
class PlayerController extends ChangeNotifier {
  PlayerController(this.handler) {
    handler.trackNotifier.addListener(_bump);
    handler.queueNotifier.addListener(_bump);
    handler.shuffleNotifier.addListener(_bump);
    handler.repeatNotifier.addListener(_bump);
    handler.errorNotifier.addListener(_bump);
    handler.contextNotifier.addListener(_bump);
    handler.embed.changes.listen((_) => _bump());
  }

  final AppAudioHandler handler;

  void _bump() => notifyListeners();

  Track? get current => handler.currentTrack;
  int get currentIndex => handler.currentIndex;
  bool get isPlaying => handler.hasLoadedTrack && handler.embed.playing.value;
  bool get shuffle => handler.shuffleNotifier.value;
  RepeatMode get repeat => handler.repeatNotifier.value;
  List<Track> get queue => handler.queueTracks;
  String get context => handler.contextNotifier.value;
  String? get error => handler.errorNotifier.value;
  Stream<Duration> get positionStream =>
      handler.embed.changes.map((_) => handler.embed.position.value);
  Duration get position => handler.embed.position.value;

  Duration get duration {
    final Duration d = handler.embed.duration.value;
    if (d.inMilliseconds > 0) return d;
    return handler.currentTrack?.duration ?? Duration.zero;
  }

  bool get hasTrack => handler.currentTrack != null;

  Future<void> playQueue(List<Track> tracks, int index,
          {String context = ''}) =>
      handler.playQueue(tracks, index, context: context);

  Future<void> playTrack(Track track,
      {List<Track>? queue, String context = ''}) {
    final List<Track> list =
        queue == null ? <Track>[track] : List<Track>.from(queue);
    int index = list.indexWhere((Track t) => t.id == track.id);
    if (index < 0) {
      list.insert(0, track);
      index = 0;
    }
    return handler.playQueue(list, index, context: context);
  }

  Future<void> toggle() async {
    if (!hasTrack) return;
    if (isPlaying) {
      await handler.pause();
    } else {
      await handler.play();
    }
  }

  Future<void> next() => handler.skipToNext();
  Future<void> previous() => handler.skipToPrevious();
  Future<void> seek(Duration position) => handler.seek(position);
  Future<void> jumpTo(int index) => handler.jumpTo(index);
  Future<void> toggleShuffle() => handler.toggleShuffle();
  Future<void> cycleRepeat() => handler.cycleRepeat();
  Future<void> addToQueue(Track track) => handler.addToQueue(track);
  Future<void> removeFromQueue(int index) => handler.removeFromQueueAt(index);

  Timer? _sleepTimer;
  DateTime? sleepDeadline;

  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    sleepDeadline = duration == null ? null : DateTime.now().add(duration);
    if (duration != null) {
      _sleepTimer = Timer(duration, () {
        sleepDeadline = null;
        unawaited(handler.pause());
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void clearError() {
    handler.errorNotifier.value = null;
  }
}
