// ignore_for_file: avoid_print
// Audio resolution, in order of what actually plays:
//   1. SoundCloud  - the public api-v2 with the web client_id, no account.
//                    Only streams SoundCloud serves in the clear are used;
//                    DRM (SAMPLE-AES / FairPlay) tracks are skipped.
//   2. Deezer      - the official 30 second preview, no auth.
//   3. iTunes      - Apple's public 30 second preview, no auth.
//   4. YouTube     - last, because it answers playback from an app with a bot
//                    check, which is what the first build ran into.
//
// Matching is tolerant on purpose: the catalogue transliterates Arabic titles
// its own way ("We Akhryan" against Deezer's "We Akhyran", "اسمعنا" against
// "اشمعنا"), so titles are compared fuzzily and a candidate is only accepted
// when the artist or the running time backs the title up.
//
// Nothing here talks to a server of ours: every request leaves the phone and
// the stream URL goes straight into the player.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models.dart';
import 'music_api.dart';
import 'soundcloud_catalogue.dart';

class ResolvedAudio {
  const ResolvedAudio({
    required this.url,
    required this.source,
    required this.fullLength,
    this.isHls = false,
  });

  final String url;
  final String source;
  final bool fullLength;
  final bool isHls;

  @override
  String toString() => 'source=$source full=$fullLength hls=$isHls';
}

class _Candidate {
  _Candidate({
    required this.score,
    required this.source,
    required this.title,
    required this.artist,
    required this.durationMs,
    this.url,
    this.isHls = false,
  });

  final double score;
  final String source;
  final String title;
  final String artist;
  final int durationMs;
  final String? url;
  final bool isHls;
}

class _CachedResolution {
  _CachedResolution(this.audio, this.at);
  final ResolvedAudio audio;
  final DateTime at;
}

class AudioResolver {
  AudioResolver({MusicApi? youtube, http.Client? client, SoundCloudCatalogue? catalogue})
      : _youtube = youtube ?? MusicApi(),
        _client = client ?? http.Client(),
        _catalogue = catalogue ?? SoundCloudCatalogue(client: client);

  final MusicApi _youtube;
  final http.Client _client;
  final SoundCloudCatalogue _catalogue;

  final Map<int, _CachedResolution> _cache = <int, _CachedResolution>{};
  static const Duration _ttl = Duration(minutes: 10);


  /// A candidate needs this much backing before its audio is used.
  static const double _acceptScore = 2.2;

  static const Map<String, String> _ua = <String, String>{
    'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
        'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept-Language': 'en-US,en;q=0.9,ar;q=0.8',
  };

  /// Resolves a playable stream for [track], trying each source in turn.
  Future<ResolvedAudio> resolve(Track track) async {
    final _CachedResolution? cached = _cache[track.id];
    if (cached != null && DateTime.now().difference(cached.at) < _ttl) {
      return cached.audio;
    }

    // A row that came from the SoundCloud catalogue carries its own stream:
    // no matching, no guessing.
    if (track.transcodings.isNotEmpty) {
      final ResolvedAudio? own = await _fromOwnTranscodings(track);
      if (own != null) {
        print('[audio] "${track.title}" -> soundcloud (catalogue row)');
        _cache[track.id] = _CachedResolution(own, DateTime.now());
        return own;
      }
    }

    final List<Future<ResolvedAudio?> Function()> sources =
        <Future<ResolvedAudio?> Function()>[
      () => _fromSoundCloud(track),
      () => _fromDeezer(track),
      () => _fromItunes(track),
    ];

    for (final Future<ResolvedAudio?> Function() source in sources) {
      try {
        final ResolvedAudio? audio = await source();
        if (audio != null) {
          print('[audio] "${track.title}" / "${track.artistName}" -> '
              '${audio.source} full=${audio.fullLength} hls=${audio.isHls}');
          _cache[track.id] = _CachedResolution(audio, DateTime.now());
          return audio;
        }
      } catch (error) {
        print('[audio] ${track.id} source failed: $error');
      }
    }

    // Last resort: the catalogue's own player endpoint.
    final String url = await _youtube.streamUrl(track.id);
    print('[audio] "${track.title}" / "${track.artistName}" -> youtube');
    final ResolvedAudio audio = ResolvedAudio(
      url: url,
      source: 'youtube',
      fullLength: true,
    );
    _cache[track.id] = _CachedResolution(audio, DateTime.now());
    return audio;
  }

  // ---------------------------------------------------------------- SoundCloud

