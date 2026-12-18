import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models.dart';

/// Only files explicitly selected from the device, never remote streams.
class OfflineLibrary extends ChangeNotifier {
  OfflineLibrary({Future<Directory> Function()? root})
      : _root = root ?? getApplicationDocumentsDirectory;

  static const maxBytes = 250 * 1024 * 1024;
  static const extensions = <String>[
    'mp3',
    'm4a',
    'aac',
    'wav',
    'ogg',
    'opus',
    'flac'
  ];
  final Future<Directory> Function() _root;
  final Map<int, OfflineSong> _songs = <int, OfflineSong>{};
  Directory? _directory;
  bool _busy = false;
  bool get busy => _busy;
  List<OfflineSong> get songs => List<OfflineSong>.unmodifiable(_songs.values);
  String? fileFor(int id) => _songs[id]?.file.path;

  Future<void> load() async {
    final Directory root = await _root();
    final Directory directory = Directory('${root.path}/local-audio-v1');
    _directory = await directory.create(recursive: true);
    await for (final FileSystemEntity entry
        in directory.list(followLinks: false)) {
      if (entry is! File || !entry.path.endsWith('.json')) continue;
      try {
        final Map<String, dynamic> data =
            jsonDecode(await entry.readAsString()) as Map<String, dynamic>;
        final int id = data['id'] as int;
        final String title = data['title'] as String;
        final String extension = data['extension'] as String;
        if (id >= 0 ||
            !extensions.contains(extension) ||
            entry.path != '${directory.path}/$id.json') continue;
        final File audio = File('${directory.path}/$id.$extension');
        if (!await audio.exists()) continue;
        _songs[id] = OfflineSong(id, title, audio, await audio.length(), entry);
      } on Object catch (_) {
        // A bad entry must not hide the rest of the offline library.
        continue;
      }
    }
    notifyListeners();
  }

  Future<void> importAudio(String name, Stream<List<int>> bytes) async {
    if (_busy) throw StateError('Import already running');
    final Directory directory =
        _directory ?? (throw StateError('Storage unavailable'));
    final int dot = name.lastIndexOf('.');
    if (dot < 1) throw const FormatException('Missing audio extension');
    final String extension = name.substring(dot + 1).toLowerCase();
    if (!extensions.contains(extension))
      throw const FormatException('Unsupported audio format');
    final Random random = Random.secure();
    int id;
    do {
      id = -(1 + random.nextInt(1 << 30));
    } while (_songs.containsKey(id));
    final File target = File('${directory.path}/$id.$extension');
    final File partial = File('${target.path}.partial');
    final File metadata = File('${directory.path}/$id.json');
    final File metadataTemp = File('${metadata.path}.partial');
    final String title = name.substring(0, dot).trim();
    _busy = true;
    notifyListeners();
    bool saved = false;
    try {
      int size = 0;
      final IOSink sink = partial.openWrite();
      try {
        await sink.addStream(bytes.map((List<int> chunk) {
          size += chunk.length;
          if (size > maxBytes)
            throw const FormatException('Audio file too large');
          return chunk;
        }));
      } finally {
        await sink.close();
      }
      if (size == 0) throw const FormatException('Empty audio file');
      await partial.rename(target.path);
      await metadataTemp.writeAsString(
          jsonEncode(<String, dynamic>{
            'id': id,
            'title': title,
            'extension': extension,
          }),
          flush: true);
      await metadataTemp.rename(metadata.path);
      _songs[id] = OfflineSong(id, title, target, size, metadata);
      saved = true;
    } finally {
      _busy = false;
      if (!saved) {
        for (final File file in <File>[partial, target, metadataTemp]) {
          try {
            if (await file.exists()) await file.delete();
          } on FileSystemException catch (_) {
            // Do not replace the import error with a cleanup error.
          }
        }
      }
      notifyListeners();
    }
  }
}

class OfflineSong {
  const OfflineSong(this.id, this.title, this.file, this.bytes, this.metadata);

  final int id;
  final String title;
  final File file;
  final int bytes;
  final File metadata;

  Track get track => Track(
        id: id,
        title: title,
        durationMs: 0,
        artistName: 'ملف من جهازك',
      );
}
