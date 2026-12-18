import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../audio/player_controller.dart';
import '../data/library_store.dart';
import '../models.dart';
import '../theme.dart';
import '../ui/kit.dart';
import '../widgets/sheets.dart';
import '../ui/home.dart';
import '../ui/library.dart';
import '../ui/more.dart';
import '../ui/player.dart';
import '../ui/search.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> with WidgetsBindingObserver {
  late int _index = widget.initialIndex;
  PlayerController? _player;
  LibraryStore? _library;
  String? _lastError;
  int? _lastTrackId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AppScope scope = AppScope.of(context);
    _library = scope.library;
    if (_player != scope.player) {
      _player?.removeListener(_onPlayerChanged);
      _player = scope.player;
      _player!.addListener(_onPlayerChanged);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _player?.removeListener(_onPlayerChanged);
    super.dispose();
  }

  void _onPlayerChanged() {
    final PlayerController? player = _player;
    if (player == null) return;
    final track = player.current;
    if (track != null && track.id != _lastTrackId) {
      _lastTrackId = track.id;
      _library?.addRecent(track);
    }
    final String? error = player.error;
    if (error != null && error != _lastError) {
      _lastError = error;
      if (mounted) {
        showSnack(context, error);
        player.clearError();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      final LibraryStore? library = _library;
      if (library != null && !library.backgroundPlayback) {
        _player?.handler.pause();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppScope scope = AppScope.of(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: <Widget>[
            Expanded(
              child: IndexedStack(
                index: _index,
                children: const <Widget>[
                  CassetteHomeScreen(),
                  LiveSearchScreen(),
                  CassetteLibraryLiveScreen(),
                ],
              ),
            ),
            _LiveMiniPlayer(
              player: scope.player,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LivePlayerScreen()),
              ),
            ),
            _BottomNav(
              index: _index,
              onSelect: (int value) => setState(() => _index = value),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: IdNavBar(kCassette, activeIndex: index)),
          Positioned.fill(
            child: Row(
              children: <Widget>[
                for (int i = 0; i < 4; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (i < 3) {
                          onSelect(i);
                        } else {
                          Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => const LiveTogetherScreen()));
                        }
                      },
                      child: const SizedBox.expand(),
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

/// The mini player, on real playback state.
class _LiveMiniPlayer extends StatelessWidget {
  const _LiveMiniPlayer({required this.player, required this.onTap});

  final PlayerController player;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: player,
      builder: (BuildContext context, _) {
        final Track? track = player.current;
        if (track == null) return const SizedBox.shrink();
        final double total = player.duration.inMilliseconds.toDouble();
        final double done = player.position.inMilliseconds.toDouble();
        return GestureDetector(
          onTap: onTap,
          child: IdMiniPlayer(
            kCassette,
            title: track.title,
            artist: track.artistName,
            cover: track.artworkMedium() ?? '',
            time: '${Kit.duration(done.round())} / ${Kit.duration(total.round())}',
            progress: total <= 0 ? 0 : (done / total).clamp(0.0, 1.0),
            isPlaying: player.isPlaying,
            onPlay: player.toggle,
            onNext: player.next,
            onPrevious: player.previous,
          ),
        );
      },
    );
  }
}
