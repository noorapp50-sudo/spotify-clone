import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cassette_ui/src/components.dart' as comps;
import 'package:cassette_ui/src/home.dart' as home;
import 'package:cassette_ui/src/library.dart' as lib;
import 'package:cassette_ui/src/player.dart' as player;
import 'package:cassette_ui/src/reels.dart' as reels;
import 'package:cassette_ui/src/search.dart' as search;
import 'package:cassette_ui/src/splash.dart' as splash;
import 'package:cassette_ui/src/wave2.dart' as w2;
import 'package:cassette_ui/src/wave3.dart' as w3;
import 'package:cassette_ui/src/wave4.dart' as w4;
import 'package:cassette_ui/src/wave5.dart' as w5;
import 'package:cassette_ui/src/wave6.dart' as w6;
import 'package:cassette_ui/src/identity.dart' as ident;
import 'package:cassette_ui/src/main.dart' as lab;

const Map<String, List<String>> _fonts = <String, List<String>>{
  'Lalezar': <String>['assets/fonts/Lalezar-Regular.ttf'],
  'PlexAr': <String>[
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ],
  'Ruqaa': <String>['assets/fonts/ArefRuqaa-Regular.ttf', 'assets/fonts/ArefRuqaa-Bold.ttf'],
  'Almarai': <String>[
    'assets/fonts/Almarai-Regular.ttf',
    'assets/fonts/Almarai-Bold.ttf',
    'assets/fonts/Almarai-ExtraBold.ttf',
  ],
  'Tajawal': <String>[
    'assets/fonts/Tajawal-Regular.ttf',
    'assets/fonts/Tajawal-Bold.ttf',
    'assets/fonts/Tajawal-ExtraBold.ttf',
  ],
  'Mono': <String>['assets/fonts/JetBrainsMono[wght].ttf'],
  'MaterialIcons': <String>['assets/fonts/MaterialIcons-Regular.otf'],
};

Future<void> _loadFonts() async {
  for (final MapEntry<String, List<String>> e in _fonts.entries) {
    final FontLoader loader = FontLoader(e.key);
    for (final String path in e.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}

Future<void> _shot(WidgetTester tester, Widget child, Size logical, String name) async {
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = Size(logical.width * 3, logical.height * 3);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(child: child));
  // let asset artwork decode for real before the frame is captured
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 50));
  await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('shots/$name.png'));
}

