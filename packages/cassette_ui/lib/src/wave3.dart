import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'main.dart' show G, Glyph, Grain;

const Identity _id = kCassette;

/// Full lyrics with karaoke: the line being sung is the biggest thing on the
/// screen, what is already sung is behind you, and every hard word can be
/// explained without leaving the song.
class CassetteKaraokeScreen extends StatelessWidget {
  const CassetteKaraokeScreen({super.key, this.screenHeight = 780});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(),
                  const _SongHead(),
                  const SizedBox(height: 6),
                  const _Toggles(),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            for (final _Line l in _lines) _LyricLine(line: l),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const _Foot(),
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
  const _Bar({this.title = 'الكلمات'});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border.all(color: _id.line, width: _id.borderWidth),
              borderRadius: BorderRadius.circular(_id.radiusSmall),
            ),
            child: Center(child: Glyph(G.chevron, size: 13, color: _id.text, mirror: false)),
          ),
          const Spacer(),
          Text(title, style: _id.display(16, height: 1.1)),
          const Spacer(),
          if (title == 'الكلمات') IdChip(_id, 'كاريوكي', filled: true, icon: G.mic) else SizedBox(width: 30),
        ],
      ),
    );
  }
}

class _SongHead extends StatelessWidget {
  const _SongHead();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_id.radiusSmall),
              border: Border.all(color: _id.line, width: _id.borderWidth),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
              child: Image.asset('assets/covers/hamo3.jpg', fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('عيال جديدة لانج',
                    style: _id.body(13, color: _id.text, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('حمو المرشدي · كلمات مظبوطة على الثانية',
                    style: _id.body(8.5, color: _id.muted, height: 1.2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Toggles extends StatelessWidget {
  const _Toggles();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        children: <Widget>[
          IdChip(_id, 'عربي', filled: true),
          const SizedBox(width: 6),
          IdChip(_id, 'ترجمة', icon: G.text),
          const SizedBox(width: 6),
          IdChip(_id, 'اشرح الكلام', icon: G.spark),
        ],
      ),
    );
  }
}

class _Line {
  const _Line(this.text, {this.state = 'next', this.at, this.note});
  final String text;
  final String state; // sung | now | next
  final String? at;
  final String? note;
}

const List<_Line> _lines = <_Line>[
  _Line('بنلف الشوارع', state: 'sung'),
  _Line('وعيال جديدة لانج', state: 'sung'),
  _Line('بنلف الشوارع', state: 'now', at: '١:١٢', note: '«بنلف» يعني بنتمشى من غير هدف'),
  _Line('والليل بيقول كلام', state: 'next'),
  _Line('عيال جديدة لانج', state: 'next'),
  _Line('على الشريط القديم', state: 'next'),
  _Line('وعشان بحبك', state: 'next'),
];

class _LyricLine extends StatelessWidget {
  const _LyricLine({required this.line});
  final _Line line;

  @override
  Widget build(BuildContext context) {
    final bool now = line.state == 'now';
    final bool sung = line.state == 'sung';
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: now
          ? BoxDecoration(
              color: _id.surfaceAlt,
              borderRadius: BorderRadius.circular(_id.radiusSmall),
              border: Border(right: BorderSide(color: _id.accentAlt, width: 3)),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (line.at != null)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 3),
              child: Text(line.at!, style: _id.mono(8.5, color: _id.accentAlt)),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  line.text,
                  style: now
                      ? _id.display(23, color: _id.accentAlt, height: 1.15)
                      : _id.body(15,
                          color: sung ? _id.muted.withValues(alpha: 0.55) : _id.text,
                          weight: now ? FontWeight.w700 : FontWeight.w400,
                          height: 1.3),
                ),
                if (line.note != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(line.note!, style: _id.body(9, color: _id.muted, height: 1.3)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExplainCard extends StatelessWidget {
  const _ExplainCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(11),
      decoration: _id.card(fill: _id.surfaceAlt),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: _id.accent, shape: BoxShape.circle),
            child: Center(child: Glyph(G.spark, size: 12, color: _id.onAccent)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('«لانج» يعني إيه؟',
                    style: _id.body(11, color: _id.text, weight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('لانج = الطقم، أو الشلة اللي بتبقى مع بعض على طول. وجاية من «lounge».',
                    style: _id.body(9, color: _id.muted, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: _id.surface,
        border: Border(top: BorderSide(color: _id.line, width: 0.8)),
      ),
      child: Column(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              children: <Widget>[
                Container(height: 4, color: _id.line),
                Row(
                  children: <Widget>[
                    Expanded(flex: 36, child: Container(height: 4, color: _id.accentAlt)),
                    const Spacer(flex: 64),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              // current time first, so in RTL it sits on the right, where the
              // bar starts filling. Same order as the player.
              Text('١:١٢', style: _id.mono(9, color: _id.accentAlt, weight: FontWeight.w700)),
              const SizedBox(width: 5),
              Text('/', style: _id.mono(9, color: _id.muted)),
              const SizedBox(width: 5),
              Text('٣:١٧', style: _id.mono(9, color: _id.muted)),
              const Spacer(),
              Text('-٢:٠٥', style: _id.mono(8, color: _id.muted.withValues(alpha: 0.8))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _TransportButton(glyph: G.next, size: 34),
              const SizedBox(width: 10),
              _TransportButton(glyph: G.pause, size: 46, filled: true),
              const SizedBox(width: 10),
              _TransportButton(glyph: G.next, mirror: true, size: 34),
              const Spacer(),
              IdChip(_id, 'تكبير الخط', icon: G.text),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransportButton extends StatelessWidget {
  const _TransportButton({
    required this.glyph,
    this.size = 34,
    this.filled = false,
    this.mirror = false,
  });
  final G glyph;
  final double size;
  final bool filled;
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled ? _id.accent : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: filled ? _id.accent : _id.line,
          width: _id.borderWidth,
        ),
      ),
      child: Center(
        child: Glyph(
          glyph,
          size: filled ? 15 : 12,
          color: filled ? _id.onAccent : _id.text,
          mirror: mirror,
        ),
      ),
    );
  }
}

/// The card you send someone: one lyric, one cover, and the app's mark small
/// enough that it never competes with the line.
class CassetteShareCardScreen extends StatelessWidget {
  const CassetteShareCardScreen({super.key, this.screenHeight = 462});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'كارت الأغنية'),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        IdChip(_id, 'كارت', filled: true),
                        const SizedBox(width: 6),
                        IdChip(_id, 'ستوري ٩:١٦'),
                        const Spacer(),
                        Text('اسحب لتغيير السطر', style: _id.label(8.5, color: _id.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _ShareCard(),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        IdButton(_id, 'ابعتها'),
                        const SizedBox(width: 8),
                        IdButton(_id, 'احفظها', icon: G.download, primary: false),
                        const Spacer(),
                        IdChip(_id, '٢٤ أغنية اتبعتت الشهر ده', icon: G.heart),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareCard extends StatelessWidget {
  const _ShareCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: _id.surfaceAlt,
        borderRadius: BorderRadius.circular(_id.radiusCard),
        border: Border.all(color: _id.line, width: _id.borderWidth),
      ),
      child: Column(
        children: <Widget>[
          Stack(
            children: <Widget>[
              SizedBox(
                height: 190,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      // the song's own artwork, blurred: the card keeps its colour
                      ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                        child: Image.asset('assets/covers/hamo3.jpg', fit: BoxFit.cover),
                      ),
                      Container(color: _id.bg.withValues(alpha: 0.55)),
                      // and the artwork whole, square for square, so the title
                      // printed on it is never cut in half
                      Center(
                        child: Container(
                          width: 142,
                          height: 142,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(_id.radiusSmall),
                            border: Border.all(color: _id.line, width: _id.borderWidth),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
                            child: Image.asset('assets/covers/hamo3.jpg', fit: BoxFit.contain),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  color: _id.bg.withValues(alpha: 0.82),
                  child: Text('كاسيت', style: _id.display(11, color: _id.accentAlt, height: 1.0)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('«بنلف الشوارع وعيال جديدة لانج»',
                    style: _id.display(19, color: _id.text, height: 1.25)),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Text('عيال جديدة لانج — حمو المرشدي',
                        style: _id.body(9.5, color: _id.muted)),
                    const Spacer(),
                    Text('١:١٢', style: _id.mono(9, color: _id.accentAlt)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < 22; i++) ...<Widget>[
                      Container(
                        width: i.isEven ? 2.0 : 3.0,
                        height: 8 + ((i * 13) % 9).toDouble(),
                        color: i < 9 ? _id.accentAlt : _id.muted.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 2.5),
                    ],
                    const Spacer(),
                    Text('كاسيت · اسمعها كاملة',
                        style: _id.body(7.5, color: _id.muted)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sleep timer: pick a length, and the sound goes down before it stops so it
/// does not cut a song in half.
class CassetteSleepSheet extends StatelessWidget {
  const CassetteSleepSheet({super.key, this.screenHeight = 322});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg.withValues(alpha: 0.96),
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
              decoration: BoxDecoration(
                color: _id.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border(top: BorderSide(color: _id.line, width: _id.borderWidth)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: _id.muted.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Text('مؤقت النوم', style: _id.display(18, height: 1.1)),
                      const Spacer(),
                      IdChip(_id, '٣٠ دقيقة', filled: true),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('الصوت بيهدى آخر دقيقة، فمش بيقطع الأغنية في نصها.',
                      style: _id.body(9, color: _id.muted, height: 1.3)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      IdChip(_id, '١٥ دقيقة'),
                      IdChip(_id, '٣٠ دقيقة', filled: true),
                      IdChip(_id, '٤٥ دقيقة'),
                      IdChip(_id, 'ساعة'),
                      IdChip(_id, 'لما الأغنية تخلص'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: _id.card(fill: _id.surfaceAlt, shadow: false),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('الهدوء التدريجي',
                                  style: _id.body(11, color: _id.text, weight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text('آخر دقيقة تنزل من الصوت لصفر.',
                                  style: _id.body(8.5, color: _id.muted, height: 1.25)),
                            ],
                          ),
                        ),
                        const _SwitchInline(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      IdButton(_id, 'ابدأ المؤقت'),
                      const SizedBox(width: 8),
                      IdButton(_id, 'إلغاء', primary: false),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchInline extends StatelessWidget {
  const _SwitchInline();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 21,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: _id.accent,
        border: Border.all(color: _id.accent, width: _id.borderWidth),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(color: _id.onAccent, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Ask for a playlist in plain Egyptian Arabic. The app shows what it
/// understood before it shows the songs, so a wrong reading is one tap away.
class CassetteAskScreen extends StatelessWidget {
  const CassetteAskScreen({super.key, this.screenHeight = 522});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'اطلب قائمة'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: _id.card(fill: _id.surfaceAlt),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'عايز حاجة هادية من مكتبتي، مصري، ومش طويلة',
                              style: _id.body(12.5, color: _id.text, height: 1.35),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(color: _id.accent, shape: BoxShape.circle),
                            child: Center(child: Glyph(G.mic, size: 12, color: _id.onAccent)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: Row(
                      children: <Widget>[
                        Text('فهمت من كلامك', style: _id.label(9, color: _id.muted)),
                        const Spacer(),
                        Text('دوس على أي واحدة تغيّرها',
                            style: _id.body(8, color: _id.muted.withValues(alpha: 0.8))),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        IdChip(_id, 'هادي', filled: true, icon: G.moon),
                        IdChip(_id, 'من مكتبتي', filled: true),
                        IdChip(_id, 'مصري', filled: true),
                        IdChip(_id, 'أقل من ٤ دقايق', filled: true),
                        IdChip(_id, 'غيّرها', icon: G.spark),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: _id.card(fill: _id.accentAlt, shadow: false),
                      child: Row(
                        children: <Widget>[
                          Text('١٤ أغنية', style: _id.display(20, color: _id.bg, height: 1.1)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('٥٢ دقيقة · كلها بتيجي أوفلاين في ٦١ ميجا',
                                style: _id.body(8.5, color: _id.bg, height: 1.25)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: _id.bg,
                              borderRadius: BorderRadius.circular(_id.radiusSmall),
                            ),
                            child: Row(
                              children: <Widget>[
                                Glyph(G.heart, size: 10, color: _id.accentAlt),
                                const SizedBox(width: 5),
                                Text('احفظها',
                                    style: _id.body(9.5, color: _id.accentAlt, weight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          children: <Widget>[
                            IdTrackRow(_id,
                                index: '٠١',
                                title: 'تملي معاك',
                                artist: 'عمرو دياب',
                                duration: '٣:٤٤',
                                mb: '٤.٣',
                                cover: 'assets/covers/amrdiab.jpg'),
                            IdTrackRow(_id,
                                index: '٠٢',
                                title: 'يا ساتر يا رب',
                                artist: 'تامر حسني',
                                duration: '٣:٥٢',
                                mb: '٤.٤',
                                cover: 'assets/covers/tamer.jpg'),
                            IdTrackRow(_id,
                                index: '٠٣',
                                title: 'قبل ما تقولي',
                                artist: 'حمو المرشدي',
                                duration: '٣:٤١',
                                mb: '٤.٥',
                                cover: 'assets/covers/hamo4.jpg'),
                            IdTrackRow(_id,
                                index: '٠٤',
                                title: 'الولا حمو جه',
                                artist: 'حمو المرشدي',
                                duration: '٣:٤٤',
                                mb: '٤.٢',
                                cover: 'assets/covers/hamo2.jpg'),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    decoration: BoxDecoration(
                      color: _id.surface,
                      border: Border(top: BorderSide(color: _id.line, width: 0.8)),
                    ),
                    child: Row(
                      children: <Widget>[
                        IdChip(_id, 'قائمة بتكبر لوحدها', icon: G.spark),
                        const Spacer(),
                        IdButton(_id, 'اسمعها', icon: G.play),
                      ],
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

/// Guess the song: a few seconds of tape, four names, and a score that keeps
/// you honest about how well you actually know your own library.
class CassetteGuessScreen extends StatelessWidget {
  const CassetteGuessScreen({super.key, this.screenHeight = 452});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'خمّن الأغنية'),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                    child: Row(
                      children: <Widget>[
                        IdChip(_id, '٦ صح من ٧', filled: true, icon: G.bolt),
                        const SizedBox(width: 6),
                        IdChip(_id, '٣ ورا بعض'),
                        const Spacer(),
                        Text('سؤال ٨ من ١٠', style: _id.body(8.5, color: _id.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    decoration: _id.card(fill: _id.surfaceAlt),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text('٠:٠٤', style: _id.mono(11, color: _id.accentAlt, weight: FontWeight.w700)),
                            const SizedBox(width: 6),
                            Text('/', style: _id.mono(11, color: _id.muted)),
                            const SizedBox(width: 6),
                            Text('٠:١٢', style: _id.mono(11, color: _id.muted)),
                            const Spacer(),
                            Text('مقطع من نص الأغنية',
                                style: _id.body(8.5, color: _id.muted)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            for (int i = 0; i < 26; i++) ...<Widget>[
                              Container(
                                width: i.isEven ? 3.0 : 4.0,
                                height: 10 + ((i * 17) % 22).toDouble(),
                                color: i < 10
                                    ? _id.accentAlt
                                    : _id.muted.withValues(alpha: 0.45),
                              ),
                              const SizedBox(width: 3),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            IdChip(_id, 'اسمع تاني', icon: G.play),
                            const SizedBox(width: 6),
                            IdChip(_id, '٣ محاولات لسه'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(child: _GuessOption('عيال جديدة لانج', 'حمو المرشدي', right: true)),
                            const SizedBox(width: 8),
                            Expanded(child: _GuessOption('تملي معاك', 'عمرو دياب')),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(child: _GuessOption('يا ساتر يا رب', 'تامر حسني')),
                            const SizedBox(width: 8),
                            Expanded(child: _GuessOption('الولا حمو جه', 'حمو المرشدي')),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: _id.card(fill: _id.surface, shadow: false),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(color: _id.accentAlt, shape: BoxShape.circle),
                            child: Center(child: Glyph(G.bolt, size: 12, color: _id.bg)),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text('صح، دي «عيال جديدة لانج»',
                                    style: _id.body(11, color: _id.text, weight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text('جاوبتها في ٢ ثانية، وهو أسرع من المرة اللي فاتت.',
                                    style: _id.body(8.5, color: _id.muted, height: 1.25)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    decoration: BoxDecoration(
                      color: _id.surface,
                      border: Border(top: BorderSide(color: _id.line, width: 0.8)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Text('أصعب حاجة جت في مكتبتك', style: _id.label(9, color: _id.muted)),
                        const Spacer(),
                        IdButton(_id, 'اللي بعدها'),
                      ],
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

class _GuessOption extends StatelessWidget {
  const _GuessOption(this.title, this.artist, {this.right = false});
  final String title;
  final String artist;
  final bool right;

  @override
  Widget build(BuildContext context) {
    final Color fill = right ? _id.accentAlt : _id.surfaceAlt;
    final Color ink = right ? _id.bg : _id.text;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(_id.radiusSmall),
        border: Border.all(color: _id.line, width: _id.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _id.body(11, color: ink, weight: FontWeight.w700, height: 1.2)),
          const SizedBox(height: 2),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _id.body(8.5, color: right ? _id.bg : _id.muted, height: 1.2)),
              ),
              if (right) Text('إجابتك', style: _id.body(7.5, color: _id.bg, weight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Listening together: everyone hears the same second, and the screen says so
/// instead of leaving you to wonder whether it drifted.
class CassetteTogetherScreen extends StatelessWidget {
  const CassetteTogetherScreen({super.key, this.screenHeight = 418});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: _id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (_id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _Bar(title: 'اسمعوا مع بعض'),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        IdChip(_id, 'مباشر', filled: true, icon: G.signal),
                        const SizedBox(width: 6),
                        IdChip(_id, '٣ معاك'),
                        const Spacer(),
                        Text('٠٠:٤١:١٢', style: _id.mono(9, color: _id.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: _id.card(fill: _id.surfaceAlt),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(_id.radiusSmall),
                                border: Border.all(color: _id.line, width: _id.borderWidth),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
                                child: Image.asset('assets/covers/hamo3.jpg', fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text('عيال جديدة لانج',
                                      style: _id.body(13, color: _id.text, weight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text('حمو المرشدي', style: _id.body(9, color: _id.muted)),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: <Widget>[
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                            color: _id.accentAlt, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 5),
                                      Text('كل واحد بيسمع نفس الثانية',
                                          style: _id.body(8.5, color: _id.accentAlt)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: Stack(
                            children: <Widget>[
                              Container(height: 4, color: _id.line),
                              Row(
                                children: <Widget>[
                                  Expanded(flex: 41, child: Container(height: 4, color: _id.accent)),
                                  const Spacer(flex: 59),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            Text('١:٢١', style: _id.mono(9, color: _id.accentAlt)),
                            const SizedBox(width: 5),
                            Text('/', style: _id.mono(9, color: _id.muted)),
                            const SizedBox(width: 5),
                            Text('٣:١٧', style: _id.mono(9, color: _id.muted)),
                            const Spacer(),
                            Text('فرق التزامن ٠.٢ ثانية',
                                style: _id.body(8, color: _id.muted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        Text('معاك في الغرفة', style: _id.label(9, color: _id.muted)),
                        const Spacer(),
                        Text('٣ من الأصدقاء', style: _id.body(8.5, color: _id.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: <Widget>[
                        _Guest('مروان', 'assets/covers/amrdiab.jpg', host: true),
                        const SizedBox(width: 8),
                        _Guest('نور', 'assets/covers/hamo1.jpg'),
                        const SizedBox(width: 8),
                        _Guest('حسن', 'assets/covers/hamo4.jpg'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: _id.card(fill: _id.surface, shadow: false),
                      child: Row(
                        children: <Widget>[
                          Text('مروان', style: _id.body(9, color: _id.accentAlt, weight: FontWeight.w700)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text('«السطر ده أحلى حاجة في الأغنية»',
                                style: _id.body(9, color: _id.text, height: 1.3)),
                          ),
                          Glyph(G.heart, size: 12, color: _id.accent),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    decoration: BoxDecoration(
                      color: _id.surface,
                      border: Border(top: BorderSide(color: _id.line, width: 0.8)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: _id.accent, shape: BoxShape.circle),
                          child: Center(child: Glyph(G.pause, size: 13, color: _id.onAccent)),
                        ),
                        const Spacer(),
                        IdButton(_id, 'ابعت الدعوة'),
                        const SizedBox(width: 6),
                        IdButton(_id, 'اسمع لوحدك', primary: false),
                      ],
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

class _Guest extends StatelessWidget {
  const _Guest(this.name, this.cover, {this.host = false});
  final String name;
  final String cover;
  final bool host;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: host ? _id.accentAlt : _id.line,
              width: host ? 2 : _id.borderWidth,
            ),
          ),
          child: ClipOval(child: Image.asset(cover, fit: BoxFit.cover)),
        ),
        const SizedBox(height: 3),
        Text(name, style: _id.body(8, color: _id.muted)),
      ],
    );
  }
}
