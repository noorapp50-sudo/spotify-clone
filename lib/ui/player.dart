import 'dart:math' as math;

import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart' hide RepeatMode;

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
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(id.radiusSmall),
                            border: Border.all(
                                color: id.line, width: id.borderWidth),
                          ),
                          child: Center(
                            child: Glyph(G.heart,
                                size: 15,
                                color: liked ? id.accent : id.muted),
                          ),
                        ),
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
                _quickActions(context, id, player),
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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: <Widget>[
          GestureDetector(
            onTapDown: (TapDownDetails d) {
              final double x = d.localPosition.dx;
              final double width = MediaQuery.of(context).size.width - 32;
              final double fraction =
                  ((width - x) / width).clamp(0.0, 1.0); // the tape runs RTL
              player.seek(Duration(milliseconds: (fraction * total).round()));
            },
            child: SizedBox(
              width: double.infinity,
              height: 40,
              child: CustomPaint(painter: _WaveScrub(id, progress: value)),
            ),
          ),
          Row(
            children: <Widget>[
              Text(Kit.duration(player.position.inMilliseconds),
                  style: id.mono(9.5, color: id.text)),
              const Spacer(),
              Text('-${Kit.duration((total - done).round().clamp(0, total).toInt())}',
                  style: id.mono(9.5, color: id.muted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controls(Identity id, PlayerController player) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: GestureDetector(
                onTap: player.toggleShuffle,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: id.pill(),
                  child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                    Icon(Icons.shuffle,
                        size: 11,
                        color:
                            player.shuffle ? id.accentAlt : id.muted),
                    const SizedBox(width: 4),
                    Text('خلط',
                        style: id.body(8.5,
                            color: id.text, weight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: player.previous,
            child: Glyph(G.next, size: 17, color: id.text, mirror: false),
          ),
          const SizedBox(width: 20),
          GestureDetector(
            onTap: player.toggle,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: id.accent,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                      color: id.accentAlt.withOpacity(0.28),
                      offset: const Offset(0, 4),
                      blurRadius: 12),
                ],
              ),
              child: Center(
                child: Glyph(player.isPlaying ? G.pause : G.play,
                    size: 22, color: id.onAccent, mirror: false),
              ),
            ),
          ),
          const SizedBox(width: 20),
          GestureDetector(
            onTap: player.next,
            child: Glyph(G.next, size: 17, color: id.text),
          ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: GestureDetector(
                onTap: player.cycleRepeat,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: id.pill(),
                  child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                    Icon(
                        player.repeat == RepeatMode.one
                            ? Icons.repeat_one
                            : Icons.repeat,
                        size: 11,
                        color: player.repeat == RepeatMode.off
                            ? id.muted
                            : id.accentAlt),
                    const SizedBox(width: 4),
                    Text('تكرار',
                        style: id.body(8.5,
                            color: id.text, weight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The five quick actions the design puts under the transport.
  Widget _quickActions(BuildContext context, Identity id, PlayerController player) {
    final List<List<Object>> acts = <List<Object>>[
      <Object>['الكلمات', G.text],
      <Object>['مؤقت النوم', G.moon],
      <Object>['كارت مشاركة', G.grid],
      <Object>['نغمة رنين', G.spark],
      <Object>['مقطع ريلز', G.play],
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          for (final List<Object> a in acts)
            GestureDetector(
              onTap: () {
                if (a[0] == 'مؤقت النوم') {
                  player.setSleepTimer(const Duration(minutes: 30));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('هيقف بعد ٣٠ دقيقة.',
                            style: id.body(12))),
                  );
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text('${a[0]} مش متاح لسه.', style: id.body(12))),
                );
              },
              child: Column(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: id.card(fill: id.surfaceAlt, shadow: false),
                    child: Center(
                        child: Glyph(a[1] as G, size: 15, color: id.accentAlt)),
                  ),
                  const SizedBox(height: 4),
                  Text(a[0] as String,
                      style: id.body(8, color: id.muted, height: 1.1)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The waveform scrubber: played bars in the accent, the rest dimmed, and the
/// playhead on the real fraction of the track.
class _WaveScrub extends CustomPainter {
  _WaveScrub(this.id, {required this.progress});
  final Identity id;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const int bars = 58;
    final double cy = size.height / 2 + 2;
    final double step = size.width / bars;
    final math.Random r = math.Random(7);
    final List<double> heights = <double>[
      for (int i = 0; i < bars; i++) (0.28 + r.nextDouble() * 0.72) * 26,
    ];
    for (int i = 0; i < bars; i++) {
      final bool played = (i / bars) < progress;
      final double h = played ? heights[i] : heights[i] * 0.42;
      final double x = size.width - step * i - step / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x - step * 0.28, cy - h / 2, step * 0.56, h),
            const Radius.circular(1.4)),
        Paint()
          ..color = played ? id.accent : id.muted.withOpacity(0.38),
      );
    }
    final double px = size.width - size.width * progress;
    canvas.drawLine(Offset(px, cy - 19), Offset(px, cy + 15),
        Paint()
          ..color = id.text
          ..strokeWidth = 1.6);
  }

  @override
  bool shouldRepaint(covariant _WaveScrub old) => old.progress != progress;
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
