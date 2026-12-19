import 'package:cassette_ui/cassette_ui.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../audio/player_controller.dart';
import '../data/library_store.dart';
import '../models.dart';
import '../theme.dart';
import '../ui/kit.dart';
import '../ui/home.dart';
import '../ui/library.dart';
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
  int? _lastTrackId;
  bool _playerOpen = false;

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
      // The player only makes sound while it is on screen, so a new track
      // takes the person there. Pushing has to wait for the frame to end: a
      // track can arrive while the shell is still building.
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPlayer());
    }
  }

  Future<void> _openPlayer() async {
    if (_playerOpen || !mounted) return;
    _playerOpen = true;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LivePlayerScreen()),
    );
    _playerOpen = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // There is no background playback: leaving the app stops the sound.
    if (state == AppLifecycleState.paused) {
      _player?.handler.pause();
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
                children: <Widget>[
                  CassetteHomeScreen(onOpenSearch: () => setState(() => _index = 1)),
                  const LiveSearchScreen(),
                  const CassetteLibraryLiveScreen(),
                ],
              ),
            ),
            AnimatedBuilder(
              animation: scope.player,
              builder: (BuildContext context, _) =>
                  PlaybackNotice(player: scope.player),
            ),
            _LiveMiniPlayer(
              player: scope.player,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const LivePlayerScreen()),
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
                for (int i = 0; i < 3; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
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
            artist: player.error ?? track.artistName,
            cover: track.artworkMedium() ?? '',
            time:
                '${Kit.duration(done.round())} / ${Kit.duration(total.round())}',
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
