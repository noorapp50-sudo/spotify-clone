import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';

import 'app_scope.dart';
import 'audio/player_controller.dart';
import 'audio/player_handler.dart';
import 'data/library_store.dart';
import 'data/soundcloud_api.dart';
import 'data/soundcloud_catalogue.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';
import 'ui/embed_host.dart';

/// The handler owns the hidden embed; the widget tree needs it for the host.
late final AppAudioHandler audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SoundCloudApi api = SoundCloudApi();
  final SoundCloudCatalogue catalogue = SoundCloudCatalogue();
  final LibraryStore library = LibraryStore();
  await library.load();

  final AppAudioHandler handler = await AudioService.init<AppAudioHandler>(
    builder: () => AppAudioHandler(api: api),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.seif.spotifyclone.channel',
      androidNotificationChannelName: 'Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );

  audioHandler = handler;
  final PlayerController player = PlayerController(handler);
  handler.autoplayNotifier.value = library.autoplay;
  library.addListener(() => handler.autoplayNotifier.value = library.autoplay);

  runApp(SpotifyCloneApp(
      api: api, catalogue: catalogue, library: library, player: player));
}

class SpotifyCloneApp extends StatelessWidget {
  const SpotifyCloneApp({
    super.key,
    required this.api,
    required this.catalogue,
    required this.library,
    required this.player,
  });

  final SoundCloudApi api;
  final SoundCloudCatalogue catalogue;
  final LibraryStore library;
  final PlayerController player;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: api,
      catalogue: catalogue,
      library: library,
      player: player,
      child: MaterialApp(
        title: 'كاسيت',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        // The catalogue and the person using it are Arabic-first, so the whole
        // layout runs right to left: rows mirror, the overflow menu sits on the
        // leading edge, and the transport reads right to left.
        // The hidden player rides above every screen so the sound survives
        // navigation.
        builder: (BuildContext context, Widget? child) => Directionality(
          textDirection: TextDirection.rtl,
          child: Stack(
            children: <Widget>[
              // Behind every screen and covered by it: the web view needs a
              // real size on screen to be allowed to play sound.
              Positioned.fill(
                child: IgnorePointer(
                  child: EmbedHost(player: audioHandler.embed),
                ),
              ),
              if (child != null) child,
            ],
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
