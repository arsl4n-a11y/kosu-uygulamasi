import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

/// Every effect is generated from maths at runtime: no audio files.
class SoundSynth {
  static const _rate = 22050;
  final _player = AudioPlayer();
  final _random = Random();

  List<double> _tone(double from, double to, double sec, {double decay = 3}) {
    final n = (sec * _rate).round();
    var phase = 0.0;
    return List.generate(n, (i) {
      final x = i / n;
      phase += 2 * pi * (from * pow(to / from, x)) / _rate;
      final attack = min(1.0, i / (0.005 * _rate));
      return sin(phase) * attack * exp(-decay * x) * (1 - x) * 0.8;
    });
  }

  List<double> _silence(double sec) => List.filled((sec * _rate).round(), 0);

  /// Low-pass filtered noise burst.
  List<double> _noise(double sec, double gain, double tau) {
    var last = 0.0;
    return List.generate((sec * _rate).round(), (i) {
      last += 0.6 * ((_random.nextDouble() * 2 - 1) - last);
      return last * gain * exp(-i / (tau * 3));
    });
  }

  /// Three short beeps one second apart, then a long "go".
  Future<void> countdown() => _play([
        for (var i = 0; i < 3; i++) ...[..._tone(880, 880, 0.2, decay: 1), ..._silence(0.8)],
        ..._tone(1320, 1320, 0.7, decay: 1),
      ]);

  Future<void> waterDrop() => _play([
        ..._tone(500, 1500, 0.14), ..._silence(0.1), ..._tone(700, 1900, 0.18),
      ]);

  Future<void> badge() => _play([
        for (final f in [523.25, 659.25, 783.99]) ..._tone(f, f, 0.12, decay: 1),
        ..._tone(1046.5, 1046.5, 0.6),
      ]);

  // mirror slap, motor whirr, shutter close
  Future<void> shutter() => _play([
        ..._noise(0.025, 0.9, 60), ..._tone(180, 90, 0.04), ..._noise(0.07, 0.15, 800),
        ..._noise(0.035, 0.7, 90), ..._tone(140, 70, 0.05),
      ]);

  Future<void> chime() => _play([..._tone(784, 784, 0.12), ..._tone(1175, 1175, 0.3)]);

  Future<void> _play(List<double> samples) async {
    await _player.stop();
    await _player.play(BytesSource(_wav(samples), mimeType: 'audio/wav'));
  }

  /// 16-bit mono PCM with a 44-byte WAV header.
  Uint8List _wav(List<double> s) {
    final size = s.length * 2;
    final b = ByteData(44 + size);
    void text(int at, String v) {
      for (var i = 0; i < v.length; i++) {
        b.setUint8(at + i, v.codeUnitAt(i));
      }
    }
    void u32(int at, int v) => b.setUint32(at, v, Endian.little);
    void u16(int at, int v) => b.setUint16(at, v, Endian.little);
    text(0, 'RIFF'); u32(4, 36 + size); text(8, 'WAVE');
    text(12, 'fmt '); u32(16, 16); u16(20, 1); u16(22, 1);
    u32(24, _rate); u32(28, _rate * 2); u16(32, 2); u16(34, 16);
    text(36, 'data'); u32(40, size);
    for (var i = 0; i < s.length; i++) {
      b.setInt16(44 + i * 2, (s[i].clamp(-1.0, 1.0) * 32767).round(), Endian.little);
    }
    return b.buffer.asUint8List();
  }
}
