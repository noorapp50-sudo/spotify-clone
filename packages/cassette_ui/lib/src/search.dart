import 'package:flutter/material.dart';

import 'components.dart';
import 'identity.dart';
import 'main.dart' show G, Glyph, Grain;
import 'strings.dart';

/// Search for «كاسيت»: one field that takes Arabic or Latin, and the three
/// ways this app lets you look for a song that other apps do not.
class CassetteSearchScreen extends StatelessWidget {
  const CassetteSearchScreen({super.key, this.screenHeight = 800});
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
                  const _SearchBar(),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _Field(id),
                            _Modes(id),
                            IdSectionHeader(id, 'اطلب قائمة بالعربي', number: '٠١'),
                            _AskCard(id),
                            IdSectionHeader(id, 'نتايج', number: '٠٢', trailing: '٣ أغاني'),
                            _Results(id),
                            IdSectionHeader(id, Ar.yourLists, number: '٠٣', trailing: 'قائمتين'),
                            _Lists(id),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const IdNavBar(kCassette, activeIndex: 1),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: <Widget>[
          // no controls here: search is a tab, so there is nothing to skip and
          // nothing to go back to
          const SizedBox(width: 30, height: 30),
          const Spacer(),
          Text(Ar.search, style: id.display(17, height: 1.1)),
          const Spacer(),
          const SizedBox(width: 30, height: 30),
        ],
      ),
    );
  }
}

/// The field, filled, with the query in Latin and the Arabic it resolved to.
class _Field extends StatelessWidget {
  const _Field(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Glyph(G.search, size: 15, color: id.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Hamo',
                    style: id.body(13, weight: FontWeight.w700, color: id.text)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: id.accentAlt.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('حمو',
                    style: id.body(9, color: id.accentAlt, weight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Glyph(G.mic, size: 15, color: id.muted),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(Ar.searchArabicLatinHint,
                  style: id.body(8.5, color: id.muted, height: 1.2)),
              const Spacer(),
              Text('٥ نتايج',
                  style: id.label(8.5, color: id.accentAlt)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Modes extends StatelessWidget {
  const _Modes(this.id);
  final Identity id;

  static const List<List<Object>> _modes = <List<Object>>[
    <Object>['أغنية', G.search, true],
    <Object>[Ar.searchByLyric, G.text, false],
    <Object>[Ar.searchByScreenshot, G.grid, false],
    <Object>[Ar.searchByVoice, G.mic, false],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
        children: _modes.map((List<Object> m) {
          final bool on = m[2] as bool;
          return Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: on ? id.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(id.radiusSmall + 3),
                border: Border.all(color: on ? id.accent : id.line, width: id.borderWidth),
              ),
              child: Row(
                children: <Widget>[
                  Glyph(m[1] as G, size: 10, color: on ? id.onAccent : id.muted),
                  const SizedBox(width: 4),
                  Text(m[0] as String,
                      style: id.body(9, color: on ? id.onAccent : id.text, weight: FontWeight.w700)),
                ],
              ),
            ),
          );
        }).toList(),
        ),
      ),
    );
  }
}

/// Natural-language playlist request: the example is the whole pitch.
class _AskCard extends StatelessWidget {
  const _AskCard(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Glyph(G.spark, size: 13, color: id.accentAlt),
              const SizedBox(width: 6),
              Text(Ar.askPlaylistExample,
                  style: id.display(15, height: 1.3, color: id.text)),
            ],
          ),
          const SizedBox(height: 6),
          Text('بتفهم الكلام العادي: مزاج، وقت، مكان، أو حتى «زي اللي فات»',
              style: id.body(8.5, color: id.muted, height: 1.3)),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              IdButton(id, 'اعملها', icon: G.spark),
              const SizedBox(width: 8),
              IdButton(id, Ar.regenerate, icon: G.tune, primary: false),
              const Spacer(),
              Text('١٢ أغنية', style: id.label(8.5, color: id.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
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
            title: 'عيال جديدة لانج',
            artist: 'حمو المرشدي',
            duration: '٣:١٧',
            mb: '٣.٩',
            cover: 'assets/covers/hamo3.jpg'),
        IdTrackRow(id,
            index: '٠٣',
            title: 'اخوك جايبها م الصفر',
            artist: 'حمو المرشدي',
            duration: '٣:٠٥',
            mb: '٣.٦',
            oneVersion: true,
            cover: 'assets/covers/hamo1.jpg'),
      ],
    );
  }
}

