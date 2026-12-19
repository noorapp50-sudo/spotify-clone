import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/library_store.dart';
import '../data/music_api.dart';
import '../models.dart';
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
                          caption: 'وفّرت ٧٧٪',
                          action: 'تفاصيل',
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: widget.onOpenSearch,
                          child: const IdSearchField(kCassette),
                        ),
                        const SizedBox(height: 12),
                        IdSectionHeader(id, Ar.tapePicks, number: '٠١'),
                        ..._rows(id, _picks, _play),
                        IdSectionHeader(id, 'حاجات تانية', number: '٠٢'),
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

  /// «شريط اليوم»: the card the design opens with.
  Widget _hero(Identity id) {
    final Track? lead = _picks.isEmpty ? null : _picks.first;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      decoration: id.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: id.line, width: 1)),
            ),
            child: Row(
              children: <Widget>[
                Text('شريط اليوم', style: id.body(10.5, weight: FontWeight.w700)),
                const Spacer(),
                Transform.rotate(
                  angle: -4 * 3.14159265 / 180,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: id.accentAlt,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                            color: id.accent.withOpacity(0.55),
                            blurRadius: 2.5,
                            offset: const Offset(0, 1)),
                      ],
                    ),
                    child: Text('الجانب أ · ٤٥ دقيقة',
                        style: id.label(10,
                            color: const Color(0xFF0B0B0D),
                            weight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: lead?.artworkLarge() != null
                      ? Image.network(lead!.artworkLarge()!,
                          height: 208,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(height: 208, color: id.surfaceAlt))
                      : Container(height: 208, color: id.surfaceAlt),
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Row(
                    children: <Widget>[
                      Text(lead?.title ?? 'شريط اليوم',
                          style: id.body(11, weight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      _waveform(id),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _waveform(Identity id) {
    const List<double> bars = <double>[4, 9, 14, 7, 11, 5, 13, 8, 12, 6, 10, 4];
    return SizedBox(
      height: 14,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          for (final double h in bars)
            Container(
              width: 2.5,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 0.7),
              color: id.accentAlt,
            ),
        ],
      ),
    );
  }

  /// The moving strip under the hero.
  Widget _ticker(Identity id) {
    const String line =
        'شريط اليوم · أم كلثوم · عبد الحليم · فريد الأطرش · محمد عبد الوهاب · وردة · نجاة · صباح';
    return Container(
      height: 28,
      alignment: Alignment.centerRight,
      decoration: BoxDecoration(
        color: id.accent,
        border: Border.symmetric(
            horizontal: BorderSide(color: id.accent.withOpacity(0.6))),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: <Widget>[
          Center(
              child: Text(line,
                  style: id.body(11,
                      color: const Color(0xFFFFFFFF),
                      weight: FontWeight.w700))),
        ],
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
            cover: tracks[i].artworkMedium(),
preview: tracks[i].previewOnly,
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: <Widget>[
          const CassetteMark(width: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('كاسيت', style: id.display(20)),
                Text(
                  name.trim().isEmpty ? Ar.tagline : 'أهلاً يا $name',
                  style: id.body(9.5, color: id.muted, height: 1.2),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: id.accentAlt.withOpacity(0.14),
              borderRadius: BorderRadius.circular(id.radiusSmall),
            ),
            child: Text(Ar.noAccount,
                style: id.body(9,
                    color: id.accentAlt, weight: FontWeight.w700, height: 1.1)),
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
preview: p.tracks[i].previewOnly,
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
