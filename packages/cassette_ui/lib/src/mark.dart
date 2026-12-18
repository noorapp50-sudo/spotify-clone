import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'identity.dart';

/// The cassette mark, as geometry rather than pixels.
///
/// The concept came out of the image model; this is the same mark rebuilt as
/// vector geometry so every size is drawn at its own resolution. Nothing here
/// is upscaled from a render, and the same painter produces the app icon, the
/// adaptive layers and the monochrome notification mark.
///
/// Design box: 100 x 60 units (the cassette's own aspect), y down.
class CassetteMark extends StatelessWidget {
  const CassetteMark({
    super.key,
    required this.width,
    this.shell,
    this.reel,
    this.ink,
    this.ring,
    this.mono = false,
    this.detail = true,
  });

  final double width;
  final Color? shell;
  final Color? reel;
  final Color? ink;
  final Color? ring;

  /// One colour: everything drawn in [shell], cut-outs in [ink].
  final bool mono;

  /// Small sizes drop the gear teeth and screws; they turn to mush below 40px.
  final bool detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 60 / 100,
      child: CustomPaint(
        painter: _MarkPainter(
          shell: shell ?? kCassette.accentAlt,
          reel: mono ? (shell ?? kCassette.accentAlt) : (reel ?? kCassette.accent),
          ink: ink ?? kCassette.bg,
          ring: ring ?? kCassette.surfaceAlt,
          detail: detail,
          mono: mono,
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.shell,
    required this.reel,
    required this.ink,
    required this.ring,
    required this.detail,
    required this.mono,
  });

  final Color shell;
  final Color reel;
  final Color ink;
  final Color ring;
  final bool detail;
  final bool mono;

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.width / 100; // one design unit
    canvas.save();
    canvas.scale(u, u);

    if (mono) {
      // one colour on transparent: the cut-outs have to punch through, so the
      // whole mark is composed in its own layer and erased where it is cut.
      canvas.saveLayer(Rect.fromLTWH(0, 0, 100, 60), Paint());
    }
    final Paint shellP = Paint()..color = shell;
    final Paint inkP = Paint()
      ..color = ink
      ..blendMode = mono ? BlendMode.clear : BlendMode.srcOver;
    final Paint reelP = Paint()..color = mono ? shell : reel;
    final Paint ringP = Paint()
      ..color = ring
      ..blendMode = mono ? BlendMode.clear : BlendMode.srcOver;

    // ---- body
    final RRect body = RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 60), const Radius.circular(3.4));
    canvas.drawRRect(body, shellP);

    // ---- window
    final RRect window = RRect.fromRectAndRadius(
        const Rect.fromLTWH(5.6, 7.0, 88.8, 36.6), const Radius.circular(2.6));
    canvas.drawRRect(window, inkP);

    // ---- hubs and reels
    const Offset left = Offset(25.6, 25.2);
    const Offset right = Offset(74.4, 25.2);
    canvas.drawCircle(left, 16.4, ringP);
    canvas.drawCircle(right, 16.4, ringP);
    canvas.drawCircle(left, 13.2, reelP);
    canvas.drawCircle(right, 13.2, reelP);

    // ---- tape ribbon between the hubs
    final Path ribbon = Path()
      ..addRRect(RRect.fromRectAndRadius(
          const Rect.fromLTWH(34, 19.4, 32, 11.6), const Radius.circular(1.2)));
    canvas.drawPath(ribbon, shellP);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(36.2, 19.4, 5.2, 11.6), const Radius.circular(1.0)),
        inkP);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(58.6, 19.4, 5.2, 11.6), const Radius.circular(1.0)),
        inkP);

    // ---- reel gears
    for (final Offset c in <Offset>[left, right]) {
      if (detail) {
        const int teeth = 8;
        for (int i = 0; i < teeth; i++) {
          final double a = i * 2 * math.pi / teeth;
          canvas.save();
          canvas.translate(c.dx + math.cos(a) * 5.2, c.dy + math.sin(a) * 5.2);
          canvas.rotate(a);
          canvas.drawRRect(
              RRect.fromRectAndRadius(
                  const Rect.fromLTWH(-1.5, -1.7, 3.0, 3.4), const Radius.circular(0.7)),
              inkP);
          canvas.restore();
        }
      }
      canvas.drawCircle(c, 4.6, inkP);
    }

    // ---- bottom label plate
    final Path plate = Path()
      ..moveTo(16.9, 47.1)
      ..lineTo(83.1, 47.1)
      ..lineTo(86.4, 60)
      ..lineTo(13.6, 60)
      ..close();
    final Paint edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ink
      ..blendMode = mono ? BlendMode.clear : BlendMode.srcOver;
    canvas.drawPath(plate, edge);

    // ---- the four openings on the plate
    canvas.drawCircle(const Offset(23.4, 53.6), 2.7, inkP);
    canvas.drawCircle(const Offset(76.6, 53.6), 2.7, inkP);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(33.4, 51.1, 4.6, 4.6), const Radius.circular(0.8)),
        inkP);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(62.0, 51.1, 4.6, 4.6), const Radius.circular(0.8)),
        inkP);

    // ---- corner screws
    if (detail) {
      for (final Offset s in <Offset>[
        const Offset(4.6, 4.4),
        const Offset(95.4, 4.4),
        const Offset(4.6, 55.6),
        const Offset(95.4, 55.6),
      ]) {
        canvas.drawCircle(s, 2.1, inkP);
      }
    }

    if (mono) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarkPainter old) =>
      old.shell != shell ||
      old.reel != reel ||
      old.ink != ink ||
      old.ring != ring ||
      old.detail != detail ||
      old.mono != mono;
}

