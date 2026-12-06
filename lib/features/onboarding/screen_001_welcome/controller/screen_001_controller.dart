import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Immutable UI preferences & debug scrubber state for Screen 001.
class Screen001State {
  const Screen001State({
    this.isMuted = true,
    this.lowCostSmoke = false,
    this.scrubValue,
  });

  /// Audio cue starts muted by default per spec.
  final bool isMuted;

  /// Allows toggling the lower-cost CustomPainter smoke fallback path.
  final bool lowCostSmoke;

  /// Non-null when driven deterministically by the debug scrubber (`0.0..1.0`).
  final double? scrubValue;

  Screen001State copyWith({
    bool? isMuted,
    bool? lowCostSmoke,
    double? scrubValue,
    bool clearScrubValue = false,
  }) {
    return Screen001State(
      isMuted: isMuted ?? this.isMuted,
      lowCostSmoke: lowCostSmoke ?? this.lowCostSmoke,
      scrubValue: clearScrubValue ? null : (scrubValue ?? this.scrubValue),
    );
  }
}

/// Riverpod Notifier managing Screen 001 audio mute & rendering mode.
class Screen001Controller extends Notifier<Screen001State> {
  @override
  Screen001State build() => const Screen001State();

  void toggleMute() {
    state = state.copyWith(isMuted: !state.isMuted);
  }

  void setMuted(bool muted) {
    state = state.copyWith(isMuted: muted);
  }

  void setLowCostSmoke(bool lowCost) {
    state = state.copyWith(lowCostSmoke: lowCost);
  }

  void setScrubValue(double? value) {
    if (value == null) {
      state = state.copyWith(clearScrubValue: true);
    } else {
      state = state.copyWith(scrubValue: value.clamp(0.0, 1.0));
    }
  }
}

final screen001ControllerProvider =
    NotifierProvider<Screen001Controller, Screen001State>(
      Screen001Controller.new,
    );
