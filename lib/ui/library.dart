import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/library_store.dart';
import 'kit.dart';
import 'local_audio.dart';
import 'more.dart';

/// The library, from what is actually on the device: likes, playlists, recents.
class CassetteLibraryLiveScreen extends StatefulWidget {
  const CassetteLibraryLiveScreen({super.key});

  @override
  State<CassetteLibraryLiveScreen> createState() =>
      _CassetteLibraryLiveScreenState();
}

class _CassetteLibraryLiveScreenState extends State<CassetteLibraryLiveScreen> {
  bool _creating = false;

  Future<void> _create(LibraryStore library) async {
    final TextEditingController controller = TextEditingController();
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('قائمة جديدة', style: kCassette.display(16)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: kCassette.body(14),
          decoration: const InputDecoration(hintText: 'اسم القائمة'),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(Ar.cancel,
                style: kCassette.body(12, color: kCassette.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: Text(Ar.done,
                style: kCassette.body(12, color: kCassette.accent)),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    setState(() => _creating = true);
    await library.createPlaylist(name);
    if (mounted) setState(() => _creating = false);
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final LibraryStore library = scope.library;

    return Material(
      color: id.bg,
      child: AnimatedBuilder(
        animation: library,
        builder: (BuildContext context, _) {
          return Stack(
            children: <Widget>[
              if (id.grain)
                const Positioned.fill(
                    child: Grain(color: Color(0x12F2E7CF), step: 5)),
              Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Row(
                      children: <Widget>[
                        Text(Ar.library, style: id.display(22)),
                        const Spacer(),
                        GestureDetector(
                          onTap: _creating ? null : () => _create(library),
                          child: Glyph(G.bolt, size: 18, color: id.accent),
                        ),
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (_) => const LiveSettingsScreen())),
                          key: const ValueKey('cassette-settings'),
                          child: Glyph(G.tune, size: 18, color: id.text),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 16),
                      children: <Widget>[
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (_) => const LiveLikedScreen())),
                          child: IdSectionHeader(id, 'أغاني معجبة',
                              number: '٠١',
                              trailing:
                                  '${Kit.count(library.liked.length)} أغنية'),
                        ),
                        if (library.liked.isEmpty)
                          IdEmptyState(id,
                              title: 'لسه مفيش أغاني معجبة',
                              hint: 'دوس على القلب في أي أغنية وهتلاقيها هنا.')
                        else
                          for (int i = 0; i < library.liked.length; i++)
                            GestureDetector(
                              onTap: () => scope.player.playQueue(
                                  library.liked, i,
                                  context: 'المعجبة'),
                              onLongPress: () => showCassetteTrackSheet(
                                  context, library.liked[i]),
                              child: IdTrackRow(
                                id,
                                index: Kit.index(i),
                                title: library.liked[i].title,
                                artist: library.liked[i].artistName,
                                duration:
                                    Kit.duration(library.liked[i].durationMs),
                                mb: Kit.megabytes(library.liked[i].durationMs),
                                active: scope.player.current?.id ==
                                    library.liked[i].id,
                                cover: library.liked[i].artworkMedium(),
                              ),
                            ),
                        IdSectionHeader(id, 'قوائمي',
                            number: '٠٢',
                            trailing:
                                '${Kit.count(library.playlists.length)} قائمة'),
                        for (final UserPlaylist p in library.playlists)
                          ListTile(
                            onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                    builder: (_) => LiveUserPlaylistScreen(
                                        playlistId: p.id))),
                            leading: p.artworkSmall() != null
                                ? idCover(p.artworkSmall()!,
                                    width: 40,
                                    height: 40,
                                    radius: id.radiusSmall)
                                : Icon(Icons.queue_music, color: id.accent),
                            title: Text(p.name,
                                style: id.body(13, weight: FontWeight.w700)),
                            subtitle: Text(
                                '${Kit.count(p.tracks.length)} أغنية',
                                style: id.body(10, color: id.muted)),
                          ),
                        if (scope.offline != null)
                          ListTile(
                            leading: const Icon(Icons.audio_file_outlined),
                            title: Text('مكتبتي المحلية', style: id.body(13)),
                            onTap: () => Navigator.of(context)
                                .push(MaterialPageRoute<void>(
                              builder: (_) =>
                                  LocalAudioScreen(library: scope.offline!),
                            )),
                          ),
                        ListTile(
                          leading: const Icon(Icons.bar_chart),
                          title: Text('الإحصاءات', style: id.body(13)),
                          onTap: () => Navigator.of(context)
                              .push(MaterialPageRoute<void>(
                            builder: (_) => const LiveStatsScreen(),
                          )),
                        ),
                        ListTile(
                          leading: const Icon(Icons.people_outline),
                          title: Text(Ar.navTogether, style: id.body(13)),
                          onTap: () => Navigator.of(context)
                              .push(MaterialPageRoute<void>(
                            builder: (_) => const LiveTogetherScreen(),
                          )),
                        ),
                        IdSectionHeader(id, 'اتسمعت قريب', number: '٠٣'),
                        for (int i = 0;
                            i < library.recent.length && i < 12;
                            i++)
                          GestureDetector(
                            onTap: () => scope.player.playQueue(
                                library.recent, i,
                                context: 'اتسمعت قريب'),
                            onLongPress: () => showCassetteTrackSheet(
                                context, library.recent[i]),
                            child: IdTrackRow(
                              id,
                              index: Kit.index(i),
                              title: library.recent[i].title,
                              artist: library.recent[i].artistName,
                              duration:
                                  Kit.duration(library.recent[i].durationMs),
                              mb: Kit.megabytes(library.recent[i].durationMs),
                              active: scope.player.current?.id ==
                                  library.recent[i].id,
                              cover: library.recent[i].artworkMedium(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
