import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'main.dart' show G, Glyph, Grain;
import 'strings.dart';

const Identity _id = kCassette;

/// A top bar with a back button that points right, because Arabic reads right
/// to left and "back" is the way you came from.
class _Bar extends StatelessWidget {
  const _Bar({required this.title, this.trailing = G.grid, this.sub});
  final String title;
  final G trailing;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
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
          Column(
            children: <Widget>[
              if (sub != null) Text(sub!, style: _id.body(8, color: _id.muted, height: 1.1)),
              if (sub != null) const SizedBox(height: 1),
              Text(title,
                  style: _id.body(sub != null ? 9.5 : 11,
                      color: sub != null ? _id.accentAlt : _id.text,
                      weight: FontWeight.w700)),
            ],
          ),
          const Spacer(),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              border: Border.all(color: _id.line, width: _id.borderWidth),
              borderRadius: BorderRadius.circular(_id.radiusSmall),
            ),
            child: Center(child: Glyph(trailing, size: 13, color: _id.text)),
          ),
        ],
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
          Text('٩:٤١', style: _id.mono(11, color: _id.text, weight: FontWeight.w700)),
          const Spacer(),
          Glyph(G.signal, size: 13, color: _id.text),
          const SizedBox(width: 6),
          Glyph(G.wifi, size: 13, color: _id.text),
          const SizedBox(width: 6),
          Glyph(G.battery, size: 15, color: _id.text),
        ],
      ),
    );
  }
}

