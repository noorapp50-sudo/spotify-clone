// Renders the design pack's own screens at exactly the phone's frame size
// (360×800 logical, 2× = 720×1600 px) so each one can sit beside the app's
// own screenshot of the same screen.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cassette_ui/src/home.dart' as home;
import 'package:cassette_ui/src/library.dart' as lib;
import 'package:cassette_ui/src/player.dart' as player;
import 'package:cassette_ui/src/search.dart' as search;

const Map<String, List<String>> _fonts = <String, List<String>>{
  'Lalezar': <String>['assets/fonts/Lalezar-Regular.ttf'],
  'PlexAr': <String>[
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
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

Future<void> _shot2x(WidgetTester tester, Widget child, String name) async {
  const Size logical = Size(360, 800);
  const double k = 2.0;
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(logical.width * k, logical.height * k);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RepaintBoundary(
    child: SizedBox(
      width: logical.width * k,
      height: logical.height * k,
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
  await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 800)));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 50));
  await expectLater(
      find.byType(RepaintBoundary).first, matchesGoldenFile('shots/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('cmp-home', (WidgetTester tester) async {
    await _shot2x(tester, const home.CassetteHomeSystem(screenHeight: 800), 'cmp-home');
  });

  testWidgets('cmp-player', (WidgetTester tester) async {
    await _shot2x(tester, const player.CassettePlayerScreen(screenHeight: 800), 'cmp-player');
  });

  testWidgets('cmp-search', (WidgetTester tester) async {
    await _shot2x(tester, const search.CassetteSearchScreen(screenHeight: 800), 'cmp-search');
  });

  testWidgets('cmp-library', (WidgetTester tester) async {
    await _shot2x(tester, const lib.CassetteLibraryScreen(screenHeight: 800), 'cmp-library');
  });
}
