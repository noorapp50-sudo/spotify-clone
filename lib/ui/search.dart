import 'dart:async';

import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/music_api.dart';
import '../models.dart';
import 'home.dart' show LivePlaylistScreen;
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
  /// The catalogue people search by default is SoundCloud, because every row
  /// it returns has a full stream behind it. YouTube is the second option.
  String _source = 'soundcloud';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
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
      final AppScope scope = AppScope.of(context);
      final SearchResults results = _source == 'soundcloud'
          ? SearchResults(
              tracks: await scope.catalogue.search(query),
              artists: const <Artist>[],
              playlists: const <Playlist>[],
            )
          : await scope.api.search(query);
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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: <Widget>[
                    Text(Ar.search, style: id.display(22)),
                    const Spacer(),
                    Glyph(G.search, size: 16, color: id.muted),
                  ],
                ),
              ),
              _field(id),
              _sourceRow(id),
              const SizedBox(height: 8),
              Expanded(child: _body(id, scope, results)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(Identity id) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: id.surface,
        borderRadius: BorderRadius.circular(id.radiusSmall),
        border: Border.all(color: id.line, width: id.borderWidth),
      ),
      child: Row(
        children: <Widget>[
          Glyph(G.search, size: 14, color: id.muted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              style: id.body(13, color: id.text),
              cursorColor: id.accent,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'دوّر على أغنية أو مطرب أو قائمة',
                hintStyle: id.body(12, color: id.muted),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _controller.clear();
                _onChanged('');
              },
              child: Text('مسح', style: id.body(10, color: id.accent)),
            ),
        ],
      ),
    );
  }

  Widget _sourceRow(Identity id) {
    Widget chip(String key, String label) {
      final bool on = _source == key;
      return GestureDetector(
        onTap: () {
          if (_source == key) return;
          setState(() => _source = key);
          if (_query.isNotEmpty) _run(_query);
        },
        child: Container(
          margin: const EdgeInsets.only(left: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: on ? id.accentAlt.withOpacity(0.16) : id.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: on ? id.accentAlt : id.line,
                width: on ? 1 : id.borderWidth),
          ),
          child: Text(label,
              style: id.body(10.5,
                  color: on ? id.accentAlt : id.muted,
                  weight: FontWeight.w700)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: <Widget>[
          chip('soundcloud', 'ساوند كلاود'),
          chip('youtube', 'يوتيوب'),
        ],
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
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: <Widget>[
        if (results.tracks.isNotEmpty) ...<Widget>[
          IdSectionHeader(id, 'أغاني',
              number: '٠١',
              trailing: '${Kit.count(results.tracks.length)} نتيجة'),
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
                cover: results.tracks[i].artworkMedium(),
preview: results.tracks[i].previewOnly,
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
preview: _tracks[i].previewOnly,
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
