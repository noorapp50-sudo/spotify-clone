import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'main.dart' show G, Glyph, Grain;
import 'strings.dart';

/// The player for «كاسيت»: the same identity, the same components, and the
/// places where the listening features actually live — chorus start, synced
/// lyrics, sleep timer with a fade, cost per song, one version, the share card.
class CassettePlayerScreen extends StatelessWidget {
  const CassettePlayerScreen({super.key, this.screenHeight = 800});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  const _PlayerBar(),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _Sleeve(id),
                            _Titles(id),
                            _Scrubber(id),
                            _Transport(id),
                            _QuickActions(id),
                            IdSectionHeader(id, Ar.syncedLyrics, number: '٠١', trailing: Ar.karaoke),
                            _Lyrics(id),
                            IdSectionHeader(id, 'أدوات السامع', number: '٠٢'),
                            _Tools(id),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class _PlayerBar extends StatelessWidget {
  const _PlayerBar();

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border.all(color: id.line, width: id.borderWidth),
              borderRadius: BorderRadius.circular(id.radiusSmall),
            ),
            child: Center(
              // back points right in Arabic: the glyph's own mirroring is off
              child: Glyph(G.next, size: 13, color: id.text, mirror: false),
            ),
          ),
          const Spacer(),
          Column(
            children: <Widget>[
              Text(Ar.nowPlaying, style: id.body(8, color: id.muted, height: 1.1)),
              const SizedBox(height: 1),
              Text('شريط اليوم', style: id.body(9.5, color: id.accentAlt, weight: FontWeight.w700)),
            ],
          ),
          const Spacer(),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border.all(color: id.line, width: id.borderWidth),
              borderRadius: BorderRadius.circular(id.radiusSmall),
            ),
            child: Center(child: Glyph(G.grid, size: 13, color: id.text)),
          ),
        ],
      ),
    );
  }
}