/// Capture at 2x: the screen still lays out at its phone size, but every glyph
/// is rasterised at double resolution so small Arabic can be read in review.
Future<void> _shot2x(WidgetTester tester, Widget child, Size logical, String name, {double k = 2.0}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(logical.width * k, logical.height * k);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    child: SizedBox(
      width: logical.width * k,
      height: logical.height * k,
      // OverflowBox so the screen really lays out at phone width inside the
      // 2x canvas, then Transform scales the painted result up.
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: logical.width,
        maxWidth: logical.width,
        minHeight: logical.height,
        maxHeight: logical.height,
        child: Transform.scale(
          scale: k,
          alignment: Alignment.topLeft,
          child: child,
        ),
      ),
    ),
  ));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 50));
  await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('shots/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  for (final ident.Identity id in ident.kIdentities) {
    testWidgets('sheet-${id.key}', (WidgetTester tester) async {
      await _shot(tester, comps.ComponentSheet(id), const Size(360, 820), 'sheet-${id.key}');
    });
  }

  testWidgets('d1-home', (WidgetTester tester) async {
    await _shot(tester, const lab.CassetteHome(), const Size(360, 800), 'd1-home');
  });

  testWidgets('d1-brand', (WidgetTester tester) async {
    await _shot(
      tester,
      lab.IdentitySheet(
        icon: const lab.D1Icon(),
        name: 'كاسيت',
        tagline: 'موسيقى الشارع المصرية: كاسيت وملصقات وأسفلت أسود بألوان فاقعة.',
        palette: <Color>[lab.kInk, lab.kFuchsia, lab.kAcid, lab.kSand, lab.kMuted],
        paletteNames: <String>['#0B0B0D', '#FF2E7E', '#D8FF4A', '#F2E7CF', '#8C8C97'],
        bg: lab.kInk,
        fg: lab.kSand,
        muted: lab.kMuted,
        display: 'Lalezar',
        bodyFont: 'PlexAr',
        displayLabel: 'Lalezar',
        bodyLabel: 'IBM Plex Sans Arabic',
      ),
      const Size(360, 300),
      'd1-brand',
    );
  });

  testWidgets('home-system', (WidgetTester tester) async {
    await _shot(tester, const home.CassetteHomeSystem(), const Size(360, 800), 'home-system');
  });

  testWidgets('home-full', (WidgetTester tester) async {
    await _shot(tester, const home.CassetteHomeSystem(screenHeight: 1150), const Size(360, 1150), 'home-full');
  });

  testWidgets('player-screen', (WidgetTester tester) async {
    await _shot(tester, const player.CassettePlayerScreen(), const Size(360, 800), 'player-screen');
  });

  testWidgets('player-full', (WidgetTester tester) async {
    await _shot(tester, const player.CassettePlayerScreen(screenHeight: 1000), const Size(360, 1000), 'player-full');
  });

  testWidgets('search-screen', (WidgetTester tester) async {
    await _shot(tester, const search.CassetteSearchScreen(), const Size(360, 800), 'search-screen');
  });

  testWidgets('search-full', (WidgetTester tester) async {
    await _shot(tester, const search.CassetteSearchScreen(screenHeight: 1020), const Size(360, 1020), 'search-full');
  });

  testWidgets('player-full-2x', (WidgetTester tester) async {
    await _shot2x(tester, const player.CassettePlayerScreen(screenHeight: 1000), const Size(360, 1000), 'player-full-2x');
  });

  testWidgets('home-full-2x', (WidgetTester tester) async {
    await _shot2x(tester, const home.CassetteHomeSystem(screenHeight: 1150), const Size(360, 1150), 'home-full-2x');
  });

  testWidgets('splash-2x', (WidgetTester tester) async {
    await _shot2x(tester, const splash.CassetteSplash(), const Size(360, 800), 'splash-2x');
  });

  for (final reels.ReelStyle st in reels.ReelStyle.values) {
    testWidgets('reel-${st.name}', (WidgetTester tester) async {
      await _shot2x(tester, reels.ReelFrame(style: st), const Size(360, 640), 'reel-${st.name}', k: 3.0);
    });
  }

  testWidgets('reel-maker-2x', (WidgetTester tester) async {
    await _shot2x(tester, const reels.CassetteReelMaker(screenHeight: 1000), const Size(360, 1000), 'reel-maker-2x');
  });

  testWidgets('search-empty-2x', (WidgetTester tester) async {
    await _shot2x(tester, const search.CassetteSearchEmptyScreen(screenHeight: 850), const Size(360, 850), 'search-empty-2x');
  });

  testWidgets('library-2x', (WidgetTester tester) async {
    await _shot2x(tester, const lib.CassetteLibraryScreen(screenHeight: 960), const Size(360, 960), 'library-2x');
  });

  testWidgets('search-full-2x', (WidgetTester tester) async {
    await _shot2x(tester, const search.CassetteSearchScreen(screenHeight: 730), const Size(360, 730), 'search-full-2x');
  });

  testWidgets('playlist-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w2.CassettePlaylistScreen(screenHeight: 790), const Size(360, 790), 'playlist-2x');
  });

  testWidgets('artist-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w2.CassetteArtistScreen(screenHeight: 900), const Size(360, 900), 'artist-2x');
  });

  testWidgets('queue-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w2.CassetteQueueScreen(screenHeight: 640), const Size(360, 640), 'queue-2x');
  });

  testWidgets('downloads-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w2.CassetteDownloadsScreen(screenHeight: 660), const Size(360, 660), 'downloads-2x');
  });

  testWidgets('karaoke-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w3.CassetteKaraokeScreen(screenHeight: 620), const Size(360, 620), 'karaoke-2x');
  });

  testWidgets('ask-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w3.CassetteAskScreen(screenHeight: 522), const Size(360, 522), 'ask-2x');
  });

  testWidgets('guess-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w3.CassetteGuessScreen(screenHeight: 452), const Size(360, 452), 'guess-2x');
  });

  testWidgets('together-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w3.CassetteTogetherScreen(screenHeight: 418), const Size(360, 418), 'together-2x');
  });

  testWidgets('share-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w3.CassetteShareCardScreen(screenHeight: 462), const Size(360, 462), 'share-2x');
  });

  testWidgets('sleep-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w3.CassetteSleepSheet(screenHeight: 322), const Size(360, 322), 'sleep-2x');
  });

  testWidgets('welcome-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w4.CassetteWelcomeScreen(screenHeight: 550), const Size(360, 550), 'welcome-2x');
  });

  testWidgets('taste-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w4.CassetteTasteScreen(screenHeight: 460), const Size(360, 460), 'taste-2x');
  });

  testWidgets('empty-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w4.CassetteEmptyLibraryScreen(screenHeight: 470), const Size(360, 470), 'empty-2x');
  });

  testWidgets('offline-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w4.CassetteOfflineScreen(screenHeight: 372), const Size(360, 372), 'offline-2x');
  });

  testWidgets('stats-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w5.CassetteStatsScreen(screenHeight: 430), const Size(360, 430), 'stats-2x');
  });

  testWidgets('ringtone-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w5.CassetteRingtoneScreen(screenHeight: 372), const Size(360, 372), 'ringtone-2x');
  });

  testWidgets('fromimage-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w5.CassetteFromImageScreen(screenHeight: 468), const Size(360, 468), 'fromimage-2x');
  });

  testWidgets('memories-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w5.CassetteMemoriesScreen(screenHeight: 322), const Size(360, 322), 'memories-2x');
  });

  testWidgets('budget-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w5.CassetteBudgetScreen(screenHeight: 376), const Size(360, 376), 'budget-2x');
  });

  testWidgets('dupes-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w6.CassetteDuplicatesScreen(screenHeight: 492), const Size(360, 492), 'dupes-2x');
  });

  testWidgets('explicit-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w6.CassetteExplicitScreen(screenHeight: 316), const Size(360, 316), 'explicit-2x');
  });

  testWidgets('weekly-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w6.CassetteWeeklyScreen(screenHeight: 470), const Size(360, 470), 'weekly-2x');
  });

  testWidgets('timeofday-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w6.CassetteTimeOfDayScreen(screenHeight: 356), const Size(360, 356), 'timeofday-2x');
  });

  testWidgets('voice-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w6.CassetteVoiceScreen(screenHeight: 388), const Size(360, 388), 'voice-2x');
  });

  testWidgets('settings-2x', (WidgetTester tester) async {
    await _shot2x(tester, const w2.CassetteSettingsScreen(screenHeight: 880), const Size(360, 880), 'settings-2x');
  });
}