/// The launcher icon: asphalt field, mark at the width the platform expects.
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, this.size = 192, this.markWidth = 0.88, this.bg});

  final double size;
  final double markWidth;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ColoredBox(
        color: bg ?? kCassette.bg,
        child: Center(
          child: CassetteMark(width: size * markWidth, detail: size >= 96),
        ),
      ),
    );
  }
}

/// Adaptive icon foreground: transparent, mark kept inside the 66/108 safe zone.
class AdaptiveForeground extends StatelessWidget {
  const AdaptiveForeground({super.key, this.size = 432});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Center(child: CassetteMark(width: size * 0.47, detail: true)),
    );
  }
}

/// Adaptive icon background layer.
class AdaptiveBackground extends StatelessWidget {
  const AdaptiveBackground({super.key, this.size = 432, this.bg});
  final double size;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: ColoredBox(color: bg ?? kCassette.bg));
  }
}

/// Mask shapes launchers apply. We render them ourselves so the icon is checked
/// against what the phone will actually show.
Path squirclePath(Rect r, {double n = 4.2, int steps = 180}) {
  final Path p = Path();
  final double a = r.width / 2, b = r.height / 2;
  final Offset c = r.center;
  for (int i = 0; i <= steps; i++) {
    final double t = 2 * math.pi * i / steps;
    final double ct = math.cos(t), st = math.sin(t);
    final double x = c.dx + a * ct.sign * math.pow(ct.abs(), 2 / n);
    final double y = c.dy + b * st.sign * math.pow(st.abs(), 2 / n);
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  p.close();
  return p;
}

class MaskedIcon extends StatelessWidget {
  const MaskedIcon({super.key, this.size = 432, this.shape = 'circle'});
  final double size;
  final String shape;

  @override
  Widget build(BuildContext context) {
    final Rect r = Rect.fromLTWH(0, 0, size, size);
    final Path clip = shape == 'squircle'
        ? squirclePath(r)
        : (Path()..addOval(r));
    return SizedBox(
      width: size,
      height: size,
      child: ClipPath(
        clipper: _ShapeClipper(clip),
        child: AppIcon(size: size, markWidth: 0.76),
      ),
    );
  }
}

class _ShapeClipper extends CustomClipper<Path> {
  _ShapeClipper(this.path);
  final Path path;
  @override
  Path getClip(Size size) => path;
  @override
  bool shouldReclip(covariant _ShapeClipper old) => old.path != path;
}

/// Monochrome mark for the status bar and notification: one colour, no reels.
class MonoMark extends StatelessWidget {
  const MonoMark({super.key, required this.width, this.color = Colors.white, this.bg = Colors.transparent});
  final double width;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return CassetteMark(
      width: width,
      shell: color,
      reel: color,
      ink: bg,
      ring: bg,
      mono: true,
      detail: width >= 40,
    );
  }
}
