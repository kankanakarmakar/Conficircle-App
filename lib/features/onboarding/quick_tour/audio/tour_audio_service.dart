import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Synthesizes all Quick Tour sound cues as in-memory PCM16 WAV buffers and
/// manages playback, rapid-tap cancellation (20 ms fade), and mute state.
class TourAudioService {
  TourAudioService() {
    _forwardWav = _synthNotesWav(
      notesHz: const [523.25, 659.25],
      noteDurationSec: 0.060,
      amplitude: 0.20,
      useTriangle: true,
    );
    _arrivalWav = _synthNotesWav(
      notesHz: const [523.25, 659.25, 783.99],
      noteDurationSec: 0.135,
      amplitude: 0.24,
      useTriangle: false,
    );
    _bubblePopWav = _synthNotesWav(
      notesHz: const [140.0],
      noteDurationSec: 0.060,
      amplitude: 0.22,
      useTriangle: false,
    );
    _beamTickWav = _synthDualToneWav(
      freqA: 520.0,
      freqB: 780.0,
      durationSec: 0.090,
      amplitude: 0.24,
      useTriangle: true,
    );
    _sparkleWav = _synthNotesWav(
      notesHz: const [880.0, 1318.5],
      noteDurationSec: 0.070,
      amplitude: 0.20,
      useTriangle: false,
    );
  }

  late final Uint8List _forwardWav;
  late final Uint8List _arrivalWav;
  late final Uint8List _bubblePopWav;
  late final Uint8List _beamTickWav;
  late final Uint8List _sparkleWav;

  final AudioPlayer _transitionPlayer = AudioPlayer();
  final AudioPlayer _fxPlayer = AudioPlayer();

  bool _isMuted = false;
  bool _hasArrived006 = false;
  int _playEpoch = 0;

  bool get isMuted => _isMuted;

  void setMuted(bool muted) {
    _isMuted = muted;
    if (muted) {
      stopAllImmediate();
    }
  }

  void toggleMute() => setMuted(!_isMuted);

  void resetArrivalGuard() {
    _hasArrived006 = false;
  }

  Future<void> stopAllImmediate() async {
    _playEpoch++;
    try {
      await _transitionPlayer.setVolume(0.0);
      await _fxPlayer.setVolume(0.0);
      await Future.delayed(const Duration(milliseconds: 20));
      await _transitionPlayer.stop();
      await _fxPlayer.stop();
    } catch (_) {
      // Safe no-op in headless tests.
    }
  }

  Future<void> playForwardTone() async {
    await _cancelAndPlay(_transitionPlayer, _forwardWav, volume: 0.45);
  }

  /// Plays the warm 3-note arrival chime exactly once per arrival at Screen006.
  Future<void> playArrivalCueOnce() async {
    if (_hasArrived006) return;
    _hasArrived006 = true;
    await _cancelAndPlay(_transitionPlayer, _arrivalWav, volume: 0.55);
  }

  Future<void> playBubblePop() async {
    await _playFx(_bubblePopWav, volume: 0.35);
  }

  Future<void> playBeamTick() async {
    await _playFx(_beamTickWav, volume: 0.42);
  }

  Future<void> playSparkle() async {
    await _playFx(_sparkleWav, volume: 0.40);
  }

  Future<void> _cancelAndPlay(
    AudioPlayer player,
    Uint8List wavBytes, {
    required double volume,
  }) async {
    final epoch = ++_playEpoch;
    try {
      await _fxPlayer.setVolume(0.0);
      await _fxPlayer.stop();
      await player.setVolume(0.0);
      await Future.delayed(const Duration(milliseconds: 20));
      if (epoch != _playEpoch || _isMuted) return;
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(volume);
      await player.play(BytesSource(wavBytes));
    } catch (e) {
      debugPrint('TourAudioService transition skipped: $e');
    }
  }

  Future<void> _playFx(Uint8List wavBytes, {required double volume}) async {
    if (_isMuted) return;
    final epoch = _playEpoch;
    try {
      if (epoch != _playEpoch) return;
      await _fxPlayer.setReleaseMode(ReleaseMode.stop);
      await _fxPlayer.setVolume(volume);
      await _fxPlayer.play(BytesSource(wavBytes));
    } catch (_) {
      // Safe no-op in headless tests.
    }
  }

  Future<void> dispose() async {
    try {
      await _transitionPlayer.dispose();
      await _fxPlayer.dispose();
    } catch (_) {
      // Safe no-op in headless tests.
    }
  }

  static Uint8List _synthNotesWav({
    required List<double> notesHz,
    required double noteDurationSec,
    required double amplitude,
    required bool useTriangle,
  }) {
    const sampleRate = 22050;
    final perNote = (sampleRate * noteDurationSec).round();
    final totalSamples = perNote * notesHz.length;
    final pcm = Int16List(totalSamples);

    for (var n = 0; n < notesHz.length; n++) {
      final freq = notesHz[n];
      for (var i = 0; i < perNote; i++) {
        final t = i / sampleRate;
        final u = i / perNote;
        final env =
            math.sin(math.min(1.0, u * 8.0) * math.pi * 0.5) *
            math.exp(-3.4 * u);
        final phase = (t * freq) % 1.0;
        final wave = useTriangle
            ? (4.0 * (phase - 0.5).abs() - 1.0)
            : math.sin(phase * math.pi * 2.0);
        pcm[n * perNote + i] = (wave * env * amplitude * 32767.0).round().clamp(
          -32767,
          32767,
        );
      }
    }
    return _wrapWav(pcm, sampleRate);
  }

  static Uint8List _synthDualToneWav({
    required double freqA,
    required double freqB,
    required double durationSec,
    required double amplitude,
    required bool useTriangle,
  }) {
    const sampleRate = 22050;
    final totalSamples = (sampleRate * durationSec).round();
    final pcm = Int16List(totalSamples);

    for (var i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      final u = i / totalSamples;
      final env =
          math.sin(math.min(1.0, u * 10.0) * math.pi * 0.5) *
          math.exp(-5.0 * u);
      final pA = (t * freqA) % 1.0;
      final pB = (t * freqB) % 1.0;
      final wA = useTriangle
          ? (4.0 * (pA - 0.5).abs() - 1.0)
          : math.sin(pA * math.pi * 2.0);
      final wB = useTriangle
          ? (4.0 * (pB - 0.5).abs() - 1.0)
          : math.sin(pB * math.pi * 2.0);
      pcm[i] = (((wA + wB) * 0.5) * env * amplitude * 32767.0).round().clamp(
        -32767,
        32767,
      );
    }
    return _wrapWav(pcm, sampleRate);
  }

  static Uint8List _wrapWav(Int16List pcm, int sampleRate) {
    final dataSize = pcm.length * 2;
    final buffer = ByteData(44 + dataSize);
    void writeAscii(int offset, String s) {
      for (var i = 0; i < s.length; i++) {
        buffer.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    buffer.setUint32(4, 36 + dataSize, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    buffer.setUint32(40, dataSize, Endian.little);

    for (var i = 0; i < pcm.length; i++) {
      buffer.setInt16(44 + i * 2, pcm[i], Endian.little);
    }
    return buffer.buffer.asUint8List();
  }
}