class _Lists extends StatelessWidget {
  const _Lists(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: <Widget>[
          _row('حاجات هادية للسواقة', '١٢ أغنية · معمولة بالكلام', id.accentAlt),
          const SizedBox(height: 7),
          _row('أحلى ما غنّى حمو', '١٨ أغنية · قائمة بتكبر لوحدها', id.accent),
        ],
      ),
    );
  }

  Widget _row(String title, String hint, Color dot) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Row(
        children: <Widget>[
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: dot.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(id.radiusSmall),
            ),
            child: Center(child: Glyph(G.eq, size: 12, color: dot)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: id.body(11, weight: FontWeight.w700, height: 1.2)),
                const SizedBox(height: 1),
                Text(hint, style: id.body(8.5, color: id.muted, height: 1.2)),
              ],
            ),
          ),
          Glyph(G.chevron, size: 13, color: id.muted),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search, before anything is typed
// ---------------------------------------------------------------------------
/// The empty search. No "no results" dead end here: what he looked for
/// before, the three ways this app searches that others do not, and the
/// tracks he left off on.
class CassetteSearchEmptyScreen extends StatelessWidget {
  const CassetteSearchEmptyScreen({super.key, this.screenHeight = 900});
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
                  const _SearchBar(),
                  Expanded(
                    child: ClipRect(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _EmptyField(id),
                            IdSectionHeader(id, Ar.recentSearches, number: '٠١'),
                            _Recent(id),
                            IdSectionHeader(id, Ar.otherWays, number: '٠٢', trailing: '٣ طرق'),
                            _Ways(id),
                            IdSectionHeader(id, Ar.recentlyPlayed, number: '٠٣'),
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
                            IdSectionHeader(id, Ar.readyLists, number: '٠٤'),
                            _Ready(id),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const IdNavBar(kCassette, activeIndex: 1),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyField extends StatelessWidget {
  const _EmptyField(this.id);
  final Identity id;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Glyph(G.search, size: 15, color: id.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(Ar.searchEmptyHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: id.body(11.5, color: id.muted)),
              ),
              const SizedBox(width: 8),
              Glyph(G.mic, size: 15, color: id.accentAlt),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(Ar.searchLatinHint, style: id.body(8.5, color: id.muted, height: 1.2)),
              const Spacer(),
              Text('بيدوّر في الكلمات كمان', style: id.body(8.5, color: id.accentAlt, height: 1.2)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent(this.id);
  final Identity id;

  static const List<String> _terms = <String>[
    'حمو المرشدي',
    'عمرو دياب',
    'عبد الحليم',
    'فيروز',
    'كاظم الساهر',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: _terms
            .map((String t) => IdChip(id, t, icon: G.search))
            .toList(),
      ),
    );
  }
}

/// The three search routes that only this app has.
class _Ways extends StatelessWidget {
  const _Ways(this.id);
  final Identity id;

  static const List<List<Object>> _rows = <List<Object>>[
    <Object>[Ar.searchByLyric, Ar.searchByLyricHint, G.text],
    <Object>[Ar.searchByScreenshot, Ar.searchByScreenshotHint, G.grid],
    <Object>[Ar.searchByVoice, Ar.voiceHint, G.mic],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: _rows.map((List<Object> r) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Container(
              padding: const EdgeInsets.fromLTRB(9, 9, 9, 9),
              decoration: id.card(fill: id.surfaceAlt, shadow: false),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: id.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(id.radiusSmall),
                    ),
                    child: Center(child: Glyph(r[2] as G, size: 13, color: id.accent)),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(r[0] as String,
                            style: id.body(11.5, weight: FontWeight.w700, height: 1.2)),
                        const SizedBox(height: 2),
                        Text(r[1] as String,
                            maxLines: 2,
                            style: id.body(8.5, color: id.muted, height: 1.3)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Glyph(G.chevron, size: 12, color: id.muted),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Ready-made lists at the bottom of the empty search: something to leave with
/// instead of a blank page.
class _Ready extends StatelessWidget {
  const _Ready(this.id);
  final Identity id;

  static const List<List<String>> _cards = <List<String>>[
    <String>['حاجات هادية للسواقة', 'assets/covers/hamo1.jpg', '١٢'],
    <String>['ليل القاهرة', 'assets/covers/amrdiab.jpg', '١٢'],
    <String>['كلاسيك عالمي', '', '٣٠'],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _cards.map((List<String> c) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Container(
                padding: const EdgeInsets.fromLTRB(7, 7, 7, 8),
                decoration: id.card(fill: id.surfaceAlt, shadow: false),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (c[1].isEmpty)
                      IdPlaylistCover(id, name: c[0], size: 58, radius: id.radiusSmall, fillWidth: true)
                    else
                      ClipRRect(
                        borderRadius: BorderRadius.circular(id.radiusSmall),
                        child: Image.asset(c[1],
                            width: double.infinity, height: 58, fit: BoxFit.cover),
                      ),
                    const SizedBox(height: 6),
                    Text(c[0],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: id.body(9.5, weight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 2),
                    Text('${arabicDigits(c[2]!)} أغنية',
                        style: id.body(8, color: id.muted, height: 1.1)),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
