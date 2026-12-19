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
    // EMBED_VISIBLE=true in the test build puts the player on screen so its own
    // state can be seen in a screenshot. The shipping build leaves it behind
    // the screens, covered.
    const bool show = bool.fromEnvironment('EMBED_VISIBLE');
    final Widget web = InAppWebView(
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
      onConsoleMessage:
          (InAppWebViewController controller, ConsoleMessage message) {
        // ignore: avoid_print
        print('[embed] console: ${message.message}');
      },
    );
    if (!show) return web;
    return Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 260, height: 146, child: web),
    );
  }
}