/// A small switch drawn in the identity's language: hard edges, one colour.
class _Switch extends StatelessWidget {
  const _Switch({this.on = true});
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 21,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: on ? _id.accent : Colors.transparent,
        border: Border.all(color: on ? _id.accent : _id.line, width: _id.borderWidth),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Align(
        alignment: on ? Alignment.centerLeft : Alignment.centerRight,
        child: Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: on ? _id.onAccent : _id.muted,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// One settings line: label on the right, value on the left, chevron after it.
class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, this.value, this.switchOn, this.hint});
  final String label;
  final String? value;
  final bool? switchOn;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _id.line, width: 0.6)),
      ),
      child: Row(
        children: <Widget>[
          if (switchOn != null)
            _Switch(on: switchOn!)
          else ...<Widget>[
            if (value != null)
              Text(value!, style: _id.label(9.5, color: _id.text, weight: FontWeight.w600)),
            if (value != null) const SizedBox(width: 6),
            Glyph(G.chevron, size: 11, color: _id.muted),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(label, style: _id.body(11.5, color: _id.text)),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(hint!, style: _id.body(8.5, color: _id.muted, height: 1.25)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Playlist / album detail
// ---------------------------------------------------------------------------
class CassettePlaylistScreen extends StatelessWidget {
  const CassettePlaylistScreen({super.key, this.screenHeight = 900});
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
                  const _StatusBar(),
                  const _Bar(title: 'قائمة', trailing: G.heart),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const _PlaylistHero(),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(
                                children: <Widget>[
                                  IdButton(_id, 'شغّلها', icon: G.play),
                                  const SizedBox(width: 8),
                                  IdButton(_id, 'حمّلها', icon: G.download, primary: false),
                                  const Spacer(),
                                  Text('آخر تحديث امبارح', style: _id.label(9.5, color: _id.muted)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            IdSectionHeader(_id, 'التراكات', number: '٠١', trailing: '١٢ أغنية'),
                            IdTrackRow(_id,
                                index: '٠١',
                                title: 'عيال جديدة لانج',
                                artist: 'حمو المرشدي',
                                duration: '٣:١٧',
                                mb: '٣.٩',
                                cover: 'assets/covers/hamo3.jpg',
                                active: true),
                            IdTrackRow(_id,
                                index: '٠٢',
                                title: 'تملي معاك',
                                artist: 'عمرو دياب',
                                duration: '٤:٢٩',
                                mb: '٥.٤',
                                cover: 'assets/covers/amrdiab.jpg',
                                oneVersion: true),
                            IdTrackRow(_id,
                                index: '٠٣',
                                title: 'قبل ما تقولي',
                                artist: 'حمو المرشدي',
                                duration: '٤:٠٢',
                                mb: '٤.٨',
                                cover: 'assets/covers/hamo1.jpg'),
                            IdTrackRow(_id,
                                index: '٠٤',
                                title: 'يا ساتر يا رب',
                                artist: 'تامر حسني',
                                duration: '٣:٥٢',
                                mb: '٤.٦',
                                cover: 'assets/covers/tamer.jpg'),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IdMiniPlayer(_id,
                      title: 'عيال جديدة لانج',
                      artist: 'حمو المرشدي',
                      cover: 'assets/covers/hamo3.jpg',
                      time: '١:١٢ / ٣:١٧'),
                  const IdNavBar(kCassette, activeIndex: 2),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaylistHero extends StatelessWidget {
  const _PlaylistHero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
      child: Column(
        children: <Widget>[
          Container(
            width: 168,
            height: 168,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_id.radiusCard),
              border: Border.all(color: _id.line, width: _id.borderWidth),
              boxShadow: <BoxShadow>[
                BoxShadow(color: _id.accent.withValues(alpha: 0.28), offset: const Offset(6, 6), blurRadius: 0),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_id.radiusCard - 2),
              // a playlist the user made has no artwork of its own, so the
              // cover is the four songs it opens with
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: Row(
                      children: const <Widget>[
                        Expanded(child: _MosaicTile('assets/covers/amrdiab.jpg')),
                        Expanded(child: _MosaicTile('assets/covers/hamo3.jpg')),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: const <Widget>[
                        Expanded(child: _MosaicTile('assets/covers/tamer.jpg')),
                        Expanded(child: _MosaicTile('assets/covers/hamo1.jpg')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('ليل القاهرة', style: _id.display(27, height: 1.1)),
          const SizedBox(height: 4),
          Text('قائمة من عندك · ١٢ أغنية · ٤٨ دقيقة',
              style: _id.label(9.5, color: _id.muted, weight: FontWeight.w500)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: <Widget>[
              IdChip(_id, 'هادي', icon: G.moon),
              IdChip(_id, 'للسواقة'),
              IdChip(_id, 'بيتحدّث لوحده', icon: G.spark),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Artist
// ---------------------------------------------------------------------------
class CassetteArtistScreen extends StatelessWidget {
  const CassetteArtistScreen({super.key, this.screenHeight = 1000});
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
                  const _StatusBar(),
                  const _Bar(title: 'مطرب', trailing: G.spark),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const _ArtistHero(),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Row(
                                children: <Widget>[
                                  IdButton(_id, 'شغّل', icon: G.play),
                                  const SizedBox(width: 8),
                                  IdButton(_id, 'مع بعض', icon: G.eq, primary: false),
                                  const SizedBox(width: 8),
                                  IdButton(_id, 'متابعة', primary: false),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            IdSectionHeader(_id, 'أشهر الأغاني', number: '٠١', trailing: '٣ أغاني'),
                            IdTrackRow(_id,
                                index: '٠١',
                                title: 'عيال جديدة لانج',
                                artist: 'حمو المرشدي',
                                duration: '٣:١٧',
                                mb: '٣.٩',
                                cover: 'assets/covers/hamo3.jpg',
                                active: true),
                            IdTrackRow(_id,
                                index: '٠٢',
                                title: 'الولا حمو جه',
                                artist: 'حمو المرشدي',
                                duration: '٣:٤٣',
                                mb: '٤.٥',
                                cover: 'assets/covers/hamo2.jpg'),
                            IdTrackRow(_id,
                                index: '٠٣',
                                title: 'اخوك جايبها م الصفر',
                                artist: 'حمو المرشدي',
                                duration: '٣:٠٥',
                                mb: '٣.٦',
                                cover: 'assets/covers/hamo4.jpg',
                                oneVersion: true),
                            IdSectionHeader(_id, 'ألبومات', number: '٠٢', trailing: '٤ ألبومات'),
                            const _AlbumRow(),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IdMiniPlayer(_id,
                      title: 'عيال جديدة لانج',
                      artist: 'حمو المرشدي',
                      cover: 'assets/covers/hamo3.jpg',
                      time: '١:١٢ / ٣:١٧'),
                  const IdNavBar(kCassette, activeIndex: 2),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MosaicTile extends StatelessWidget {
  const _MosaicTile(this.path);
  final String path;

  @override
  Widget build(BuildContext context) {
    return Image.asset(path, fit: BoxFit.cover, width: double.infinity);
  }
}

class _ArtistHero extends StatelessWidget {
  const _ArtistHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_id.radiusCard),
        border: Border.all(color: _id.line, width: _id.borderWidth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_id.radiusCard - 2),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Image.asset('assets/covers/hamo1.jpg', fit: BoxFit.cover),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    _id.bg.withValues(alpha: 0.15),
                    _id.bg.withValues(alpha: 0.55),
                    _id.bg.withValues(alpha: 0.96),
                  ],
                  stops: const <double>[0.0, 0.55, 1.0],
                ),
              ),
            ),
            // the name sits on solid asphalt, not on top of the artwork's own
            // printed type
            Positioned(
              right: 0,
              left: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                decoration: BoxDecoration(
                  color: _id.bg,
                  border: Border(top: BorderSide(color: _id.line, width: 0.8)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('حمو المرشدي', style: _id.display(27, height: 1.0)),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Text('٣.٩ مليون مستمع شهريًا',
                            style: _id.label(9.5, color: _id.accentAlt, weight: FontWeight.w600)),
                        const SizedBox(width: 8),
                        Text('·', style: _id.body(9.5, color: _id.muted)),
                        const SizedBox(width: 8),
                        Text('١٨ أغنية', style: _id.label(9.5, color: _id.muted)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumRow extends StatelessWidget {
  const _AlbumRow();

  @override
  Widget build(BuildContext context) {
    const List<List<String>> albums = <List<String>>[
      <String>['عيال جديدة', '٢٠٢٤', 'assets/covers/hamo3.jpg'],
      <String>['بنلف الشوارع', '٢٠٢٣', 'assets/covers/hamo2.jpg'],
      <String>['م الصفر', '٢٠٢٢', 'assets/covers/hamo4.jpg'],
    ];
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: albums.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int i) {
          final List<String> a = albums[i];
          return SizedBox(
            width: 96,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 96,
                  height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_id.radiusSmall),
                    border: Border.all(color: _id.line, width: _id.borderWidth),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_id.radiusSmall - 1),
                    child: Image.asset(a[2], fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 5),
                Text(a[0],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _id.body(9.5, color: _id.text, weight: FontWeight.w600)),
                Text(a[1], style: _id.mono(8, color: _id.muted)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Queue
// ---------------------------------------------------------------------------
class CassetteQueueScreen extends StatelessWidget {
  const CassetteQueueScreen({super.key, this.screenHeight = 900});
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
                  const _StatusBar(),
                  const _Bar(title: 'قايمة التشغيل', trailing: G.tune),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const _NowCard(),
                            const SizedBox(height: 12),
                            IdSectionHeader(_id, 'بعد كده', number: '٠١', trailing: '٣٤ أغنية'),
                            const _QueueRow(
                                title: 'تملي معاك',
                                artist: 'عمرو دياب',
                                duration: '٤:٢٩',
                                cover: 'assets/covers/amrdiab.jpg'),
                            const _QueueRow(
                                title: 'قبل ما تقولي',
                                artist: 'حمو المرشدي',
                                duration: '٤:٠٢',
                                cover: 'assets/covers/hamo1.jpg'),
                            const _QueueRow(
                                title: 'يا ساتر يا رب',
                                artist: 'تامر حسني',
                                duration: '٣:٥٢',
                                cover: 'assets/covers/tamer.jpg'),
                            const _QueueRow(
                                title: 'بنلف',
                                artist: 'حمو المرشدي',
                                duration: '٣:٣١',
                                cover: 'assets/covers/hamo2.jpg'),
                            const SizedBox(height: 12),
                            const _QueueFoot(),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const IdNavBar(kCassette, activeIndex: 0),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NowCard extends StatelessWidget {
  const _NowCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(12),
      decoration: _id.card(fill: _id.surfaceAlt),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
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
                    Text('بيتشغّل دلوقتي',
                        style: _id.body(8, color: _id.accentAlt, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('عيال جديدة لانج',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _id.body(12.5, color: _id.text, weight: FontWeight.w700)),
                    Text('حمو المرشدي', style: _id.body(9, color: _id.muted)),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: _id.accent, shape: BoxShape.circle),
                child: Center(child: Glyph(G.pause, size: 14, color: _id.onAccent)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              children: <Widget>[
                Container(height: 4, color: _id.line),
                Row(
                  children: <Widget>[
                    Expanded(flex: 37, child: Container(height: 4, color: _id.accentAlt)),
                    const Spacer(flex: 63),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Text('١:١٢', style: _id.mono(9, color: _id.text)),
              const Spacer(),
              Text('٣:١٧', style: _id.mono(9, color: _id.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow(
      {required this.title, required this.artist, required this.duration, required this.cover});
  final String title;
  final String artist;
  final String duration;
  final String cover;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: _id.surface,
        borderRadius: BorderRadius.circular(_id.radiusSmall),
        border: Border.all(color: _id.line, width: 0.8),
      ),
      child: Row(
        children: <Widget>[
          Glyph(G.grid, size: 14, color: _id.muted),
          const SizedBox(width: 8),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _id.line, width: 0.8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset(cover, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _id.body(11.5, color: _id.text, weight: FontWeight.w600)),
                Text(artist, style: _id.body(9, color: _id.muted)),
              ],
            ),
          ),
          Text(duration, style: _id.mono(9, color: _id.muted)),
        ],
      ),
    );
  }
}

class _QueueFoot extends StatelessWidget {
  const _QueueFoot();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(12),
      decoration: _id.card(fill: _id.surfaceAlt),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('لما القايمة تخلص', style: _id.body(11.5, color: _id.text, weight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('٣٤ أغنية · ٢:١١:٤٠ في القايمة',
              style: _id.label(9, color: _id.muted, weight: FontWeight.w500)),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              IdChip(_id, 'كمّل عشوائي', filled: true, icon: G.bolt),
              const SizedBox(width: 6),
              IdChip(_id, 'وقّف'),
              const SizedBox(width: 6),
              IdChip(_id, 'كرّر الشريط', icon: G.radio),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Downloads
// ---------------------------------------------------------------------------
class CassetteDownloadsScreen extends StatelessWidget {
  const CassetteDownloadsScreen({super.key, this.screenHeight = 980});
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
                  const _StatusBar(),
                  const _Bar(title: 'التحميلات', trailing: G.tune),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: IdDataMeter(_id,
                                  used: '٤٨',
                                  total: '٢٠٠',
                                  percent: 0.24,
                                  caption: '١١ أغنية على الجهاز',
                                  action: Ar.dataDetails),
                            ),
                            const SizedBox(height: 10),
                            const _WifiCard(),
                            IdSectionHeader(_id, 'بينزل دلوقتي', number: '٠١', trailing: '١ شغال'),
                            const _DownloadingRow(),
                            IdSectionHeader(_id, 'محمّل', number: '٠٢', trailing: '٤ قوايم · ١١ أغنية'),
                            const _DownloadedGrid(),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IdMiniPlayer(_id,
                      title: 'عيال جديدة لانج',
                      artist: 'حمو المرشدي',
                      cover: 'assets/covers/hamo3.jpg',
                      time: '١:١٢ / ٣:١٧'),
                  const IdNavBar(kCassette, activeIndex: 2),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WifiCard extends StatelessWidget {
  const _WifiCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: _id.card(fill: _id.surfaceAlt),
      child: Row(
        children: <Widget>[
          const _Switch(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('حمّل على الواي فاي بس',
                    style: _id.body(11.5, color: _id.text, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('مفيش ميجا بتتصرف من غير ما تعرف.',
                    style: _id.body(8.5, color: _id.muted, height: 1.25)),
              ],
            ),
          ),
          Glyph(G.wifi, size: 16, color: _id.accentAlt),
        ],
      ),
    );
  }
}

class _DownloadingRow extends StatelessWidget {
  const _DownloadingRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _id.surface,
        borderRadius: BorderRadius.circular(_id.radiusSmall),
        border: Border.all(color: _id.line, width: 0.8),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _id.line, width: 0.8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Image.asset('assets/covers/hamo2.jpg', fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('بنلف',
                        style: _id.body(11.5, color: _id.text, weight: FontWeight.w600)),
                    Text('حمو المرشدي · ٤.٨ ميجا',
                        style: _id.label(9, color: _id.muted, weight: FontWeight.w500)),
                  ],
                ),
              ),
              Text('٦٢%', style: _id.mono(9.5, color: _id.accentAlt, weight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              children: <Widget>[
                Container(height: 4, color: _id.line),
                Row(
                  children: <Widget>[
                    Expanded(flex: 62, child: Container(height: 4, color: _id.accentAlt)),
                    const Spacer(flex: 38),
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

class _DownloadedGrid extends StatelessWidget {
  const _DownloadedGrid();

  @override
  Widget build(BuildContext context) {
    const List<List<String>> items = <List<String>>[
      <String>['ليل القاهرة', '٣ من ١٢ أوفلاين · ١٢ ميجا', 'assets/covers/amrdiab.jpg'],
      <String>['أحلى ما غنّى', '٤ من ١٨ أوفلاين · ١٦ ميجا', 'assets/covers/hamo2.jpg'],
      <String>['كلاسيك عالمي', '٢ من ٣٠ أوفلاين · ٨ ميجا', ''],
      <String>['حاجات منسية', '٢ من ٩ أوفلاين · ٧ ميجا', 'assets/covers/weeknd.jpg'],
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: <Widget>[
          for (int r = 0; r < 2; r++)
            Padding(
              padding: EdgeInsets.only(bottom: r == 0 ? 10 : 0),
              child: Row(
                children: <Widget>[
                  for (int c = 0; c < 2; c++) ...<Widget>[
                    if (c == 1) const SizedBox(width: 10),
                    Expanded(child: _DownloadTile(item: items[r * 2 + c])),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DownloadTile extends StatelessWidget {
  const _DownloadTile({required this.item});
  final List<String> item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _id.surface,
        borderRadius: BorderRadius.circular(_id.radiusSmall),
        border: Border.all(color: _id.line, width: 0.8),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _id.line, width: 0.8),
            ),
            child: item[2].isEmpty
                ? const IdPlaylistCover(kCassette, name: 'كلاسيك عالمي', size: 46, radius: 6)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Image.asset(item[2], fit: BoxFit.cover),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(item[0],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _id.body(10, color: _id.text, weight: FontWeight.w600)),
                const SizedBox(height: 1),
                Text(item[1], style: _id.label(8, color: _id.muted, weight: FontWeight.w500)),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Glyph(G.download, size: 9, color: _id.accentAlt),
                    const SizedBox(width: 3),
                    Text('أوفلاين', style: _id.body(7.5, color: _id.accentAlt)),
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

// ---------------------------------------------------------------------------
// 5. Settings
// ---------------------------------------------------------------------------
class CassetteSettingsScreen extends StatelessWidget {
  const CassetteSettingsScreen({super.key, this.screenHeight = 1020});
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
                  const _StatusBar(),
                  const _Bar(title: 'الإعدادات', trailing: G.spark),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const _AccountCard(),
                            IdSectionHeader(_id, 'الصوت', number: '٠١'),
                            _SettingRow(label: 'جودة البث', value: 'تلقائي', hint: 'بتنزل لما تحتاج بس'),
                            _SettingRow(label: 'جودة التحميل', value: 'عالية'),
                            _SettingRow(label: 'الإيكولايزر', value: 'مفتوح'),
                            _SettingRow(label: 'تطبيع الصوت', value: 'مقفول', hint: 'بيخلي كل الأغاني بنفس الصوت'),
                            IdSectionHeader(_id, 'التحميل', number: '٠٢'),
                            _SettingRow(label: 'واي فاي بس', switchOn: true),
                            _SettingRow(label: 'المساحة المستخدمة', value: '٤٨ من ٢٠٠ ميجا'),
                            IdSectionHeader(_id, 'الشكل', number: '٠٣'),
                            _SettingRow(label: 'داكن على طول', switchOn: true),
                            _SettingRow(label: 'حجم الخط', value: 'وسط'),
                            IdSectionHeader(_id, 'تاني', number: '٠٤'),
                            _SettingRow(label: 'مؤقت النوم', value: '٣٠ دقيقة'),
                            _SettingRow(label: 'اللغة', value: 'عربي'),
                            _SettingRow(label: 'الخصوصية'),
                            _SettingRow(label: 'عن كاسيت', value: '١.٠'),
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

class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      padding: const EdgeInsets.all(12),
      decoration: _id.card(fill: _id.surfaceAlt),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _id.accent,
                  borderRadius: BorderRadius.circular(_id.radiusSmall),
                ),
                child: Center(
                    child: Text('ك',
                        style: _id.display(20, color: _id.onAccent, height: 1.0))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('من غير حساب',
                        style: _id.body(12.5, color: _id.text, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('قوايمك محفوظة على الجهاز. سجّل عشان تفضل معاك على أي موبايل.',
                        style: _id.body(8.5, color: _id.muted, height: 1.3)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              IdButton(_id, 'سجّل دخول', icon: G.bolt),
              const SizedBox(width: 8),
              IdButton(_id, 'استورد قوايمك', primary: false),
            ],
          ),
        ],
      ),
    );
  }
}
