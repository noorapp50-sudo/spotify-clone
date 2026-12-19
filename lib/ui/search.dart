import 'dart:async';

import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/library_store.dart';
import '../data/music_api.dart';
import '../models.dart';
import 'home.dart' show LivePlaylistScreen;
import 'cover.dart';
import 'kit.dart';
import 'more.dart';

/// Search, on real results: songs, artists and playlists from the catalogue.
class LiveSearchScreen extends StatefulWidget {
  const LiveSearchScreen({super.key});

  @override
  State<LiveSearchScreen> createState() => _LiveSearchScreenState();
}

class _LiveSearchScreenState extends State<LiveSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  SearchResults? _results;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }


  /// The Arabic form to tag beside a Latin query: the first Arabic name that
  /// came back. Null when the query is already Arabic, or nothing Arabic did.
  String? get _arabicTag {
    if (_query.isEmpty || Kit.hasArabic(_query)) return null;
    final SearchResults? r = _results;
    if (r == null) return null;
    for (final Track t in r.tracks) {
      for (final String candidate in <String>[t.artistName, t.title]) {
        if (Kit.hasArabic(candidate)) {
          return candidate.length <= 14
              ? candidate
              : '${candidate.substring(0, 14)}…';
        }
      }
    }
    return null;
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    setState(() {
      _query = value.trim();
      _results = null;
      _loading = _query.isNotEmpty;
      _error = null;
    });
    if (value.trim().isEmpty) {
      setState(() {
        _results = null;
        _loading = false;
        _error = null;
      });
      return;
    }
    _debounce =
        Timer(const Duration(milliseconds: 450), () => _run(value.trim()));
  }

  Future<void> _run(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final SearchResults results =
          await AppScope.of(context).api.search(query);
      if (!mounted || _query != query) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || _query != query) return;
      setState(() {
        _loading = false;
        _error =
            error is ApiException ? error.message : 'مش قادر أدوّر دلوقتي.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final SearchResults? results = _results;

    return Material(
      color: id.bg,
      child: Stack(
        children: <Widget>[
          if (id.grain)
            const Positioned.fill(
                child: Grain(color: Color(0x12F2E7CF), step: 5)),
          Column(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(
                    16, 8 + MediaQuery.of(context).padding.top, 16, 6),
                child: Center(
                  child: Text(Ar.search,
                      style: id.display(17), textAlign: TextAlign.center),
                ),
              ),
              _field(id, results),
              _modes(id),
              const SizedBox(height: 12),
              IdSectionHeader(id, 'اطلب قائمة بالعربي', number: '٠١'),
              _askCard(id),
              const SizedBox(height: 10),
              Expanded(child: _body(id, scope, results)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(Identity id, SearchResults? results) {
    final int count = results?.tracks.length ?? 0;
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
                child: TextField(
                  controller: _controller,
                  onChanged: _onChanged,
                  textInputAction: TextInputAction.search,
                  style:
                      id.body(13, weight: FontWeight.w700, color: id.text),
                  cursorColor: id.accent,
                  keyboardAppearance: Brightness.dark,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: 'اكتب اسم أغنية أو مطرب',
                    hintStyle: id.body(12, color: id.muted),
                  ),
                ),
              ),
              if (_arabicTag != null) ...<Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: id.accentAlt,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(_arabicTag!,
                      style: id.body(9,
                          color: id.bg, weight: FontWeight.w700, height: 1.1)),
                ),
                const SizedBox(width: 6),
              ],
              if (_query.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _controller.clear();
                    _onChanged('');
                  },
                  child: Text('مسح', style: id.body(9, color: id.accent)),
                ),
              const SizedBox(width: 8),
              Glyph(G.mic, size: 15, color: id.muted),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text('عربي أو إنجليزي',
                  style: id.body(8.5, color: id.muted, height: 1.2)),
              const Spacer(),
              Text('${Kit.count(count)} نتايج',
                  style: id.label(8.5, color: id.accentAlt)),
            ],
          ),
        ],
      ),
    );
  }

  /// Natural-language playlist request, as the design frames it.
  Widget _askCard(Identity id) {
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
              Text('«حاجات هادية للطريق الصبح»',
                  style: id.display(15, height: 1.3, color: id.text)),
            ],
          ),
          const SizedBox(height: 6),
          Text('بتفهم الكلام العادي: مزاج، وقت، مكان، أو حتى «زي اللي فات»',
              style: id.body(8.5, color: id.muted, height: 1.3)),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: () {
                  _controller.text = 'حاجات هادية للطريق الصبح';
                  _onChanged(_controller.text);
                },
                child: IdButton(id, 'اعملها', icon: G.spark),
              ),
              const Spacer(),
              Text('بالكتالوج كله', style: id.label(8.5, color: id.muted)),
            ],
          ),
        ],
      ),
    );
  }

  /// The four ways the design offers to look for a song. Only the first one
  /// searches today; the others say so when tapped.
  Widget _modes(Identity id) {
    const List<List<Object>> modes = <List<Object>>[
      <Object>['أغنية', G.search, true],
      <Object>['دوّر بسطر من الكلمات', G.text, false],
      <Object>['قائمة من صورة', G.grid, false],
      <Object>['اتكلم', G.mic, false],
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            for (final List<Object> m in modes)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: GestureDetector(
                  onTap: () {
                    if (m[2] as bool) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('${m[0]} مش متاح لسه.',
                              style: id.body(12))),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(
                      color: (m[2] as bool) ? id.accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(id.radiusSmall + 3),
                      border: Border.all(
                          color: (m[2] as bool) ? id.accent : id.line,
                          width: id.borderWidth),
                    ),
                    child: Row(
                      children: <Widget>[
                        Glyph(m[1] as G,
                            size: 10,
                            color: (m[2] as bool) ? id.onAccent : id.muted),
                        const SizedBox(width: 4),
                        Text(m[0] as String,
                            style: id.body(9,
                                color: (m[2] as bool) ? id.onAccent : id.text,
                                weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _body(Identity id, AppScope scope, SearchResults? results) {
    if (_query.isEmpty) {
      return IdEmptyState(id,
          title: Ar.emptyTitle, hint: 'دوّر على أغنية أو مطرب أو قائمة');
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Column(
        children: <Widget>[
          const SizedBox(height: 20),
          IdEmptyState(id, title: 'مفيش نت', hint: _error!),
        ],
      );
    }
    if (results == null || results.isEmpty) {
      return IdEmptyState(id,
          title: Ar.emptyTitle, hint: 'مفيش حاجة بالاسم ده. جرّب اسم تاني.');
    }

    final int currentId = scope.player.current?.id ?? 0;
    final Set<int> oneVersion = Kit.oneVersionIndexes(results.tracks);
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: <Widget>[
        if (results.tracks.isNotEmpty) ...<Widget>[
          IdSectionHeader(id, 'نتايج',
              number: '٠١',
              trailing: '${Kit.count(results.tracks.length)} أغاني'),
          for (int i = 0; i < results.tracks.length; i++)
            GestureDetector(
              onTap: () =>
                  scope.player.playQueue(results.tracks, i, context: _query),
              onLongPress: () =>
                  showCassetteTrackSheet(context, results.tracks[i]),
              child: IdTrackRow(
                id,
                index: Kit.index(i),
                title: results.tracks[i].title,
                artist: results.tracks[i].artistName,
                duration: Kit.duration(results.tracks[i].durationMs),
                mb: Kit.megabytes(results.tracks[i].durationMs),
                active: results.tracks[i].id == currentId,
                oneVersion: oneVersion.contains(i),
                cover: results.tracks[i].artworkMedium(),
              ),
            ),
        ],
        if (results.artists.isNotEmpty) ...<Widget>[
          IdSectionHeader(id, 'مطربين', number: '٠٢'),
          for (final Artist a in results.artists)
            ListTile(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => LiveArtistScreen(artist: a)),
              ),
              leading:
                  idCover(a.avatarUrl ?? '', width: 40, height: 40, radius: 20),
              title: Text(a.name, style: id.body(13, weight: FontWeight.w700)),
              subtitle: a.followers > 0
                  ? Text('${Kit.count(a.followers)} متابع',
                      style: id.body(10, color: id.muted))
                  : null,
            ),
        ],
        // «قوائمك» is a fixed block on the design's search page: the lists
        // that live on this device, whether or not the query returned any.
        IdSectionHeader(id, 'قوائمك', number: '٠٤'),
        if (scope.library.playlists.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Text('لسه مفيش قوائم. اعمل واحدة من المكتبة.',
                style: id.body(9, color: id.muted)),
          )
        else
          for (final UserPlaylist p in scope.library.playlists)
            ListTile(
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => LiveUserPlaylistScreen(playlistId: p.id))),
              leading: p.artworkSmall() != null
                  ? idCover(p.artworkSmall()!,
                      width: 40, height: 40, radius: id.radiusSmall)
                  : Icon(Icons.queue_music, color: id.accent),
              title: Text(p.name, style: id.body(13, weight: FontWeight.w700)),
              subtitle: Text('${Kit.count(p.tracks.length)} أغنية',
                  style: id.body(10, color: id.muted)),
            ),
        if (results.playlists.isNotEmpty) ...<Widget>[
          IdSectionHeader(id, 'قوائم', number: '٠٣'),
          for (final Playlist p in results.playlists)
            ListTile(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => LivePlaylistScreen(playlist: p)),
              ),
              leading: idCover(p.artworkUrl ?? '',
                  width: 40, height: 40, radius: id.radiusSmall),
              title: Text(p.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: id.body(12.5, weight: FontWeight.w700)),
              subtitle: Text(p.userName, style: id.body(10, color: id.muted)),
            ),
        ],
      ],
    );
  }
}

