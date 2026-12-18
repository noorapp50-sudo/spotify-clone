import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

/// The app's palette, read from the «كاسيت» identity rather than written here.
/// Every screen still asks for the same names, so the whole app changes colour
/// and typeface in one place.
class AppColors {
  static const Identity _id = kCassette;

  static const Color bg = Color(0xFF0B0B0D);
  static const Color bgDeep = Color(0xFF000000);
  static const Color surface = Color(0xFF141417);
  static const Color surfaceHigh = Color(0xFF1B1B20);
  static const Color accent = Color(0xFFFF2E7E);
  static const Color accentAlt = Color(0xFFD8FF4A);
  static const Color text = Color(0xFFF2E7CF);
  static const Color muted = Color(0xFF8C8A85);
  static const Color faint = Color(0xFF5F5E5A);
  static const Color divider = Color(0xFF2A2A30);
  static const Color nav = Color(0xFF08080A);
  static const Color danger = Color(0xFFE91429);
  static const Color likedGradientStart = Color(0xFFFF2E7E);
  static const Color likedGradientEnd = Color(0xFFD8FF4A);

  /// Kept so nothing that reads the identity directly has to import the package.
  static Identity get id => _id;
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;
}

/// The typeface families the identity ships. A screen asks for one of these
/// names, never for a font file.
class AppFonts {
  static const String display = 'Lalezar';
  static const String body = 'PlexAr';
  static const String mono = 'Mono';
}

/// Named text styles, so a screen never writes a TextStyle of its own.
class AppType {
  static const TextStyle display = TextStyle(
      fontFamily: AppFonts.display, fontSize: 30, height: 1.1, color: AppColors.text);
  static const TextStyle title = TextStyle(
      fontFamily: AppFonts.display, fontSize: 22, height: 1.15, color: AppColors.text);
  static const TextStyle section = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: AppColors.text);
  static const TextStyle body = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.35,
      color: AppColors.text);
  static const TextStyle bodyStrong = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.35,
      color: AppColors.text);
  static const TextStyle caption = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.3,
      color: AppColors.muted);
  static const TextStyle overline = TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: AppColors.muted);
  static const TextStyle mono = TextStyle(
      fontFamily: AppFonts.mono,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: AppColors.text);
}

ThemeData buildAppTheme() {
  const Identity id = kCassette;
  final ThemeData base = ThemeData.dark(useMaterial3: false);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    canvasColor: AppColors.bg,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.accent,
      secondary: AppColors.accentAlt,
      surface: AppColors.surface,
      onPrimary: AppColors.bgDeep,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: AppColors.text,
      titleTextStyle: id.display(20),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(id.radiusCard)),
      ),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: AppColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: id.display(18),
      contentTextStyle: TextStyle(fontFamily: AppFonts.body, fontSize: 14, color: AppColors.muted),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 3,
      activeTrackColor: AppColors.accent,
      inactiveTrackColor: AppColors.divider,
      thumbColor: AppColors.accent,
      overlayColor: Colors.transparent,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: TextStyle(fontFamily: AppFonts.body, color: AppColors.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(id.radiusSmall)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.accent),
    textTheme: base.textTheme.apply(
      fontFamily: AppFonts.body,
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
  );
}
