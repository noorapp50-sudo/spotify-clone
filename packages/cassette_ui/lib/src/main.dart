import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'identity.dart';

// ---------------------------------------------------------------------------
// Palette — direction 1: «كاسيت» (street cassette / mahraganat poster)
// ---------------------------------------------------------------------------
const Color kInk = Color(0xFF0B0B0D);
const Color kSurface = Color(0xFF141418);
const Color kSurface2 = Color(0xFF1B1B21);
const Color kLine = Color(0xFF26262E);
const Color kFuchsia = Color(0xFFFF2E7E);
const Color kAcid = Color(0xFFD8FF4A);
const Color kSand = Color(0xFFF2E7CF);
const Color kMuted = Color(0xFF8C8C97);

// ---------------------------------------------------------------------------
// Catalogue — real titles, artists and durations (iTunes catalogue, EG store)
// ---------------------------------------------------------------------------
class Song {
  const Song(this.title, this.artist, this.cover, this.dur, this.mb,
      {this.oneVersion = false});
  final String title;
  final String artist;
  final String cover;
  final String dur;
  final String mb;
  final bool oneVersion;
}

const String cHamo1 = 'assets/covers/hamo1.jpg';
const String cHamo2 = 'assets/covers/hamo2.jpg';
const String cHamo3 = 'assets/covers/hamo3.jpg';
const String cHamo4 = 'assets/covers/hamo4.jpg';
const String cAmr = 'assets/covers/amrdiab.jpg';
const String cTamer = 'assets/covers/tamer.jpg';
const String cQueen = 'assets/covers/queen.jpg';
const String cWeeknd = 'assets/covers/weeknd.jpg';

const List<Song> kSongs = <Song>[
  Song('عيال جديدة لانج', 'حمو المرشدي', cHamo2, '٣:١٧', '٣.٩'),
  Song('تملي معاك', 'عمرو دياب', cAmr, '٤:٢٩', '٥.٤', oneVersion: true),
  Song('يا بنت الإيه', 'تامر حسني', cTamer, '٤:١١', '٥.٠'),
  Song('الولا حمو جه', 'حمو المرشدي', cHamo3, '٣:٤٣', '٤.٥'),
  Song('Bohemian Rhapsody', 'Queen', cQueen, '٥:٥٥', '٧.١'),
  Song('Call Out My Name', 'The Weeknd', cWeeknd, '٣:٤٨', '٤.٦'),
];

// ---------------------------------------------------------------------------
// Type helpers
// ---------------------------------------------------------------------------
TextStyle disp(double size,
        {Color color = kSand, double height = 1.12, double spacing = 0}) =>
    TextStyle(
        fontFamily: 'Lalezar',
        fontSize: size,
        color: color,
        height: height,
        letterSpacing: spacing);

TextStyle body(double size,
        {Color color = kSand,
        FontWeight weight = FontWeight.w400,
        double height = 1.3,
        double spacing = 0}) =>
    TextStyle(
        fontFamily: 'PlexAr',
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing);

TextStyle mono(double size, {Color color = kMuted, FontWeight weight = FontWeight.w400}) =>
    TextStyle(
        fontFamily: 'Mono',
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: 0.2);

// ---------------------------------------------------------------------------
// Shared marks
// ---------------------------------------------------------------------------

/// The cassette mark: a tape shell whose two reels are the brand's two colours.
class CassetteMark extends StatelessWidget {
  const CassetteMark({super.key, this.size = 30, this.ink = kAcid, this.reel = kFuchsia});
  final double size;
  final Color ink;
  final Color reel;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.78),
      painter: _CassettePainter(ink: ink, reel: reel),
    );
  }
}

