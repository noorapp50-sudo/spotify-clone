// ignore_for_file: avoid_print
// The playback engine: the official YouTube embed, running in a hidden web
// view, driven over the IFrame API. Our screens are the only thing a person
// sees; the sound and the position come from the player inside this page.
//
// The page is loaded with a real origin (baseUrl) on purpose: a top level
// navigation straight to /embed is rejected by YouTube with player error 153.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class EmbedPlayer {
  final ValueNotifier<bool> playing = ValueNotifier<bool>(false);
  final ValueNotifier<Duration> position =
      ValueNotifier<Duration>(Duration.zero);
  final ValueNotifier<Duration> duration =
      ValueNotifier<Duration>(Duration.zero);
  final ValueNotifier<bool> ready = ValueNotifier<bool>(false);
  final ValueNotifier<String?> failure = ValueNotifier<String?>(null);

  /// Fires whenever the transport state or the position changes.
  final StreamController<void> _changes = StreamController<void>.broadcast();
  Stream<void> get changes => _changes.stream;

  InAppWebViewController? _web;
  String? _videoId;
  bool _wantPlaying = false;

  bool get attached => _web != null;

  void attach(InAppWebViewController controller) {
    _web = controller;
    controller.addJavaScriptHandler(
      handlerName: 'yt',
      callback: (List<dynamic> args) {
        _onMessage(args.isNotEmpty ? '${args.first}' : '');
        return null;
      },
    );
    final String? pending = _videoId;
    if (pending != null) {
      unawaited(_render(pending));
    }
  }

  /// Loads a video and starts it. Safe to call before the view exists.
  Future<void> load(String videoId) async {
    _videoId = videoId;
    _wantPlaying = true;
    playing.value = false;
    position.value = Duration.zero;
    duration.value = Duration.zero;
    ready.value = false;
    failure.value = null;
    if (_web != null) {
      await _render(videoId);
    }
  }

  Future<void> _render(String videoId) async {
    try {
      await _web?.loadData(
        data: _page(videoId),
        mimeType: 'text/html',
        encoding: 'utf-8',
        baseUrl: WebUri('https://cassette.app/'),
      );
    } catch (error) {
      failure.value = 'مش قادر أشغّل الأغنية دي دلوقتي.';
    }
  }

  Future<void> play() async {
    _wantPlaying = true;
    await _js('cPlay()');
  }

  Future<void> pause() async {
    _wantPlaying = false;
    await _js('cPause()');
    playing.value = false;
    _bump();
  }

  Future<void> seek(Duration to) async {
    final double seconds = to.inMilliseconds / 1000.0;
    await _js('cSeek($seconds)');
    position.value = to;
    _bump();
  }

  Future<void> stop() async {
    _wantPlaying = false;
    await _js('cStop()');
    playing.value = false;
    position.value = Duration.zero;
    _bump();
  }

  Future<void> _js(String code) async {
    final InAppWebViewController? web = _web;
    if (web == null) return;
    try {
      await web.evaluateJavascript(source: code);
    } catch (_) {
      return;
    }
  }

  void _onMessage(String raw) {
    Map<String, dynamic> data;
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      data = Map<String, dynamic>.from(decoded);
    } catch (_) {
      return;
    }
    final String event = (data['e'] as String?) ?? '';
    if (event == 'state') {
      final int state = (data['v'] as num?)?.toInt() ?? -1;
      if (state == 1) {
        playing.value = true;
      } else if (state == 2 || state == 0) {
        playing.value = false;
      }
      if (state == 0) {
        _ended?.call();
      }
      _bump();
      return;
    }
    if (event == 'time') {
      final num t = (data['t'] as num?) ?? 0;
      final num d = (data['d'] as num?) ?? 0;
      if (d > 0 && duration.value.inMilliseconds != (d * 1000).round()) {
        duration.value = Duration(milliseconds: (d * 1000).round());
      }
      final Duration next = Duration(milliseconds: (t * 1000).round());
      if ((next - position.value).abs() > const Duration(milliseconds: 250)) {
        position.value = next;
        _bump();
      }
      return;
    }
    if (event == 'ready') {
      ready.value = true;
      if (_wantPlaying) {
        _js('cPlay()');
      }
      _bump();
      return;
    }
    if (event == 'error') {
      failure.value = 'مش قادر أشغّل الأغنية دي دلوقتي.';
      playing.value = false;
      _bump();
    }
  }

  void _bump() {
    if (!_changes.isClosed) _changes.add(null);
  }

  /// Called when the video reaches its end.
  void Function()? _ended;
  set onEnded(void Function()? callback) => _ended = callback;

  String _page(String videoId) {
    return '''
<!doctype html><html><head>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>html,body{margin:0;background:#000;height:100%;overflow:hidden}
#p{width:1px;height:1px}</style>
</head><body>
<div id="p"></div>
<script src="https://www.youtube.com/iframe_api"></script>
<script>
var player = null;
function send(o){ try { window.flutter_inappwebview.callHandler('yt', JSON.stringify(o)); } catch (e) {} }
function onYouTubeIframeAPIReady() {
  player = new YT.Player('p', {
    height: '1', width: '1', videoId: '$videoId',
    playerVars: {autoplay: 1, playsinline: 1, controls: 0, rel: 0, origin: 'https://cassette.app'},
    events: {
      onReady: function () { send({e: 'ready'}); },
      onStateChange: function (ev) { send({e: 'state', v: ev.data}); },
      onError: function (ev) { send({e: 'error', v: ev.data}); }
    }
  });
}
function cPlay(){ if (player && player.playVideo) player.playVideo(); }
function cPause(){ if (player && player.pauseVideo) player.pauseVideo(); }
function cStop(){ if (player && player.stopVideo) player.stopVideo(); }
function cSeek(s){ if (player && player.seekTo) player.seekTo(s, true); }
setInterval(function () {
  if (!player || !player.getCurrentTime) return;
  send({e: 'time', t: player.getCurrentTime(), d: player.getDuration()});
}, 500);
</script>
</body></html>
''';
  }
}
