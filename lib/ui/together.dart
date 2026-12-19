import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';

/// «مع بعض»: the fourth tab of the design. Listening together is not wired to
/// a room yet, so the screen says so plainly instead of pretending.
class TogetherScreen extends StatelessWidget {
  const TogetherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    final AppScope scope = AppScope.of(context);
    final String? current = scope.player.current?.title;

    return Material(
      color: id.bg,
      child: Stack(
        children: <Widget>[
          if (id.grain)
            const Positioned.fill(
                child: Grain(color: Color(0x12F2E7CF), step: 5)),
          ListView(
            padding: EdgeInsets.fromLTRB(
                0, MediaQuery.of(context).padding.top + 12, 0, 24),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: Text(Ar.navTogether,
                      style: id.display(17), textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(height: 14),
              IdSectionHeader(id, 'شريط مشترك', number: '٠١'),
              if (current != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: id.card(fill: id.surfaceAlt),
                    child: Row(
                      children: <Widget>[
                        Glyph(G.eq, size: 14, color: id.accentAlt),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(current,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  id.body(11.5, weight: FontWeight.w700)),
                        ),
                        Text('شغّال عندك',
                            style: id.body(8.5, color: id.muted)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              IdEmptyState(id,
                  title: 'لسه مفيش حد معاك',
                  hint: 'الشريط المشترك محتاج صاحب يفتح شريطه معاك.'),
            ],
          ),
        ],
      ),
    );
  }
}
