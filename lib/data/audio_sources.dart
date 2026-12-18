// ignore_for_file: avoid_print
// Audio resolution, in order of what actually plays:
//   1. SoundCloud  - the public api-v2 with the web client_id, no account.
//                    Only the streams SoundCloud serves in the clear are used;
//                    DRM (SAMPLE-AES / FairPlay) tracks are skipped.
//   2. Deezer      - the official 30 second preview, no auth.
//   3. iTunes      - Apple's public 30 second preview, no auth.
//   4. YouTube     - last, because it now answers playback from an app with a
//                    bot check, which is what the first build ran into.
//
// Nothing here talks to a server of ours: every request leaves the phone and
// the stream URL goes straight into the player.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models.dart';
import 'music_api.dart';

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

class _CachedResolution {
  _CachedResolution(this.audio, this.at);
  final ResolvedAudio audio;
  final DateTime at;
}

class AudioResolver {
  AudioResolver({MusicApi? youtube, http.Client? client})
      : _youtube = youtube ?? MusicApi(),
        _client = client ?? http.Client();

  final MusicApi _youtube;
  final http.Client _client;

  final Map<int, _CachedResolution> _cache = <int, _CachedResolution>{};
  static const Duration _ttl = Duration(minutes: 10);

  String? _scClientId;

  static const Map<String, String> _ua = <String, String>{
    'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
        'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept-Language': 'en-US,en;q=0.9,ar;q=0.8',
  };

