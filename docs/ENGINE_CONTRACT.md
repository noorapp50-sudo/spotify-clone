# Engine contract

Everything a screen needs is reached through one object:

```dart
final AppScope scope = AppScope.of(context);
scope.api      // the catalogue
scope.player   // playback
scope.library  // what is on this device
```

Screens never make network calls themselves, never touch `http`, and never
construct a `Track` by hand. They call these and render what comes back.

All three are `ChangeNotifier`s (the player and the library are; `api` is not),
so a screen that wants to rebuild subscribes with `AnimatedBuilder` or
`ListenableBuilder` on `scope.player` / `scope.library`.

## scope.api — the catalogue

Every call can throw `ApiException`. Its `message` is already Arabic, one line,
and safe to show as-is.

```dart
Future<List<Track>>    searchTracks(String query, {int limit = 30, int offset = 0})
Future<List<Artist>>   searchArtists(String query, {int limit = 10})
Future<List<Playlist>> searchPlaylists(String query, {int limit = 10})
Future<SearchResults>  search(String query)            // all three at once
Future<List<Track>>    charts({String genre, int limit = 20})
Future<Playlist>       playlist(int playlistId)        // includes .tracks
Future<Artist>         artist(int artistId)
Future<List<Track>>    artistTracks(int artistId, {int limit = 50})
Future<Track>          track(int trackId)
Future<String>         streamUrl(int trackId)          // fresh audio URL
void                   clearCache()
```

Arabic queries work as typed. `scope.api.searchTracks('حمو المرشدي')` returns
20 real rows with artwork and durations.

## scope.player — playback

```dart
Track?  current;  int currentIndex;  bool isPlaying;  bool hasTrack;
bool    shuffle;  RepeatMode repeat;  String context;  String? error;
Duration position;  Duration duration;  Stream<Duration> positionStream;
List<Track> queue;

Future<void> playQueue(List<Track> tracks, int index, {String context = ''});
Future<void> playTrack(Track track, {List<Track>? queue, String context = ''});
Future<void> toggle();  next();  previous();  seek(Duration);  jumpTo(int);
Future<void> toggleShuffle();  cycleRepeat();  addToQueue(Track);  removeFromQueue(int);
void clearError();
```

`error` is set when a track cannot be played and is already the Arabic one-liner.
`RootShell` shows it as a snackbar and clears it. A new screen does not need to
handle it, but it must not block the UI while a track resolves.

## scope.library — what is on the device

```dart
String displayName;  bool hasName;
List<Track> liked;  List<UserPlaylist> playlists;  List<Track> recent;
bool backgroundPlayback;  bool dataSaver;  bool autoplay;

bool isLiked(int trackId);            Future<bool> toggleLike(Track);
Future<void> addRecent(Track);
UserPlaylist? playlistById(String id);
Future<UserPlaylist> createPlaylist(String name);
Future<void> renamePlaylist(String id, String name);
Future<void> deletePlaylist(String id);
Future<bool> addTrackToPlaylist(String playlistId, Track track);
Future<void> removeTrackFromPlaylist(String playlistId, int trackId);
Future<void> setDisplayName(String name);
Future<void> setBackgroundPlayback(bool); setDataSaver(bool); setAutoplay(bool);
Future<void> resetLibrary();
```

## Models

`Track`: `id` (int, stable), `videoId`, `title`, `artistName`, `artistId`,
`durationMs`, `duration`, `artworkUrl`, `artworkSmall()`, `artworkMedium()`,
`artworkLarge()`, `genre`, `permalinkUrl`.
Artwork is already requested at 544px, so a large tile is sharp.

`Artist`: `id`, `name`, `avatarUrl`, `avatarSmall()`, `avatarLarge()`, `followers`.
`Playlist`: `id`, `title`, `userName`, `trackCount`, `artworkUrl`, `tracks`, `isAlbum`.
`SearchResults`: `tracks`, `artists`, `playlists`, `isEmpty`, `total`.

## Theme

`lib/theme.dart` holds every colour (`AppColors`), spacing (`AppSpacing`) and the
one `ThemeData` the app runs on. A new identity replaces that file and nothing
else, as long as screens take colours and sizes from it instead of writing
literals.

## States every screen has to handle

1. **Loading**: a skeleton or a centred spinner, never an empty screen.
2. **Empty**: a line of text that says what is missing, not a blank area.
3. **Error**: `ApiException.message` verbatim, one line, with a way to retry.
4. **Offline**: the same as error; the catalogue is unreachable.

A refusal to play a licensed track is normal on some networks and must never
look like a broken screen: the song stays selected, the mini player stays, and
the message says the network is the reason.
