import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Synthesizes audio cues for Screens 010–024 (`playForwardTone` on tile/Next
/// navigation, `playSelectTick` on radio/option selection, `playCheerChime` on
/// correct scenario answers, `playWrongTone` on incorrect answers, and
/// `playCompletionChime` when a problem finishes and its tile turns grey).
class ExploreAudioService {
  ExploreAudioService() {
    _forwardWav = _synthNotesWav(
      notesHz: const [523.25, 659.25],
      noteDurationSec: 0.055,
      amplitude: 0.18,
    );
    _selectWav = _synthNotesWav(
      notesHz: const [587.33],
      noteDurationSec: 0.038,
      amplitude: 0.14,
    );
    _cheerWav = _synthNotesWav(
      notesHz: const [523.25, 659.25, 783.99, 1046.50],
      noteDurationSec: 0.068,
      amplitude: 0.22,
    );
    _wrongWav = _synthNotesWav(
      notesHz: const [349.23, 293.66],
      noteDurationSec: 0.095,
      amplitude: 0.17,
    );
    _completionWav = _synthNotesWav(
      notesHz: const [587.33, 739.99, 880.0, 1174.66],
      noteDurationSec: 0.085,
      amplitude: 0.22,
    );
    _videoPulseWav = _synthNotesWav(
      notesHz: const [440.0, 554.37, 659.25],
      noteDurationSec: 0.14,
      amplitude: 0.12,
    );
  }

  late final Uint8List _forwardWav;
  late final Uint8List _selectWav;
  late final Uint8List _cheerWav;
  late final Uint8List _wrongWav;
  late final Uint8List _completionWav;
  late final Uint8List _videoPulseWav;

  final AudioPlayer _player = AudioPlayer();
  bool _isMuted = false;
  int _epoch = 0;

  void setMuted(bool muted) {
    _isMuted = muted;
    if (muted) stop();
  }

  Future<void> stop() async {
    _epoch++;
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('ExploreAudio stop skipped: $e');
    }
  }

  Future<void> playForwardTone() => _playBytes(_forwardWav);

  Future<void> playSelectTick() => _playBytes(_selectWav);

  Future<void> playCheerChime() => _playBytes(_cheerWav);

  Future<void> playWrongTone() => _playBytes(_wrongWav);

  Future<void> playCompletionChime() => _playBytes(_completionWav);

  Future<void> playVideoPulse() => _playBytes(_videoPulseWav);

  Future<void> _playBytes(Uint8List wav) async {
    if (_isMuted) return;
    final token = ++_epoch;
    try {
      await _player.stop();
      if (_isMuted || token != _epoch) return;
      await _player.setVolume(1.0);
      await _player.play(BytesSource(wav));
    } catch (e) {
      debugPrint('ExploreAudio play skipped: $e');
    }
  }

  void dispose() {
    _player.dispose();
  }

  Uint8List _synthNotesWav({
    required List<double> notesHz,
    required double noteDurationSec,
    required double amplitude,
  }) {
    const sampleRate = 22050;
    final perNote = (sampleRate * noteDurationSec).round();
    final samples = Int16List(perNote * notesHz.length);

    for (var n = 0; n < notesHz.length; n++) {
      final freq = notesHz[n];
      final start = n * perNote;
      for (var i = 0; i < perNote; i++) {
        final t = i / sampleRate;
        final attack = math.min(1.0, t / 0.008);
        final release = math.min(1.0, (noteDurationSec - t) / 0.032);
        final env = attack * release;
        final val = math.sin(2.0 * math.pi * freq * t) * amplitude * env;
        samples[start + i] = (val * 32767).round().clamp(-32768, 32767);
      }
    }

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

final exploreAudioProvider = Provider<ExploreAudioService>((ref) {
  final service = ExploreAudioService();
  ref.onDispose(service.dispose);
  return service;
});
