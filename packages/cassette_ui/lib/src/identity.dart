import 'package:flutter/material.dart';

/// The identity contract. Every direction is an instance of this and nothing
/// else: one set of widgets reads it, so choosing a direction is choosing a
/// theme, not a rewrite.
class Identity {
  const Identity({
    required this.key,
    required this.name,
    required this.bg,
    required this.bgAlt,
    required this.surface,
    required this.surfaceAlt,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentAlt,
    required this.positive,
    required this.onAccent,
    required this.displayFont,
    required this.bodyFont,
    required this.monoFont,
    required this.displayWeight,
    required this.radiusCard,
    required this.radiusSmall,
    required this.borderWidth,
    required this.outlineOnly,
    required this.hardShadow,
    required this.shadowOffset,
    required this.grain,
  });

  final String key;
  final String name;
  final Color bg;
  final Color bgAlt;
  final Color surface;
  final Color surfaceAlt;
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentAlt;
  final Color positive;
  final Color onAccent;
  final String displayFont;
  final String bodyFont;
  final String monoFont;
  final FontWeight displayWeight;
  final double radiusCard;
  final double radiusSmall;
  final double borderWidth;
  final bool outlineOnly;
  final bool hardShadow;
  final Offset shadowOffset;
  final bool grain;

  // ------------------------------------------------------------------ type
  TextStyle display(double size, {Color? color, double height = 1.15, double spacing = 0}) =>
      TextStyle(
          fontFamily: displayFont,
          fontSize: size,
          color: color ?? text,
          fontWeight: displayWeight,
          height: height,
          letterSpacing: spacing);

  TextStyle body(double size,
          {Color? color,
          FontWeight weight = FontWeight.w400,
          double height = 1.3,
          double spacing = 0}) =>
      TextStyle(
          fontFamily: bodyFont,
          fontSize: size,
          color: color ?? text,
          fontWeight: weight,
          height: height,
          letterSpacing: spacing);

  /// The mono face has no Arabic and no Arabic-Indic digits, so anything that
  /// mixes words with numbers uses this instead of [mono].
  TextStyle label(double size,
          {Color? color, FontWeight weight = FontWeight.w600, double height = 1.2}) =>
      TextStyle(
          fontFamily: bodyFont,
          fontSize: size,
          color: color ?? muted,
          fontWeight: weight,
          height: height,
          letterSpacing: 0);

  TextStyle mono(double size, {Color? color, FontWeight weight = FontWeight.w500}) =>
      TextStyle(
          fontFamily: monoFont,
          // JetBrains Mono has no Arabic-Indic glyphs: digits fall back to the
          // body face so ٠-٩ always render, while Latin islands stay mono.
          fontFamilyFallback: <String>[bodyFont],
          fontSize: size,
          color: color ?? muted,
          fontWeight: weight,
          letterSpacing: -0.2);

  // ------------------------------------------------------------- surfaces
  BoxDecoration card({Color? fill, double? radius, bool shadow = true}) {
    final Color base = fill ?? (outlineOnly ? Colors.transparent : surface);
    return BoxDecoration(
      color: base,
      borderRadius: BorderRadius.circular(radius ?? radiusCard),
      border: Border.all(color: line, width: borderWidth),
      boxShadow: <BoxShadow>[
        if (hardShadow && shadow)
          BoxShadow(color: shadowOffset == Offset.zero ? line : line, offset: shadowOffset, blurRadius: 0)
        else if (!outlineOnly && shadow)
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), offset: const Offset(0, 6), blurRadius: 16),
      ],
    );
  }

  BoxDecoration pill({Color? fill}) => BoxDecoration(
        color: fill ?? Colors.transparent,
        borderRadius: BorderRadius.circular(radiusSmall + 4),
        border: Border.all(color: fill ?? line, width: borderWidth),
      );
}

/// «كاسيت» — asphalt, tape fuchsia, acid lime, poster type.
const Identity kCassette = Identity(
  key: 'cassette',
  name: 'كاسيت',
  bg: Color(0xFF0B0B0D),
  bgAlt: Color(0xFF0E0E11),
  surface: Color(0xFF141418),
  surfaceAlt: Color(0xFF1B1B21),
  line: Color(0xFF26262E),
  text: Color(0xFFF2E7CF),
  muted: Color(0xFF8C8C97),
  accent: Color(0xFFFF2E7E),
  accentAlt: Color(0xFFD8FF4A),
  positive: Color(0xFFD8FF4A),
  onAccent: Colors.white,
  displayFont: 'Lalezar',
  bodyFont: 'PlexAr',
  monoFont: 'Mono',
  displayWeight: FontWeight.w400,
  radiusCard: 14,
  radiusSmall: 8,
  borderWidth: 1,
  outlineOnly: false,
  hardShadow: false,
  shadowOffset: Offset.zero,
  grain: true,
);

/// «طرب» — midnight, gold hairlines, ivory, calligraphy.
const Identity kTarab = Identity(
  key: 'tarab',
  name: 'طرب',
  bg: Color(0xFF070A12),
  bgAlt: Color(0xFF0E1424),
  surface: Color(0xFF0E1424),
  surfaceAlt: Color(0xFF131B30),
  line: Color(0x55C9A24A),
  text: Color(0xFFF5EFE2),
  muted: Color(0xFF8A93A6),
  accent: Color(0xFFC9A24A),
  accentAlt: Color(0xFFC9A24A),
  positive: Color(0xFFC9A24A),
  onAccent: Color(0xFF070A12),
  displayFont: 'Ruqaa',
  bodyFont: 'Almarai',
  monoFont: 'Mono',
  displayWeight: FontWeight.w700,
  radiusCard: 3,
  radiusSmall: 2,
  borderWidth: 1,
  outlineOnly: true,
  hardShadow: false,
  shadowOffset: Offset.zero,
  grain: false,
);

/// «نبض» — paper, ink, one electric blue, instrument blocks.
const Identity kNabd = Identity(
  key: 'nabd',
  name: 'نبض',
  bg: Color(0xFFF3F1EA),
  bgAlt: Color(0xFFE9E6DC),
  surface: Color(0xFFF3F1EA),
  surfaceAlt: Color(0xFFE9E6DC),
  line: Color(0xFF111214),
  text: Color(0xFF111214),
  muted: Color(0xFF7E8085),
  accent: Color(0xFF2B4EFF),
  accentAlt: Color(0xFF00B87A),
  positive: Color(0xFF00B87A),
  onAccent: Color(0xFFF3F1EA),
  displayFont: 'Tajawal',
  bodyFont: 'Tajawal',
  monoFont: 'Mono',
  displayWeight: FontWeight.w800,
  radiusCard: 12,
  radiusSmall: 8,
  borderWidth: 1.4,
  outlineOnly: false,
  hardShadow: true,
  shadowOffset: Offset(3, 3),
  grain: false,
);

const List<Identity> kIdentities = <Identity>[kCassette, kTarab, kNabd];

/// Arabic-Indic digits, everywhere: no screen may print a Latin numeral.
String arabicDigits(Object? v) {
  const String latin = '0123456789';
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  final String raw = v?.toString() ?? '';
  final StringBuffer out = StringBuffer();
  for (final String ch in raw.split('')) {
    final int i = latin.indexOf(ch);
    out.write(i < 0 ? ch : arabic[i]);
  }
  return out.toString();
}