  Future<ResolvedAudio?> _fromOwnTranscodings(Track track) async {
    final String? cid = await _catalogue.clientId();
    if (cid == null) return null;
    final List<Transcoding> ordered = <Transcoding>[
      ...track.transcodings.where((Transcoding t) => t.protocol == 'progressive'),
      ...track.transcodings.where((Transcoding t) => t.protocol == 'hls'),
    ];
    for (final Transcoding t in ordered) {
      final String? stream = await _openTranscoding(t.url, cid);
      if (stream == null) continue;
      return ResolvedAudio(
        url: stream,
        source: 'soundcloud',
        fullLength: true,
        isHls: t.protocol == 'hls',
      );
    }
    return null;
  }

  Future<ResolvedAudio?> _fromSoundCloud(Track track) async {
    final String? cid = await _catalogue.clientId();
    if (cid == null) return null;

    final List<Map<String, dynamic>> hits = <Map<String, dynamic>>[];
    for (final String query in _queries(track)) {
      final Uri search = Uri.https(
        'api-v2.soundcloud.com',
        '/search/tracks',
        <String, String>{
          'q': query,
          'client_id': cid,
          'limit': '12',
          'app_locale': 'en',
        },
      );
      try {
        final http.Response res = await _client
            .get(search, headers: _ua)
            .timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) continue;
        final dynamic decoded = jsonDecode(res.body);
        if (decoded is! Map) continue;
        for (final dynamic raw
            in (decoded['collection'] as List<dynamic>?) ?? <dynamic>[]) {
          if (raw is Map) hits.add(Map<String, dynamic>.from(raw));
        }
      } catch (_) {
        continue;
      }
    }
    if (hits.isEmpty) {
      print('[audio] soundcloud: no hits for "${track.title}"');
      return null;
    }

    final List<_Candidate> ranked = <_Candidate>[];
    for (final Map<String, dynamic> hit in hits) {
      final Map<String, dynamic> user = hit['user'] is Map
          ? Map<String, dynamic>.from(hit['user'] as Map)
          : <String, dynamic>{};
      final double score = _score(
        track,
        candTitle: (hit['title'] as String?) ?? '',
        candArtist: (user['username'] as String?) ?? '',
        candDurationMs: (hit['duration'] as num?)?.toInt() ?? 0,
      );
      // A 30 second SoundCloud snip is a preview, not the song.
      if ((hit['policy'] as String?) == 'SNIP') continue;
      if (score < _acceptScore) continue;
      final Map<dynamic, dynamic> media =
          hit['media'] is Map ? hit['media'] as Map : <dynamic, dynamic>{};
      Map<dynamic, dynamic>? progressive;
      Map<dynamic, dynamic>? plainHls;
      for (final dynamic raw
          in (media['transcodings'] as List<dynamic>?) ?? <dynamic>[]) {
        if (raw is! Map) continue;
        final Map<dynamic, dynamic> format =
            raw['format'] is Map ? raw['format'] as Map : <dynamic, dynamic>{};
        final String protocol = (format['protocol'] as String?) ?? '';
        if (protocol == 'progressive') {
          progressive ??= raw;
        } else if (protocol == 'hls') {
          plainHls ??= raw;
        }
      }
      final Map<dynamic, dynamic>? pick = progressive ?? plainHls;
      if (pick == null) continue; // DRM only: not ours to decrypt.
      ranked.add(_Candidate(
        score: score,
        source: 'soundcloud',
        title: (hit['title'] as String?) ?? '',
        artist: (user['username'] as String?) ?? '',
        durationMs: (hit['duration'] as num?)?.toInt() ?? 0,
        url: (pick['url'] as String?) ?? '',
        isHls: progressive == null,
      ));
    }
    ranked.sort((_Candidate a, _Candidate b) => b.score.compareTo(a.score));

