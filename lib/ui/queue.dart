import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../audio/player_controller.dart';
import '../models.dart';
import 'kit.dart';
import 'more.dart';

/// The queue, from the real play queue.
class LiveQueueScreen extends StatelessWidget {
  const LiveQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final PlayerController player = scope.player;

    return Scaffold(
      backgroundColor: id.bg,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: player,
          builder: (BuildContext context, _) {
            final List<Track> queue = player.queue;
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Glyph(G.chevron,
                            size: 18, color: id.text, mirror: false),
                      ),
                      Text('الطابور', style: id.display(18)),
                      const Spacer(),
                      Text('${Kit.count(queue.length)} أغنية',
                          style: id.body(10, color: id.muted)),
                    ],
                  ),
                ),
                Expanded(
                  child: queue.isEmpty
                      ? IdEmptyState(id,
                          title: Ar.emptyTitle, hint: Ar.askInArabic)
                      : ListView(
                          padding: const EdgeInsets.only(top: 8, bottom: 16),
                          children: <Widget>[
                            for (int i = 0; i < queue.length; i++)
                              GestureDetector(
                                onTap: () => player.jumpTo(i),
                                onLongPress: () =>
                                    showCassetteTrackSheet(context, queue[i]),
                                child: IdTrackRow(
                                  id,
                                  index: Kit.index(i),
                                  title: queue[i].title,
                                  artist: queue[i].artistName,
                                  duration: Kit.duration(queue[i].durationMs),
                                  mb: Kit.megabytes(queue[i].durationMs),
                                  active: i == player.currentIndex,
                                  cover: queue[i].artworkMedium(),
preview: queue[i].previewOnly,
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
