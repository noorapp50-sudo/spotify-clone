import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/library_store.dart';
import '../models.dart';
import 'kit.dart';

/// Settings, on the identity, with the same switches the old screen had.
class LiveSettingsScreen extends StatefulWidget {
  const LiveSettingsScreen({super.key});

  @override
  State<LiveSettingsScreen> createState() => _LiveSettingsScreenState();
}

class _LiveSettingsScreenState extends State<LiveSettingsScreen> {
  final TextEditingController _name = TextEditingController();
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _name.text = AppScope.of(context).library.displayName;
    _ready = true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final LibraryStore library = scope.library;

    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: library,
          builder: (BuildContext context, _) {
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Glyph(G.chevron, size: 18, color: id.text),
                      ),
                      Text(Ar.settings, style: id.display(18)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: <Widget>[
                      IdSectionHeader(id, 'اسمك', number: '٠١'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: id.surface,
                            borderRadius: BorderRadius.circular(id.radiusSmall),
                            border: Border.all(color: id.line, width: id.borderWidth),
                          ),
                          child: TextField(
                            controller: _name,
                            style: id.body(14, color: id.text),
                            cursorColor: id.accent,
                            onSubmitted: (String v) => library.setDisplayName(v.trim()),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'اكتب اسمك',
                              hintStyle: id.body(12, color: id.muted),
                            ),
                          ),
                        ),
                      ),
                      IdSectionHeader(id, 'التشغيل', number: '٠٢'),
                      _switch(id, 'شغل في الخلفية', 'يكمل لما تقفل الشاشة',
                          library.backgroundPlayback, library.setBackgroundPlayback),
                      _switch(id, 'كمّل لوحدك', 'يجيب أغاني شبه اللي بتسمعه',
                          library.autoplay, library.setAutoplay),
                      _switch(id, 'توفير البيانات', 'صور أصغر',
                          library.dataSaver, library.setDataSaver),
                      IdSectionHeader(id, 'الكتالوج', number: '٠٣'),
                      ListTile(
                        onTap: () {
                          scope.api.clearCache();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('اتفضّى الكاش.', style: id.body(12))),
                          );
                        },
                        title: Text('افضي الكاش', style: id.body(13, weight: FontWeight.w700)),
                        subtitle: Text('يمسح نتايج البحث المحفوظة', style: id.body(10, color: id.muted)),
                        trailing: Glyph(G.bolt, size: 16, color: id.accent),
                      ),
                      ListTile(
                        onTap: () async {
                          final bool? ok = await showDialog<bool>(
                            context: context,
                            builder: (BuildContext context) => AlertDialog(
                              title: Text('تمسح كل حاجة؟', style: id.display(16)),
                              content: Text('المعجبين والقوائم والاسم هيتشالوا.',
                                  style: id.body(12, color: id.muted)),
                              actions: <Widget>[
                                TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: Text(Ar.cancel, style: id.body(12, color: id.muted))),
                                TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    child: Text('امسح', style: id.body(12, color: id.accent))),
                              ],
                            ),
                          );
                          if (ok == true) await library.resetLibrary();
                        },
                        title: Text('امسح المكتبة', style: id.body(13, weight: FontWeight.w700)),
                        trailing: const Icon(Icons.delete_outline, color: Color(0xFFE91429), size: 18),
                      ),
                      IdSectionHeader(id, 'عن التطبيق', number: '٠٤'),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'كاسيت ١.٠ — الكتالوج من يوتيوب ميوزك، وبيتحل على التليفون نفسه. '
                          'مفيش حساب ومفيش حاجة بتطلع من جهازك.',
                          style: id.body(11, color: id.muted, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _switch(Identity id, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: id.accent,
      title: Text(title, style: id.body(13, weight: FontWeight.w700)),
      subtitle: Text(subtitle, style: id.body(10, color: id.muted)),
    );
  }
}