  /// Resolves a playable stream for [track], trying each source in turn.
  Future<ResolvedAudio> resolve(Track track) async {
    final _CachedResolution? cached = _cache[track.id];
    if (cached != null &&
        DateTime.now().difference(cached.at) < _ttl) {
      return cached.audio;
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
          print('[audio] resolved track=${track.id} ${audio.source} '
              'full=${audio.fullLength} hls=${audio.isHls}');
          _cache[track.id] = _CachedResolution(audio, DateTime.now());
          return audio;
        }
      } catch (error) {
        print('[audio] ${track.id} source failed: $error');
      }
    }

    // Last resort: the catalogue's own player endpoint.
    final String url = await _youtube.streamUrl(track.id);
    print('[audio] resolved track=${track.id} youtube full=true hls=false');
    final ResolvedAudio audio = ResolvedAudio(
      url: url,
      source: 'youtube',
      fullLength: true,
    );
    _cache[track.id] = _CachedResolution(audio, DateTime.now());
    return audio;
  }

  // ---------------------------------------------------------------- SoundCloud

  Future<String?> _soundCloudClientId() async {
    final String? known = _scClientId;
    if (known != null) return known;
    final http.Response home = await _client
        .get(Uri.parse('https://soundcloud.com/'), headers: _ua)
        .timeout(const Duration(seconds: 15));
    if (home.statusCode != 200) return null;
    final Iterable<Match> assets = RegExp(
            r'src="(https://a-v2\.sndcdn\.com/assets/[^"]+\.js)"')
        .allMatches(home.body);
    final List<String> urls = assets
        .map((Match m) => m.group(1) ?? '')
        .where((String u) => u.isNotEmpty)
        .toList()
        .reversed
        .take(10)
        .toList();
    for (final String url in urls) {
      try {
        final http.Response js = await _client
            .get(Uri.parse(url), headers: _ua)
            .timeout(const Duration(seconds: 15));
        final RegExpMatch? m = RegExp(r'client_id:"([A-Za-z0-9]{32})"')
            .firstMatch(js.body);
        if (m != null) {
          _scClientId = m.group(1);
          return _scClientId;
        }
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  Future<ResolvedAudio?> _fromSoundCloud(Track track) async {
    final String? cid = await _soundCloudClientId();
    if (cid == null) return null;

    final Uri search = Uri.https(
      'api-v2.soundcloud.com',
      '/search/tracks',
      <String, String>{
        'q': '${track.title} ${track.artistName}',
        'client_id': cid,
        'limit': '12',
        'app_locale': 'en',
      },
    );
    final http.Response res = await _client
        .get(search, headers: _ua)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;

    final dynamic decoded = jsonDecode(res.body);
    if (decoded is! Map) return null;
    final List<dynamic> hits =
        (decoded['collection'] as List<dynamic>?) ?? <dynamic>[];

    Map<String, dynamic>? best;
    double bestScore = 0;
    for (final dynamic raw in hits) {
      if (raw is! Map) continue;
      final Map<String, dynamic> hit = Map<String, dynamic>.from(raw);
      final Map<String, dynamic> user =
          hit['user'] is Map ? Map<String, dynamic>.from(hit['user'] as Map) : <String, dynamic>{};
      final double score = _score(
        track,
        candTitle: (hit['title'] as String?) ?? '',
        candArtist: (user['username'] as String?) ?? '',
        candDurationMs: (hit['duration'] as num?)?.toInt() ?? 0,
      );
      final String policy = (hit['policy'] as String?) ?? '';
      final double adjusted = policy == 'SNIP' ? score - 0.6 : score;
      if (adjusted > bestScore) {
        bestScore = adjusted;
        best = hit;
      }
    }
    if (best == null || bestScore < 2.5) {
      print('[audio] soundcloud no match for ${track.id} '
          '(${hits.length} hits, best=$bestScore)');
      return null;
    }

    final Map<dynamic, dynamic> media =
        best['media'] is Map ? best['media'] as Map : <dynamic, dynamic>{};
    final List<dynamic> transcodings =
        (media['transcodings'] as List<dynamic>?) ?? <dynamic>[];
    Map<dynamic, dynamic>? progressive;
    Map<dynamic, dynamic>? plainHls;
    for (final dynamic raw in transcodings) {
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
    if (pick == null) {
      // Only encrypted (FairPlay / SAMPLE-AES) renditions: not ours to decrypt.
      print('[audio] soundcloud match is DRM only for ${track.id}');
      return null;
    }

    final String? streamUrl = await _openTranscoding(
        (pick['url'] as String?) ?? '', cid);
    if (streamUrl == null) return null;
    return ResolvedAudio(
      url: streamUrl,
      source: 'soundcloud',
      fullLength: true,
      isHls: progressive == null,
    );
  }

  Future<String?> _openTranscoding(String url, String clientId) async {
    if (url.isEmpty) return null;
    final Uri base = Uri.parse(url);
    final Uri withKey = base.replace(queryParameters: <String, String>{
      ...base.queryParameters,
      'client_id': clientId,
    });
    final http.Response res = await _client
        .get(withKey, headers: _ua)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final dynamic decoded = jsonDecode(res.body);
    if (decoded is! Map) return null;
    final String? stream = decoded['url'] as String?;
    if (stream == null || stream.isEmpty) return null;
    return stream;
  }

  // -------------------------------------------------------------------- Deezer

  Future<ResolvedAudio?> _fromDeezer(Track track) async {
    final Uri search = Uri.https('api.deezer.com', '/search', <String, String>{
      'q': 'track:"${track.title}" artist:"${track.artistName}"',
      'limit': '8',
    });
    final http.Response res = await _client
        .get(search, headers: _ua)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final dynamic decoded = jsonDecode(res.body);
    if (decoded is! Map) return null;
    final List<dynamic> hits = (decoded['data'] as List<dynamic>?) ?? <dynamic>[];

    String? bestPreview;
    double bestScore = 0;
    for (final dynamic raw in hits) {
      if (raw is! Map) continue;
      final Map<String, dynamic> hit = Map<String, dynamic>.from(raw);
      final Map<String, dynamic> artist =
          hit['artist'] is Map ? Map<String, dynamic>.from(hit['artist'] as Map) : <String, dynamic>{};
      final String preview = (hit['preview'] as String?) ?? '';
      if (preview.isEmpty) continue;
      final double score = _score(
        track,
        candTitle: (hit['title'] as String?) ?? '',
        candArtist: (artist['name'] as String?) ?? '',
        candDurationMs: ((hit['duration'] as num?)?.toInt() ?? 0) * 1000,
      );
      if (score > bestScore) {
        bestScore = score;
        bestPreview = preview;
      }
    }
    if (bestPreview == null || bestScore < 2.5) {
      print('[audio] deezer no match for ${track.id} best=$bestScore');
      return null;
    }
    return ResolvedAudio(
      url: bestPreview,
      source: 'deezer',
      fullLength: false,
    );
  }

  // -------------------------------------------------------------------- iTunes

  Future<ResolvedAudio?> _fromItunes(Track track) async {
    final Uri search =
        Uri.https('itunes.apple.com', '/search', <String, String>{
      'term': '${track.artistName} ${track.title}',
      'entity': 'song',
      'media': 'music',
      'limit': '10',
    });
    final http.Response res = await _client
        .get(search, headers: _ua)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final dynamic decoded = jsonDecode(res.body);
    if (decoded is! Map) return null;
    final List<dynamic> hits =
        (decoded['results'] as List<dynamic>?) ?? <dynamic>[];

    String? bestPreview;
    double bestScore = 0;
    for (final dynamic raw in hits) {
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
      if (score > bestScore) {
        bestScore = score;
        bestPreview = preview;
      }
    }
    if (bestPreview == null || bestScore < 2.5) {
      print('[audio] itunes no match for ${track.id} best=$bestScore');
      return null;
    }
    return ResolvedAudio(
      url: bestPreview,
      source: 'itunes',
      fullLength: false,
    );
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

    double score = 0;
    if (gotTitle == wantTitle) {
      score += 2;
    } else if (gotTitle.contains(wantTitle) || wantTitle.contains(gotTitle)) {
      score += 1.2;
    } else {
      final Set<String> a = wantTitle.split(' ').toSet();
      final Set<String> b = gotTitle.split(' ').toSet();
      final int shared = a.intersection(b).length;
      final int total = a.union(b).length;
      final double overlap = total == 0 ? 0 : shared / total;
      if (overlap < 0.6) return 0;
      score += 0.9;
    }

    final String wantArtist = _normalize(track.artistName);
    final String gotArtist = _normalize(candArtist);
    if (wantArtist.isNotEmpty) {
      if (gotArtist.contains(wantArtist) ||
          wantArtist.contains(gotArtist) && gotArtist.isNotEmpty ||
          gotTitle.contains(wantArtist)) {
        score += 1;
      }
    }

    if (track.durationMs > 0 && candDurationMs > 0) {
      final int delta = (candDurationMs - track.durationMs).abs();
      if (delta <= 5000) {
        score += 1;
      } else if (delta <= 15000) {
        score += 0.3;
      } else {
        score -= 1;
      }
    }

    final String wantLower = track.title.toLowerCase();
    final String gotLower = candTitle.toLowerCase();
    for (final String word in _versionWords) {
      if (gotLower.contains(word) && !wantLower.contains(word)) score -= 2;
    }
    return score;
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
