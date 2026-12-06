import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';

/// Evaluates normalized progress `[0, 1]` within `[begin, end]` using [curve].
double evalInterval(
  double t,
  double begin,
  double end, {
  Curve curve = Curves.linear,
}) {
  if (t <= begin) return 0.0;
  if (t >= end) return 1.0;
  final raw = (t - begin) / (end - begin);
  return curve.transform(raw.clamp(0.0, 1.0));
}

/// Evaluates a clamped linear interpolation across `[begin, end]`.
double lerpInterval(
  double t,
  double begin,
  double end,
  double from,
  double to, {
  Curve curve = Curves.linear,
}) {
  final p = evalInterval(t, begin, end, curve: curve);
  return lerpDouble(from, to, p) ?? to;
}

/// Evaluates a pulse envelope peaking at `1.0` inside `[begin, end]`.
double evalEnvelope(
  double t,
  double fadeInStart,
  double peakStart,
  double peakEnd,
  double fadeOutEnd, {
  Curve fadeInCurve = Curves.easeOut,
  Curve fadeOutCurve = Curves.easeIn,
}) {
  if (t <= fadeInStart || t >= fadeOutEnd) return 0.0;
  if (t < peakStart) {
    return evalInterval(t, fadeInStart, peakStart, curve: fadeInCurve);
  }
  if (t <= peakEnd) return 1.0;
  return 1.0 - evalInterval(t, peakEnd, fadeOutEnd, curve: fadeOutCurve);
}
