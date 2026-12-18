import 'package:http/http.dart' as http;
import 'package:spotifyclone/data/music_api.dart';
import 'package:spotifyclone/models.dart';

Future<void> main() async {
  final MusicApi api = MusicApi();

  final List<Track> tracks = await api.searchTracks('حمو المرشدي', limit: 20);
  print('SEARCH tracks: ${tracks.length}');
  for (final Track t in tracks.take(4)) {
    print('  ${t.id} | ${t.title} | ${t.artistName} | ${formatDurationMs(t.durationMs)} | art=${t.artworkUrl == null ? "none" : t.artworkUrl!.substring(0, 60)} | video=${t.videoId}');
  }

  final List<Artist> artists = await api.searchArtists('حمو المرشدي', limit: 5);
  print('SEARCH artists: ${artists.length}');
  if (artists.isNotEmpty) {
    final Artist a = await api.artist(artists.first.id);
    print('  artist page: ${a.name} | followers=${a.followers} | art=${a.avatarUrl != null}');
    final List<Track> at = await api.artistTracks(artists.first.id, limit: 20);
    print('  artist tracks: ${at.length}');
  }

  final List<Playlist> pls = await api.searchPlaylists('عربي', limit: 10);
  print('SEARCH playlists: ${pls.length}');
  for (final Playlist p in pls.take(3)) {
    print('  ${p.title.substring(0, p.title.length > 40 ? 40 : p.title.length)} | by ${p.userName} | art=${p.artworkUrl != null}');
  }
  if (pls.isNotEmpty) {
    final Playlist full = await api.playlist(pls.first.id);
    print('  playlist page: "${full.title}" by ${full.userName} | tracks=${full.tracks.length} | count=${full.trackCount} | art=${full.artworkUrl != null}');
    if (full.tracks.isNotEmpty) {
      final Track t = full.tracks.first;
      print('    first: ${t.title} | ${t.artistName} | ${formatDurationMs(t.durationMs)}');
    }
  }

  final List<Track> charts = await api.charts(limit: 20);
  print('CHARTS: ${charts.length}');

  final SearchResults sr = await api.search('عمرو دياب');
  print('SEARCH all: tracks=${sr.tracks.length} artists=${sr.artists.length} playlists=${sr.playlists.length}');

  if (tracks.isNotEmpty) {
    final String url = await api.streamUrl(tracks.first.id);
    print('STREAM url host: ${Uri.parse(url).host} len=${url.length}');
    final http.Response res = await http.get(
      Uri.parse(url),
      headers: <String, String>{'Range': 'bytes=0-131071'},
    );
    print('STREAM fetch: ${res.statusCode} ${res.headers['content-type']} ${res.bodyBytes.length} bytes');
  }
  api.clearCache();
}