/// The liked songs, on the identity.
class LiveLikedScreen extends StatelessWidget {
  const LiveLikedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: scope.library,
          builder: (BuildContext context, _) {
            final List<Track> liked = scope.library.liked;
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Glyph(G.chevron, size: 18, color: id.text),
                      ),
                      Text('أغاني معجبة', style: id.display(18)),
                      const Spacer(),
                      Text('${Kit.count(liked.length)} أغنية', style: id.body(10, color: id.muted)),
                    ],
                  ),
                ),
                Expanded(
                  child: liked.isEmpty
                      ? IdEmptyState(id,
                          title: 'لسه مفيش أغاني معجبة',
                          hint: 'دوس على القلب في أي أغنية وهتلاقيها هنا.')
                      : ListView(
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          children: <Widget>[
                            for (int i = 0; i < liked.length; i++)
                              GestureDetector(
                                onTap: () => scope.player.playQueue(liked, i, context: 'المعجبة'),
                                onLongPress: () => showCassetteTrackSheet(context, liked[i]),
                                child: IdTrackRow(
                                  id,
                                  index: Kit.index(i),
                                  title: liked[i].title,
                                  artist: liked[i].artistName,
                                  duration: Kit.duration(liked[i].durationMs),
                                  mb: Kit.megabytes(liked[i].durationMs),
                                  active: scope.player.current?.id == liked[i].id,
                                  cover: liked[i].artworkMedium(),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A playlist the person made, on the identity.
class LiveUserPlaylistScreen extends StatelessWidget {
  const LiveUserPlaylistScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: scope.library,
          builder: (BuildContext context, _) {
            final UserPlaylist? playlist = scope.library.playlistById(playlistId);
            if (playlist == null) {
              return Center(child: IdEmptyState(id, title: 'القائمة مش موجودة', hint: ''));
            }
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Glyph(G.chevron, size: 18, color: id.text),
                      ),
                      Expanded(
                        child: Text(playlist.name,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: id.display(18)),
                      ),
                      Text('${Kit.count(playlist.tracks.length)} أغنية',
                          style: id.body(10, color: id.muted)),
                    ],
                  ),
                ),
                Expanded(
                  child: playlist.tracks.isEmpty
                      ? IdEmptyState(id,
                          title: 'القائمة فاضية',
                          hint: 'افتح أي أغنية واختار «ضيف لقائمة».')
                      : ListView(
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          children: <Widget>[
                            for (int i = 0; i < playlist.tracks.length; i++)
                              GestureDetector(
                                onTap: () => scope.player
                                    .playQueue(playlist.tracks, i, context: playlist.name),
                                onLongPress: () =>
                                    showCassetteTrackSheet(context, playlist.tracks[i]),
                                child: IdTrackRow(
                                  id,
                                  index: Kit.index(i),
                                  title: playlist.tracks[i].title,
                                  artist: playlist.tracks[i].artistName,
                                  duration: Kit.duration(playlist.tracks[i].durationMs),
                                  mb: Kit.megabytes(playlist.tracks[i].durationMs),
                                  active: scope.player.current?.id == playlist.tracks[i].id,
                                  cover: playlist.tracks[i].artworkMedium(),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Radios: a seed, and the queue keeps itself going with autoplay.
class LiveRadiosScreen extends StatelessWidget {
  const LiveRadiosScreen({super.key});

  static const List<List<String>> _seeds = <List<String>>[
    <String>['حمو المرشدي', 'مهرجانات'],
    <String>['عمرو دياب', 'رومانسي'],
    <String>['تامر حسني', 'بوب عربي'],
    <String>['فايزة أحمد', 'قديم'],
    <String>['عبد الحليم حافظ', 'كلاسيك'],
    <String>['ويجز', 'راب'],
  ];

  Future<void> _start(BuildContext context, String seed, String label) async {
    final AppScope scope = AppScope.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final List<Track> tracks = await scope.api.searchTracks(seed, limit: 20);
      if (tracks.isEmpty) {
        messenger.showSnackBar(SnackBar(
            content: Text('مفيش حاجة للإذاعة دي دلوقتي.', style: kCassette.body(12))));
        return;
      }
      await scope.player.playQueue(tracks, 0, context: 'إذاعة $label');
    } catch (error) {
      messenger.showSnackBar(SnackBar(
          content: Text('مش قادر أفتح الإذاعة دلوقتي.', style: kCassette.body(12))));
    }
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Glyph(G.chevron, size: 18, color: id.text),
                  ),
                  Text(Ar.radios, style: id.display(18)),
                  const Spacer(),
                  Text(Ar.live, style: id.body(10, color: id.accentAlt)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: <Widget>[
                  IdSectionHeader(id, Ar.egyptRadios, number: '٠١'),
                  for (int i = 0; i < _seeds.length; i++)
                    ListTile(
                      onTap: () => _start(context, _seeds[i][0], _seeds[i][1]),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: id.surfaceAlt,
                          borderRadius: BorderRadius.circular(id.radiusSmall),
                          border: Border.all(color: id.line, width: id.borderWidth),
                        ),
                        child: Center(child: Glyph(G.radio, size: 18, color: id.accent)),
                      ),
                      title: Text(_seeds[i][0], style: id.body(13, weight: FontWeight.w700)),
                      subtitle: Text(_seeds[i][1], style: id.body(10, color: id.muted)),
                      trailing: Glyph(G.play, size: 14, color: id.text, mirror: false),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// مع بعض needs a shared session between two phones, and the app has no
/// server by design, so the screen says that instead of showing a mock.
class LiveTogetherScreen extends StatelessWidget {
  const LiveTogetherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Glyph(G.chevron, size: 18, color: id.text),
                  ),
                  Text(Ar.navTogether, style: id.display(18)),
                ],
              ),
            ),
            Expanded(
              child: IdEmptyState(id,
                  title: 'مع بعض لسه مش شغالة',
                  hint: 'السمع مع بعض محتاج سيرفر يوصّل التليفونين، والتطبيق ده شغال من غير سيرفر. '
                      'لو حبيت، دي أول حاجة نضيفها بعد كده.'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The row menu, on the identity: like, and add to one of the person's lists.
Future<void> showCassetteTrackSheet(BuildContext context, Track track) async {
  const Identity id = kCassette;
  final AppScope scope = AppScope.of(context);
  final bool liked = scope.library.isLiked(track.id);
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: id.surfaceAlt,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(id.radiusCard)),
    ),
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: <Widget>[
                  idCover(track.artworkMedium() ?? '', width: 44, height: 44, radius: id.radiusSmall),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: id.body(13, weight: FontWeight.w700)),
                        Text(track.artistName, style: id.body(10, color: id.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              onTap: () async {
                await scope.library.toggleLike(track);
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              },
              leading: Glyph(G.heart, size: 18, color: liked ? id.accent : id.muted),
              title: Text(liked ? 'شيلها من المعجبة' : 'ضيفها للمعجبة',
                  style: id.body(13, weight: FontWeight.w700)),
            ),
            ListTile(
              onTap: () async {
                Navigator.of(sheetContext).pop();
                if (!context.mounted) return;
                await _addToPlaylist(context, track);
              },
              leading: Glyph(G.library, size: 18, color: id.text),
              title: Text('ضيفها لقائمة', style: id.body(13, weight: FontWeight.w700)),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

Future<void> _addToPlaylist(BuildContext context, Track track) async {
  const Identity id = kCassette;
  final AppScope scope = AppScope.of(context);
  final LibraryStore library = scope.library;
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

  if (library.playlists.isEmpty) {
    final TextEditingController controller = TextEditingController();
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('قائمة جديدة', style: id.display(16)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: id.body(14),
          decoration: const InputDecoration(hintText: 'اسم القائمة'),
        ),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(Ar.cancel, style: id.body(12, color: id.muted))),
          TextButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: Text(Ar.done, style: id.body(12, color: id.accent))),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final UserPlaylist created = await library.createPlaylist(name);
    await library.addTrackToPlaylist(created.id, track);
    messenger.showSnackBar(SnackBar(
        content: Text('اتضافت في «${created.name}».', style: id.body(12))));
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: id.surfaceAlt,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(id.radiusCard)),
    ),
    builder: (BuildContext sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text('ضيفها لقائمة', style: id.display(16)),
          ),
          for (final UserPlaylist p in library.playlists)
            ListTile(
              onTap: () async {
                final bool added = await library.addTrackToPlaylist(p.id, track);
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                messenger.showSnackBar(SnackBar(
                    content: Text(added ? 'اتضافت في «${p.name}».' : 'هي موجودة في «${p.name}» أصلاً.',
                        style: id.body(12))));
              },
              leading: Glyph(G.library, size: 16, color: id.text),
              title: Text(p.name, style: id.body(13, weight: FontWeight.w700)),
              subtitle: Text('${Kit.count(p.tracks.length)} أغنية',
                  style: id.body(10, color: id.muted)),
            ),
        ],
      ),
    ),
  );
}
