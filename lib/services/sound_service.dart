import 'sound_service_stub.dart'
    if (dart.library.js_interop) 'sound_service_web.dart' as impl;

class SoundService {
  static void unlock({bool enabled = true}) {
    if (!enabled) return;
    impl.unlockAudioEngine();
  }

  static void playTick({bool enabled = true}) {
    if (!enabled) return;
    impl.playSpinTickSound();
  }

  static void playWinFanfare({bool enabled = true}) {
    if (!enabled) return;
    impl.playWinFanfareSound();
  }
}
