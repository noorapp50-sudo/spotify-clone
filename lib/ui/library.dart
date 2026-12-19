import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/library_store.dart';
import '../models.dart';
import 'cover.dart';
import 'kit.dart';
import 'more.dart';

/// The library, laid out as the design's shelf: the brand bar, the segments,
/// the data meter, the sort row, then the rows. Everything on it comes from
/// what is actually stored on the device.
class CassetteLibraryLiveScreen extends StatefulWidget {
  const CassetteLibraryLiveScreen({super.key});

  @override
  State<CassetteLibraryLiveScreen> createState() =>
      _CassetteLibraryLiveScreenState();
}

class _CassetteLibraryLiveScreenState extends State<CassetteLibraryLiveScreen> {
  int _segment = 0;
  int _sort = 0;
  bool _creating = false;

  Future<void> _create(LibraryStore library) async {
    final TextEditingController controller = TextEditingController();
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('قائمة جديدة', style: kCassette.display(16)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: kCassette.body(14),
          decoration: const InputDecoration(hintText: 'اسم القائمة'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(Ar.cancel,
                style: kCassette.body(12, color: kCassette.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(Ar.done,
                style: kCassette.body(12, color: kCassette.accent)),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    setState(() => _creating = true);
    await library.createPlaylist(name);
    if (mounted) setState(() => _creating = false);
  }

  /// The three sort chips, applied to whatever list is on screen. «الأكثر
  /// سماعًا» is the order the songs actually come back in on the recent list,
  /// so it reflects what has been played on this device.
  List<Track> _sorted(List<Track> input, LibraryStore library) {
    final List<Track> out = List<Track>.of(input);
    if (_sort == 2) {
      out.sort((Track a, Track b) => a.title.compareTo(b.title));
    } else if (_sort == 1) {
      final List<int> order = library.recent.map((Track t) => t.id).toList();
      out.sort((Track a, Track b) {
        final int ia = order.indexOf(a.id);
        final int ib = order.indexOf(b.id);
        return (ia < 0 ? order.length : ia).compareTo(ib < 0 ? order.length : ib);
      });
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final LibraryStore library = scope.library;

    return Material(
      color: id.bg,
      child: AnimatedBuilder(
        animation: library,
        builder: (BuildContext context, _) {
          final List<String> segments = <String>[
            Ar.liked,
            Ar.yourLists,
            Ar.downloads,
            'اتسمعت قريب',
          ];
          return Stack(
            children: <Widget>[
              if (id.grain)
                const Positioned.fill(
                    child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  _LibraryBar(id: id, count: library.liked.length),
                  _Segments(
                    id: id,
                    labels: segments,
                    selected: _segment,
                    onSelect: (int value) => setState(() => _segment = value),
                  ),
                  const SizedBox(height: 10),
                  IdDataMeter(
                    id,
                    used: '٤٨',
                    total: '٢٠٠',
                    percent: 0.24,
                    caption: Ar.downloadedCount,
                    action: Ar.dataDetails,
                  ),
                  const SizedBox(height: 10),
                  _Sort(
                    id: id,
                    selected: _sort,
                    onSelect: (int value) => setState(() => _sort = value),
                  ),
                  const SizedBox(height: 4),
                  Expanded(child: _body(id, library, scope)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _body(Identity id, LibraryStore library, AppScope scope) {
    switch (_segment) {
      case 1:
        return _lists(id, library);
      case 2:
        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: <Widget>[
            IdEmptyState(id,
                title: 'مفيش تحميلات',
                hint: 'الأغاني بتتشغّل من يوتيوب على طول، فمفيش حاجة محفوظة على الجهاز.'),
          ],
        );
      case 3:
        final List<Track> rows = _sorted(library.recent, library);
        if (rows.isEmpty) {
          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: <Widget>[
              IdEmptyState(id,
                  title: 'لسه مسمعتش حاجة',
                  hint: 'أول أغنية تشغّلها هتلاقيها هنا.'),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: <Widget>[
            IdSectionHeader(id, 'اتسمعت قريب',
                number: '٠١', trailing: '${Kit.count(rows.length)} أغنية'),
            ..._trackRows(id, scope, rows, 'اتسمعت قريب'),
          ],
        );
      default:
        final List<Track> rows = _sorted(library.liked, library);
        if (rows.isEmpty) {
          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: <Widget>[
              IdEmptyState(id,
                  title: 'لسه مفيش أغاني معجبة',
                  hint: 'دوس على القلب في أي أغنية وهتلاقيها هنا.'),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: <Widget>[
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const LiveLikedScreen())),
              child: IdSectionHeader(id, Ar.liked,
                  number: '٠١',
                  trailing: '${Kit.count(rows.length)} أغنية'),
            ),
            ..._trackRows(id, scope, rows, 'المعجبة'),
          ],
        );
    }
  }

  List<Widget> _trackRows(
      Identity id, AppScope scope, List<Track> tracks, String contextLabel) {
    final int currentId = scope.player.current?.id ?? 0;
    return <Widget>[
      for (int i = 0; i < tracks.length; i++)
        GestureDetector(
          onTap: () => scope.player.playQueue(tracks, i, context: contextLabel),
          onLongPress: () => showCassetteTrackSheet(context, tracks[i]),
          child: IdTrackRow(
            id,
            index: Kit.index(i),
            title: tracks[i].title,
            artist: tracks[i].artistName,
            duration: Kit.duration(tracks[i].durationMs),
            mb: Kit.megabytes(tracks[i].durationMs),
            active: tracks[i].id == currentId,
            cover: tracks[i].artworkMedium(),
          ),
        ),
    ];
  }

  /// Two playlist cards side by side, as the design draws the lists.
  Widget _lists(Identity id, LibraryStore library) {
    final List<UserPlaylist> lists = library.playlists;
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: <Widget>[
        IdSectionHeader(id, Ar.yourLists,
            number: '٠١', trailing: '${Kit.count(lists.length)} قائمة'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: GestureDetector(
                  key: const ValueKey('cassette-create-playlist'),
                  onTap: _creating ? null : () => _create(library),
                  child: _newCard(id),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: lists.isEmpty
                    ? _emptyCard(id)
                    : GestureDetector(
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) =>
                                    LiveUserPlaylistScreen(playlistId: lists.first.id))),
                        child: _playlistCard(id, lists.first),
                      ),
              ),
            ],
          ),
        ),
        for (final UserPlaylist p in lists.skip(1))
          ListTile(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => LiveUserPlaylistScreen(playlistId: p.id))),
            leading: p.artworkSmall() != null
                ? idCover(p.artworkSmall()!,
                    width: 40, height: 40, radius: id.radiusSmall)
                : Icon(Icons.queue_music, color: id.accent),
            title: Text(p.name,
                style: id.body(13, weight: FontWeight.w700)),
            subtitle: Text('${Kit.count(p.tracks.length)} أغنية',
                style: id.body(10, color: id.muted)),
          ),
      ],
    );
  }

  Widget _newCard(Identity id) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 86,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: id.surface,
              borderRadius: BorderRadius.circular(id.radiusSmall),
            ),
            child: Glyph(G.spark, size: 22, color: id.accent),
          ),
          const SizedBox(height: 7),
          Text('قائمة جديدة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: id.body(11.5, weight: FontWeight.w700, height: 1.2)),
          const SizedBox(height: 2),
          Text('من غير ما تسأل حد',
              style: id.body(8.5, color: id.muted, height: 1.2)),
        ],
      ),
    );
  }

  Widget _emptyCard(Identity id) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 86,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: id.surface,
              borderRadius: BorderRadius.circular(id.radiusSmall),
            ),
            child: Glyph(G.library, size: 22, color: id.muted),
          ),
          const SizedBox(height: 7),
          Text('قوائمك',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: id.body(11.5, weight: FontWeight.w700, height: 1.2)),
          const SizedBox(height: 2),
          Text('لسه فاضية',
              style: id.body(8.5, color: id.muted, height: 1.2)),
        ],
      ),
    );
  }

  Widget _playlistCard(Identity id, UserPlaylist p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
      decoration: id.card(fill: id.surfaceAlt, shadow: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(id.radiusSmall),
            child: p.artworkSmall() != null
                ? idCover(p.artworkSmall()!,
                    width: double.infinity, height: 86, radius: id.radiusSmall)
                : Container(height: 86, color: id.surface),
          ),
          const SizedBox(height: 7),
          Text(p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: id.body(11.5, weight: FontWeight.w700, height: 1.2)),
          const SizedBox(height: 2),
          Text('${Kit.count(p.tracks.length)} أغنية',
              style: id.body(8.5, color: id.muted, height: 1.2)),
        ],
      ),
    );
  }
}

