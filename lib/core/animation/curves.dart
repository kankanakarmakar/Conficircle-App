import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// Underdamped spring curve that settles cleanly to `1.0` at `t = 1.0`.
class DampedSpringCurve extends Curve {
  const DampedSpringCurve({this.damping = 6.2, this.frequency = 14.5});

  final double damping;
  final double frequency;

  @override
  double transformInternal(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;
    final raw = 1.0 - math.exp(-damping * t) * math.cos(frequency * t);
    final end = 1.0 - math.exp(-damping) * math.cos(frequency);
    return (raw / end).clamp(-0.35, 1.35);
  }
}

/// Smooth ease-out curve with a subtle `~3.5%` overshoot before settling.
class SubtleOvershootCurve extends Curve {
  const SubtleOvershootCurve({this.tension = 1.35});

  final double tension;

  @override
  double transformInternal(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;
    final inv = t - 1.0;
    return 1.0 + inv * inv * ((tension + 1.0) * inv + tension);
  }
}

/// Custom curves shared across Screen 001 timeline phases.
abstract final class AppCurves {
  static const Curve screenScaleIn = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve ribbonSweep = Cubic(0.25, 0.85, 0.30, 1.0);
  static const Curve morphCondense = Cubic(0.32, 0.0, 0.20, 1.0);
  static const Curve needleSpring = DampedSpringCurve(
    damping: 5.8,
    frequency: 13.8,
  );
  static const Curve sheetSlide = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve avatarOvershoot = SubtleOvershootCurve(tension: 1.25);
  static const Curve copyRise = Cubic(0.20, 0.90, 0.30, 1.0);
}