class _CassettePainter extends CustomPainter {
  _CassettePainter({required this.ink, required this.reel});
  final Color ink;
  final Color reel;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final RRect shell = RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 1, w - 2, h - 2), Radius.circular(h * 0.16));
    canvas.drawRRect(
        shell,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.062);

    // label window
    final Rect label = Rect.fromLTWH(w * 0.1, h * 0.1, w * 0.8, h * 0.46);
    canvas.drawRRect(RRect.fromRectAndRadius(label, Radius.circular(h * 0.07)),
        Paint()..color = ink.withValues(alpha: 0.10));

    // reels: spools with hubs, not eyes
    final double r = h * 0.11;
    for (final double cx in <double>[w * 0.32, w * 0.68]) {
      final Offset c = Offset(cx, h * 0.33);
      canvas.drawCircle(c, r, Paint()..color = reel);
      canvas.drawCircle(c, r * 0.55, Paint()..color = ink);
      for (int i = 0; i < 3; i++) {
        final double a = i * math.pi / 3;
        canvas.drawLine(c + Offset(math.cos(a) * r * 0.2, math.sin(a) * r * 0.2),
            c + Offset(math.cos(a) * r * 0.95, math.sin(a) * r * 0.95),
            Paint()
              ..color = ink
              ..strokeWidth = w * 0.028);
      }
    }

    // tape running between the reels
    canvas.drawLine(Offset(w * 0.34, h * 0.5), Offset(w * 0.66, h * 0.5),
        Paint()
          ..color = ink.withValues(alpha: 0.45)
          ..strokeWidth = w * 0.045);

    // head slot: a wide slot with tape guides, not a mouth
    final Rect slot = Rect.fromLTWH(w * 0.22, h * 0.76, w * 0.56, h * 0.1);
    canvas.drawRRect(RRect.fromRectAndRadius(slot, Radius.circular(h * 0.03)),
        Paint()..color = ink.withValues(alpha: 0.6));
    canvas.drawLine(Offset(slot.left + w * 0.06, slot.center.dy),
        Offset(slot.right - w * 0.06, slot.center.dy),
        Paint()
          ..color = reel.withValues(alpha: 0.8)
          ..strokeWidth = w * 0.022);

    // screws
    for (final double sx in <double>[w * 0.1, w * 0.9]) {
      canvas.drawCircle(Offset(sx, h * 0.62), w * 0.022, Paint()..color = ink.withValues(alpha: 0.5));
    }
  }

  @override
  bool shouldRepaint(covariant _CassettePainter old) =>
      old.ink != ink || old.reel != reel;
}

/// Static waveform bars, used on radio cards and the mini player.
class WaveBars extends StatelessWidget {
  const WaveBars(
      {super.key, this.count = 16, this.color = kAcid, this.height = 14, this.seed = 3});
  final int count;
  final Color color;
  final double height;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
        size: Size(count * 3.0, height), painter: _WavePainter(count, color, seed));
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.count, this.color, this.seed);
  final int count;
  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random rnd = math.Random(seed);
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final double step = size.width / count;
    for (int i = 0; i < count; i++) {
      final double t = i / (count - 1);
      final double env = math.sin(t * math.pi) * 0.75 + 0.25;
      final double bh = (0.25 + rnd.nextDouble() * 0.75) * env * size.height;
      final double x = step * i + step / 2;
      canvas.drawLine(Offset(x, size.height / 2 - bh / 2),
          Offset(x, size.height / 2 + bh / 2), p);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => old.color != color;
}

/// Fine halftone grain so the dark surface reads as printed paper, not a flat fill.
class Grain extends StatelessWidget {
  const Grain({super.key, this.color = const Color(0x14F2E7CF), this.step = 5});
  final Color color;
  final double step;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _GrainPainter(color, step));
}

class _GrainPainter extends CustomPainter {
  _GrainPainter(this.color, this.step);
  final Color color;
  final double step;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()..color = color;
    for (double y = 0; y < size.height; y += step) {
      for (double x = (y ~/ step).isEven ? 0 : step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), 0.7, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter old) => false;
}

// ---------------------------------------------------------------------------
// Hand-drawn glyphs — the identity's own icon set, no borrowed icon font
// ---------------------------------------------------------------------------
enum G {
  play,
  pause,
  next,
  search,
  mic,
  tune,
  bolt,
  library,
  radio,
  eq,
  download,
  signal,
  wifi,
  battery,
  heart,
  spark,
  text,
  moon,
  grid,
  chevron,
}

