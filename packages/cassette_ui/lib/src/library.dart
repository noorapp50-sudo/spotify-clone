import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'mark.dart';
import 'main.dart' show G, Glyph, Grain;
import 'strings.dart';

/// The library of «كاسيت»: the shelf, not a settings dump. Same components as
/// Home, so a row of songs looks the same wherever it appears.
class CassetteLibraryScreen extends StatelessWidget {
  const CassetteLibraryScreen({super.key, this.screenHeight = 1250});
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
                  _LibraryBar(id),
                  _Segments(id),
                  const SizedBox(height: 10),
                  IdDataMeter(id,
                      used: '٤٨',
                      total: '٢٠٠',
                      percent: 0.24,
                      caption: Ar.downloadedCount,
                      action: Ar.dataDetails),
                  const SizedBox(height: 10),
                  _Sort(id),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            IdSectionHeader(id, Ar.liked, number: '٠١', trailing: Ar.likedCount),
                            IdTrackRow(id,
                                index: '٠١',
                                title: 'عيال جديدة لانج',
                                artist: 'حمو المرشدي',
                                duration: '٣:١٧',
                                mb: '٣.٩',
                                cover: 'assets/covers/hamo3.jpg',
                                active: true),
                            IdTrackRow(id,
                                index: '٠٢',
                                title: 'تملي معاك',
                                artist: 'عمرو دياب',
                                duration: '٤:٢٩',
                                mb: '٥.٤',
                                cover: 'assets/covers/amrdiab.jpg',
                                oneVersion: true),
                            IdTrackRow(id,
                                index: '٠٣',
                                title: 'يا ساتر يا رب',
                                artist: 'تامر حسني',
                                duration: '٣:٥٢',
                                mb: '٤.٦',
                                cover: 'assets/covers/tamer.jpg'),
                            IdTrackRow(id,
                                index: '٠٤',
                                title: 'الولا حمو جه',
                                artist: 'حمو المرشدي',
                                duration: '٣:٤٣',
                                mb: '٤.٥',
                                cover: 'assets/covers/hamo2.jpg'),
                            IdSectionHeader(id, Ar.yourLists, number: '٠٢', trailing: '٣ كمان'),
                            _Lists(id),
                            IdSectionHeader(id, Ar.deepCuts, number: '٠٣', trailing: Ar.deepCutsCount),
                            IdTrackRow(id,
                                index: '٠١',
                                title: 'قبل ما تقولي',
                                artist: 'حمو المرشدي',
                                duration: '٤:٠٢',
                                mb: '٤.٨',
                                cover: 'assets/covers/hamo4.jpg'),
                            IdTrackRow(id,
                                index: '٠٢',
                                title: 'بحبك',
                                artist: 'تامر حسني',
                                duration: '٣:٣١',
                                mb: '٤.١',
                                cover: 'assets/covers/tamer.jpg'),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
                              child: Text(Ar.deepCutsHint,
                                  style: id.body(8.5, color: id.muted, height: 1.3)),
                            ),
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
                  IdNavBar(id, activeIndex: 2),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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

/// Same header as Home: the mark and the name at the brand position, the
/// personal line under it, one chip on the far side.
class _LibraryBar extends StatelessWidget {
  const _LibraryBar(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Row(
        children: <Widget>[
          const CassetteMark(width: 46),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(id.name, style: id.display(22, height: 1.0)),
              const SizedBox(height: 1),
              Text(Ar.librarySub, style: id.body(8.5, color: id.muted, height: 1.1)),
            ],
          ),
          const Spacer(),
          IdChip(id, '٤٢ أغنية', icon: G.library),
        ],
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments(this.id);
  final Identity id;

  static const List<String> _tabs = <String>[
    Ar.liked,
    Ar.yourLists,
    Ar.downloads,
    Ar.deepCuts,
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          children: _tabs.asMap().entries.map((MapEntry<int, String> e) {
            final bool on = e.key == 0;
            return Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: on ? id.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(id.radiusSmall + 3),
                  border: Border.all(color: on ? id.accent : id.line, width: id.borderWidth),
                ),
                child: Text(e.value,
                    style: id.body(9.5,
                        color: on ? id.onAccent : id.text, weight: FontWeight.w700)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _Sort extends StatelessWidget {
  const _Sort(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: <Widget>[
          IdChip(id, Ar.sortNewest, filled: true),
          const SizedBox(width: 6),
          IdChip(id, Ar.sortMost),
          const SizedBox(width: 6),
          IdChip(id, Ar.sortAlpha),
        ],
      ),
    );
  }
}

/// Two playlists side by side, one of them the one that grows by itself.
class _Lists extends StatelessWidget {
  const _Lists(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: _card(
              cover: 'assets/covers/hamo1.jpg',
              title: 'أحلى ما غنّى',
              hint: '١٨ أغنية',
              badge: Ar.growingList,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _card(
              cover: 'assets/covers/amrdiab.jpg',
              title: 'ليل القاهرة',
              hint: '١٢ أغنية',
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(
      {required String cover,
      required String title,
      required String hint,
      String? badge}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(id.radiusSmall),
            child: Image.asset(cover, width: double.infinity, height: 86, fit: BoxFit.cover),
          ),
          const SizedBox(height: 7),
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: id.body(11.5, weight: FontWeight.w700, height: 1.2)),
          const SizedBox(height: 2),
          Text(hint, style: id.body(8.5, color: id.muted, height: 1.2)),
          if (badge != null) ...<Widget>[
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: id.accentAlt.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(badge,
                      style: id.body(7.5, color: id.accentAlt, weight: FontWeight.w700, height: 1.1)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
