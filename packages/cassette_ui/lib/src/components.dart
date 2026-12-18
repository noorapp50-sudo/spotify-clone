import 'package:flutter/material.dart';

import 'identity.dart';
import 'main.dart' show G, Glyph, Grain;
import 'strings.dart';

/// One set of components, three skins. Everything here reads an [Identity];
/// nothing here knows which direction it is drawing.
///
/// If a component needs a decision the tokens cannot express, it becomes a
/// token, not an `if (id.key == ...)`.


/// A cover that can be either a bundled asset or a live URL. Real catalogue
/// artwork arrives as a URL; the identity's demo art is an asset.
Widget idCover(String path,
    {required double width, required double height, double radius = 12, BoxFit fit = BoxFit.cover}) {
  final Widget image = path.startsWith('http')
      ? Image.network(
          path,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
              Container(width: width, height: height, color: kCassette.surfaceAlt),
        )
      : Image.asset(path, width: width, height: height, fit: fit);
  return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
}

class IdSectionHeader extends StatelessWidget {
  const IdSectionHeader(this.id, this.title, {super.key, this.number, this.trailing});
  final Identity id;
  final String title;
  final String? number;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: <Widget>[
          if (number != null) ...<Widget>[
            Text(number!, style: id.body(11, color: id.accent, weight: FontWeight.w800)),
            const SizedBox(width: 8),
          ],
          Text(title, style: id.display(18, height: 1.1)),
          const SizedBox(width: 10),
          Expanded(child: Container(height: id.borderWidth * 0.7, color: id.line)),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 8),
            Text(trailing!, style: id.body(9, color: id.accent, weight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}

class IdChip extends StatelessWidget {
  const IdChip(this.id, this.text, {super.key, this.icon, this.filled = false, this.trailing});
  final Identity id;
  final String text;
  final G? icon;
  final bool filled;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final Color fg = filled ? id.onAccent : id.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: id.pill(fill: filled ? id.accent : null),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Glyph(icon!, size: 9, color: fg),
            const SizedBox(width: 4),
          ],
          Text(text, style: id.body(9.5, color: fg, weight: FontWeight.w700, height: 1.1)),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 4),
            Text(trailing!, style: id.mono(8, color: filled ? id.onAccent : id.muted)),
          ],
        ],
      ),
    );
  }
}

class IdButton extends StatelessWidget {
  const IdButton(this.id, this.label, {super.key, this.icon, this.primary = true});
  final Identity id;
  final String label;
  final G? icon;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: primary ? id.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(id.radiusSmall + 2),
        border: Border.all(color: primary ? id.accent : id.line, width: id.borderWidth),
        boxShadow: <BoxShadow>[
          if (id.hardShadow && primary)
            BoxShadow(color: id.line, offset: id.shadowOffset, blurRadius: 0),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Glyph(icon!, size: 10, color: primary ? id.onAccent : id.text),
            const SizedBox(width: 5),
          ],
          Text(label,
              style: id.body(10.5,
                  color: primary ? id.onAccent : id.text, weight: FontWeight.w700, height: 1.1)),
        ],
      ),
    );
  }
}

class IdTrackRow extends StatelessWidget {
  const IdTrackRow(this.id,
      {super.key,
      required this.index,
      required this.title,
      required this.artist,
      required this.duration,
      required this.mb,
      this.oneVersion = false,
      this.active = false,
      this.cover});
  final Identity id;
  final String index;
  final String title;
  final String artist;
  final String duration;
  final String mb;
  final bool oneVersion;
  final bool active;
  final String? cover;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: id.card(
        fill: active ? (id.outlineOnly ? id.surfaceAlt : id.surfaceAlt) : null,
      ),
      child: Row(
        children: <Widget>[
          if (cover != null) ...<Widget>[
            idCover(cover!, width: 38, height: 38, radius: id.radiusSmall),
            const SizedBox(width: 8),
          ] else ...<Widget>[
            Text(index, style: id.body(9, color: id.muted)),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: id.body(12.5, weight: FontWeight.w700, height: 1.15)),
                const SizedBox(height: 2),
                Row(children: <Widget>[
                  Flexible(
                    child: Text(artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: id.body(9, color: id.muted, height: 1.2)),
                  ),
                  if (oneVersion) ...<Widget>[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: id.accentAlt.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(Ar.oneVersion,
                          style: id.body(7.5, color: id.accentAlt, weight: FontWeight.w700, height: 1.1)),
                    ),
                  ],
                ]),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(duration, style: id.body(9.5, color: id.text)),
              const SizedBox(height: 2),
              Text('$mb ${Ar.megabyte}', style: id.body(8.5, color: id.muted, height: 1.1)),
            ],
          ),
        ],
      ),
    );
  }
}

