import 'package:audioplayers/audioplayers.dart';

/// Dokunuş ve tamamlanma ses efektlerini çalan ince bir sarmalayıcı.
///
/// Hızlı art arda dokunuşlarda gecikme/çakışma olmaması için `lowLatency`
/// oynatma modu kullanılıyor (Android'de SoundPool, iOS'ta önbelleğe
/// alınmış kısa sesler ile çalışır). Her ses tipi için ayrı bir
/// [AudioPlayer] tutuluyor ki tamamlanma sesi, arka arkaya gelen dokunuş
/// sesleriyle aynı kanalı paylaşıp kesilmesin.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _tapPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  final AudioPlayer _completePlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _tapPlayer.setPlayerMode(PlayerMode.lowLatency);
    await _completePlayer.setPlayerMode(PlayerMode.lowLatency);
    _initialized = true;
  }

  Future<void> playTap() async {
    await _ensureInitialized();
    await _tapPlayer.play(AssetSource('sounds/tap.wav'), volume: 0.6);
  }

  Future<void> playComplete() async {
    await _ensureInitialized();
    await _completePlayer.play(AssetSource('sounds/complete.wav'), volume: 0.9);
  }
}
