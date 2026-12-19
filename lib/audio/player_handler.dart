import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';

import '../data/soundcloud_api.dart';
import '../models.dart';
import 'embed_player.dart';

enum RepeatMode { off, all, one }

/// Playback engine. Owns the queue and the hidden YouTube embed, and publishes
/// what the system notification and the lock screen need.
class AppAudioHandler extends BaseAudioHandler with SeekHandler {
  AppAudioHandler({required this.api}) {
    embed.onEnded = _onCompleted;
    embed.onFailed = _onUnavailable;
    embed.changes.listen((_) => _publish());
  }

  final SoundCloudApi api;
  int? _loadedId;
  final EmbedPlayer embed = EmbedPlayer();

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

  int _autoSkips = 0;

  /// The embed could not play this track here (region, rights, a dead video).
  /// Try the next one once; after that tell the person plainly.
  Future<void> _onUnavailable() async {
    if (_autoSkips < 1 && _index + 1 < _queue.length) {
      _autoSkips++;
      await _load(_index + 1);
      return;
    }
    errorNotifier.value = EmbedPlayer.unavailable;
    await embed.pause();
  }

  void _publish() {
    playbackState.add(PlaybackState(
      controls: <MediaControl>[
        MediaControl.skipToPrevious,
        embed.playing.value ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const <MediaAction>{MediaAction.seek},
      androidCompactActionIndices: const <int>[0, 1, 2],
      processingState: AudioProcessingState.ready,
      playing: embed.playing.value,
      updatePosition: embed.position.value,
      bufferedPosition: embed.position.value,
      speed: 1.0,
      queueIndex: _index < 0 ? 0 : _index,
    ));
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
      final String? videoId = track.videoId;
      if (videoId == null || videoId.isEmpty) {
        throw ApiException('الأغنية دي مش مربوطة بفيديو على يوتيوب.');
      }
      await embed.load(videoId);
      if (token != _loadToken) return;
      _loadedId = track.id;
      _resolving = false;
      await embed.play();
      _publish();
    } catch (error) {
      if (token != _loadToken) return;
      _resolving = false;
      errorNotifier.value = error is ApiException
          ? error.message
          : 'مش قادر أشغّل الأغنية دي دلوقتي.';
      await embed.pause();
    }
  }

  void _rebuildShuffle() {
    _shuffleOrder = List<int>.generate(_queue.length, (int i) => i)..shuffle();
    _shufflePos = _shuffleOrder.indexOf(_index);
    if (_shufflePos < 0) _shufflePos = 0;
  }

  Future<void> _onCompleted() async {
    if (repeatNotifier.value == RepeatMode.one) {
      await embed.seek(Duration.zero);
      await embed.play();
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
    if (_loadedId != currentTrack?.id) {
      await _load(_index);
      return;
    }
    await embed.play();
    _publish();
  }

  @override
  Future<void> pause() {
    if (_resolving) {
      _loadToken++;
      _resolving = false;
    }
    return embed.pause();
  }

  @override
  Future<void> seek(Duration position) => embed.seek(position);

  @override
  Future<void> stop() async {
    _loadToken++;
    _resolving = false;
    _loadedId = null;
    await embed.stop();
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
      await embed.pause();
      await embed.seek(Duration.zero);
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
    await embed.pause();
    await embed.seek(Duration.zero);
  }

  @override
  Future<void> skipToPrevious() async {
    if (_queue.isEmpty) return;
    if (embed.position.value > const Duration(seconds: 3)) {
      await embed.seek(Duration.zero);
      return;
    }
    if (shuffleNotifier.value) {
      if (_shufflePos > 0) {
        _shufflePos--;
        await _load(_shuffleOrder[_shufflePos]);
        return;
      }
      await embed.seek(Duration.zero);
      return;
    }
    if (_index > 0) {
      await _load(_index - 1);
      return;
    }
    await embed.seek(Duration.zero);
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
        await embed.stop();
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
