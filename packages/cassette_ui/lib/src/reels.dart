import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'mark.dart';
import 'main.dart' show G, Glyph, Grain;
import 'strings.dart';

/// Three reel treatments of the same chorus. Each is a real 9:16 frame:
/// 360x640 laid out, captured at 3x, which is 1080x1920 exactly.
enum ReelStyle { art, poster, tape }

const String kReelSong = 'عيال جديدة لانج';
const String kReelArtist = 'حمو المرشدي';
const String kReelLineA = 'عيال جديدة لانج،';
const String kReelLineB = 'بنلف الشوارع';
const String kReelHighlight = 'الشوارع';

class ReelFrame extends StatelessWidget {
  const ReelFrame({super.key, required this.style});
  final ReelStyle style;

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        width: 360,
        height: 640,
        child: switch (style) {
          ReelStyle.art => const _ArtReel(id),
          ReelStyle.poster => const _PosterReel(id),
          ReelStyle.tape => const _TapeReel(id),
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1 — the artwork, and the lyric as the subject of the frame
// ---------------------------------------------------------------------------
class _ArtReel extends StatelessWidget {
  const _ArtReel(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // pushed in tight: the face carries the frame, the cover's own
        // lettering falls out of the bottom instead of fighting the lyric
        Transform.scale(
          scale: 1.5,
          alignment: const Alignment(0, -0.45),
          child: Image.asset('assets/covers/hamo3.jpg', fit: BoxFit.cover),
        ),
        // the scrim: the top of the art stays visible, the bottom becomes ink
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: <double>[0.0, 0.26, 0.40, 0.52, 0.64, 0.78, 1.0],
              colors: <Color>[
                Color(0x77000000),
                Color(0x22000000),
                Color(0x550B0B0D),
                Color(0x880B0B0D),
                Color(0xC00B0B0D),
                Color(0xF20B0B0D),
                Color(0xFF0B0B0D),
              ],
            ),
          ),
        ),
        // brand line, small and out of the way
        Positioned(
          top: 22,
          right: 20,
          left: 20,
          child: Row(
            children: <Widget>[
              const MonoMark(width: 17, color: Color(0xF2F2E7CF)),
              const SizedBox(width: 6),
              Text('كاسيت', style: id.label(8.5, color: const Color(0xF2F2E7CF))),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0x33000000),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0x40F2E7CF), width: 1),
                ),
                child: Text('٠:٤٧', style: id.mono(8, color: const Color(0xF2F2E7CF))),
              ),
            ],
          ),
        ),
        // the lyric, word-highlighted the way karaoke moves through it
        Positioned(
          right: 22,
          left: 22,
          bottom: 74,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: id.accentAlt,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('الكورس', style: id.body(9, color: id.bg, weight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              Text(kReelLineA, style: id.display(40, height: 1.12, color: id.text)),
              const SizedBox(height: 2),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text('بنلف ', style: id.display(40, height: 1.12, color: id.text)),
                  Container(
                    padding: const EdgeInsets.fromLTRB(6, 0, 6, 2),
                    color: id.accent,
                    child: Text(kReelHighlight, style: id.display(40, height: 1.12, color: id.onAccent)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Text(kReelArtist, style: id.body(10.5, color: id.muted, weight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  Text('·', style: id.body(10.5, color: id.muted)),
                  const SizedBox(width: 8),
                  Text(kReelSong, style: id.body(10.5, color: id.muted)),
                ],
              ),
            ],
          ),
        ),
        // a live waveform at the very bottom, played part in acid
        Positioned(
          right: 22,
          left: 22,
          bottom: 26,
          child: _WaveRow(id, played: 0.46, height: 22, accent: id.accentAlt),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 2 — the poster: no photograph, the words are the artwork
// ---------------------------------------------------------------------------
class _PosterReel extends StatelessWidget {
  const _PosterReel(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const ColoredBox(color: Color(0xFF0B0B0D)),
        if (id.grain) const Positioned.fill(child: Grain(color: Color(0x16F2E7CF), step: 4)),
        // one big ring, half off the frame, so the type sits in front of something
        Positioned(
          top: 60,
          left: -150,
          child: Container(
            width: 420,
            height: 420,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: id.accent.withValues(alpha: 0.75), width: 3),
            ),
          ),
        ),
        Positioned(
          bottom: -110,
          right: -90,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: id.accentAlt.withValues(alpha: 0.35), width: 2),
            ),
          ),
        ),
        Positioned(
          top: 22,
          right: 22,
          left: 22,
          child: Row(
            children: <Widget>[
              const MonoMark(width: 17, color: Color(0xFFF2E7CF)),
              const SizedBox(width: 6),
              Text('كاسيت', style: id.label(8.5, color: id.text)),
              const Spacer(),
              Text('كليب من التطبيق', style: id.body(8, color: id.muted)),
            ],
          ),
        ),
        Positioned.fill(
          top: 70,
          bottom: 120,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // the song is a credit line, the lyric is the frame
              Text('عيال جديدة لانج', style: id.display(22, height: 1.0, color: id.muted)),
              const SizedBox(height: 10),
              Container(height: 1, color: id.line),
              const SizedBox(height: 22),
              Text('بنلف', style: id.display(58, height: 1.0, color: id.text)),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                color: id.accent,
                child: Text(kReelHighlight,
                    style: id.display(58, height: 1.0, color: id.onAccent)),
              ),
            ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 24,
          left: 24,
          bottom: 96,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(height: 1, color: id.line),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Text(kReelArtist, style: id.body(11, color: id.text, weight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  Text('·', style: id.body(11, color: id.muted)),
                  const SizedBox(width: 6),
                  Text(kReelSong, style: id.body(11, color: id.muted)),
                  const Spacer(),
                  Text('٠:٤٧', style: id.mono(9, color: id.accentAlt)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3 — the tape: the frame is a cassette sleeve, the lyric is printed on the label
// ---------------------------------------------------------------------------
class _TapeReel extends StatelessWidget {
  const _TapeReel(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Expanded(
          flex: 56,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset('assets/covers/hamo3.jpg',
                  fit: BoxFit.cover, alignment: const Alignment(0, -0.95)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Color(0x00000000), Color(0xCC0B0B0D)],
                  ),
                ),
              ),
              Positioned(
                top: 22,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(color: id.accentAlt, borderRadius: BorderRadius.circular(4)),
                  child: Text('الجانب أ', style: id.body(9, color: id.bg, weight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 44,
          child: Container(
            color: id.bg,
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const MonoMark(width: 18, color: Color(0xFFF2E7CF)),
                    const SizedBox(width: 7),
                    Text('كاسيت', style: id.body(9, color: id.muted, weight: FontWeight.w700)),
                    const SizedBox(width: 5),
                    Text('C-٦٠', style: id.mono(9, color: id.muted)),
                    const Spacer(),
                    Text('٠:٤٧', style: id.mono(9, color: id.accentAlt)),
                  ],
                ),
                const SizedBox(height: 12),
                // a real tape label has a ruled line, so does this one
                _Dashes(id),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: id.accentAlt, width: 1),
                      ),
                      child: Text('الكورس',
                          style: id.body(8, color: id.accentAlt, weight: FontWeight.w700)),
                    ),
                  ],
                ),
                const Spacer(),
                Text(kReelLineA, style: id.display(28, height: 1.15, color: id.text)),
                Text(kReelLineB, style: id.display(42, height: 1.1, color: id.accentAlt)),
                const Spacer(),
                _WaveRow(id, played: 0.46, height: 20, accent: id.accentAlt),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Text(kReelArtist, style: id.body(10, color: id.text, weight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    Text('·', style: id.body(10, color: id.muted)),
                    const SizedBox(width: 6),
                    Text(kReelSong, style: id.body(10, color: id.muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(
        26,
        (int i) => Expanded(
          child: Container(height: 1, margin: const EdgeInsets.only(left: 3), color: id.line),
        ),
      ),
    );
  }
}

/// A waveform used as a position, not as decoration: the played part is the
/// accent colour and it starts at the right edge, because Arabic reads right
/// to left.
class _WaveRow extends StatelessWidget {
  const _WaveRow(this.id, {required this.played, required this.height, required this.accent});
  final Identity id;
  final double played;
  final double height;
  final Color accent;

  static const List<double> _amps = <double>[
    0.35, 0.62, 0.9, 0.48, 0.72, 1.0, 0.55, 0.3, 0.78, 0.42,
    0.88, 0.6, 0.34, 0.7, 0.95, 0.5, 0.28, 0.66, 0.84, 0.4,
    0.58, 0.92, 0.46, 0.74, 0.36, 0.8, 0.52, 0.9, 0.44, 0.68,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: _amps.asMap().entries.map((MapEntry<int, double> e) {
          final double pos = e.key / (_amps.length - 1);
          final bool on = pos <= played;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.only(left: 1.5),
              height: (height * e.value).clamp(2.0, height),
              color: on ? accent : id.line,
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The maker: the screen where a reel is built
// ---------------------------------------------------------------------------
class CassetteReelMaker extends StatelessWidget {
  const CassetteReelMaker({super.key, this.screenHeight = 900, this.style = ReelStyle.art});
  final double screenHeight;
  final ReelStyle style;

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
                  const _Bar(),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _Stage(id, style: style),
                            IdSectionHeader(id, 'المقطع', number: '٠١', trailing: '١٧ ثانية'),
                            _Segment(id),
                            IdSectionHeader(id, 'الشكل', number: '٠٢', trailing: '٣ أشكال'),
                            _Styles(id, selected: style),
                            IdSectionHeader(id, 'الكادر', number: '٠٣'),
                            _Options(id),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: id.accent,
                                        borderRadius: BorderRadius.circular(id.radiusSmall + 2),
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(color: id.accentAlt, offset: const Offset(3, 3)),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: <Widget>[
                                          Glyph(G.play, size: 12, color: id.onAccent),
                                          const SizedBox(width: 6),
                                          Text('اعمل الكليب',
                                              style: id.body(12, color: id.onAccent, weight: FontWeight.w800)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    height: 44,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(id.radiusSmall + 2),
                                      border: Border.all(color: id.line, width: id.borderWidth),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Glyph(G.download, size: 12, color: id.text),
                                        const SizedBox(width: 6),
                                        Text('نزّل',
                                            style: id.body(11, color: id.text, weight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
                              child: Row(
                                children: <Widget>[
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text('١٠٨٠ × ١٩٢٠',
                                        style: id.mono(8, color: id.muted)),
                                  ),
                                  Text(' بكسل · من غير علامة مائية',
                                      style: id.body(8.5, color: id.muted)),
                                ],
                              ),
                            ),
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

class _Bar extends StatelessWidget {
  const _Bar();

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
            child: Center(child: Glyph(G.next, size: 13, color: id.text, mirror: false)),
          ),
          const Spacer(),
          Text(Ar.reelsClip, style: id.display(17, height: 1.1)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: id.accentAlt.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(4),
            ),
            // a ratio is laid out left to right even inside an Arabic line
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text('٩:١٦', style: id.label(9, color: id.accentAlt)),
            ),
          ),
        ],
      ),
    );
  }
}

/// The preview sits on a stage, the way a reel would look in a feed.
class _Stage extends StatelessWidget {
  const _Stage(this.id, {required this.style});
  final Identity id;
  final ReelStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(color: id.accent, borderRadius: BorderRadius.circular(3)),
                child: Text('معاينة', style: id.body(8, color: id.onAccent, weight: FontWeight.w800)),
              ),
              const Spacer(),
              Text('١٧ ثانية', style: id.label(8.5, color: id.muted)),
            ],
          ),
          const SizedBox(height: 9),
          Center(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(id.radiusSmall + 2),
                border: Border.all(color: id.line, width: id.borderWidth),
                boxShadow: <BoxShadow>[
                  BoxShadow(color: id.accent.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 6)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(id.radiusSmall),
                child: SizedBox(
                  width: 148,
                  height: 263,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: ReelFrame(style: style),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              Glyph(G.eq, size: 10, color: id.accentAlt),
              const SizedBox(width: 5),
              Text('بيتعمل دلوقتي', style: id.body(8.5, color: id.muted)),
              const Spacer(),
              // a range in Latin digits must not be re-ordered by the RTL line
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text('٠:٠٠ / ٠:١٧', style: id.mono(8.5, color: id.muted)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment(this.id);
  final Identity id;

  static const List<double> _amps = <double>[
    0.3, 0.55, 0.8, 0.42, 0.68, 0.95, 0.5, 0.28, 0.72, 0.38,
    0.85, 0.58, 0.32, 0.66, 0.9, 0.46, 0.26, 0.62, 0.8, 0.36,
    0.54, 0.88, 0.44, 0.7, 0.34, 0.76, 0.48, 0.86, 0.4, 0.64,
    0.3, 0.58, 0.82, 0.44, 0.7, 0.94, 0.52, 0.3, 0.74, 0.4,
  ];

  @override
  Widget build(BuildContext context) {
    // selection runs from bar 12 to bar 26, counted from the right edge
    const int start = 13;
    const int end = 18;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            decoration: id.card(fill: id.surfaceAlt, shadow: false),
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: 40,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: _amps.asMap().entries.map((MapEntry<int, double> e) {
                      final bool inside = e.key >= start && e.key < end;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(left: 1.5),
                          height: (40 * e.value).clamp(3.0, 40),
                          color: inside ? id.accent : id.line,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Text('من', style: id.body(8.5, color: id.muted)),
                    const SizedBox(width: 4),
                    Text('١:١٢', style: id.mono(9.5, color: id.accent)),
                    const SizedBox(width: 4),
                    Text('لـ', style: id.body(8.5, color: id.muted)),
                    const SizedBox(width: 4),
                    Text('١:٢٩', style: id.mono(9.5, color: id.accent)),
                    const Spacer(),
                    Text('الكورس · ١٧ ثانية', style: id.body(8.5, color: id.muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              IdChip(id, 'الكورس', filled: true, icon: G.bolt),
              const SizedBox(width: 6),
              IdChip(id, 'من الأول'),
              const SizedBox(width: 6),
              IdChip(id, 'آخر الأغنية'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Styles extends StatelessWidget {
  const _Styles(this.id, {required this.selected});
  final Identity id;
  final ReelStyle selected;

  static const List<List<Object>> _items = <List<Object>>[
    <Object>['صورة وكلمة', ReelStyle.art],
    <Object>['بوستر', ReelStyle.poster],
    <Object>['شريط', ReelStyle.tape],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _items.map((List<Object> it) {
          final bool on = it[1] == selected;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Column(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(id.radiusSmall + 2),
                      border: Border.all(
                          color: on ? id.accent : id.line, width: on ? 2 : id.borderWidth),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(id.radiusSmall - 1),
                      child: SizedBox(
                        height: 96,
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: ReelFrame(style: it[1] as ReelStyle),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(it[0] as String,
                      style: id.body(9,
                          color: on ? id.accent : id.muted,
                          weight: on ? FontWeight.w800 : FontWeight.w400)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: <Widget>[
          _row('الكلمات تتحرك مع الأغنية', 'كل كلمة تنوّر في وقتها', true),
          const SizedBox(height: 7),
          _row('اللوجو في الكادر', 'صغير في الركن، مش في نص الكلام', true),
          const SizedBox(height: 7),
          _row('الكلام الوسخ بيتشال', 'الكلمات الخارجة بتتقص من الكليب لوحدها', false),
        ],
      ),
    );
  }

  Widget _row(String title, String hint, bool on) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: id.body(10.5, weight: FontWeight.w700, height: 1.2)),
                const SizedBox(height: 1),
                Text(hint, style: id.body(8, color: id.muted, height: 1.2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 34,
            height: 19,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: on ? id.accent : id.line,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Align(
              alignment: on ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: on ? id.onAccent : id.muted,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
