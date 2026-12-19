// ignore_for_file: avoid_print
// The playback engine: the official YouTube embed, running in a hidden web
// view, driven with the iframe's own postMessage commands. Our screens are the
// only thing a person sees; the sound and the position come from the player
// inside this page.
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

  /// The player screen went away; the view is gone with it.
  void detach() {
    _web = null;
    _wantPlaying = false;
    playing.value = false;
    _bump();
  }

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
      print('[embed] loaded $videoId');
      unawaited(_watchStart());
    } catch (error) {
      print('[embed] load failed: $error');
      failure.value = unavailable;
    }
  }

  /// A track that cannot play on this network shows a blank player and no
  /// sound. The player can take a while on a cold start, so give it twenty
  /// seconds before saying so.
  Future<void> _watchStart() async {
    await Future<void>.delayed(const Duration(seconds: 20));
    if (_web == null || !_wantPlaying || playing.value) return;
    if (failure.value != null) return;
    print('[embed] no sound after 20s for $_videoId');
    failure.value = unavailable;
    playing.value = false;
    _bump();
    _failed?.call();
  }

  static const String unavailable = 'الأغنية مش متاحة على الشبكة دي';

  void Function()? _failed;
  set onFailed(void Function()? callback) => _failed = callback;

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
      final Object? out = await web.evaluateJavascript(source: code);
      if (code.startsWith('cPlay')) print('[embed] js $code -> $out');
    } catch (error) {
      print('[embed] js failed: $error');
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
    print('[embed] msg $event $raw');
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
      failure.value = unavailable;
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
    final String src = 'https://www.youtube.com/embed/$videoId'
        '?autoplay=1&playsinline=1&rel=0&modestbranding=1&enablejsapi=1'
        '&origin=https%3A%2F%2Fcassette.app';
    return '''
<!doctype html><html><head>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>html,body{margin:0;background:#000;height:100%;overflow:hidden}
iframe{border:0;width:100%;height:100%}</style>
</head><body>
<iframe id="f" src="$src" allow="autoplay; encrypted-media" allowfullscreen></iframe>
<script>
var f = document.getElementById('f');
function send(o){ try { window.flutter_inappwebview.callHandler('yt', JSON.stringify(o)); } catch (e) {} }
function post(o){ try { f.contentWindow.postMessage(JSON.stringify(o), '*'); } catch (e) {} }
function cPlay(){ post({event:'command', func:'playVideo', args:''}); }
function cPause(){ post({event:'command', func:'pauseVideo', args:''}); }
function cStop(){ post({event:'command', func:'stopVideo', args:''}); }
function cSeek(s){ post({event:'command', func:'seekTo', args:[s, true]}); }
send({e:'log', m:'script ready'});
var seen = {};
window.addEventListener('message', function (e) {
  var d;
  try { d = JSON.parse(e.data); } catch (err) { return; }
  if (d.event && !seen[d.event]) { seen[d.event] = 1; console.log('yt event ' + d.event); }
  if (d.event === 'onReady') { send({e:'ready'}); }
  if (d.event === 'onStateChange') { send({e:'state', v: d.info}); }
  if (d.event === 'infoDelivery' && d.info) {
    if (d.info.currentTime !== undefined) { send({e:'time', t: d.info.currentTime, d: d.info.duration || 0}); }
    if (d.info.playerState !== undefined) {
      send({e:'state', v: d.info.playerState});
    }
  }
});
setTimeout(function () { post({event:'listening', id: 1}); }, 2000);
</script>
</body></html>
''';
  }
}
