/// The catalogue is YouTube Music now, so the implementation lives in
/// `music_api.dart`. This shim keeps the existing imports and call sites
/// untouched: the same class, under the name the app already uses.
import 'music_api.dart';

export 'music_api.dart';

typedef SoundCloudApi = MusicApi;
