import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../audio/embed_player.dart';

/// Holds the hidden web view that plays the official YouTube embed. It lives
/// at the root of the app so the sound keeps going while the person moves
/// between screens.
class EmbedHost extends StatelessWidget {
  const EmbedHost({super.key, required this.player});

  final EmbedPlayer player;

  @override
  Widget build(BuildContext context) {
    // Build-time switch for the test rig: 1x1 hidden in the real app, a small
    // visible box when we need to see what the embed itself is showing.
    const bool show = bool.fromEnvironment('EMBED_VISIBLE');
    return SizedBox(
      width: show ? 240 : 1,
      height: show ? 135 : 1,
      child: Opacity(
        opacity: 0.0,
        child: InAppWebView(
          initialSettings: InAppWebViewSettings(
            mediaPlaybackRequiresUserGesture: false,
            allowsInlineMediaPlayback: true,
            javaScriptEnabled: true,
            useHybridComposition: true,
          ),
          onWebViewCreated: (InAppWebViewController controller) {
            player.attach(controller);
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
          onConsoleMessage: (InAppWebViewController controller,
              ConsoleMessage message) {
            // ignore: avoid_print
            print('[embed] console: ${message.message}');
          },
        ),
      ),
    );
  }
}