/// Icons that carry a direction, and are therefore mirrored in Arabic.
///
/// The rule, written once and applied by the widget:
/// - direction, forward, back, next, previous, reveal, expand: mirrored in RTL.
/// - real-world objects and non-directional symbols (cassette, note, heart,
///   download arrow, wifi, battery, moon, mic): never mirrored.
/// - progress, waveforms and timelines run right to left, start at the right.
///
/// `mirror: null` follows the rule; pass true/false only to override it, which
/// is how "back" and "previous" stay unmirrored while "next" flips.
class Glyph extends StatelessWidget {
  const Glyph(this.kind, {super.key, this.size = 16, this.color = kSand, this.mirror});
  final G kind;
  final double size;
  final Color color;
  final bool? mirror;

  static const Set<G> directional = <G>{G.next, G.chevron};

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool flip = mirror ?? (rtl && directional.contains(kind));
    final Widget paint =
        CustomPaint(size: Size.square(size), painter: _GlyphPainter(kind, color));
    return flip ? Transform.scale(scaleX: -1, child: paint) : paint;
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.kind, this.color);
  final G kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final Paint fill = Paint()..color = color;
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case G.play:
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.3, s * 0.16)
              ..lineTo(s * 0.84, s * 0.5)
              ..lineTo(s * 0.3, s * 0.84)
              ..close(),
            fill);
        break;
      case G.pause:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.24, s * 0.16, s * 0.18, s * 0.68),
                Radius.circular(s * 0.06)),
            fill);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.58, s * 0.16, s * 0.18, s * 0.68),
                Radius.circular(s * 0.06)),
            fill);
        break;
      case G.next:
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.16, s * 0.18)
              ..lineTo(s * 0.62, s * 0.5)
              ..lineTo(s * 0.16, s * 0.82)
              ..close(),
            fill);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.68, s * 0.18, s * 0.14, s * 0.64),
                Radius.circular(s * 0.05)),
            fill);
        break;
      case G.chevron:
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.38, s * 0.16)
              ..lineTo(s * 0.66, s * 0.5)
              ..lineTo(s * 0.38, s * 0.84),
            stroke
              ..strokeWidth = s * 0.13
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round);
        break;
      case G.search:
        canvas.drawCircle(Offset(s * 0.43, s * 0.43), s * 0.26, stroke);
        canvas.drawLine(Offset(s * 0.63, s * 0.63), Offset(s * 0.85, s * 0.85), stroke);
        break;
      case G.mic:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.36, s * 0.1, s * 0.28, s * 0.44),
                Radius.circular(s * 0.14)),
            stroke);
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.22, s * 0.48)
              ..arcToPoint(Offset(s * 0.78, s * 0.48),
                  radius: Radius.circular(s * 0.28), clockwise: false),
            stroke);
        canvas.drawLine(Offset(s * 0.5, s * 0.76), Offset(s * 0.5, s * 0.9), stroke);
        break;
      case G.tune:
        for (int i = 0; i < 3; i++) {
          final double y = s * (0.24 + i * 0.26);
          canvas.drawLine(Offset(s * 0.14, y), Offset(s * 0.86, y), stroke);
          final double x = s * (i == 1 ? 0.34 : 0.64);
          canvas.drawCircle(Offset(x, y), s * 0.1, fill);
        }
        break;
      case G.bolt:
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.56, s * 0.06)
              ..lineTo(s * 0.22, s * 0.56)
              ..lineTo(s * 0.46, s * 0.56)
              ..lineTo(s * 0.4, s * 0.94)
              ..lineTo(s * 0.78, s * 0.42)
              ..lineTo(s * 0.52, s * 0.42)
              ..close(),
            fill);
        break;
      case G.library:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.14, s * 0.16, s * 0.14, s * 0.68),
                Radius.circular(s * 0.05)),
            fill);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.36, s * 0.16, s * 0.14, s * 0.68),
                Radius.circular(s * 0.05)),
            fill);
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.6, s * 0.26)
              ..lineTo(s * 0.84, s * 0.18)
              ..lineTo(s * 0.84, s * 0.78)
              ..lineTo(s * 0.6, s * 0.86)
              ..close(),
            fill);
        break;
      case G.radio:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.1, s * 0.36, s * 0.8, s * 0.5),
                Radius.circular(s * 0.1)),
            stroke);
        canvas.drawCircle(Offset(s * 0.42, s * 0.61), s * 0.11, fill);
        canvas.drawLine(Offset(s * 0.66, s * 0.61), Offset(s * 0.78, s * 0.61), stroke);
        canvas.drawLine(Offset(s * 0.32, s * 0.36), Offset(s * 0.68, s * 0.1), stroke);
        break;
      case G.eq:
        for (int i = 0; i < 4; i++) {
          final double h = s * (i.isEven ? 0.5 : 0.78);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(s * (0.14 + i * 0.2), (s - h) / 2, s * 0.1, h),
                  Radius.circular(s * 0.05)),
              fill);
        }
        break;
      case G.download:
        canvas.drawLine(Offset(s * 0.5, s * 0.12), Offset(s * 0.5, s * 0.62), stroke);
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.3, s * 0.44)
              ..lineTo(s * 0.5, s * 0.66)
              ..lineTo(s * 0.7, s * 0.44),
            stroke);
        canvas.drawLine(Offset(s * 0.18, s * 0.86), Offset(s * 0.82, s * 0.86), stroke);
        break;
      case G.signal:
        for (int i = 0; i < 4; i++) {
          final double h = s * (0.22 + i * 0.19);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(s * (0.08 + i * 0.22), s * 0.9 - h, s * 0.13, h),
                  Radius.circular(s * 0.04)),
              fill);
        }
        break;
      case G.wifi:
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.1, s * 0.42)
              ..arcToPoint(Offset(s * 0.9, s * 0.42),
                  radius: Radius.circular(s * 0.6), clockwise: false),
            stroke);
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.3, s * 0.64)
              ..arcToPoint(Offset(s * 0.7, s * 0.64),
                  radius: Radius.circular(s * 0.35), clockwise: false),
            stroke);
        canvas.drawCircle(Offset(s * 0.5, s * 0.85), s * 0.08, fill);
        break;
      case G.battery:
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.08, s * 0.3, s * 0.72, s * 0.4),
                Radius.circular(s * 0.08)),
            stroke);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.84, s * 0.42, s * 0.08, s * 0.16),
                Radius.circular(s * 0.03)),
            fill);
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(s * 0.16, s * 0.38, s * 0.4, s * 0.24),
                Radius.circular(s * 0.04)),
            fill);
        break;
      case G.heart:
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.5, s * 0.84)
              ..cubicTo(s * 0.06, s * 0.56, s * 0.16, s * 0.12, s * 0.5, s * 0.34)
              ..cubicTo(s * 0.84, s * 0.12, s * 0.94, s * 0.56, s * 0.5, s * 0.84)
              ..close(),
            fill);
        break;
      case G.text:
        for (int i = 0; i < 3; i++) {
          final double y = s * (0.26 + i * 0.24);
          canvas.drawLine(Offset(s * 0.16, y), Offset(s * (i == 2 ? 0.62 : 0.84), y), stroke);
        }
        break;
      case G.moon:
        canvas.drawPath(
            Path()
              ..addOval(Rect.fromCircle(center: Offset(s * 0.52, s * 0.5), radius: s * 0.36))
              ..addOval(Rect.fromCircle(center: Offset(s * 0.72, s * 0.34), radius: s * 0.34))
              ..fillType = PathFillType.evenOdd,
            fill);
        break;
      case G.grid:
        for (int r = 0; r < 2; r++) {
          for (int c = 0; c < 2; c++) {
            canvas.drawRRect(
                RRect.fromRectAndRadius(
                    Rect.fromLTWH(s * (0.14 + c * 0.4), s * (0.14 + r * 0.4), s * 0.28, s * 0.28),
                    Radius.circular(s * 0.06)),
                fill);
          }
        }
        break;
      case G.spark:
        canvas.drawPath(
            Path()
              ..moveTo(s * 0.5, s * 0.04)
              ..lineTo(s * 0.6, s * 0.4)
              ..lineTo(s * 0.96, s * 0.5)
              ..lineTo(s * 0.6, s * 0.6)
              ..lineTo(s * 0.5, s * 0.96)
              ..lineTo(s * 0.4, s * 0.6)
              ..lineTo(s * 0.04, s * 0.5)
              ..lineTo(s * 0.4, s * 0.4)
              ..close(),
            fill);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) =>
      old.kind != kind || old.color != color;
}

