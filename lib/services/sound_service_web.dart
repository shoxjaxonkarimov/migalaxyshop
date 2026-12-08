import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _window;

JSObject? _audioCtx;

JSObject? _ensureAudioContext() {
  try {
    if (_audioCtx != null) return _audioCtx;
    final ctor = _window.getProperty('AudioContext'.toJS);
    if (!ctor.isUndefinedOrNull) {
      _audioCtx = (ctor as JSFunction).callAsConstructor<JSObject>();
      return _audioCtx;
    }
    final webkitCtor = _window.getProperty('webkitAudioContext'.toJS);
    if (!webkitCtor.isUndefinedOrNull) {
      _audioCtx = (webkitCtor as JSFunction).callAsConstructor<JSObject>();
      return _audioCtx;
    }
  } catch (_) {}
  return null;
}

void unlockAudioEngine() {
  try {
    final ctx = _ensureAudioContext();
    if (ctx == null) return;
    final stateProp = ctx.getProperty('state'.toJS);
    final state = stateProp.isUndefinedOrNull ? '' : (stateProp as JSString).toDart;
    if (state == 'suspended') {
      ctx.callMethod('resume'.toJS);
    }
  } catch (_) {}
}

void _playTone(
  double freq,
  double startOffset,
  double durationSec,
  double gainVal, {
  String waveType = 'triangle',
}) {
  try {
    final ctx = _ensureAudioContext();
    if (ctx == null) return;

    final nowProp = ctx.getProperty('currentTime'.toJS);
    final now = (nowProp as JSNumber).toDartDouble;
    final startTime = now + startOffset;

    final osc = ctx.callMethod('createOscillator'.toJS) as JSObject;
    final gain = ctx.callMethod('createGain'.toJS) as JSObject;
    final dest = ctx.getProperty('destination'.toJS) as JSObject;

    osc.setProperty('type'.toJS, waveType.toJS);
    final freqParam = osc.getProperty('frequency'.toJS) as JSObject;
    freqParam.callMethod('setValueAtTime'.toJS, freq.toJS, startTime.toJS);

    final gainParam = gain.getProperty('gain'.toJS) as JSObject;
    gainParam.callMethod('setValueAtTime'.toJS, gainVal.toJS, startTime.toJS);
    gainParam.callMethod(
      'exponentialRampToValueAtTime'.toJS,
      0.001.toJS,
      (startTime + durationSec).toJS,
    );

    osc.callMethod('connect'.toJS, gain);
    gain.callMethod('connect'.toJS, dest);

    osc.callMethod('start'.toJS, startTime.toJS);
    osc.callMethod('stop'.toJS, (startTime + durationSec).toJS);
  } catch (_) {}
}

void playSpinTickSound() {
  unlockAudioEngine();
  // Crisp mechanical wheel peg click + high woodblock overtone
  _playTone(680, 0.0, 0.032, 0.09, waveType: 'triangle');
  _playTone(1180, 0.0, 0.018, 0.04, waveType: 'sine');
}

void playWinFanfareSound() {
  unlockAudioEngine();
  // Festive celebratory arpeggio + chord (C5 -> E5 -> G5 -> C6)
  _playTone(523.25, 0.0, 0.22, 0.14, waveType: 'triangle');
  _playTone(659.25, 0.11, 0.22, 0.14, waveType: 'triangle');
  _playTone(783.99, 0.22, 0.24, 0.15, waveType: 'triangle');
  _playTone(1046.50, 0.34, 0.55, 0.18, waveType: 'triangle');
  _playTone(523.25, 0.34, 0.55, 0.09, waveType: 'sine');
  _playTone(783.99, 0.34, 0.55, 0.09, waveType: 'sine');
}
