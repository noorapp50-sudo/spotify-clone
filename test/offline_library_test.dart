import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:spotifyclone/data/offline_library.dart';

void main() {
  late Directory root;
  setUp(() async =>
      root = await Directory.systemTemp.createTemp('cassette-test'));
  tearDown(() async => root.delete(recursive: true));

  test('the selected bytes are copied, measured and found after reopening',
      () async {
    final OfflineLibrary store = OfflineLibrary(root: () async => root);
    await store.load();
    final File original =
        await File('${root.path}/original.wav').writeAsBytes(<int>[1, 2, 3, 4]);
    await store.importAudio('تجربة.wav', original.openRead());
    await original.delete();
    final OfflineLibrary reopened = OfflineLibrary(root: () async => root);
    await reopened.load();
    final OfflineSong saved = reopened.songs.single;
    expect(saved.title, 'تجربة');
    expect(saved.id, isNegative);
    expect(saved.bytes, 4);
    expect(await File(reopened.fileFor(saved.id)!).readAsBytes(),
        <int>[1, 2, 3, 4]);
  });

  test('rejects non-audio and empty imports without adding either to library',
      () async {
    final OfflineLibrary store = OfflineLibrary(root: () async => root);
    await store.load();
    await expectLater(
        store.importAudio('mock.txt', const Stream<List<int>>.empty()),
        throwsFormatException);
    await expectLater(
        store.importAudio('empty.wav', const Stream<List<int>>.empty()),
        throwsFormatException);
    expect(store.songs, isEmpty);
    expect(await Directory('${root.path}/local-audio-v1').list().toList(),
        isEmpty);
  });
}
