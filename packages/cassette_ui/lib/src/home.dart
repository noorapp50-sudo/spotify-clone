import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'mark.dart';
import 'main.dart' show G, Glyph, Grain;
import 'strings.dart';

/// The Home screen of «كاسيت», built the way the app will be built: an
/// [Identity] plus the shared components plus [Ar]. Nothing here is a mock —
/// every block below is a component the other screens will reuse.
class CassetteHomeSystem extends StatelessWidget {
  const CassetteHomeSystem({super.key, this.screenHeight = 800});

  /// Logical height to lay out into. 800 shows the phone viewport; a taller
  /// value unrolls the whole page so the review can see everything at once.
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
                  _StatusBar(id),
                  _BrandBar(id),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _TapeOfDay(id),
                            _Ticker(id),
                            const SizedBox(height: 10),
                            IdDataMeter(id,
                                used: '٤٨',
                                total: '٢٠٠',
                                percent: 0.24,
                                caption: Ar.dataSaved,
                                action: Ar.dataDetails),
                            const SizedBox(height: 10),
                            IdSearchField(id, hint: Ar.askInArabic),
                            const SizedBox(height: 4),
                            IdSectionHeader(id, Ar.tapePicks, number: '٠١', trailing: Ar.seeAll),
                            IdTrackRow(id,
                                index: '٠١',
                                title: 'الولا حمو جه',
                                artist: 'حمو المرشدي',
                                duration: '٣:٤٣',
                                mb: '٤.٥',
                                cover: 'assets/covers/hamo2.jpg',
                                active: true),
                            IdTrackRow(id,
                                index: '٠٢',
                                title: 'تملي معاك',
                                artist: 'عمرو دياب',
                                duration: '٤:٢٩',
                                mb: '٥.٤',
                                oneVersion: true,
                                cover: 'assets/covers/amrdiab.jpg'),
                            IdTrackRow(id,
                                index: '٠٣',
                                title: 'عيال جديدة لانج',
                                artist: 'حمو المرشدي',
                                duration: '٣:١٧',
                                mb: '٣.٩',
                                cover: 'assets/covers/hamo4.jpg'),
                            IdSectionHeader(id, Ar.more, number: '٠٢', trailing: '٦ من ٣٠'),
                            _FeatureGrid(id),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IdMiniPlayer(id,
                      title: 'عيال جديدة لانج',
                      artist: 'حمو المرشدي',
                      time: '١:١٢ / ٣:١٧',
                      cover: 'assets/covers/hamo3.jpg'),
                  IdNavBar(id),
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
// Shell
// ---------------------------------------------------------------------------
class _StatusBar extends StatelessWidget {
  const _StatusBar(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 2),
      child: Row(
        children: <Widget>[
          Text('٩:٤١', style: id.mono(11, color: id.text, weight: FontWeight.w700)),
          const Spacer(),
          Glyph(G.signal, size: 13, color: id.text),
          const SizedBox(width: 4),
          Glyph(G.wifi, size: 13, color: id.text),
          const SizedBox(width: 4),
          Glyph(G.battery, size: 14, color: id.text),
        ],
      ),
    );
  }
}