// ---------------------------------------------------------------------------
// PROBE — checks fonts, icons and artwork all render before the real screens
// ---------------------------------------------------------------------------
class Probe extends StatelessWidget {
  const Probe({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: kInk,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text('كاسيت — شريط اليوم', style: disp(34)),
            Text('أهلاً يا سيف، عندك ٤٨ ميجا النهارده', style: body(15)),
            Text('طرب · الفصل الأول', style: TextStyle(fontFamily: 'Ruqaa', fontSize: 26, color: kSand)),
            Text('نبض · ٧٨٪', style: TextStyle(fontFamily: 'Tajawal', fontSize: 24, color: kSand, fontWeight: FontWeight.w800)),
            Row(children: <Widget>[
              Text('٣:٤٣', style: mono(14, color: kAcid)),
              const SizedBox(width: 10),
              const Icon(Icons.play_arrow_rounded, color: kAcid, size: 26),
              const SizedBox(width: 10),
              const CassetteMark(size: 34),
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(cHamo1, width: 54, height: 54, fit: BoxFit.cover),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DIRECTION 1 — «كاسيت»
// ---------------------------------------------------------------------------
class CassetteHome extends StatelessWidget {
  const CassetteHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: kInk,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(child: Grain()),
            Column(
              children: <Widget>[
                const _StatusBar(),
                const _BrandBar(),
                Expanded(
                  child: ClipRect(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        children: const <Widget>[
                          _Hero(),
                          _Ticker(),
                          _DataStrip(),
                          _SearchPill(),
                          _Radios(),
                          _TrackSection(),
                        ],
                      ),
                    ),
                  ),
                ),
                const _MiniPlayer(),
                const _Nav(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 2),
      child: Row(
        children: <Widget>[
          Text('٩:٤١', style: mono(11, color: kSand, weight: FontWeight.w700)),
          const Spacer(),
          const Glyph(G.signal, size: 13, color: kSand),
          const SizedBox(width: 4),
          const Glyph(G.wifi, size: 13, color: kSand),
          const SizedBox(width: 4),
          const Glyph(G.battery, size: 14, color: kSand),
        ],
      ),
    );
  }
}

class _BrandBar extends StatelessWidget {
  const _BrandBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Row(
        children: <Widget>[
          const CassetteMark(size: 30),
          const SizedBox(width: 9),
          Text('كاسيت', style: disp(25, spacing: 0.4)),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: kFuchsia.withValues(alpha: 0.6)),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text('بيتا', style: body(8.5, color: kFuchsia, weight: FontWeight.w700, spacing: 0.6)),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text('أهلاً يا سيف', style: body(11.5, color: kSand, weight: FontWeight.w700)),
              Text('من غير حساب', style: body(9.5, color: kMuted)),
            ],
          ),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kLine),
              color: kSurface,
            ),
            child: const Glyph(G.tune, size: 15, color: kSand),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, {this.color = kSand, this.fill, this.icon});
  final String text;
  final Color color;
  final Color? fill;
  final G? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fill ?? Colors.transparent,
        border: Border.all(color: fill ?? color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Glyph(icon!, size: 10, color: fill != null ? kInk : color),
            const SizedBox(width: 3),
          ],
          Text(text,
              style: body(10,
                  color: fill != null ? kInk : color,
                  weight: FontWeight.w700,
                  height: 1.1)),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 222,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(cHamo1, fit: BoxFit.cover, alignment: Alignment.topCenter),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const <double>[0, 0.35, 0.72, 1],
                    colors: <Color>[
                      kInk.withValues(alpha: 0.10),
                      kInk.withValues(alpha: 0.25),
                      kInk.withValues(alpha: 0.86),
                      kInk,
                    ],
                  ),
                ),
              ),
              // sticker
              Positioned(
                top: 12,
                right: 12,
                child: Transform.rotate(
                  angle: -0.055,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: kAcid,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: kFuchsia.withValues(alpha: 0.9), offset: const Offset(3, 3)),
                      ],
                    ),
                    child: Text('شريط اليوم',
                        style: body(11, color: kInk, weight: FontWeight.w700, spacing: 0.4)),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: kInk.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(children: <Widget>[
                    const Glyph(G.bolt, size: 10, color: kAcid),
                    const SizedBox(width: 3),
                    Text('٢.٦ ميجا', style: body(9.5, color: kSand, weight: FontWeight.w700)),
                  ]),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('حمو المرشدي', style: body(11.5, color: kAcid, weight: FontWeight.w700, spacing: 0.3)),
                    const SizedBox(height: 2),
                    Text('اخوك جايبها م الصفر', style: disp(27, height: 1.16)),
                    const SizedBox(height: 8),
                    Row(children: <Widget>[
                      const _Chip('من الكورس', color: kSand, icon: G.next),
                      const SizedBox(width: 6),
                      const _Chip('٢:٣٤', color: kMuted),
                      const SizedBox(width: 6),
                      const _Chip('نسخة واحدة', color: kAcid),
                      const Spacer(),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: kFuchsia,
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(color: kAcid.withValues(alpha: 0.35), offset: const Offset(0, 4), blurRadius: 12),
                          ],
                        ),
                        child: const Glyph(G.play, color: Colors.white, size: 22),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ticker extends StatelessWidget {
  const _Ticker();

  @override
  Widget build(BuildContext context) {
    const String line =
        'الولا حمو جه   ·   تملي معاك   ·   يا بنت الإيه   ·   اركب الدبابه   ·   صباحك بيور   ·   عيال جديدة لانج   ·   عشان بحبك   ·';
    return Container(
      height: 30,
      margin: const EdgeInsets.only(top: 12),
      color: kFuchsia,
      child: ClipRect(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(line,
                  maxLines: 1,
                  style: body(11.5, color: Colors.white, weight: FontWeight.w700, height: 1.0)),
            ),
          ),
        ),
      ),
    );
  }
}