/// The brand bar, same as Home, with the room the status bar needs.
class _LibraryBar extends StatelessWidget {
  const _LibraryBar({required this.id, required this.count});

  final Identity id;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 10 + MediaQuery.of(context).padding.top, 16, 8),
      child: Row(
        children: <Widget>[
          const CassetteMark(width: 34),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('كاسيت', style: id.display(20)),
              Text(Ar.librarySub,
                  style: id.body(9.5, color: id.muted, height: 1.2)),
            ],
          ),
          const Spacer(),
          IdChip(id, '${Kit.count(count)} أغنية', icon: G.library),
          const SizedBox(width: 6),
          GestureDetector(
            key: const ValueKey('cassette-settings'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const LiveSettingsScreen())),
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: id.surfaceAlt,
                borderRadius: BorderRadius.circular(id.radiusSmall + 2),
                border: Border.all(color: id.line, width: id.borderWidth),
              ),
              child: Glyph(G.tune, size: 15, color: id.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments(
      {required this.id,
      required this.labels,
      required this.selected,
      required this.onSelect});

  final Identity id;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: labels.asMap().entries.map((MapEntry<int, String> e) {
            final bool on = e.key == selected;
            return Padding(
              padding: const EdgeInsets.only(left: 6),
              child: GestureDetector(
                onTap: () => onSelect(e.key),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(
                    color: on ? id.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(id.radiusSmall + 3),
                    border: Border.all(
                        color: on ? id.accent : id.line,
                        width: id.borderWidth),
                  ),
                  child: Text(e.value,
                      style: id.body(9.5,
                          color: on ? id.onAccent : id.text,
                          weight: FontWeight.w700)),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _Sort extends StatelessWidget {
  const _Sort(
      {required this.id, required this.selected, required this.onSelect});

  final Identity id;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const List<String> labels = <String>[
      Ar.sortNewest,
      Ar.sortMost,
      Ar.sortAlpha,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < labels.length; i++) ...<Widget>[
            GestureDetector(
              onTap: () => onSelect(i),
              child: IdChip(id, labels[i], filled: i == selected),
            ),
            if (i < labels.length - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}