class IdDataMeter extends StatelessWidget {
  const IdDataMeter(this.id,
      {super.key,
      required this.used,
      required this.total,
      required this.percent,
      this.caption,
      this.action});
  final Identity id;
  final String used;
  final String total;
  final double percent;
  final String? caption;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
      decoration: id.card(fill: id.surfaceAlt),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Glyph(G.bolt, size: 10, color: id.accent),
              const SizedBox(width: 6),
              Text(Ar.dataMonth, style: id.body(10.5, weight: FontWeight.w700)),
              const Spacer(),
              Text(used, style: id.mono(9.5, color: id.text)),
              Text(' من ', style: id.label(9, color: id.muted)),
              Text(total, style: id.mono(9.5, color: id.muted)),
              const SizedBox(width: 3),
              Text(Ar.megabyte, style: id.body(8.5, color: id.muted)),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Row(children: <Widget>[
              Expanded(
                  flex: (percent * 100).round().clamp(1, 99).toInt(),
                  child: Container(height: 5, color: id.accent)),
              Expanded(
                  flex: 100 - (percent * 100).round().clamp(1, 99).toInt(),
                  child: Container(height: 5, color: id.line)),
            ]),
          ),
          if (caption != null || action != null) ...<Widget>[
            const SizedBox(height: 7),
            Row(children: <Widget>[
              if (caption != null)
                Flexible(
                  child: Text(caption!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: id.body(8.5, color: id.muted)),
                ),
              const Spacer(),
              if (action != null)
                Text(action!, style: id.body(8.5, color: id.accent, weight: FontWeight.w700)),
            ]),
          ],
        ],
      ),
    );
  }
}

class IdSearchField extends StatelessWidget {
  const IdSearchField(this.id, {super.key, this.hint = Ar.searchHint});
  final Identity id;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Row(
        children: <Widget>[
          Glyph(G.search, size: 14, color: id.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: id.body(11, color: id.muted)),
          ),
          Glyph(G.mic, size: 14, color: id.muted),
        ],
      ),
    );
  }
}

/// Splits "1:12 / 3:17" into two Latin islands inside an RTL row, so the
/// current time lands on the right and the total on the left everywhere.
List<Widget> _clockPair(Identity id, String raw) {
  final List<String> parts = raw.split('/');
  if (parts.length != 2) {
    return <Widget>[
      Directionality(
        textDirection: TextDirection.ltr,
        child: Text(raw, style: id.mono(8, color: id.muted)),
      ),
    ];
  }
  // "1:12 من 3:17": the current time first, so in RTL it sits on the right,
  // and the word between them so the pair cannot be read backwards.
  return <Widget>[
    Text(parts[0].trim(), style: id.body(8, color: id.muted)),
    Text(' من ', style: id.body(8, color: id.muted)),
    Text(parts[1].trim(), style: id.body(8, color: id.muted)),
  ];
}

class IdMiniPlayer extends StatelessWidget {
  const IdMiniPlayer(this.id,
      {super.key,
      required this.title,
      required this.artist,
      required this.cover,
      this.time,
      this.progress = 0.33,
      this.isPlaying = true,
      this.onPlay,
      this.onNext,
      this.onPrevious});
  final Identity id;
  final String title;
  final String artist;