class _DataStrip extends StatelessWidget {
  const _DataStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: kSurface,
        border: Border.all(color: kLine),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: kAcid.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Glyph(G.bolt, size: 14, color: kAcid),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('وضع التوفير شغال',
                      style: body(11.5, weight: FontWeight.w700, color: kSand)),
                  Text('٤٨ ميجا النهارده بدل ٢١٠',
                      style: body(9.5, color: kMuted)),
                ],
              ),
              const Spacer(),
              Container(
                width: 34,
                height: 18,
                decoration: BoxDecoration(
                  color: kAcid,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.all(2.5),
                    width: 13,
                    height: 13,
                    decoration: const BoxDecoration(color: kInk, shape: BoxShape.circle),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Row(children: <Widget>[
              Expanded(flex: 23, child: Container(height: 4, color: kAcid)),
              Expanded(flex: 77, child: Container(height: 4, color: kLine)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kSurface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLine),
      ),
      child: Row(
        children: <Widget>[
          const Glyph(G.search, size: 15, color: kFuchsia),
          const SizedBox(width: 8),
          Text('اكتب أغنية، أو اطلب قائمة بالعربي',
              style: body(11.5, color: kMuted)),
          const Spacer(),
          const Glyph(G.mic, size: 15, color: kSand),
        ],
      ),
    );
  }
}

