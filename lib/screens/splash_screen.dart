import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../data/music_api.dart';
import 'onboarding_screen.dart';
import 'root_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _boot();
  }

  Future<void> _boot() async {
    final AppScope scope = AppScope.of(context);
    // Warm the catalogue while the mark shows; opening without a network is
    // fine, every screen carries its own error state.
    _warm(scope.api);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final Widget next =
        scope.library.hasName ? const RootShell() : const OnboardingScreen();
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      pageBuilder: (_, __, ___) => next,
      transitionsBuilder: (_, Animation<double> animation, __, Widget child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  Future<void> _warm(MusicApi api) async {
    try {
      await api.charts(limit: 12);
    } catch (_) {
      // Ignored on purpose.
    }
  }

  @override
  Widget build(BuildContext context) {
    const Identity id = kCassette;
    return Scaffold(
      backgroundColor: id.bg,
      body: Stack(
        children: <Widget>[
          if (id.grain)
            const Positioned.fill(child: Grain(color: Color(0x12F2E7CF), step: 5)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const CassetteMark(width: 120),
                const SizedBox(height: 22),
                Text('كاسيت', style: id.display(34)),
                const SizedBox(height: 6),
                Text(Ar.tagline, style: id.body(12, color: id.muted)),
                const SizedBox(height: 26),
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(id.accent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