/// An artist opened from Search: real tracks.
class LiveArtistScreen extends StatefulWidget {
  const LiveArtistScreen({super.key, required this.artist});

  final Artist artist;

  @override
  State<LiveArtistScreen> createState() => _LiveArtistScreenState();
}

class _LiveArtistScreenState extends State<LiveArtistScreen> {
  List<Track> _tracks = <Track>[];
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
      final List<Track> tracks = await AppScope.of(context)
          .api
          .artistTracks(widget.artist.id, limit: 40);
      if (!mounted) return;
      setState(() {
        _tracks = tracks;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is ApiException
            ? error.message
            : 'مش قادر أجيب أغاني المطرب.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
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
                    child: Text(widget.artist.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: id.display(17)),
                  ),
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
                            for (int i = 0; i < _tracks.length; i++)
                              GestureDetector(
                                onTap: () => scope.player.playQueue(_tracks, i,
                                    context: widget.artist.name),
                                onLongPress: () =>
                                    showCassetteTrackSheet(context, _tracks[i]),
                                child: IdTrackRow(
                                  id,
                                  index: Kit.index(i),
                                  title: _tracks[i].title,
                                  artist: _tracks[i].artistName,
                                  duration: Kit.duration(_tracks[i].durationMs),
                                  mb: Kit.megabytes(_tracks[i].durationMs),
                                  active:
                                      scope.player.current?.id == _tracks[i].id,
                                  cover: _tracks[i].artworkMedium(),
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
