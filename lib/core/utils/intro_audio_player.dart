import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../constants/assets.dart';

/// Optional muted-by-default player for `assets/audio/intro_cue.m4a`.
///
/// Safe in headless tests and platforms without audio backends: failures are
/// caught and treated as a no-op so visual rendering is never disrupted.
class IntroAudioPlayer {
  IntroAudioPlayer() : _player = AudioPlayer();

  final AudioPlayer _player;
  bool _isMuted = true;
  bool _isInitialized = false;

  bool get isMuted => _isMuted;

  Future<void> prepareAndPlay() async {
    try {
      if (!_isInitialized) {
        await _player.setReleaseMode(ReleaseMode.stop);
        await _player.setVolume(_isMuted ? 0.0 : 0.7);
        await _player.play(
          AssetSource(AppAssets.introAudioCue.replaceFirst('assets/', '')),
        );
        _isInitialized = true;
      } else {
        await _player.seek(Duration.zero);
        await _player.resume();
      }
    } catch (error) {
      debugPrint('IntroAudioPlayer skipped: $error');
    }
  }

  Future<void> setMuted(bool muted) async {
    _isMuted = muted;
    try {
      await _player.setVolume(muted ? 0.0 : 0.7);
    } catch (_) {
      // Ignore in test/headless environments.
    }
  }

  Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (_) {
      // Ignore in test/headless environments.
    }
  }
}
