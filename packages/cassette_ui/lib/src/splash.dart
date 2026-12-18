import 'package:flutter/material.dart';

import 'identity.dart';
import 'main.dart' show Grain;
import 'strings.dart';

/// The splash. The sticker mark (B) lives here at full size, where its halftone
/// and torn edge can actually be seen — it is never shrunk to an icon.
class CassetteSplash extends StatelessWidget {
  const CassetteSplash({super.key, this.screenHeight = 800});
  final double screenHeight;

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: id.bg,
        child: SizedBox(
          width: 360,
          height: screenHeight,
          child: Stack(
            children: <Widget>[
              if (id.grain) const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
              // a single acid edge so the splash has a spine like a tape case
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                child: Container(width: 6, color: id.accentAlt),
              ),
              Column(
                children: <Widget>[
                  const Spacer(flex: 3),
                  // the sticker, at full size, slightly off square like a real one
                  Transform.rotate(
                    angle: -0.035,
                    child: Image.asset('assets/logos/splash.png', width: 300),
                  ),
                  const SizedBox(height: 26),
                  Text(id.name, style: id.display(46, height: 1.0)),
                  const SizedBox(height: 8),
                  Text(Ar.tagline,
                      style: id.body(12, color: id.muted, weight: FontWeight.w700)),
                  const Spacer(flex: 4),
                  SizedBox(
                    width: 120,
                    height: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: Row(
                        children: <Widget>[
                          Expanded(flex: 38, child: Container(color: id.accent)),
                          Expanded(flex: 62, child: Container(color: id.line)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(Ar.noAccount, style: id.label(8.5, color: id.muted)),
                  const SizedBox(height: 22),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