/// The cover sits inside a cassette sleeve, because this app's object is a tape.
class _Sleeve extends StatelessWidget {
  const _Sleeve(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Container(
        decoration: id.card(fill: id.surfaceAlt),
        padding: const EdgeInsets.all(8),
        child: Column(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(id.radiusSmall),
              child: Stack(
                children: <Widget>[
                  Image.asset('assets/covers/hamo3.jpg',
                      width: double.infinity, height: 208, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Transform.rotate(
                      angle: -0.05,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: id.accentAlt,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: <BoxShadow>[
                            BoxShadow(color: id.accent, offset: const Offset(2.5, 2.5)),
                          ],
                        ),
                        child: Text('الجانب أ · ٤٥ دقيقة',
                            style: id.body(8.5, color: id.bg, weight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Text('حمو المرشدي · ٢٠٢٤',
                    style: id.label(8.5, color: id.muted)),
                const Spacer(),
                SizedBox(
                  width: 54,
                  height: 14,
                  child: CustomPaint(painter: _Barcode(id)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('عيال جديدة لانج', style: id.display(26, height: 1.28)),
                    const SizedBox(height: 2),
                    Text('حمو المرشدي', style: id.body(11, color: id.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text('٣:١٧', style: id.mono(12, color: id.text)),
                  const SizedBox(height: 3),
                  IdChip(id, '٣.٩ ${Ar.megabyte}', filled: true, icon: G.bolt),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: <Widget>[
              IdChip(id, Ar.oneVersion, icon: G.spark),
              IdChip(id, Ar.downloaded, icon: G.download),
              IdChip(id, '١٢٨ كيلو · وفّر ٤ ميجا', icon: G.bolt),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class _Scrubber extends StatelessWidget {
  const _Scrubber(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            height: 40,
            child: CustomPaint(painter: _WaveScrub(id, progress: 72 / 197)),
          ),
          Row(
            children: <Widget>[
              Text('١:١٢', style: id.mono(9.5, color: id.text)),
              const Spacer(),
              Text('-٢:٠٥', style: id.mono(9.5, color: id.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

/// A waveform scrubber with the chorus marked on it: the point of "start at the
/// chorus" is that you can see where it is before you tap.
class _WaveScrub extends CustomPainter {
  _WaveScrub(this.id, {required this.progress});
  final Identity id;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const int bars = 58;
    const int chorusFrom = 8; // counted from the right, like the tape plays
    const int chorusTo = 20;
    final double cy = size.height / 2 + 2;
    final double step = size.width / bars;
    final math.Random r = math.Random(7);
    final List<double> heights = <double>[
      for (int i = 0; i < bars; i++) (0.28 + r.nextDouble() * 0.72) * 26,
    ];

    // the chorus is one band you can see before you touch anything
    final double bandRight = size.width - step * chorusFrom;
    final double bandLeft = size.width - step * chorusTo;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(bandLeft, cy - 20, bandRight, cy + 16), const Radius.circular(3)),
      Paint()..color = id.accentAlt.withValues(alpha: 0.12),
    );

    for (int i = 0; i < bars; i++) {
      final bool played = (i / bars) < progress;
      final bool inChorus = i >= chorusFrom && i < chorusTo;
      final double h = played ? heights[i] : heights[i] * 0.42;
      final double x = size.width - step * i - step / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x - step * 0.28, cy - h / 2, step * 0.56, h), const Radius.circular(1.4)),
        Paint()
          ..color = inChorus
              ? id.accentAlt.withValues(alpha: played ? 1 : 0.55)
              : (played ? id.accent : id.muted.withValues(alpha: 0.38)),
      );
    }

    // say what the band is, once
    final TextPainter label = TextPainter(
      text: TextSpan(
          text: 'الكورس',
          style: TextStyle(
              fontFamily: id.bodyFont,
              fontSize: 7.5,
              fontWeight: FontWeight.w700,
              color: id.accentAlt)),
      textDirection: TextDirection.rtl,
    )..layout();
    label.paint(canvas, Offset(bandRight - label.width, cy - 30));

    // playhead
    final double px = size.width - size.width * progress;
    canvas.drawLine(Offset(px, cy - 19), Offset(px, cy + 15),
        Paint()
          ..color = id.text
          ..strokeWidth = 1.6);
  }

  @override
  bool shouldRepaint(covariant _WaveScrub old) => old.progress != progress;
}

/// A cassette spine barcode: on the object it is a real barcode, so it belongs
/// on the sleeve rather than a logo tile.
class _Barcode extends CustomPainter {
  _Barcode(this.id);
  final Identity id;

  static const List<double> _w = <double>[1, 2, 1, 3, 1, 1, 2, 1, 1, 3, 1, 2, 1, 1, 2, 3, 1, 1, 2, 1];

  @override
  void paint(Canvas canvas, Size size) {
    double x = 0;
    for (int i = 0; i < _w.length; i++) {
      final double w = _w[i];
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height),
            Paint()..color = id.muted.withValues(alpha: 0.8));
      }
      x += w + 1.2;
    }
  }

  @override
  bool shouldRepaint(covariant _Barcode old) => old.id != id;
}

class _Transport extends StatelessWidget {
  const _Transport(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: IdButton(id, Ar.fromChorus, icon: G.next, primary: false),
            ),
          ),
          Glyph(G.next, size: 17, color: id.text, mirror: false), // previous: right
          const SizedBox(width: 20),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: id.accent,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                    color: id.accentAlt.withValues(alpha: 0.28),
                    offset: const Offset(0, 4),
                    blurRadius: 12),
              ],
            ),
            child: Center(child: Glyph(G.pause, size: 22, color: id.onAccent)),
          ),
          const SizedBox(width: 20),
          Glyph(G.next, size: 17, color: id.text), // next: mirrors to the left
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: id.pill(),
                child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Glyph(G.eq, size: 11, color: id.accentAlt),
                  const SizedBox(width: 4),
                  Text('تكرار', style: id.body(8.5, color: id.text, weight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions(this.id);
  final Identity id;

  static const List<List<Object>> _acts = <List<Object>>[
    <Object>[Ar.lyrics, G.text],
    <Object>[Ar.sleepTimer, G.moon],
    <Object>[Ar.shareCard, G.grid],
    <Object>[Ar.makeRingtone, G.spark],
    <Object>[Ar.reelsClip, G.play],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _acts.map((List<Object> a) {
          return Column(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: id.card(fill: id.surfaceAlt, shadow: false),
                child: Center(child: Glyph(a[1] as G, size: 15, color: id.accentAlt)),
              ),
              const SizedBox(height: 4),
              Text(a[0] as String,
                  style: id.body(8, color: id.muted, height: 1.1)),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class _Lyrics extends StatelessWidget {
  const _Lyrics(this.id);
  final Identity id;

  static const List<List<String>> _lines = <List<String>>[
    <String>['عيال جديدة لانج، بنلف الشوارع', 'now'],
    <String>['مفيش حاجة بتوقفنا', 'next'],
    <String>['وكل ليلة حكاية', 'next'],
    <String>['بنكتبها بصوتنا', 'next'],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < _lines.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == _lines.length - 1 ? 0 : 7),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 2,
                    height: 16,
                    color: _lines[i][1] == 'now' ? id.accent : Colors.transparent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_lines[i][0],
                        style: _lines[i][1] == 'now'
                            ? id.body(13, weight: FontWeight.w700, color: id.text, height: 1.25)
                            : id.body(12, color: id.muted, height: 1.25)),
                  ),
                  if (_lines[i][1] == 'now')
                    Text(Ar.explainLine,
                        style: id.body(8, color: id.accentAlt, weight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: <Widget>[
          _row('مؤقت النوم', 'بيوقف بعد مدة تحددها، والصوت يخف بالتدريج', '٣٠ دقيقة'),
          const SizedBox(height: 8),
          _row('تسوية الصوت', 'بيرفّع الهادي ويهدّي العالي، كل الأغاني بنفس الصوت', 'شغال'),
          const SizedBox(height: 8),
          _row('السرعة', '١.٢٥× والصوت زي ما هو، مش بيتغير', '١.٢٥×'),
        ],
      ),
    );
  }

  Widget _row(String title, String hint, String value) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: id.body(11, weight: FontWeight.w700, height: 1.2)),
                const SizedBox(height: 2),
                Text(hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: id.body(8.5, color: id.muted, height: 1.2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: id.accentAlt.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(id.radiusSmall),
            ),
            child: Text(value,
                style: id.body(8.5, color: id.accentAlt, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
