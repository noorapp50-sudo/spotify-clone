import 'package:cassette_ui/cassette_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/offline_library.dart';
import 'kit.dart';

class LocalAudioScreen extends StatefulWidget {
  const LocalAudioScreen({super.key, required this.library});

  final OfflineLibrary library;

  @override
  State<LocalAudioScreen> createState() => _LocalAudioScreenState();
}

class _LocalAudioScreenState extends State<LocalAudioScreen> {
  bool _importing = false;

  Future<void> _import() async {
    if (_importing) return;
    setState(() => _importing = true);
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: OfflineLibrary.extensions,
        withReadStream: true,
      );
      if (result == null) return;
      final PlatformFile file = result.files.single;
      final Stream<List<int>>? stream = file.readStream;
      if (stream == null || file.size > OfflineLibrary.maxBytes) {
        throw const FormatException('Unreadable or oversized audio file');
      }
      await widget.library.importAudio(file.name, stream);
    } on Exception catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('الملف ما اتحفظش. جرّب ملف صوت تاني أو فضّي مساحة.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('مكتبتي المحلية')),
      body: AnimatedBuilder(
        animation: widget.library,
        builder: (BuildContext context, _) {
          final List<OfflineSong> songs = widget.library.songs;
          return Column(children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(16),
              child:
                  Text('ملفات الصوت اللي بتضيفها من جهازك بتشتغل من غير نت.'),
            ),
            FilledButton.icon(
              onPressed: _importing ? null : _import,
              icon: const Icon(Icons.add),
              label: Text(_importing ? 'بيحفظ الملف…' : 'ضيف ملف صوت'),
            ),
            if (_importing) const LinearProgressIndicator(),
            Expanded(
              child: songs.isEmpty
                  ? const IdEmptyState(id,
                      title: 'لسه مفيش ملفات صوت',
                      hint: 'اختار ملف من جهازك عشان تسمعه هنا.')
                  : ListView.builder(
                      itemCount: songs.length,
                      itemBuilder: (BuildContext context, int index) {
                        final OfflineSong song = songs[index];
                        return ListTile(
                          title: Text(song.title),
                          subtitle: Text(
                              '${Kit.digits((song.bytes / 1048576).toStringAsFixed(1))} ميبي بايت'),
                          leading: const Icon(Icons.audiotrack),
                          onTap: () => scope.player.playQueue(
                            songs
                                .map((OfflineSong item) => item.track)
                                .toList(),
                            index,
                            context: 'مكتبتي المحلية',
                          ),
                        );
                      },
                    ),
            ),
          ]);
        },
      ),
    );
  }
}
