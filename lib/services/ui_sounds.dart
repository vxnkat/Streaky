import 'package:audioplayers/audioplayers.dart';
import 'package:streak/core/database/local_store.dart';

enum UiSound { tap, select, back, success, boot }

/// Short, game-style interface sounds (original, synthesised for Streaky).
///
/// They follow the "Sound when completing" switch in Settings, which is on by
/// default, and stay silent when the phone is on silent.
class UiSounds {
  const UiSounds._();

  static final Map<UiSound, AudioPlayer> _players = {};

  static bool get enabled => LocalStore.setting('checkSound', true);

  static String _asset(UiSound sound) => switch (sound) {
        UiSound.tap => 'sounds/ui_tap.wav',
        UiSound.select => 'sounds/ui_select.wav',
        UiSound.back => 'sounds/ui_back.wav',
        UiSound.success => 'sounds/ui_success.wav',
        UiSound.boot => 'sounds/system_boot.wav',
      };

  static Future<void> play(UiSound sound, {double volume = 0.55}) async {
    if (!enabled) return;
    try {
      var player = _players[sound];
      if (player == null) {
        player = _players[sound] = AudioPlayer();
        await player.setAudioContext(
          AudioContext(
            android: const AudioContextAndroid(
              contentType: AndroidContentType.sonification,
              usageType: AndroidUsageType.assistanceSonification,
              audioFocus: AndroidAudioFocus.none,
            ),
            iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
          ),
        );
      }
      await player.setVolume(volume);
      await player.stop();
      await player.play(AssetSource(_asset(sound)));
    } catch (_) {}
  }
}