  /// "1:12 / 3:17". Kept apart from the artist so a Latin range inside an
  /// Arabic line cannot be re-ordered by the text engine.
  final String? time;
  final String cover;
  final double progress;
  final bool isPlaying;
  final VoidCallback? onPlay;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
      decoration: id.card(fill: id.surfaceAlt),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(id.radiusSmall),
            child: idCover(cover, width: 36, height: 36, radius: id.radiusSmall),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: id.body(11.5, weight: FontWeight.w700, height: 1.15)),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: id.body(8.5, color: id.muted, height: 1.2)),
                    ),
                    if (time != null) ...<Widget>[
                      Text(' · ', style: id.body(8.5, color: id.muted, height: 1.2)),
                      // Current time first, so in RTL it sits on the right like
                      // the player and the karaoke foot. The two numbers are
                      // separate boxes so the text engine cannot re-order them.
                      ..._clockPair(id, time!),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Transport, in the same order as the player and the karaoke foot:
          // forward sits on the right of the pause, back on the left. The
          // waveform that used to live here was decoration in the slot the
          // most-pressed button in a player belongs in.
          GestureDetector(
            onTap: onNext,
            child: Glyph(G.next, size: 15, color: id.text, mirror: false),
          ),
          const SizedBox(width: 9),
          GestureDetector(
            onTap: onPlay,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: id.accent, shape: BoxShape.circle),
              child: Center(
                  child: Glyph(isPlaying ? G.pause : G.play,
                      size: 9, color: id.onAccent, mirror: false)),
            ),
          ),
          const SizedBox(width: 9),
          GestureDetector(
            onTap: onPrevious,
            child: Glyph(G.next, size: 15, color: id.text, mirror: true),
          ),
        ],
      ),
    );
  }
}

class _MiniWave extends CustomPainter {
  _MiniWave(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const List<double> bars = <double>[0.4, 0.8, 0.5, 1.0, 0.6, 0.3, 0.9, 0.55, 0.7, 0.35, 0.65];
    final double step = size.width / bars.length;
    for (int i = 0; i < bars.length; i++) {
      final double h = bars[i] * size.height;
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(step * i, size.height / 2 - h / 2, step * 0.5, h),
              const Radius.circular(1)),
          Paint()..color = color.withOpacity(0.75));
    }
  }

  @override
  bool shouldRepaint(covariant _MiniWave old) => old.color != color;
}

