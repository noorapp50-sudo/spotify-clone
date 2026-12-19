import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/library_store.dart';
import '../data/music_api.dart';
import '../models.dart';
import 'cover.dart';
import 'kit.dart';
import 'more.dart';

/// Home, on the «كاسيت» identity and on real catalogue rows.
class CassetteHomeScreen extends StatefulWidget {
  const CassetteHomeScreen({super.key, this.onOpenSearch});

  /// The design puts a search box on the home screen; tapping it goes to the
  /// search tab.
  final VoidCallback? onOpenSearch;

  @override
  State<CassetteHomeScreen> createState() => _CassetteHomeScreenState();
}

class _CassetteHomeScreenState extends State<CassetteHomeScreen> {
  List<Track> _picks = <Track>[];
  List<Track> _arabic = <Track>[];
  List<Playlist> _playlists = <Playlist>[];
  bool _loading = true;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading && _picks.isEmpty && _error == null) _load();
  }

  Future<void> _load() async {
    final AppScope scope = AppScope.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<Track> picks = await scope.api.charts(limit: 3);
      if (!mounted) return;
      setState(() {
        _picks = picks;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is ApiException
            ? error.message
            : 'مش قادر أجيب الأغاني دلوقتي.';
      });
    }
  }

  void _play(List<Track> list, int index) {
    AppScope.of(context).player.playQueue(list, index, context: 'الرئيسية');
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final LibraryStore library = scope.library;

    return Material(
      color: id.bg,
      child: Stack(
        children: <Widget>[
          if (id.grain)
            const Positioned.fill(
                child: Grain(color: Color(0x12F2E7CF), step: 5)),
          Column(
            children: <Widget>[
              _BrandBar(id: id, name: library.displayName),
              Expanded(
                child: RefreshIndicator(
                  color: id.accent,
                  backgroundColor: id.surfaceAlt,
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 16),
                    children: <Widget>[
                      if (_loading) ...<Widget>[
                        const SizedBox(height: 8),
                        _skeletons(id),
                      ] else if (_error != null) ...<Widget>[
                        const SizedBox(height: 24),
                        IdEmptyState(id, title: 'مفيش نت', hint: _error!),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                              onPressed: _load, child: const Text(Ar.retry)),
                        ),
                      ] else ...<Widget>[
                        _hero(id),
                        _ticker(id),
                        const SizedBox(height: 10),
                        IdDataMeter(
                          id,
                          used: '٤٨',
                          total: '٢٠٠',
                          percent: 0.24,
                          caption: 'وفّرت \u2066٧٧٪\u2069',
                          action: 'تفاصيل',
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: widget.onOpenSearch,
                          child: const IdSearchField(kCassette),
                        ),
                        const SizedBox(height: 12),
                        IdSectionHeader(id, Ar.tapePicks, number: '٠١', trailing: Ar.seeAll),
                        ..._rows(id, _picks, _play),
                        IdSectionHeader(id, 'حاجات تانية', number: '٠٢', trailing: '٦ من ٣٠'),
                        _features(id),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// «شريط اليوم»: the card the design opens with, block for block.
  Widget _hero(Identity id) {
    final Track? lead = _picks.isEmpty ? null : _picks.first;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      decoration: id.card(fill: id.surfaceAlt),
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
            decoration: BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: id.line, width: id.borderWidth)),
            ),
            child: Row(
              children: <Widget>[
                Transform.rotate(
                  angle: -0.04,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: id.accentAlt,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: <BoxShadow>[
                        BoxShadow(color: id.accent, offset: const Offset(2.5, 2.5)),
                      ],
                    ),
                    child: Text(Ar.tapeOfDay,
                        style: id.body(10,
                            color: id.bg, weight: FontWeight.w700, height: 1.05)),
                  ),
                ),
                const Spacer(),
                Text('الجانب أ · ٤٥ دقيقة',
                    style: id.label(8.5, color: id.muted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Row(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(id.radiusSmall),
                  child: lead?.artworkMedium() != null
                      ? Image.network(lead!.artworkMedium()!,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                              width: 80, height: 80, color: id.surface))
                      : Container(width: 80, height: 80, color: id.surface),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(lead?.artistName ?? 'كاسيت',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: id.body(9.5,
                              color: id.accentAlt, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(lead?.title ?? Ar.tapeOfDay,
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
                SizedBox(width: 54, height: 16, child: CustomPaint(painter: _MiniBars(id))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: SizedBox(
                      height: 34, child: CustomPaint(painter: _TapeWindow(id))),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: lead == null ? null : () => _play(_picks, 0),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: id.accent,
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                            color: id.accentAlt.withOpacity(0.30),
                            offset: const Offset(0, 3),
                            blurRadius: 10),
                      ],
                    ),
                    child: Center(child: Glyph(G.play, size: 18, color: id.onAccent)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The moving strip under the card.
  Widget _ticker(Identity id) {
    final String line = _picks.isEmpty
        ? 'شريط اليوم   ·   مختارات الشريط   ·   حاجات تانية   ·'
        : '${_picks.map((Track t) => t.title).join('   ·   ')}   ·   ';
    return Container(
      height: 28,
      margin: const EdgeInsets.only(top: 12),
      color: id.accent,
      child: ClipRect(
        child: Center(
          child: Text(line,
              maxLines: 1,
              style:
                  id.body(11, color: id.onAccent, weight: FontWeight.w700, height: 1.0)),
        ),
      ),
    );
  }

  /// Six small tiles, as the design lays them out.
  Widget _features(Identity id) {
    const List<List<Object>> tiles = <List<Object>>[
      <Object>[G.text, 'اطلب قائمة'],
      <Object>[G.eq, 'كلمات متزامنة'],
      <Object>[G.radio, 'اسمع مع بعض'],
      <Object>[G.spark, 'خمّن الأغنية'],
      <Object>[G.download, 'كارت مشاركة'],
      <Object>[G.library, 'حاجات قديمة'],
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.25,
        children: <Widget>[
          for (final List<Object> t in tiles)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: id.card(fill: id.surfaceAlt),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Glyph(t[0] as G, size: 15, color: id.accentAlt),
                  const SizedBox(height: 6),
                  Text(t[1] as String,
                      textAlign: TextAlign.center,
                      style: id.body(9, weight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _rows(
      Identity id, List<Track> tracks, void Function(List<Track>, int) onTap) {
    final AppScope scope = AppScope.of(context);
    final int currentId = scope.player.current?.id ?? 0;
    final Set<int> oneVersion = Kit.oneVersionIndexes(tracks);
    return <Widget>[
      for (int i = 0; i < tracks.length; i++)
        GestureDetector(
          onTap: () => onTap(tracks, i),
          onLongPress: () => showCassetteTrackSheet(context, tracks[i]),
          child: IdTrackRow(
            id,
            index: Kit.index(i),
            title: tracks[i].title,
            artist: tracks[i].artistName,
            duration: Kit.duration(tracks[i].durationMs),
            mb: Kit.megabytes(tracks[i].durationMs),
            active: tracks[i].id == currentId,
            oneVersion: oneVersion.contains(i),
            cover: tracks[i].artworkMedium(),
          ),
        ),
    ];
  }

  Widget _playlistStrip(Identity id, List<Playlist> lists) {
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: lists.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int i) {
          final Playlist p = lists[i];
          return GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => LivePlaylistScreen(playlist: p)),
            ),
            child: SizedBox(
              width: 116,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  idCover(p.artworkUrl ?? '',
                      width: 116, height: 116, radius: id.radiusCard),
                  const SizedBox(height: 6),
                  Text(p.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: id.body(11, weight: FontWeight.w700, height: 1.2)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _skeletons(Identity id) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < 5; i++)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            height: 54,
            decoration: id.card(fill: id.surface),
          ),
      ],
    );
  }
}

class _BrandBar extends StatelessWidget {
  const _BrandBar({required this.id, required this.name});

  final Identity id;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 10 + MediaQuery.of(context).padding.top, 16, 8),
      child: Row(
        children: <Widget>[
          const CassetteMark(width: 46),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('كاسيت', style: id.display(22, height: 1.0)),
                Text(
                  name.trim().isEmpty ? Ar.tagline : 'أهلاً يا $name',
                  style: id.body(8.5, color: id.muted, height: 1.1),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: id.accentAlt.withOpacity(0.14),
              borderRadius: BorderRadius.circular(id.radiusSmall),
              border: Border.all(color: id.line, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Glyph(G.bolt, size: 9, color: id.accentAlt),
                const SizedBox(width: 4),
                Text(Ar.noAccount,
                    style: id.body(9.5,
                        color: id.accentAlt,
                        weight: FontWeight.w700,
                        height: 1.1)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A playlist opened from Home: real tracks, real covers.
class LivePlaylistScreen extends StatefulWidget {
  const LivePlaylistScreen({super.key, required this.playlist});

  final Playlist playlist;

  @override
  State<LivePlaylistScreen> createState() => _LivePlaylistScreenState();
}

class _LivePlaylistScreenState extends State<LivePlaylistScreen> {
  Playlist? _full;
  bool _loading = true;
  String? _error;

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    try {
      final Playlist full =
          await AppScope.of(context).api.playlist(widget.playlist.id);
      if (!mounted) return;
      setState(() {
        _full = full;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
            error is ApiException ? error.message : 'مش قادر أفتح القائمة.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final Playlist p = _full ?? widget.playlist;
    final AppScope scope = AppScope.of(context);
    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Glyph(G.chevron,
                        size: 18, color: id.text, mirror: false),
                  ),
                  Expanded(
                      child: Text(p.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: id.display(17))),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? IdEmptyState(id, title: 'مفيش نت', hint: _error!)
                      : ListView(
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          children: <Widget>[
                            for (int i = 0; i < p.tracks.length; i++)
                              GestureDetector(
                                onTap: () => scope.player
                                    .playQueue(p.tracks, i, context: p.title),
                                onLongPress: () => showCassetteTrackSheet(
                                    context, p.tracks[i]),
                                child: IdTrackRow(
                                  id,
                                  index: Kit.index(i),
                                  title: p.tracks[i].title,
                                  artist: p.tracks[i].artistName,
                                  duration:
                                      Kit.duration(p.tracks[i].durationMs),
                                  mb: Kit.megabytes(p.tracks[i].durationMs),
                                  active: scope.player.current?.id ==
                                      p.tracks[i].id,
                                  cover: p.tracks[i].artworkMedium(),
                                ),
                              ),
                          ],
                        ),
            ),
          ],
        ),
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
    const double r = 9;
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
      for (int i = 0; i < 3; i++) {
        final double a = (i * 2 * 3.14159 / 3) - 1.0;
        canvas.drawLine(
            c,
            c + Offset.fromDirection(a, r - 2),
            Paint()
              ..strokeWidth = 1.2
              ..color = id.accentAlt);
      }
    }
    canvas.drawLine(left + const Offset(9, 0), right - const Offset(9, 0),
        Paint()
          ..strokeWidth = 2.4
          ..color = id.accent.withOpacity(0.55));
  }

  @override
  bool shouldRepaint(covariant _TapeWindow old) => old.id != id;
}

class _MiniBars extends CustomPainter {
  _MiniBars(this.id);
  final Identity id;

  static const List<double> _h = <double>[
    0.3, 0.6, 0.45, 0.85, 1.0, 0.55, 0.35, 0.7, 0.5, 0.9, 0.4
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / _h.length;
    for (int i = 0; i < _h.length; i++) {
      final double h = _h[i] * size.height;
      final double x = size.width - step * i - step;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, size.height - h, step * 0.5, h),
            const Radius.circular(1)),
        Paint()..color = i > 6 ? id.accentAlt : id.accent,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniBars old) => old.id != id;
}