class _Radios extends StatelessWidget {
  const _Radios();

  static const List<List<String>> _items = <List<String>>[
    <String>['المنصورة', 'مهرجانات'],
    <String>['إسكندرية', 'تسعينات'],
    <String>['القاهرة', 'طرب'],
    <String>['الصعيد', 'جديدة'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: <Widget>[
              Text('إذاعات مصر', style: disp(19)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                    color: kFuchsia, borderRadius: BorderRadius.circular(4)),
                child: Text('حيّة', style: body(8, color: Colors.white, weight: FontWeight.w700)),
              ),
              const Spacer(),
              Text('كل الإذاعات', style: body(10.5, color: kFuchsia, weight: FontWeight.w700)),
            ],
          ),
        ),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 9),
            itemBuilder: (BuildContext context, int i) {
              final bool first = i == 0;
              return Container(
                width: 132,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: first
                        ? <Color>[kFuchsia.withValues(alpha: 0.32), kSurface]
                        : <Color>[kSurface2, kSurface],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: first ? kFuchsia.withValues(alpha: 0.5) : kLine),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(children: <Widget>[
                      Text(_items[i][0], style: disp(17)),
                      const Spacer(),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                            color: first ? kAcid : kMuted, shape: BoxShape.circle),
                      ),
                    ]),
                    Text(_items[i][1], style: body(9.5, color: kMuted)),
                    const Spacer(),
                    WaveBars(count: 13, height: 16, color: first ? kAcid : kMuted, seed: i + 2),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TrackSection extends StatelessWidget {
  const _TrackSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Row(
            children: <Widget>[
              Text('مختارات الشريط', style: disp(19)),
              const SizedBox(width: 8),
              Text('٣٤ أغنية', style: body(9.5, color: kMuted)),
              const Spacer(),
              Text('اسحب', style: body(10, color: kMuted)),
            ],
          ),
        ),
        ...kSongs.take(3).toList().asMap().entries.map((MapEntry<int, Song> e) =>
            _TrackRow(index: e.key, song: e.value)),
      ],
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({required this.index, required this.song});
  final int index;
  final Song song;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: kSurface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLine),
      ),
      child: Row(
        children: <Widget>[
          Text(arabicDigits(index + 1).padLeft(2, '٠'), style: body(9.5, color: kMuted)),
          const SizedBox(width: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(song.cover, width: 40, height: 40, fit: BoxFit.cover),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(12.5, weight: FontWeight.w700, color: kSand, height: 1.2)),
                const SizedBox(height: 2),
                Row(children: <Widget>[
                  Text(song.artist, style: body(9.5, color: kMuted, height: 1.2)),
                  if (song.oneVersion) ...<Widget>[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: kAcid.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text('نسخة واحدة',
                          style: body(7.5, color: kAcid, weight: FontWeight.w700, height: 1.1)),
                    ),
                  ],
                ]),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(song.dur, style: mono(10, color: kSand)),
              const SizedBox(height: 3),
              Text('${song.mb} ميجا', style: body(8.5, color: kMuted, height: 1.1)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
      decoration: BoxDecoration(
        color: kSurface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kFuchsia.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(cHamo3, width: 38, height: 38, fit: BoxFit.cover),
          ),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('الولا حمو جه',
                  style: body(11.5, weight: FontWeight.w700, color: kSand, height: 1.15)),
              Text('حمو المرشدي · ١:١٢ / ٣:٤٣',
                  style: body(9, color: kMuted, height: 1.15)),
            ],
          ),
          const Spacer(),
          const WaveBars(count: 11, height: 15, color: kAcid, seed: 7),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(color: kAcid, shape: BoxShape.circle),
            child: const Glyph(G.pause, size: 13, color: kInk),
          ),
          const SizedBox(width: 6),
          const Glyph(G.next, size: 18, color: kSand),
        ],
      ),
    );
  }
}

