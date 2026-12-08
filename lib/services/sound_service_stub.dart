import 'package:flutter/services.dart';

void unlockAudioEngine() {}

void playSpinTickSound() {
  SystemSound.play(SystemSoundType.click);
}

void playWinFanfareSound() {
  SystemSound.play(SystemSoundType.alert);
}
