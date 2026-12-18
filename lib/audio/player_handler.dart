import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../data/audio_sources.dart';
import '../data/soundcloud_api.dart';
import '../models.dart';

enum RepeatMode { off, all, one }

/// Playback engine. Owns the queue and the just_audio player, and publishes
/// what the system notification and the lock screen need.
class AppAudioHandler extends BaseAudioHandler with SeekHandler {
  AppAudioHandler({required this.api, AudioResolver? resolver})
      : resolver = resolver ?? AudioResolver() {
    player.playbackEventStream.map(_transformEvent).pipe(playbackState);
    player.processingStateStream.listen((ProcessingState state) {
      if (state == ProcessingState.completed) {
        _onCompleted();
      }
    });
  }

  final SoundCloudApi api;
  final AudioResolver resolver;
  int? _loadedId;
  final AudioPlayer player = AudioPlayer();

  final ValueNotifier<Track?> trackNotifier = ValueNotifier<Track?>(null);
  final ValueNotifier<List<Track>> queueNotifier =
      ValueNotifier<List<Track>>(<Track>[]);
  final ValueNotifier<bool> shuffleNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<RepeatMode> repeatNotifier =
      ValueNotifier<RepeatMode>(RepeatMode.off);
  final ValueNotifier<String?> errorNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<String> contextNotifier = ValueNotifier<String>('');
  final ValueNotifier<bool> autoplayNotifier = ValueNotifier<bool>(true);

  List<Track> _queue = <Track>[];
  int _index = -1;
  List<int> _shuffleOrder = <int>[];
  int _shufflePos = 0;
  int _loadToken = 0;
  bool _resolving = false;
  bool _autoplayLoading = false;

  Track? get currentTrack =>
      (_index >= 0 && _index < _queue.length) ? _queue[_index] : null;
  int get currentIndex => _index;
  List<Track> get queueTracks => List<Track>.unmodifiable(_queue);
  bool get resolving => _resolving;
  bool get hasLoadedTrack => _loadedId != null && _loadedId == currentTrack?.id;

  PlaybackState _transformEvent(PlaybackEvent event) {
    return PlaybackState(
      controls: <MediaControl>[
        MediaControl.skipToPrevious,
        player.playing ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const <MediaAction>{MediaAction.seek},
      androidCompactActionIndices: const <int>[0, 1, 2],
      processingState: const <ProcessingState, AudioProcessingState>{
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[player.processingState]!,
      playing: player.playing,
      updatePosition: player.position,
      bufferedPosition: player.bufferedPosition,
      speed: player.speed,
      queueIndex: _index < 0 ? 0 : _index,
    );
  }

  Future<void> playQueue(List<Track> tracks, int startIndex,
      {String context = ''}) async {
    if (tracks.isEmpty) return;
    _queue = List<Track>.from(tracks);
    queueNotifier.value = List<Track>.from(_queue);
    contextNotifier.value = context;
    _rebuildShuffle();
    final int index = startIndex.clamp(0, _queue.length - 1);
    await _load(index);
    unawaited(_markPreviews());
  }

  Future<void> _load(int index) async {
    if (index < 0 || index >= _queue.length) return;
    _index = index;
    _loadedId = null;
    final Track track = _queue[index];
    trackNotifier.value = track;
    final String? art = track.artworkLarge();
    mediaItem.add(MediaItem(
      id: '${track.id}',
      title: track.title,
      artist: track.artistName,
      album: contextNotifier.value.isEmpty ? 'كاسيت' : contextNotifier.value,
      artUri: (art == null || art.isEmpty) ? null : Uri.tryParse(art),
      duration: track.duration,
    ));
    final int token = ++_loadToken;
    _resolving = true;
    errorNotifier.value = null;
    try {
      await player.stop();
      if (token != _loadToken) return;
      final ResolvedAudio audio = await resolver.resolve(track);
      if (token != _loadToken) return;
      // Say plainly when what plays is a short preview, not the whole song.
      if (track.previewOnly != !audio.fullLength) {
        track.previewOnly = !audio.fullLength;
        trackNotifier.value = track;
      }
      if (audio.isHls) {
        await player.setAudioSource(HlsAudioSource(Uri.parse(audio.url)));
      } else {
        await player.setUrl(audio.url);
      }
      if (token != _loadToken) return;
      _loadedId = track.id;
      _resolving = false;
      await player.play();
    } catch (error) {
      if (token != _loadToken) return;
      _resolving = false;
      errorNotifier.value = error is ApiException
          ? error.message
          : 'مش قادر أشغّل الصوت ده دلوقتي.';
      // A dead stream should not leave the transport stuck mid-track.
      if (player.processingState != ProcessingState.idle) {
        await player.pause();
      }
    }
  }

  /// Marks the rest of the queue once it is known which tracks only have a
  /// short preview, so the list can say so before they are tapped.
  bool _marking = false;
  Future<void> _markPreviews() async {
    if (_marking) return;
    _marking = true;
    try {
      int checked = 0;
      for (final Track track in List<Track>.from(_queue)) {
        if (checked >= 8) break;
        if (track.previewOnly || track.id == _loadedId) continue;
        checked++;
        try {
          final ResolvedAudio audio = await resolver.resolve(track);
          if (!audio.fullLength && !track.previewOnly) {
            track.previewOnly = true;
            queueNotifier.value = List<Track>.from(_queue);
          }
        } catch (_) {
          continue;
        }
      }
    } finally {
      _marking = false;
    }
  }

  void _rebuildShuffle() {
    _shuffleOrder = List<int>.generate(_queue.length, (int i) => i)..shuffle();
    _shufflePos = _shuffleOrder.indexOf(_index);
    if (_shufflePos < 0) _shufflePos = 0;
  }

  Future<void> _onCompleted() async {
    if (repeatNotifier.value == RepeatMode.one) {
      await player.seek(Duration.zero);
      await player.play();
      return;
    }
    final bool atEnd = shuffleNotifier.value
        ? _shufflePos + 1 >= _shuffleOrder.length
        : _index + 1 >= _queue.length;
    if (atEnd &&
        autoplayNotifier.value &&
        repeatNotifier.value != RepeatMode.all) {
      final bool extended = await _extendWithSimilar();
      if (extended) {
        await skipToNext();
        return;
      }
    }
    await skipToNext();
  }

  /// Keeps the music going by appending tracks from the same artist.
  Future<bool> _extendWithSimilar() async {
    if (_autoplayLoading) return false;
    final Track? seed = currentTrack;
    if (seed == null) return false;
    _autoplayLoading = true;
    try {
      final List<Track> found =
          await api.searchTracks(seed.artistName, limit: 10);
      final Set<int> known = _queue.map((Track t) => t.id).toSet();
      final List<Track> fresh = found
          .where((Track t) => !known.contains(t.id) && t.id != seed.id)
          .take(5)
          .toList();
      if (fresh.isEmpty) return false;
      _queue.addAll(fresh);
      queueNotifier.value = List<Track>.from(_queue);
      if (shuffleNotifier.value) _rebuildShuffle();
      return true;
    } catch (_) {
      return false;
    } finally {
      _autoplayLoading = false;
    }
  }

  @override
  Future<void> play() async {
    if (_queue.isEmpty || _resolving) return;
    if (_loadedId != currentTrack?.id ||
        player.processingState == ProcessingState.idle) {
      await _load(_index);
      return;
    }
    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero);
    }
    await player.play();
  }

