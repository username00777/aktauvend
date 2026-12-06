import 'package:audioplayers/audioplayers.dart';

/// Менеджер звуковых эффектов для игры «Путь одной капли».
/// Работает безопасно без падений даже при отсутствии аудиофайлов в assets (заглушки).
class GameAudio {
  GameAudio({bool enabled = true}) : _enabled = enabled;

  bool _enabled;
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool get enabled => _enabled;

  void setEnabled(bool value) {
    _enabled = value;
    if (!value) {
      _sfxPlayer.stop().catchError((_) {});
    }
  }

  Future<void> _tryPlayAsset(String assetPath) async {
    if (!_enabled) return;
    try {
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (_) {
      // В офлайн демо-прототипе без аудио-ассетов безопасно игнорируем отсутствие файла.
    }
  }

  void playJump() => _tryPlayAsset('audio/jump.wav');
  void playCollectDrop() => _tryPlayAsset('audio/drop.wav');
  void playCollectCoin() => _tryPlayAsset('audio/coin.wav');
  void playHurt() => _tryPlayAsset('audio/hurt.wav');
  void playVictory() => _tryPlayAsset('audio/victory.wav');

  Future<void> dispose() async {
    try {
      await _sfxPlayer.dispose();
    } catch (_) {}
  }
}