    for (final _Candidate candidate in ranked) {
      final String? stream = await _openTranscoding(
          candidate.url ?? '', cid);
      if (stream == null) continue;
      return ResolvedAudio(
        url: stream,
        source: 'soundcloud',
        fullLength: true,
        isHls: candidate.isHls,
      );
    }
    print('[audio] soundcloud: nothing playable for "${track.title}"');
    return null;
  }

  Future<String?> _openTranscoding(String url, String clientId) async {
    if (url.isEmpty) return null;
    final Uri base = Uri.parse(url);
    final Uri withKey = base.replace(queryParameters: <String, String>{
      ...base.queryParameters,
      'client_id': clientId,
    });
    try {
      final http.Response res = await _client
          .get(withKey, headers: _ua)
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final dynamic decoded = jsonDecode(res.body);
      if (decoded is! Map) return null;
      final String? stream = decoded['url'] as String?;
      if (stream == null || stream.isEmpty) return null;
      return stream;
    } catch (_) {
      return null;
    }
  }

  // -------------------------------------------------------------------- Deezer

  Future<ResolvedAudio?> _fromDeezer(Track track) async {
    _Candidate? best;
    for (final String query in _queries(track)) {
      final Uri search =
          Uri.https('api.deezer.com', '/search', <String, String>{
        'q': query,
        'limit': '10',
      });
      try {
        final http.Response res = await _client
            .get(search, headers: _ua)
            .timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) continue;
        final dynamic decoded = jsonDecode(res.body);
        if (decoded is! Map) continue;
        for (final dynamic raw
            in (decoded['data'] as List<dynamic>?) ?? <dynamic>[]) {
          if (raw is! Map) continue;
          final Map<String, dynamic> hit = Map<String, dynamic>.from(raw);
          final String preview = (hit['preview'] as String?) ?? '';
          if (preview.isEmpty) continue;
          final Map<String, dynamic> artist = hit['artist'] is Map
              ? Map<String, dynamic>.from(hit['artist'] as Map)
              : <String, dynamic>{};
          final double score = _score(
            track,
            candTitle: (hit['title'] as String?) ?? '',
            candArtist: (artist['name'] as String?) ?? '',
            candDurationMs: ((hit['duration'] as num?)?.toInt() ?? 0) * 1000,
          );
          if (best == null || score > best.score) {
            best = _Candidate(
              score: score,
              source: 'deezer',
              title: (hit['title'] as String?) ?? '',
              artist: (artist['name'] as String?) ?? '',
              durationMs: ((hit['duration'] as num?)?.toInt() ?? 0) * 1000,
              url: preview,
            );
          }
        }
      } catch (_) {
        continue;
      }
    }
    if (best == null || best.score < _acceptScore) {
      print('[audio] deezer: no match for "${track.title}" '
          '(best ${best?.score ?? 0})');
      return null;
    }
    return ResolvedAudio(
      url: best.url ?? '',
      source: 'deezer',
      fullLength: false,
    );
  }

  // -------------------------------------------------------------------- iTunes

  Future<ResolvedAudio?> _fromItunes(Track track) async {
    _Candidate? best;
    for (final String query in _queries(track)) {
      final Uri search =
          Uri.https('itunes.apple.com', '/search', <String, String>{
        'term': query,
        'entity': 'song',
        'media': 'music',
        'limit': '10',
      });
      try {
        final http.Response res = await _client
            .get(search, headers: _ua)
            .timeout(const Duration(seconds: 15));
        if (res.statusCode != 200) continue;
        final dynamic decoded = jsonDecode(res.body);
        if (decoded is! Map) continue;
        for (final dynamic raw
            in (decoded['results'] as List<dynamic>?) ?? <dynamic>[]) {
          if (raw is! Map) continue;
          final Map<String, dynamic> hit = Map<String, dynamic>.from(raw);
          final String preview = (hit['previewUrl'] as String?) ?? '';
          if (preview.isEmpty) continue;
          final double score = _score(
            track,
            candTitle: (hit['trackName'] as String?) ?? '',
            candArtist: (hit['artistName'] as String?) ?? '',
            candDurationMs: (hit['trackTimeMillis'] as num?)?.toInt() ?? 0,
          );
          if (best == null || score > best.score) {
            best = _Candidate(
              score: score,
              source: 'itunes',
              title: (hit['trackName'] as String?) ?? '',
              artist: (hit['artistName'] as String?) ?? '',
              durationMs: (hit['trackTimeMillis'] as num?)?.toInt() ?? 0,
              url: preview,
            );
          }
        }
      } catch (_) {
        continue;
      }
    }
    if (best == null || best.score < _acceptScore) {
      print('[audio] itunes: no match for "${track.title}" '
          '(best ${best?.score ?? 0})');
      return null;
    }
    return ResolvedAudio(
      url: best.url ?? '',
      source: 'itunes',
      fullLength: false,
    );
  }

  // ---------------------------------------------------------------- the search

  /// Field-qualified first, then free text, then the title alone: catalogues
  /// spell the same song differently and a strict query can return nothing.
  List<String> _queries(Track track) {
    final String title = track.title.trim();
    final String artist = track.artistName.trim();
    final List<String> queries = <String>[];
    if (artist.isNotEmpty) {
      queries.add('track:"$title" artist:"$artist"');
      queries.add('$title $artist');
    }
    queries.add(title);
    return queries;
  }

  // ------------------------------------------------------------------- scoring

  static const List<String> _versionWords = <String>[
    'remix',
    'cover',
    'live',
    'karaoke',
    'instrumental',
    'slowed',
    'reverb',
    'nightcore',
    'sped up',
    '8d',
    'mashup',
    'acapella',
    'acappella',
    'bootleg',
    'extended',
    'tribute',
  ];

  double _score(
    Track track, {
    required String candTitle,
    required String candArtist,
    required int candDurationMs,
  }) {
    final String wantTitle = _normalize(track.title);
    final String gotTitle = _normalize(candTitle);
    if (wantTitle.isEmpty || gotTitle.isEmpty) return 0;

    final double titleSim = _similarity(wantTitle, gotTitle);

    final String wantArtist = _normalize(track.artistName);
    final String gotArtist = _normalize(candArtist);
    double artistSim =
        (wantArtist.isNotEmpty && gotArtist.isNotEmpty)
            ? _similarity(wantArtist, gotArtist)
            : 0;
    if (wantArtist.isNotEmpty && gotTitle.contains(wantArtist) && artistSim < 0.9) {
      artistSim = 0.9;
    }

    int delta = 1 << 30;
    if (track.durationMs > 0 && candDurationMs > 0) {
      delta = (candDurationMs - track.durationMs).abs();
    }
    // A different running time by this much is a different recording.
    if (delta > 20000) return 0;

    final List<String> wantTokens = wantTitle.split(' ');
    final List<String> gotTokens = gotTitle.split(' ');
    final bool contained = wantTokens.length >= 2 &&
        wantTokens.every((String token) => gotTokens.contains(token));

    final bool accepted = (titleSim >= 0.6 && artistSim >= 0.6) ||
        (titleSim >= 0.85 && delta <= 5000) ||
        (titleSim >= 0.7 && artistSim >= 0.45 && delta <= 5000) ||
        (contained && delta <= 3000);
    if (!accepted) return 0;

    final double titleTerm = contained && titleSim < 0.6 ? 0.6 : titleSim;
    double score = 2.0 * titleTerm + 1.2 * artistSim;
    if (delta <= 5000) {
      score += 1.0;
    } else if (delta <= 10000) {
      score += 0.6;
    }

    final String wantLower = track.title.toLowerCase();
    final String gotLower = candTitle.toLowerCase();
    for (final String word in _versionWords) {
      if (gotLower.contains(word) && !wantLower.contains(word)) score -= 2;
    }
    return score;
  }

  /// Token overlap with a typo allowance (F1, so a short title does not score
  /// full marks for sitting inside a long one), backed by a whole-string ratio.
  static double _similarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0;
    if (a == b) return 1;
    final List<String> left = a.split(' ');
    final List<String> right = b.split(' ');
    final Set<int> used = <int>{};
    int matched = 0;
    for (final String word in left) {
      for (int i = 0; i < right.length; i++) {
        if (used.contains(i)) continue;
        if (word == right[i] || _ratio(word, right[i]) >= 0.78) {
          matched++;
          used.add(i);
          break;
        }
      }
    }
    final double f1 = (2.0 * matched) / (left.length + right.length);
    final double whole =
        _ratio(a.replaceAll(' ', ''), b.replaceAll(' ', '')) * 0.9;
    return f1 > whole ? f1 : whole;
  }

  static double _ratio(String a, String b) {
    if (a.isEmpty && b.isEmpty) return 1;
    if (a.isEmpty || b.isEmpty) return 0;
    final int longest = a.length > b.length ? a.length : b.length;
    return 1 - (_distance(a, b) / longest);
  }

  static int _distance(String a, String b) {
    final List<int> previous = List<int>.generate(b.length + 1, (int i) => i);
    final List<int> current = List<int>.filled(b.length + 1, 0);
    for (int i = 1; i <= a.length; i++) {
      current[0] = i;
      for (int j = 1; j <= b.length; j++) {
        final int cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        final int deletion = previous[j] + 1;
        final int insertion = current[j - 1] + 1;
        final int substitution = previous[j - 1] + cost;
        int best = deletion < insertion ? deletion : insertion;
        if (substitution < best) best = substitution;
        current[j] = best;
      }
      for (int j = 0; j <= b.length; j++) {
        previous[j] = current[j];
      }
    }
    return previous[b.length];
  }

  static String _normalize(String value) {
    String text = value.toLowerCase();
    text = text.replaceAll(RegExp(r'\[[^\]]*\]|\([^)]*\)'), ' ');
    text = text.replaceAll(RegExp('[\u064B-\u0652\u0640]'), '');
    text = text
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه');
    text = text.replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]+'), ' ');
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }
}