class _Nav extends StatelessWidget {
  const _Nav();

  static const List<List<Object>> _items = <List<Object>>[
    <Object>['الرئيسية', G.eq, true],
    <Object>['بحث', G.search, false],
    <Object>['مكتبتي', G.library, false],
    <Object>['إذاعات', G.radio, false],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: Color(0xFF0E0E11),
        border: Border(top: BorderSide(color: kLine)),
      ),
      child: Row(
        children: _items.map((List<Object> item) {
          final bool active = item[2] as bool;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                  decoration: BoxDecoration(
                    color: active ? kAcid.withValues(alpha: 0.14) : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Glyph(item[1] as G,
                      size: 17, color: active ? kAcid : kMuted),
                ),
                const SizedBox(height: 2),
                Text(item[0] as String,
                    style: body(8.5,
                        color: active ? kAcid : kMuted,
                        weight: active ? FontWeight.w700 : FontWeight.w400,
                        height: 1.0)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Identity sheet — the brand card shown next to each direction's Home screen
// ---------------------------------------------------------------------------
class IdentitySheet extends StatelessWidget {
  const IdentitySheet({
    super.key,
    required this.icon,
    required this.name,
    required this.tagline,
    required this.palette,
    required this.paletteNames,
    required this.bg,
    required this.fg,
    required this.muted,
    required this.display,
    required this.bodyFont,
    required this.displayLabel,
    required this.bodyLabel,
    this.tone = 'النبرة: جرأة · شوارع · ليل',
    this.grain = true,
  });

  final Widget icon;
  final String name;
  final String tagline;
  final List<Color> palette;
  final List<String> paletteNames;
  final Color bg;
  final Color fg;
  final Color muted;
  final String display;
  final String bodyFont;
  final String displayLabel;
  final String bodyLabel;
  final String tone;
  final bool grain;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: bg,
        child: Stack(
          children: <Widget>[
            if (grain) const Positioned.fill(child: Grain(color: Color(0x0FFFFFFF), step: 4)),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      icon,
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(name,
                                style: TextStyle(
                                    fontFamily: display, fontSize: 40, height: 1.05, color: fg)),
                            const SizedBox(height: 4),
                            Text(tagline,
                                style: TextStyle(
                                    fontFamily: bodyFont,
                                    fontSize: 11.5,
                                    height: 1.35,
                                    color: muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text('اللون',
                      style: TextStyle(
                          fontFamily: bodyFont, fontSize: 9, color: muted, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  Row(
                    children: List<Widget>.generate(palette.length, (int i) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                height: 30,
                                decoration: BoxDecoration(
                                  color: palette[i],
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(color: fg.withValues(alpha: 0.14)),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(paletteNames[i],
                                  maxLines: 1,
                                  style: TextStyle(
                                      fontFamily: bodyFont,
                                      fontSize: 7.5,
                                      color: muted,
                                      height: 1.1)),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  Text(tone,
                      style: TextStyle(fontFamily: bodyFont, fontSize: 10, color: fg)),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Text('Aa',
                          style: TextStyle(fontFamily: display, fontSize: 30, color: fg, height: 1)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(displayLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontFamily: bodyFont, fontSize: 9, color: fg, height: 1.2)),
                            Text('عناوين عريضة',
                                style: TextStyle(
                                    fontFamily: display, fontSize: 13, color: fg, height: 1.2)),
                          ],
                        ),
                      ),
                      Text('Aa',
                          style: TextStyle(
                              fontFamily: bodyFont,
                              fontSize: 26,
                              color: fg,
                              fontWeight: FontWeight.w700,
                              height: 1)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(bodyLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontFamily: bodyFont, fontSize: 9, color: fg, height: 1.2)),
                            Text('نص وأرقام ١٢:٣٠',
                                style: TextStyle(
                                    fontFamily: bodyFont, fontSize: 11, color: muted, height: 1.2)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class D1Icon extends StatelessWidget {
  const D1Icon({super.key, this.size = 92});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0xFF1A1A20), kInk],
        ),
        border: Border.all(color: kLine),
        boxShadow: <BoxShadow>[
          BoxShadow(
              color: kFuchsia.withValues(alpha: 0.5), offset: const Offset(3, 4), blurRadius: 0),
        ],
      ),
      child: Center(child: CassetteMark(size: size * 0.56)),
    );
  }
}
