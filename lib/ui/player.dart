import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../audio/player_controller.dart';
import '../audio/player_handler.dart' show RepeatMode;
import '../models.dart';
import 'embed_host.dart';
import 'cover.dart';
import 'kit.dart';
import 'queue.dart';

/// The full player, driven by the real playback state.
class LivePlayerScreen extends StatelessWidget {
  const LivePlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final PlayerController player = scope.player;

    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[player, scope.library]),
          builder: (BuildContext context, _) {
            final Track? track = player.current;
            if (track == null) {
              return Center(
                  child: IdEmptyState(id,
                      title: Ar.emptyTitle, hint: Ar.askInArabic));
            }
            final bool liked = scope.library.isLiked(track.id);
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Glyph(G.chevron,
                            size: 20, color: id.text, mirror: false),
                      ),
                      const Spacer(),
                      Text(player.isPlaying ? 'بيتشغّل دلوقتي' : 'واقف',
                          style: id.body(9.5, color: id.muted)),
                      const Spacer(),
                      PopupMenuButton<int>(
                        tooltip: 'مؤقت النوم',
                        icon: Icon(Icons.bedtime_outlined,
                            color: player.sleepDeadline == null
                                ? id.muted
                                : id.accentAlt),
                        onSelected: (int minutes) => player.setSleepTimer(
                          minutes == 0 ? null : Duration(minutes: minutes),
                        ),
                        itemBuilder: (_) => <PopupMenuEntry<int>>[
                          for (final int minutes in <int>[15, 30, 45, 60])
                            PopupMenuItem<int>(
                                value: minutes,
                                child: Text('${Kit.count(minutes)} دقيقة')),
                          if (player.sleepDeadline != null)
                            const PopupMenuItem<int>(
                                value: 0, child: Text('إلغاء المؤقت')),
                        ],
                      ),
                      IconButton(
                        key: const ValueKey('cassette-queue'),
                        tooltip: 'الطابور',
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => const LiveQueueScreen()),
                        ),
                        icon: Glyph(G.eq, size: 18, color: id.text),
                      ),
                    ],
                  ),
                ),
                PlaybackNotice(player: player),
                const Spacer(),
                // The design's sleeve: a card with the cover inset 8, the
                // «الجانب أ» chip over it, and the year and barcode under it.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Container(
                    decoration: id.card(fill: id.surfaceAlt),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(id.radiusSmall),
                          child: Stack(
                            children: <Widget>[
                              SizedBox(
                                height: 208,
                                width: double.infinity,
                                child: EmbedSurface(
                                    player: scope.player.handler.embed),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Transform.rotate(
                                  angle: -0.05,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: id.accentAlt,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                            color: id.accent,
                                            offset: const Offset(2.5, 2.5)),
                                      ],
                                    ),
                                    child: Text('الجانب أ',
                                        style: id.body(8.5,
                                            color: id.bg,
                                            weight: FontWeight.w700)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Text(
                                '${track.artistName} · ${Kit.count(DateTime.now().year)}',
                                style: id.label(8.5, color: id.muted)),
                            const Spacer(),
                            Text(
                                '${Kit.duration(player.position.inMilliseconds)} / ${Kit.duration(player.duration.inMilliseconds)}',
                                style: id.mono(9.5, color: id.muted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(track.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: id.display(26, height: 1.28)),
                            const SizedBox(height: 2),
                            Text(track.artistName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: id.body(11, color: id.muted)),
                            if (track.previewOnly) ...<Widget>[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: id.text.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: id.muted.withOpacity(0.55),
                                      width: 0.7),
                                ),
                                child: Text('٣٠ ثانية',
                                    style: id.body(9,
                                        color: id.text,
                                        weight: FontWeight.w700,
                                        height: 1.1)),
                              ),
                            ],
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => scope.library.toggleLike(track),
                        child: Glyph(G.heart,
                            size: 20, color: liked ? id.accent : id.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                StreamBuilder<Duration>(
                  stream: player.positionStream,
                  builder: (BuildContext context, _) =>
                      _progress(context, id, player),
                ),
                const SizedBox(height: 6),
                _controls(id, player),
                const SizedBox(height: 18),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _progress(BuildContext context, Identity id, PlayerController player) {
    final double total = player.duration.inMilliseconds.toDouble();
    final double done =
        player.position.inMilliseconds.toDouble().clamp(0, total);
    final double value = total <= 0 ? 0 : (done / total);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: <Widget>[
          // The bar runs right to left, and the playhead sits on the real
          // fraction of the track.
          Directionality(
            textDirection: TextDirection.rtl,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: id.accentAlt,
                inactiveTrackColor: id.line,
                thumbColor: id.accentAlt,
                trackHeight: 3,
              ),
              child: Slider(
                value: value.clamp(0, 1),
                onChanged: (double v) =>
                    player.seek(Duration(milliseconds: (v * total).round())),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(Kit.duration(player.position.inMilliseconds),
                    style: id.body(11, color: id.muted)),
                Text(Kit.duration(player.duration.inMilliseconds),
                    style: id.body(11, color: id.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(Identity id, PlayerController player) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        IconButton(
          onPressed: player.toggleShuffle,
          icon: Icon(Icons.shuffle,
              size: 20, color: player.shuffle ? id.accentAlt : id.muted),
        ),
        const SizedBox(width: 6),
        IconButton(
          onPressed: player.previous,
          icon: Glyph(G.next, size: 24, color: id.text, mirror: false),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: player.toggle,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: id.accent,
              shape: BoxShape.circle,
              boxShadow: id.hardShadow
                  ? <BoxShadow>[
                      BoxShadow(color: id.bgAlt, offset: id.shadowOffset)
                    ]
                  : null,
            ),
            child: Center(
              child: Glyph(player.isPlaying ? G.pause : G.play,
                  size: 26, color: id.onAccent, mirror: false),
            ),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          onPressed: player.next,
          icon: Glyph(G.next, size: 24, color: id.text),
        ),
        const SizedBox(width: 6),
        IconButton(
          onPressed: player.cycleRepeat,
          icon: Icon(
              player.repeat == RepeatMode.one ? Icons.repeat_one : Icons.repeat,
              size: 20,
              color: player.repeat == RepeatMode.off ? id.muted : id.accentAlt),
        ),
      ],
    );
  }
}

/// A track-level refusal stays readable until the next attempt or dismissal.
class PlaybackNotice extends StatelessWidget {
  const PlaybackNotice({super.key, required this.player});

  final PlayerController player;

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final String? message = player.error;
    if (message == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        padding: const EdgeInsetsDirectional.only(start: 12),
        decoration: id.card(fill: id.surfaceAlt, shadow: false),
        child: Row(children: <Widget>[
          Expanded(child: Text(message, style: id.body(11, color: id.text))),
          IconButton(
            tooltip: Ar.close,
            icon: Icon(Icons.close, size: 18, color: id.muted),
            onPressed: player.clearError,
          ),
        ]),
      ),
    );
  }
}
