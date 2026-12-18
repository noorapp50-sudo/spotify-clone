// ignore_for_file: avoid_print
// SoundCloud as a catalogue, not just as an audio source.
//
// Every row this returns is a track SoundCloud streams in the clear, so a row
// that appears in search always has something to play. DRM-only tracks
// (SAMPLE-AES / FairPlay) are dropped here rather than shown and refused.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models.dart';
import 'music_api.dart';

class SoundCloudCatalogue {
  SoundCloudCatalogue({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;
  String? _clientId;

  static const Map<String, String> _ua = <String, String>{
    'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
        'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept-Language': 'en-US,en;q=0.9,ar;q=0.8',
  };

  /// The web player's public client id, scraped once and reused.
  Future<String?> clientId() async {
    final String? known = _clientId;
    if (known != null) return known;
    try {
      final http.Response home = await _client
          .get(Uri.parse('https://soundcloud.com/'), headers: _ua)
          .timeout(const Duration(seconds: 15));
      if (home.statusCode != 200) return null;
      final List<String> assets = RegExp(
              r'src="(https://a-v2\.sndcdn\.com/assets/[^"]+\.js)"')
          .allMatches(home.body)
          .map((Match m) => m.group(1) ?? '')
          .where((String u) => u.isNotEmpty)
          .toList()
          .reversed
          .take(10)
          .toList();
      for (final String url in assets) {
        try {
          final http.Response js = await _client
              .get(Uri.parse(url), headers: _ua)
              .timeout(const Duration(seconds: 15));
          final RegExpMatch? m =
              RegExp(r'client_id:"([A-Za-z0-9]{32})"').firstMatch(js.body);
          if (m != null) {
            _clientId = m.group(1);
            return _clientId;
          }
        } catch (_) {
          continue;
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<List<Track>> search(String query, {int limit = 20}) async {
    final String? cid = await clientId();
    if (cid == null) {
      throw ApiException('مش قادر أوصل لساوند كلاود دلوقتي.');
    }
    final Uri uri = Uri.https(
      'api-v2.soundcloud.com',
      '/search/tracks',
      <String, String>{
        'q': query,
        'client_id': cid,
        'limit': '$limit',
        'app_locale': 'en',
      },
    );
    final http.Response res = await _client
        .get(uri, headers: _ua)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw ApiException('مش قادر أدوّر على ساوند كلاود دلوقتي.');
    }
    final dynamic decoded = jsonDecode(res.body);
    if (decoded is! Map) return <Track>[];
    final List<Track> tracks = <Track>[];
    for (final dynamic raw
        in (decoded['collection'] as List<dynamic>?) ?? <dynamic>[]) {
      if (raw is! Map) continue;
      final Map<String, dynamic> hit = Map<String, dynamic>.from(raw);
      final Map<String, dynamic> user = hit['user'] is Map
          ? Map<String, dynamic>.from(hit['user'] as Map)
          : <String, dynamic>{};
      final Map<String, dynamic> media = hit['media'] is Map
          ? Map<String, dynamic>.from(hit['media'] as Map)
          : <String, dynamic>{};
      final List<Transcoding> transcodings = <Transcoding>[];
      for (final dynamic item
          in (media['transcodings'] as List<dynamic>?) ?? <dynamic>[]) {
        if (item is! Map) continue;
        final Transcoding t =
            Transcoding.fromJson(Map<String, dynamic>.from(item));
        if (t.protocol == 'progressive' || t.protocol == 'hls') {
          transcodings.add(t);
        }
      }
      // Nothing playable in the clear: leave it out of the catalogue.
      if (transcodings.isEmpty) continue;
      final String title = ((hit['title'] as String?) ?? '').trim();
      if (title.isEmpty) continue;
      tracks.add(Track(
        id: (hit['id'] as num?)?.toInt() ?? 0,
        title: title,
        durationMs: (hit['duration'] as num?)?.toInt() ?? 0,
        artistName: ((user['username'] as String?) ?? '').trim().isEmpty
            ? 'SoundCloud'
            : user['username'] as String,
        artistAvatar: user['avatar_url'] as String?,
        artworkUrl: hit['artwork_url'] as String?,
        genre: (hit['genre'] as String?) ?? '',
        playCount: (hit['playback_count'] as num?)?.toInt() ?? 0,
        likes: (hit['likes_count'] as num?)?.toInt() ?? 0,
        permalinkUrl: hit['permalink_url'] as String?,
        transcodings: transcodings,
      ));
    }
    return tracks;
  }
}
