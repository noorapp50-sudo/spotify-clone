// The client ladder reports itself to logcat so a failed play can be told
// apart from a broken app without a debugger attached.
// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class _CacheEntry {
  _CacheEntry(this.data, this.at);
  final dynamic data;
  final DateTime at;
}

/// A repository over YouTube Music's own endpoints.
///
/// Two clients, each doing the one job it is still allowed to do:
///  * WEB_REMIX, the music web app's client, for search and browse.
///  * ANDROID_VR for the player, because it is the client that still hands back
///    direct, unenciphered audio URLs without a token and without a sign-in.
///
/// No account of anyone's, no key of ours, no server in between: every request
/// is made from the phone and the stream URL goes straight to the player.
class MusicApi {
  static const String _musicHost = 'https://music.youtube.com';
  static const String _wwwHost = 'https://www.youtube.com';
  static const String _webKey = 'AIzaSyC9XL3ZjWddXya6X74dJoCTL-WEYFDNX30';

  static const String _webVersion = '1.20261213.16.00';
  static const String _webUa =
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

  static const String _vrVersion = '1.60.19';
  static const String _vrUa =
      'com.google.android.apps.youtube.vr.oculus/1.60.19 (Linux; U; Android 12; GB) gzip';

  final http.Client _client = http.Client();
  final Map<String, _CacheEntry> _cache = <String, _CacheEntry>{};
  static const Duration _ttl = Duration(minutes: 10);

  // Music search filters, protobuf-encoded the way the web app sends them.
  static const String _filterSongs = 'EgWKAQIIAWoKEAkQBRAKEAMQBA%3D%3D';
  static const String _filterArtists = 'EgWKAQIgAWoKEAkQBRAKEAMQBA%3D%3D';
  static const String _filterPlaylists = 'EgWKAQIoAWoKEAkQBRAKEAMQBA%3D%3D';

