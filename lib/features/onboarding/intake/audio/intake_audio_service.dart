import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Synthesizes crisp short PCM16 WAV cues for onboarding intake screens
/// (`Screen007`, `Screen008`, `Screen009`) with rapid-tap overlap prevention.
class IntakeAudioService {
  IntakeAudioService() {
    _checkWav = _synthGlissWav(
      startHz: 540,
      endHz: 740,
      durationSec: 0.045,
      amplitude: 0.16,
    );
    _uncheckWav = _synthGlissWav(
      startHz: 430,
      endHz: 320,
      durationSec: 0.040,
      amplitude: 0.11,
    );
    _applyConfirmWav = _synthChordNotesWav(
      notesHz: const [523.25, 783.99],
      noteDurationSec: 0.11,
      amplitude: 0.22,
    );
  }

  late final Uint8List _checkWav;
  late final Uint8List _uncheckWav;
  late final Uint8List _applyConfirmWav;

  final AudioPlayer _checkboxPlayer = AudioPlayer();
  final AudioPlayer _confirmPlayer = AudioPlayer();

  bool _isMuted = false;
  int _epoch = 0;

  bool get isMuted => _isMuted;

  void setMuted(bool muted) {
    _isMuted = muted;
    if (muted) {
      stopAllImmediate();
    }
  }

  Future<void> stopAllImmediate() async {
    _epoch++;
    try {
      await _checkboxPlayer.stop();
      await _confirmPlayer.stop();
    } catch (e) {
      debugPrint('IntakeAudio stop skipped: $e');
    }
  }

  Future<void> playCheckboxSelect() => _playCheckboxBytes(_checkWav);

  Future<void> playCheckboxDeselect() => _playCheckboxBytes(_uncheckWav);

  Future<void> playApplyConfirmation() async {
    if (_isMuted) return;
    final token = ++_epoch;
    try {
      await _checkboxPlayer.stop();
      await _confirmPlayer.stop();
      if (_isMuted || token != _epoch) return;
      await _confirmPlayer.setVolume(1.0);
      await _confirmPlayer.play(BytesSource(_applyConfirmWav));
    } catch (e) {
      debugPrint('IntakeAudio confirmation skipped: $e');
    }
  }

  Future<void> _playCheckboxBytes(Uint8List bytes) async {
    if (_isMuted) return;
    final token = ++_epoch;
    try {
      await _checkboxPlayer.stop();
      if (_isMuted || token != _epoch) return;
      await _checkboxPlayer.setVolume(1.0);
      await _checkboxPlayer.play(BytesSource(bytes));
    } catch (e) {
      debugPrint('IntakeAudio checkbox skipped: $e');
    }
  }

  void dispose() {
    _checkboxPlayer.dispose();
    _confirmPlayer.dispose();
  }

  Uint8List _synthGlissWav({
    required double startHz,
    required double endHz,
    required double durationSec,
    required double amplitude,
  }) {
    const sampleRate = 22050;
    final totalSamples = (sampleRate * durationSec).round();
    final samples = Int16List(totalSamples);
    var phase = 0.0;

    for (var i = 0; i < totalSamples; i++) {
      final u = i / math.max(1, totalSamples - 1);
      final freq = startHz + (endHz - startHz) * u;
      phase += 2.0 * math.pi * freq / sampleRate;

      final attack = math.min(1.0, i / (sampleRate * 0.005));
      final release = math.min(
        1.0,
        (totalSamples - 1 - i) / (sampleRate * 0.015),
      );
      final env = attack * release;

      final sine = math.sin(phase);
      final tri =
          2.0 *
              (phase / (2.0 * math.pi) -
                      (phase / (2.0 * math.pi) + 0.5).floor())
                  .abs() -
          1.0;
      final wave = 0.72 * sine + 0.28 * tri;
      samples[i] = (wave * amplitude * env * 32767).round().clamp(
        -32768,
        32767,
      );
    }

    return _encodePcm16Wav(samples, sampleRate);
  }

  Uint8List _synthChordNotesWav({
    required List<double> notesHz,
    required double noteDurationSec,
    required double amplitude,
  }) {
    const sampleRate = 22050;
    final perNote = (sampleRate * noteDurationSec).round();
    final totalSamples = perNote * notesHz.length;
    final samples = Int16List(totalSamples);

    for (var n = 0; n < notesHz.length; n++) {
      final freq = notesHz[n];
      final start = n * perNote;
      for (var i = 0; i < perNote; i++) {
        final t = i / sampleRate;
        final attack = math.min(1.0, t / 0.010);
        final release = math.min(1.0, (noteDurationSec - t) / 0.040);
        final env = attack * release;
        final val = math.sin(2.0 * math.pi * freq * t) * amplitude * env;
        samples[start + i] = (val * 32767).round().clamp(-32768, 32767);
      }
    }

    return _encodePcm16Wav(samples, sampleRate);
  }

  Uint8List _encodePcm16Wav(Int16List samples, int sampleRate) {
    final dataBytes = samples.length * 2;
    final byteData = ByteData(44 + dataBytes);

    void writeAscii(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        byteData.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    byteData.setUint32(4, 36 + dataBytes, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);
    byteData.setUint16(22, 1, Endian.little);
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    byteData.setUint32(40, dataBytes, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      byteData.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }
}

final intakeAudioProvider = Provider<IntakeAudioService>((ref) {
  final service = IntakeAudioService();
  ref.onDispose(service.dispose);
  return service;
});