  @override
  Future<void> pause() {
    if (_resolving) {
      _loadToken++;
      _resolving = false;
    }
    return player.pause();
  }

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> stop() async {
    _loadToken++;
    _resolving = false;
    _loadedId = null;
    await player.stop();
    await super.stop();
  }

  @override
  Future<void> skipToNext() async {
    if (_queue.isEmpty) return;
    if (shuffleNotifier.value) {
      if (_shufflePos + 1 < _shuffleOrder.length) {
        _shufflePos++;
        await _load(_shuffleOrder[_shufflePos]);
        return;
      }
      if (repeatNotifier.value == RepeatMode.all) {
        _rebuildShuffle();
        _shufflePos = 0;
        await _load(_shuffleOrder.first);
        return;
      }
      await player.pause();
      await player.seek(Duration.zero);
      return;
    }
    if (_index + 1 < _queue.length) {
      await _load(_index + 1);
      return;
    }
    if (repeatNotifier.value == RepeatMode.all) {
      await _load(0);
      return;
    }
    await player.pause();
    await player.seek(Duration.zero);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_queue.isEmpty) return;
    if (player.position > const Duration(seconds: 3)) {
      await player.seek(Duration.zero);
      return;
    }
    if (shuffleNotifier.value) {
      if (_shufflePos > 0) {
        _shufflePos--;
        await _load(_shuffleOrder[_shufflePos]);
        return;
      }
      await player.seek(Duration.zero);
      return;
    }
    if (_index > 0) {
      await _load(_index - 1);
      return;
    }
    await player.seek(Duration.zero);
  }

  Future<void> jumpTo(int index) async {
    if (index < 0 || index >= _queue.length) return;
    if (shuffleNotifier.value) {
      _shufflePos = _shuffleOrder.indexOf(index);
      if (_shufflePos < 0) _shufflePos = 0;
    }
    await _load(index);
  }

  Future<void> toggleShuffle() async {
    shuffleNotifier.value = !shuffleNotifier.value;
    if (shuffleNotifier.value) {
      _rebuildShuffle();
    }
  }

  Future<void> cycleRepeat() async {
    switch (repeatNotifier.value) {
      case RepeatMode.off:
        repeatNotifier.value = RepeatMode.all;
        break;
      case RepeatMode.all:
        repeatNotifier.value = RepeatMode.one;
        break;
      case RepeatMode.one:
        repeatNotifier.value = RepeatMode.off;
        break;
    }
  }

  Future<void> addToQueue(Track track) async {
    _queue.add(track);
    queueNotifier.value = List<Track>.from(_queue);
    if (shuffleNotifier.value) _rebuildShuffle();
  }

  Future<void> removeFromQueueAt(int index) async {
    if (index < 0 || index >= _queue.length) return;
    if (index == _index) {
      _queue.removeAt(index);
      queueNotifier.value = List<Track>.from(_queue);
      if (_queue.isEmpty) {
        await player.stop();
        _index = -1;
        trackNotifier.value = null;
        return;
      }
      final int next = index >= _queue.length ? _queue.length - 1 : index;
      _rebuildShuffle();
      await _load(next);
      return;
    }
    _queue.removeAt(index);
    if (index < _index) _index--;
    queueNotifier.value = List<Track>.from(_queue);
    if (shuffleNotifier.value) _rebuildShuffle();
  }
}
