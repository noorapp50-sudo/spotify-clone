import 'package:flutter_test/flutter_test.dart';
import 'package:spotifyclone/data/soundcloud_api.dart';
import 'package:spotifyclone/models.dart';

void main() {
  final SoundCloudApi api = SoundCloudApi();

  test('search finds Hamo El-Morshidy and the first track resolves to a stream',
      () async {
    final List<Track> tracks = await api.searchTracks('حمو المرشدي', limit: 10);
    expect(tracks, isNotEmpty, reason: 'search returned nothing');
    final Track first = tracks.first;
    expect(first.id, greaterThan(0));
    expect(first.title.isNotEmpty, isTrue);
    expect(first.artistName.isNotEmpty, isTrue);
    final String url = await api.streamUrl(first.id);
    expect(url, contains('m3u8'));
  }, timeout: const Timeout(Duration(seconds: 120)));

  test('charts parse', () async {
    final List<Track> tracks = await api.charts(limit: 5);
    expect(tracks.length, 5);
    expect(tracks.first.artworkSmall(), isNotNull);
    expect(formatDurationMs(tracks.first.durationMs), matches(RegExp(r'^\d+:\d\d$')));
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('search returns artists and playlists too', () async {
    final SearchResults results = await api.search('عمرو دياب');
    expect(results.tracks, isNotEmpty);
    expect(results.artists, isNotEmpty);
    expect(results.playlists, isNotEmpty);
    final Playlist full = await api.playlist(results.playlists.first.id);
    expect(full.tracks, isNotEmpty);
  }, timeout: const Timeout(Duration(seconds: 90)));

  test('track json round trip keeps what the library needs', () {
    final Track track = Track(
      id: 42,
      title: 'الولا حمو جه',
      durationMs: 212000,
      artistName: 'حمو المرشدي',
      artworkUrl: 'https://i1.sndcdn.com/artworks-x-large.jpg',
    );
    final Track back = Track.fromJson(track.toJson());
    expect(back.id, 42);
    expect(back.title, 'الولا حمو جه');
    expect(back.artistName, 'حمو المرشدي');
    expect(back.artworkSmall(), contains('t200x200'));
  });
}
