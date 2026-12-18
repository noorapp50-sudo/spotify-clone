import 'package:flutter_test/flutter_test.dart';
import 'package:spotifyclone/models.dart';
import 'package:spotifyclone/ui/kit.dart';

void main() {
  test('track round trip keeps catalogue ID and artwork for saved songs', () {
    const String video = 'test-video';
    final int id = stableSourceId(video);
    final Track song = Track(
      id: id,
      videoId: video,
      title: 'أغنية للاختبار',
      durationMs: 168000,
      artistName: 'مطرب للاختبار',
      artworkUrl: 'https://example.com/art.jpg',
    );
    final Track saved = Track.fromJson(song.toJson());
    expect(saved.id, id);
    expect(saved.videoId, video);
    expect(saved.artworkLarge(), song.artworkUrl);
    expect(sourceIdForId(saved.id), video);
  });

  test('generated numbers use Arabic-Indic digits', () {
    expect(Kit.duration(0), '٠:٠٠');
    expect(Kit.duration(168000), '٢:٤٨');
    expect(Kit.duration(3605000), '١:٠٠:٠٥');
    expect(Kit.index(0), '٠١');
    expect(Kit.digits('4.8'), '٤.٨');
  });
}
