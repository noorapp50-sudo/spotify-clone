import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../audio/embed_player.dart';

/// The official YouTube player, on screen in place of the cover art. YouTube
/// only plays when the player is really visible, so this is the one place the
/// embed lives; the controls under it drive it over JavaScript.
class EmbedSurface extends StatefulWidget {
  const EmbedSurface({super.key, required this.player});

  final EmbedPlayer player;

  @override
  State<EmbedSurface> createState() => _EmbedSurfaceState();
}

class _EmbedSurfaceState extends State<EmbedSurface> {
  @override
  void dispose() {
    widget.player.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: InAppWebView(
        initialSettings: InAppWebViewSettings(
          mediaPlaybackRequiresUserGesture: false,
          allowsInlineMediaPlayback: true,
          javaScriptEnabled: true,
          useHybridComposition: true,
        ),
        onWebViewCreated: (InAppWebViewController controller) {
          widget.player.attach(controller);
        },
        onLoadStop: (InAppWebViewController controller, WebUri? url) {
          // ignore: avoid_print
          print('[embed] page loaded: $url');
        },
        onReceivedError: (InAppWebViewController controller,
            WebResourceRequest request, WebResourceError error) {
          // ignore: avoid_print
          print('[embed] resource error: ${error.description} ${request.url}');
        },
        onConsoleMessage:
            (InAppWebViewController controller, ConsoleMessage message) {
          // ignore: avoid_print
          print('[embed] console: ${message.message}');
        },
      ),
    );
  }
}