class IdStatBars extends StatelessWidget {
  const IdStatBars(this.id, {super.key, required this.values, required this.labels, this.title});
  final Identity id;
  final List<double> values;
  final List<String> labels;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        children: <Widget>[
          if (title != null)
            Row(children: <Widget>[
              Text(title!, style: id.body(10.5, weight: FontWeight.w700)),
              const Spacer(),
              Text(Ar.lastSevenDays, style: id.body(8.5, color: id.muted)),
            ]),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: values.asMap().entries.map((MapEntry<int, double> e) {
                final bool today = e.key == values.length - 1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        Container(
                          height: 24 * e.value,
                          decoration: BoxDecoration(
                            color: today ? id.accent : id.line,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(labels[e.key],
                            style: id.body(7.5,
                                color: today ? id.accent : id.muted,
                                weight: FontWeight.w700,
                                height: 1.0)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class IdNavBar extends StatelessWidget {
  const IdNavBar(this.id, {super.key, this.activeIndex = 0});
  final Identity id;
  final int activeIndex;

  static const List<List<Object>> _items = <List<Object>>[
    <Object>[Ar.home, G.grid],
    <Object>[Ar.search, G.search],
    <Object>[Ar.library, G.library],
    <Object>[Ar.navTogether, G.radio],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: id.bgAlt,
        border: Border(top: BorderSide(color: id.line, width: id.borderWidth)),
      ),
      child: Row(
        children: _items.asMap().entries.map((MapEntry<int, List<Object>> e) {
          final bool active = e.key == activeIndex;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: active ? id.accent.withOpacity(id.outlineOnly ? 0.0 : 0.14) : Colors.transparent,
                    borderRadius: BorderRadius.circular(id.radiusSmall),
                    border: Border.all(
                        color: active && id.outlineOnly ? id.accent : Colors.transparent,
                        width: id.borderWidth),
                  ),
                  child: Glyph(e.value[1] as G, size: 14, color: active ? id.accent : id.muted),
                ),
                const SizedBox(height: 3),
                Text(e.value[0] as String,
                    style: id.body(8,
                        color: active ? id.accent : id.muted,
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

class IdEmptyState extends StatelessWidget {
  const IdEmptyState(this.id, {super.key, this.title = Ar.emptyTitle, this.hint = Ar.emptyHint});
  final Identity id;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: id.line, width: id.borderWidth),
            ),
            child: Center(child: Glyph(G.search, size: 14, color: id.muted)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: id.body(11, weight: FontWeight.w700, height: 1.2)),
                const SizedBox(height: 2),
                Text(hint, style: id.body(9, color: id.muted, height: 1.2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IdButton(id, Ar.search, icon: G.search, primary: false),
        ],
      ),
    );
  }
}

/// The sheet that proves the system: the same widgets, drawn by three identities.
class ComponentSheet extends StatelessWidget {
  const ComponentSheet(this.id, {super.key});
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: id.bg,
        child: Stack(
          children: <Widget>[
            if (id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
            Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Row(
                    children: <Widget>[
                      Text(id.name, style: id.display(26)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('نظام المكوّنات · نفس الويدجت بثلاث هويات',
                            style: id.body(9, color: id.muted)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ClipRect(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          IdSectionHeader(id, 'أزرار', number: '٠١', trailing: '٣ أنواع'),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(children: <Widget>[
                              IdButton(id, Ar.play, icon: G.play),
                              const SizedBox(width: 8),
                              IdButton(id, Ar.fromChorus, icon: G.next, primary: false),
                              const SizedBox(width: 8),
                              IdButton(id, Ar.download, icon: G.download, primary: false),
                            ]),
                          ),
                          IdSectionHeader(id, 'شرائح', number: '٠٢'),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(children: <Widget>[
                              IdChip(id, Ar.oneVersion, icon: G.spark),
                              const SizedBox(width: 6),
                              IdChip(id, '2.6 ${Ar.megabyte}', filled: true),
                              const SizedBox(width: 6),
                              IdChip(id, Ar.liveNow, icon: G.radio),
                            ]),
                          ),
                          IdSectionHeader(id, Ar.picks, number: '٠٣', trailing: Ar.syncedLyrics),
                          IdTrackRow(id,
                              index: '01',
                              title: 'عيال جديدة لانج',
                              artist: 'حمو المرشدي',
                              duration: '3:17',
                              mb: '3.9',
                              cover: 'assets/covers/hamo2.jpg',
                              active: true),
                          IdTrackRow(id,
                              index: '02',
                              title: 'تملي معاك',
                              artist: 'عمرو دياب',
                              duration: '4:29',
                              mb: '5.4',
                              oneVersion: true,
                              cover: 'assets/covers/amrdiab.jpg'),
                          const SizedBox(height: 6),
                          IdDataMeter(id,
                              used: '48',
                              total: '200',
                              percent: 0.24,
                              caption: Ar.dataSaved,
                              action: Ar.dataDetails),
                          const SizedBox(height: 10),
                          IdSearchField(id, hint: Ar.askInArabic),
                          const SizedBox(height: 10),
                          IdStatBars(id,
                              title: Ar.stats,
                              values: const <double>[0.4, 0.75, 0.25, 0.9, 0.55, 0.35, 0.7],
                              labels: const <String>['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']),
                          const SizedBox(height: 10),
                          IdEmptyState(id, title: Ar.emptyTitle, hint: Ar.emptyHint),
                        ],
                      ),
                    ),
                  ),
                ),
                IdMiniPlayer(id,
                    title: 'الولا حمو جه',
                    artist: 'حمو المرشدي · 1:12 / 3:43',
                    cover: 'assets/covers/hamo3.jpg'),
                IdNavBar(id),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Artwork for a playlist the app makes itself.
///
/// Playlists the catalogue does not ship with artwork get a cover built from
/// the identity instead of a stock photograph: nothing foreign printed on it,
/// and it still looks like a tape sleeve. The pattern is picked from the name,
/// so the same playlist always gets the same cover.
class IdPlaylistCover extends StatelessWidget {
  const IdPlaylistCover(this.id,
      {super.key, required this.name, this.size = 58, this.radius, this.fillWidth = false});
  final Identity id;
  final String name;
  final double size;
  final double? radius;

  /// Cards stretch their artwork to the card's width; rows keep it square.
  final bool fillWidth;

  @override
  Widget build(BuildContext context) {
    final int seed = name.codeUnits.fold<int>(7, (int a, int b) => (a * 31 + b) % 9973);
    final bool acid = seed % 2 == 0;
    final Color field = acid ? id.accentAlt : id.accent;
    final Color shell = id.text;
    final Color ink = acid ? id.bg : id.onAccent;
    return Container(
      width: fillWidth ? double.infinity : size,
      height: size,
      decoration: BoxDecoration(
        color: field,
        borderRadius: BorderRadius.circular(radius ?? id.radiusSmall),
        border: Border.all(color: id.line, width: id.borderWidth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((radius ?? id.radiusSmall) - 1),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
                painter: _CoverPainter(
                    tilt: (seed % 7 - 3) * 0.012, shell: shell, hole: field, ink: ink)),
            // the name, printed on a band the way a sleeve would carry it
            Positioned(
              right: 0,
              left: 0,
              bottom: 0,
              child: Container(
                color: id.bg,
                padding: EdgeInsets.symmetric(
                    horizontal: size * 0.07, vertical: size * 0.05),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  textAlign: TextAlign.right,
                  style: id.display(size * 0.165, color: field, height: 1.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tape, drawn large enough to read at thumbnail size: shell, two reels, the
/// window, and the screw holes. This is the identity's own object, so a cover
/// the app makes looks made, not borrowed.
class _CoverPainter extends CustomPainter {
  _CoverPainter({required this.tilt, required this.shell, required this.hole, required this.ink});
  final double tilt;
  final Color shell;
  final Color hole;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height * 0.78;
    final Paint fill = Paint()..isAntiAlias = true;
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(tilt);
    final Rect body = Rect.fromCenter(center: Offset.zero, width: w * 0.78, height: h * 0.66);
    final RRect shellRR = RRect.fromRectAndRadius(body, Radius.circular(w * 0.05));
    fill.color = shell;
    canvas.drawRRect(shellRR, fill);

    // the window the tape shows through
    final Rect win = Rect.fromCenter(
        center: Offset(0, body.height * 0.10), width: body.width * 0.62, height: body.height * 0.42);
    fill.color = hole;
    canvas.drawRRect(RRect.fromRectAndRadius(win, Radius.circular(w * 0.02)), fill);

    // reels
    final double r = body.height * 0.20;
    for (final double dx in <double>[-body.width * 0.20, body.width * 0.20]) {
      fill.color = ink.withOpacity(0.9);
      canvas.drawCircle(Offset(dx, body.height * 0.02), r, fill);
      fill.color = hole;
      canvas.drawCircle(Offset(dx, body.height * 0.02), r * 0.45, fill);
    }

    // the bottom row: two holes and a label strip
    fill.color = ink.withOpacity(0.75);
    for (final double dx in <double>[-body.width * 0.30, body.width * 0.30]) {
      canvas.drawCircle(Offset(dx, body.height * 0.42), w * 0.018, fill);
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(0, body.height * 0.42),
                width: body.width * 0.26,
                height: body.height * 0.10),
            Radius.circular(w * 0.012)),
        fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CoverPainter old) =>
      old.tilt != tilt || old.shell != shell || old.hole != hole || old.ink != ink;
}
