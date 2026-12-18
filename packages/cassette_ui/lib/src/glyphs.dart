import 'package:flutter/material.dart';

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
  const Glyph(this.kind, {super.key, this.size = 16, this.color = const Color(0xFFF2E7CF), this.mirror});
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