  Map<String, dynamic> _webContext() => <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': 'WEB_REMIX',
          'clientVersion': _webVersion,
          'hl': 'en',
          'gl': 'US',
        },
      };

  Map<String, dynamic> _vrContext() => <String, dynamic>{
        'client': <String, dynamic>{
          'clientName': 'ANDROID_VR',
          'clientVersion': _vrVersion,
          'deviceMake': 'Oculus',
          'deviceModel': 'Quest 3',
          'osName': 'Android',
          'osVersion': '12',
          'androidSdkVersion': 32,
          'hl': 'en',
          'gl': 'US',
        },
      };

  Future<dynamic> _post(
    String host,
    String path,
    Map<String, dynamic> body, {
    required bool vr,
    bool useCache = true,
    String? cacheKey,
    String? userAgent,
  }) async {
    final String key = cacheKey ?? '$host$path${jsonEncode(body)}';
    if (useCache) {
      final _CacheEntry? hit = _cache[key];
      if (hit != null && DateTime.now().difference(hit.at) < _ttl) return hit.data;
    }
    final http.Response res;
    try {
      res = await _client
          .post(
            Uri.parse('$host$path'),
            headers: <String, String>{
              'Content-Type': 'application/json',
              'User-Agent': userAgent ?? (vr ? _vrUa : _webUa),
              'Origin': host,
              'Referer': '$host/',
              'Accept-Language': 'en-US,en;q=0.9,ar;q=0.8',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
    } catch (_) {
      throw ApiException('مش قادر أوصل للنت دلوقتي، جرّب تاني.');
    }
    if (res.statusCode != 200) {
      throw ApiException('مش قادر أجيب الأغاني دلوقتي، جرّب تاني بعد شوية.');
    }
    final dynamic data;
    try {
      data = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      throw ApiException('مش قادر أقرا الرد، جرّب تاني.');
    }
    if (useCache) {
      if (_cache.length > 120) _cache.clear();
      _cache[key] = _CacheEntry(data, DateTime.now());
    }
    return data;
  }

  // ---------------------------------------------------------------- helpers

  Iterable<Map<dynamic, dynamic>> _maps(dynamic node) sync* {
    if (node is Map) {
      yield node;
      for (final dynamic v in node.values) {
        yield* _maps(v);
      }
    } else if (node is List) {
      for (final dynamic v in node) {
        yield* _maps(v);
      }
    }
  }

  Map<dynamic, dynamic>? _firstWith(dynamic node, String key) {
    for (final Map<dynamic, dynamic> m in _maps(node)) {
      if (m.containsKey(key)) return m;
    }
    return null;
  }

  String? _textOf(dynamic node) {
    if (node == null) return null;
    if (node is String) return node;
    if (node is Map) {
      final dynamic simple = node['simpleText'];
      if (simple is String && simple.trim().isNotEmpty) return simple.trim();
      final dynamic runs = node['runs'];
      if (runs is List) {
        final StringBuffer sb = StringBuffer();
        for (final dynamic r in runs) {
          if (r is Map && r['text'] is String) sb.write(r['text']);
        }
        final String out = sb.toString().trim();
        return out.isEmpty ? null : out;
      }
    }
    return null;
  }

  /// The largest artwork the response carries, asked for at a size that looks
  /// sharp on a phone instead of the 60px rung these responses default to.
  String? _thumbnailUrl(dynamic node) {
    final Map<dynamic, dynamic>? holder =
        _firstWith(node, 'musicThumbnailRenderer') ?? _firstWith(node, 'thumbnailRenderer');
    if (holder == null) return null;
    String? best;
    int bestArea = 0;
    for (final Map<dynamic, dynamic> m in _maps(holder)) {
      final dynamic url = m['url'];
      if (url is String && m['width'] is num && m['height'] is num) {
        final int area = (m['width'] as num).toInt() * (m['height'] as num).toInt();
        if (area >= bestArea) {
          bestArea = area;
          best = url;
        }
      }
    }
    return best == null ? null : _upgradeThumb(best);
  }

  String _upgradeThumb(String url) {
    final RegExpMatch? m = RegExp(r'=w\d+-h\d+[^=]*$').firstMatch(url);
    if (m != null) {
      return url.replaceRange(m.start, m.end, '=w544-h544-l90-rj');
    }
    final RegExpMatch? s = RegExp(r'=s\d+[^=]*$').firstMatch(url);
    if (s != null) {
      return url.replaceRange(s.start, s.end, '=s544-c-k-c0x00ffffff-no-rj');
    }
    return url;
  }

  String? _videoId(dynamic item) {
    final Map<dynamic, dynamic>? direct = _firstWith(item, 'playlistItemData');
    if (direct != null && direct['videoId'] is String) return direct['videoId'] as String;
    for (final Map<dynamic, dynamic> m in _maps(item)) {
      final dynamic we = m['watchEndpoint'];
      if (we is Map && we['videoId'] is String) return we['videoId'] as String;
    }
    return null;
  }

  /// The item's own target. A playlist row also carries a link to its owner in
  /// the subtitle, so the first browse endpoint found is not the right one.
  String? _browseId(dynamic item) {
    if (item is Map) {
      final dynamic ne = item['navigationEndpoint'];
      if (ne is Map) {
        final dynamic be = ne['browseEndpoint'];
        if (be is Map && be['browseId'] is String) return be['browseId'] as String;
      }
      final dynamic title = item['title'];
      if (title is Map && title['runs'] is List) {
        for (final dynamic r in title['runs'] as List) {
          if (r is Map && r['navigationEndpoint'] is Map) {
            final dynamic be = (r['navigationEndpoint'] as Map)['browseEndpoint'];
            if (be is Map && be['browseId'] is String) return be['browseId'] as String;
          }
        }
      }
    }
    for (final Map<dynamic, dynamic> m in _maps(item)) {
      final dynamic pw = m['watchPlaylistEndpoint'];
      if (pw is Map && pw['playlistId'] is String) return 'VL${pw['playlistId']}';
    }
    return null;
  }

  List<Map<dynamic, dynamic>> _items(dynamic data) {
    final List<Map<dynamic, dynamic>> out = <Map<dynamic, dynamic>>[];
    for (final Map<dynamic, dynamic> m in _maps(data)) {
      final dynamic a = m['musicResponsiveListItemRenderer'];
      if (a is Map) {
        out.add(a);
        continue;
      }
      final dynamic b = m['musicTwoRowItemRenderer'];
      if (b is Map) out.add(b);
    }
    return out;
  }

  String? _flexText(Map<dynamic, dynamic> item, int column) {
    final dynamic flex = item['flexColumns'];
    if (flex is! List || flex.length <= column) return null;
    final dynamic col = flex[column];
    if (col is! Map) return null;
    final dynamic holder = col['musicResponsiveListItemFlexColumnRenderer'];
    if (holder is! Map) return null;
    return _textOf(holder['text']);
  }

  List<String> _subtitleParts(Map<dynamic, dynamic> item) {
    final List<String> parts = <String>[];
    dynamic text;
    final dynamic flex = item['flexColumns'];
    if (flex is List && flex.length > 1) {
      final dynamic col = flex[1];
      if (col is Map) {
        final dynamic holder = col['musicResponsiveListItemFlexColumnRenderer'];
        if (holder is Map) text = holder['text'];
      }
    }
    text ??= item['subtitle'];
    if (text is Map && text['runs'] is List) {
      for (final dynamic r in text['runs'] as List) {
        if (r is Map && r['text'] is String) {
          final String t = (r['text'] as String).trim();
          if (t.isNotEmpty && t != '•') parts.add(t);
        }
      }
    } else {
      final String? single = _textOf(text);
      if (single != null) {
        for (final String s in single.split('•')) {
          final String t = s.trim();
          if (t.isNotEmpty) parts.add(t);
        }
      }
    }
    return parts;
  }

  String? _lengthText(Map<dynamic, dynamic> item) {
    final dynamic fixed = item['fixedColumns'];
    if (fixed is List && fixed.isNotEmpty) {
      final dynamic col = fixed.first;
      if (col is Map) {
        final dynamic holder = col['musicResponsiveListItemFixedColumnRenderer'];
        if (holder is Map) {
          final String? t = _textOf(holder['text']);
          if (t != null) return t;
        }
      }
    }
    return null;
  }

  int _parseDurationMs(String? text) {
    if (text == null) return 0;
    int seconds = 0;
    for (final String b in text.split(':')) {
      final int? v = int.tryParse(b.trim());
      if (v == null) return 0;
      seconds = seconds * 60 + v;
    }
    return seconds * 1000;
  }

  Track? _trackFromItem(Map<dynamic, dynamic> item) {
    final String? id = _videoId(item);
    if (id == null) return null;
    final String? title = _flexText(item, 0) ?? _textOf(item['title']);
    if (title == null || title.isEmpty) return null;
    final List<String> parts = _subtitleParts(item);
    String? artistId;
    for (final Map<dynamic, dynamic> m in _maps(item)) {
      final dynamic be = m['browseEndpoint'];
      if (be is Map && be['browseId'] is String && (be['browseId'] as String).startsWith('UC')) {
        artistId = be['browseId'] as String;
        break;
      }
    }
    return Track(
      id: stableSourceId(id),
      videoId: id,
      title: title,
      durationMs: _parseDurationMs(_lengthText(item) ?? (parts.length > 2 ? parts.last : null)),
      artistName: parts.isNotEmpty ? parts.first : 'Unknown artist',
      artistId: artistId == null ? null : stableSourceId(artistId),
      artworkUrl: _thumbnailUrl(item),
      genre: parts.length > 2 ? parts[2] : '',
      permalinkUrl: 'https://music.youtube.com/watch?v=$id',
    );
  }

  Artist? _artistFromItem(Map<dynamic, dynamic> item) {
    final String? id = _browseId(item);
    if (id == null || !id.startsWith('UC')) return null;
    final String? name = _flexText(item, 0) ?? _textOf(item['title']);
    if (name == null || name.isEmpty) return null;
    return Artist(
      id: stableSourceId(id),
      sourceId: id,
      name: name,
      avatarUrl: _thumbnailUrl(item),
      followers: 0,
      trackCount: 0,
    );
  }

  Playlist? _playlistFromItem(Map<dynamic, dynamic> item) {
    final String? id = _browseId(item);
    if (id == null || !id.startsWith('VL')) return null;
    final String? title = _textOf(item['title']) ?? _flexText(item, 0);
    if (title == null || title.isEmpty) return null;
    final List<String> parts = _subtitleParts(item);
    int count = 0;
    for (final String p in parts) {
      final RegExpMatch? m = RegExp(r'^([\d,]+)\s+(song|track)').firstMatch(p);
      if (m != null) count = int.tryParse(m.group(1)!.replaceAll(',', '')) ?? 0;
    }
    return Playlist(
      id: stableSourceId(id),
      sourceId: id,
      title: title,
      trackCount: count,
      userName: parts.isNotEmpty ? parts.first : 'YouTube Music',
      artworkUrl: _thumbnailUrl(item),
      permalinkUrl: 'https://music.youtube.com/playlist?list=${id.substring(2)}',
    );
  }

  int _countFrom(String? text) {
    if (text == null) return 0;
    final RegExpMatch? m = RegExp(r'([\d.,]+)\s*([KMB]?)\s*(?:tracks|songs|subscribers)').firstMatch(text);
    if (m == null) return 0;
    double v = double.tryParse(m.group(1)!.replaceAll(',', '')) ?? 0;
    switch (m.group(2)) {
      case 'K':
        v *= 1000;
        break;
      case 'M':
        v *= 1000000;
        break;
      case 'B':
        v *= 1000000000;
        break;
    }
    return v.round();
  }

  // ------------------------------------------------------------------ public

  Future<dynamic> _searchRaw(String query, String? filter) {
    return _post(
      _musicHost,
      '/youtubei/v1/search?key=$_webKey&prettyPrint=false',
      <String, dynamic>{
        'context': _webContext(),
        'query': query,
        if (filter != null) 'params': filter,
      },
      vr: false,
      cacheKey: 'search:$query:${filter ?? ''}',
    );
  }

  Future<dynamic> _browseRaw(String browseId) {
    return _post(
      _musicHost,
      '/youtubei/v1/browse?key=$_webKey&prettyPrint=false',
      <String, dynamic>{'context': _webContext(), 'browseId': browseId},
      vr: false,
      cacheKey: 'browse:$browseId',
    );
  }

  Future<List<Track>> searchTracks(String query, {int limit = 30, int offset = 0}) async {
    final dynamic data = await _searchRaw(query, _filterSongs);
    final List<Track> out = <Track>[];
    for (final Map<dynamic, dynamic> item in _items(data)) {
      final Track? t = _trackFromItem(item);
      // A song, not an hour-long compilation video wearing the same filter.
      if (t != null && t.durationMs > 0 && t.durationMs <= 20 * 60 * 1000) out.add(t);
      if (out.length >= limit) break;
    }
    return out;
  }

  Future<List<Artist>> searchArtists(String query, {int limit = 10}) async {
    final dynamic data = await _searchRaw(query, _filterArtists);
    final List<Artist> out = <Artist>[];
    for (final Map<dynamic, dynamic> item in _items(data)) {
      final Artist? a = _artistFromItem(item);
      if (a != null) out.add(a);
      if (out.length >= limit) break;
    }
    return out;
  }

  Future<List<Playlist>> searchPlaylists(String query, {int limit = 10}) async {
    final dynamic data = await _searchRaw(query, _filterPlaylists);
    final List<Playlist> out = <Playlist>[];
    for (final Map<dynamic, dynamic> item in _items(data)) {
      final Playlist? p = _playlistFromItem(item);
      if (p != null) out.add(p);
      if (out.length >= limit) break;
    }
    return out;
  }

  Future<SearchResults> search(String query) async {
    final Future<List<Track>> tracks = searchTracks(query, limit: 30);
    final Future<List<Artist>> artists = searchArtists(query, limit: 10);
    final Future<List<Playlist>> playlists = searchPlaylists(query, limit: 10);
    return SearchResults(
      tracks: await tracks,
      artists: await artists,
      playlists: await playlists,
    );
  }

  /// The home rows. This client has no open trending endpoint, so a row is a
  /// search, the same shape the screens already expect.
  Future<List<Track>> charts({
    String genre = 'soundcloud:genres:all-music',
    int limit = 20,
  }) {
    const Map<String, String> rows = <String, String>{
      'soundcloud:genres:all-music': 'أغاني جديدة',
      'electronic': 'electronic music',
      'hiphop': 'hip hop',
    };
    return searchTracks(rows[genre] ?? 'أغاني جديدة', limit: limit);
  }

  Future<Playlist> playlist(int id) async {
    final String source = _requireSource(id, 'playlist');
    final dynamic data = await _browseRaw(source);
    final List<Track> tracks = <Track>[];
    for (final Map<dynamic, dynamic> item in _items(data)) {
      final Track? t = _trackFromItem(item);
      if (t != null) tracks.add(t);
    }
    final Map<dynamic, dynamic>? header = _firstWith(data, 'musicResponsiveHeaderRenderer') ??
        _firstWith(data, 'musicEditablePlaylistDetailHeaderRenderer') ??
        _firstWith(data, 'musicDetailHeaderRenderer');
    String title = 'Playlist';
    String owner = 'YouTube Music';
    int count = tracks.length;
    if (header != null) {
      title = _textOf(header['title']) ?? title;
      final dynamic sub = header['subtitle'];
      if (sub is Map && sub['runs'] is List) {
        for (final dynamic r in sub['runs'] as List) {
          if (r is Map && r['navigationEndpoint'] is Map) {
            final String? n = _textOf(r);
            if (n != null && n.isNotEmpty) owner = n;
          }
        }
      }
      final int parsed = _countFrom(_textOf(header['secondSubtitle']));
      if (parsed > 0) count = parsed;
    }
    return Playlist(
      id: id,
      sourceId: source,
      title: title,
      trackCount: count,
      userName: owner,
      artworkUrl: header == null ? null : _thumbnailUrl(header),
      tracks: tracks,
      permalinkUrl:
          'https://music.youtube.com/playlist?list=${source.startsWith('VL') ? source.substring(2) : source}',
    );
  }

  Future<Artist> artist(int id) async {
    final String source = _requireSource(id, 'artist');
    final dynamic data = await _browseRaw(source);
    final Map<dynamic, dynamic>? header = _firstWith(data, 'musicImmersiveHeaderRenderer') ??
        _firstWith(data, 'musicVisualHeaderRenderer') ??
        _firstWith(data, 'musicResponsiveHeaderRenderer');
    String name = 'Artist';
    String? avatar;
    int followers = 0;
    if (header != null) {
      name = _textOf(header['title']) ?? name;
      avatar = _thumbnailUrl(header);
    }
    for (final Map<dynamic, dynamic> m in _maps(data)) {
      for (final dynamic v in m.values) {
        final String? t = _textOf(v);
        if (t != null && t.contains('subscriber')) {
          final int n = _countFrom(t);
          if (n > 0) followers = n;
          break;
        }
      }
      if (followers > 0) break;
    }
    return Artist(
      id: id,
      sourceId: source,
      name: name,
      avatarUrl: avatar,
      followers: followers,
    );
  }

  Future<List<Track>> artistTracks(int id, {int limit = 50}) async {
    final String source = _requireSource(id, 'artist');
    final dynamic data = await _browseRaw(source);
    final List<Track> out = <Track>[];
    for (final Map<dynamic, dynamic> item in _items(data)) {
      final Track? t = _trackFromItem(item);
      if (t != null) out.add(t);
      if (out.length >= limit) break;
    }
    return out;
  }

  Future<Track> track(int id) async {
    final String source = _requireSource(id, 'track');
    final Map<String, dynamic> details = await _player(source);
    final Map<dynamic, dynamic> vd = (details['videoDetails'] as Map?) ?? <dynamic, dynamic>{};
    return Track(
      id: id,
      videoId: source,
      title: (vd['title'] as String?) ?? 'Untitled',
      durationMs: (int.tryParse('${vd['lengthSeconds']}') ?? 0) * 1000,
      artistName: (vd['author'] as String?) ?? 'Unknown artist',
      permalinkUrl: 'https://music.youtube.com/watch?v=$source',
    );
  }

  /// The player is asked by several clients in turn. YouTube refuses a given
  /// client on some networks and for some catalogue entries, and a different
  /// one answers; whichever answers first is remembered for next time.
  static const List<String> _playerClients = <String>[
    'ANDROID_VR',
    'IOS',
    'TVHTML5',
    'MWEB',
  ];

  String? _preferredClient;

  Map<String, dynamic> _playerContext(String name) {
    switch (name) {
      case 'IOS':
        return <String, dynamic>{
          'clientName': 'IOS',
          'clientVersion': '20.10.4',
          'deviceMake': 'Apple',
          'deviceModel': 'iPhone16,2',
          'osName': 'iPhone',
          'osVersion': '18.3.2.22D82',
          'hl': 'en',
          'gl': 'US',
        };
      case 'TVHTML5':
        return <String, dynamic>{
          'clientName': 'TVHTML5',
          'clientVersion': '7.20250120.19.00',
          'hl': 'en',
          'gl': 'US',
        };
      case 'MWEB':
        return <String, dynamic>{
          'clientName': 'MWEB',
          'clientVersion': '2.20250101.00.00',
          'hl': 'en',
          'gl': 'US',
        };
      default:
        return _vrContext()['client'] as Map<String, dynamic>;
    }
  }

  String _playerUa(String name) {
    switch (name) {
      case 'IOS':
        return 'com.google.ios.youtube/20.10.4 (iPhone16,2; U; CPU iOS 18_3_2 like Mac OS X;)';
      case 'TVHTML5':
        return 'Mozilla/5.0 (ChromiumStylePlatform) Cobalt/Version';
      case 'MWEB':
        return 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 '
            '(KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';
      default:
        return _vrUa;
    }
  }

  Future<Map<String, dynamic>> _playerOnce(String videoId, String clientName) async {
    final dynamic data = await _post(
      _wwwHost,
      '/youtubei/v1/player?prettyPrint=false',
      <String, dynamic>{
        'context': <String, dynamic>{'client': _playerContext(clientName)},
        'videoId': videoId,
        'contentCheckOk': true,
        'racyCheckOk': true,
      },
      vr: true,
      useCache: false,
      userAgent: _playerUa(clientName),
    );
    if (data is! Map) {
      throw ApiException('مش قادر أشغّل الأغنية دي دلوقتي، جرّب أغنية تانية.');
    }
    return Map<String, dynamic>.from(data);
  }

  /// Resolves the playable payload, trying each client until one answers.
  Future<Map<String, dynamic>> _player(String videoId) async {
    final List<String> order = <String>[
      if (_preferredClient != null) _preferredClient!,
      ..._playerClients.where((String c) => c != _preferredClient),
    ];
    String? lastReason;
    for (final String client in order) {
      Map<String, dynamic> data;
      try {
        data = await _playerOnce(videoId, client);
      } on ApiException {
        continue;
      }
      final Map<dynamic, dynamic> status =
          (data['playabilityStatus'] as Map?) ?? <dynamic, dynamic>{};
      final Map<dynamic, dynamic> streaming =
          (data['streamingData'] as Map?) ?? <dynamic, dynamic>{};
      final bool hasAudio = streaming['adaptiveFormats'] is List ||
          streaming['formats'] is List;
      if (status['status'] == 'OK' && hasAudio) {
        _preferredClient = client;
        print('[ytmusic] win rung=$client video=$videoId');
        return data;
      }
      final String reason = (status['reason'] as String?) ?? '';
      print('[ytmusic] rung=$client video=$videoId status=${status['status']} reason=$reason');
      if (reason.isNotEmpty) lastReason = reason;
    }
    print('[ytmusic] refused video=$videoId tried=${order.join(',')} last=${lastReason ?? 'none'}');
    if (lastReason != null && lastReason.toLowerCase().contains('not a bot')) {
      throw ApiException(
        'مش قادر أشغّل الأغنية دي من الشبكة دي دلوقتي، جرّب أغنية تانية أو شبكة تانية.',
      );
    }
    throw ApiException('مش قادر أشغّل الأغنية دي دلوقتي، جرّب أغنية تانية.');
  }

  /// A fresh, direct audio URL. Never cached: they expire within hours and they
  /// are tied to the network that asked for them.
  Future<String> streamUrl(int trackId) async {
    final String videoId = _requireSource(trackId, 'track');
    final Map<String, dynamic> data = await _player(videoId);
    final Map<dynamic, dynamic> sd = (data['streamingData'] as Map?) ?? <dynamic, dynamic>{};
    final List<dynamic> all = <dynamic>[
      ...((sd['adaptiveFormats'] as List?) ?? <dynamic>[]),
      ...((sd['formats'] as List?) ?? <dynamic>[]),
    ];
    if (all.isEmpty) {
      throw ApiException('مش قادر أشغّل الأغنية دي دلوقتي، جرّب أغنية تانية.');
    }
    Map<dynamic, dynamic>? chosen;
    for (final int itag in <int>[140, 251, 139, 249]) {
      for (final dynamic f in all) {
        if (f is Map && f['itag'] == itag && f['url'] is String) {
          chosen = f;
          break;
        }
      }
      if (chosen != null) break;
    }
    if (chosen == null) {
      for (final dynamic f in all) {
        if (f is Map && f['url'] is String && '${f['mimeType']}'.startsWith('audio')) {
          chosen = f;
          break;
        }
      }
    }
    final dynamic url = chosen?['url'];
    if (url is! String || url.isEmpty) {
      throw ApiException('مش قادر أشغّل الأغنية دي دلوقتي، جرّب أغنية تانية.');
    }
    return url;
  }

  String _requireSource(int id, String kind) {
    final String? source = sourceIdForId(id);
    if (source == null || source.isEmpty) {
      throw ApiException('الأغنية دي مش موجودة في الكتالوج، دوّر عليها تاني.');
    }
    return source;
  }

  void clearCache() => _cache.clear();
}