class _BrandBar extends StatelessWidget {
  const _BrandBar(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Row(
        children: <Widget>[
          // the mark, drawn from geometry so it stays sharp at every size
          const CassetteMark(width: 46),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(id.name, style: id.display(22, height: 1.0)),
              const SizedBox(height: 1),
              Text(Ar.hello, style: id.body(8.5, color: id.muted, height: 1.1)),
            ],
          ),
          const Spacer(),
          IdChip(id, Ar.noAccount, icon: G.bolt),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tape of the day
// ---------------------------------------------------------------------------
class _TapeOfDay extends StatelessWidget {
  const _TapeOfDay(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      decoration: id.card(fill: id.surfaceAlt),
      child: Column(
        children: <Widget>[
          // label row, like the printed header of a cassette sleeve
          Container(
            padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: id.line, width: id.borderWidth)),
            ),
            child: Row(
              children: <Widget>[
                Transform.rotate(
                  angle: -0.04,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: id.accentAlt,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: id.accent, offset: const Offset(2.5, 2.5)),
                      ],
                    ),
                    child: Text(Ar.tapeOfDay,
                        style: id.body(10, color: id.bg, weight: FontWeight.w700, height: 1.05)),
                  ),
                ),
                const Spacer(),
                Text('الجانب أ · ٤٥ دقيقة', style: id.label(8.5, color: id.muted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(id.radiusSmall),
                  child: Image.asset('assets/covers/hamo1.jpg',
                      width: 80, height: 80, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text('حمو المرشدي',
                          style: id.body(9.5, color: id.accentAlt, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text('اخوك جايبها م الصفر',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: id.display(18, height: 1.34)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            child: Row(
              children: <Widget>[
                IdChip(id, Ar.fromChorus, icon: G.next),
                const SizedBox(width: 5),
                IdChip(id, '٢.٦ ${Ar.megabyte}', filled: true),
                const SizedBox(width: 5),
                IdChip(id, Ar.oneVersion, icon: G.spark),
                const Spacer(),
                SizedBox(
                  width: 54,
                  height: 16,
                  child: CustomPaint(painter: _MiniBars(id)),
                ),
              ],
            ),
          ),
          // the tape itself: two reels, a stretched ribbon, and the transport
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: CustomPaint(painter: _TapeWindow(id)),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: id.accent,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(color: id.accentAlt.withValues(alpha: 0.30), offset: const Offset(0, 3), blurRadius: 10),
                    ],
                  ),
                  child: Center(child: Glyph(G.play, size: 18, color: id.onAccent)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TapeWindow extends CustomPainter {
  _TapeWindow(this.id);
  final Identity id;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(id.radiusSmall),
    );
    canvas.drawRRect(body, Paint()..color = id.bg);
    canvas.drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = id.borderWidth
          ..color = id.line);

    final double cy = size.height / 2;
    final double r = 9;
    final Paint reelFill = Paint()..color = id.surfaceAlt;
    final Paint reelLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = id.accent;

    final Offset left = Offset(size.width * 0.30, cy);
    final Offset right = Offset(size.width * 0.70, cy);
    for (final Offset c in <Offset>[left, right]) {
      canvas.drawCircle(c, r, reelFill);
      canvas.drawCircle(c, r, reelLine);
      // three spokes so the reel reads as a reel and not a dot
      for (int i = 0; i < 3; i++) {
        final double a = (i * 2 * 3.14159 / 3) - 1.0;
        canvas.drawLine(c, c + Offset.fromDirection(a, r - 2),
            Paint()
              ..strokeWidth = 1.2
              ..color = id.accentAlt);
      }
    }
    canvas.drawLine(left + Offset(r, 0), right - Offset(r, 0),
        Paint()
          ..strokeWidth = 2.4
          ..color = id.accent.withValues(alpha: 0.55));
  }

  @override
  bool shouldRepaint(covariant _TapeWindow old) => old.id != id;
}

class _Ticker extends StatelessWidget {
  const _Ticker(this.id);
  final Identity id;

  static const String _line =
      'الولا حمو جه   ·   تملي معاك   ·   يا بنت الإيه   ·   اركب الدبابه   ·   صباحك بيور   ·   عيال جديدة لانج   ·   عشان بحبك   ·';

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      margin: const EdgeInsets.only(top: 12),
      color: id.accent,
      child: ClipRect(
        child: Center(
          child: Text(_line,
              maxLines: 1,
              style: id.body(11, color: id.onAccent, weight: FontWeight.w700, height: 1.0)),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Radios
// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
// Feature entry points: where the rest of the thirty live
// ---------------------------------------------------------------------------
class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid(this.id);
  final Identity id;

  static const List<List<Object>> _tiles = <List<Object>>[
    <Object>[Ar.askPlaylist, 'قائمة على مزاجك', G.spark],
    <Object>[Ar.syncedLyrics, 'كاريوكي وترجمة', G.text],
    <Object>[Ar.listenTogether, 'أغنية واحدة للكل', G.eq],
    <Object>[Ar.guessSong, '١٠ ثواني وخمّن', G.play],
    <Object>[Ar.shareCard, 'كارت للمشاركة', G.grid],
    <Object>[Ar.deepCuts, 'حاجات حبيتها ونسيتها', G.moon],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: <Widget>[
          for (int r = 0; r < _tiles.length; r += 2)
            Padding(
              padding: EdgeInsets.only(bottom: r + 2 < _tiles.length ? 8 : 0),
              child: Row(
                children: <Widget>[
                  Expanded(child: _tile(_tiles[r])),
                  const SizedBox(width: 8),
                  Expanded(child: _tile(_tiles[r + 1])),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _tile(List<Object> t) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
      decoration: id.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: id.accentAlt.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(child: Glyph(t[2] as G, size: 12, color: id.accentAlt)),
          ),
          const SizedBox(height: 7),
          Text(t[0] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: id.body(10.5, weight: FontWeight.w700, height: 1.15)),
          const SizedBox(height: 2),
          Text(t[1] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: id.body(8, color: id.muted, height: 1.15)),
        ],
      ),
    );
  }
}

/// A small waveform used where a block would otherwise be empty: it says
/// "sound" without spending a label on it.
class _MiniBars extends CustomPainter {
  _MiniBars(this.id);
  final Identity id;

  static const List<double> _h = <double>[0.3, 0.6, 0.45, 0.85, 1.0, 0.55, 0.35, 0.7, 0.5, 0.9, 0.4];

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / _h.length;
    for (int i = 0; i < _h.length; i++) {
      final double h = _h[i] * size.height;
      final double x = size.width - step * i - step; // RTL
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, size.height - h, step * 0.5, h), const Radius.circular(1)),
        Paint()..color = i > 6 ? id.accentAlt : id.accent,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniBars old) => old.id != id;
}
