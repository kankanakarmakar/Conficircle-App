import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../../../../core/animation/curves.dart';
import '../../../../core/animation/timeline.dart';
import '../../../../core/constants/dimensions.dart';

/// Immutable, deterministic visual state for Screen 001 at normalized time [t].
///
/// Gives the initial flared ribbon entrance and swirl generous duration
/// (`0.03–0.65` of `7200 ms`, ~4.45 s) before settling smoothly into the
/// persistent animated background state.
class Screen001Snapshot {
  const Screen001Snapshot({
    required this.t,
    required this.screenScale,
    required this.screenOpacity,
    required this.neumorphicScale,
    required this.neumorphicOpacity,
    required this.ribbonProgress,
    required this.ribbonMorph,
    required this.ambientSmokeOpacity,
    required this.ringOpacity,
    required this.ringGrowth,
    required this.ringBreathScale,
    required this.compassFaceOpacity,
    required this.needleFaintOpacity,
    required this.needleColorProgress,
    required this.needleAngleDeltaRad,
    required this.needleSheen,
    required this.rippleProgress,
    required this.coralArcOpacity,
    required this.particleOpacity,
    required this.heroHeightRatio,
    required this.heroCornerRadius,
    required this.compassCenterYRatio,
    required this.compassScale,
    required this.eyebrowProgress,
    required this.headlineProgress,
    required this.bodyProgress,
    required this.avatarsProgress,
    required this.ctaProgress,
    required this.buttonGlowPhase,
    required this.chevronPulsePhase,
    required this.ambientDriftPhase,
    required this.loopIntensity,
  });

  factory Screen001Snapshot.at(
    double t, {
    double buttonGlowPhase = 0.0,
    double chevronPulsePhase = 0.0,
    double ambientDriftPhase = 0.0,
  }) {
    final clampedT = t.clamp(0.0, 1.0);

    // Phase A (t: 0.000–0.140): Screen scale & fade + neumorphic circle.
    final screenScale = lerpInterval(
      clampedT,
      0.000,
      0.140,
      0.92,
      1.00,
      curve: AppCurves.screenScaleIn,
    );
    final screenOpacity = evalInterval(
      clampedT,
      0.000,
      0.075,
      curve: Curves.easeOut,
    );
    final neumorphicScale = lerpInterval(
      clampedT,
      0.025,
      0.165,
      0.55,
      1.00,
      curve: Curves.easeOutCubic,
    );
    final neumorphicOpacity =
        evalInterval(clampedT, 0.025, 0.130, curve: Curves.easeOut) *
        (1.0 - evalInterval(clampedT, 0.520, 0.620, curve: Curves.easeIn));

    // Phase B (t: 0.030–0.560): Unhurried flared ribbon entrance & swirl.
    final ribbonProgress = evalInterval(
      clampedT,
      0.030,
      0.560,
      curve: AppCurves.ribbonSweep,
    );
    final ribbonMorph = evalInterval(
      clampedT,
      0.480,
      0.650,
      curve: AppCurves.morphCondense,
    );

    // Persistent flared ribbons fade in smoothly during morph and remain visible (0.94).
    final smokeRise = evalInterval(
      clampedT,
      0.440,
      0.640,
      curve: Curves.easeOut,
    );
    final smokeSettle = lerpInterval(
      clampedT,
      0.640,
      0.780,
      1.0,
      0.94,
      curve: Curves.easeInOut,
    );
    final ambientSmokeOpacity = smokeRise * smokeSettle;

    // Phase C (t: 0.450–0.630): Faint needle, ripples, two facing C's.
    final needleFaintOpacity =
        evalInterval(clampedT, 0.445, 0.515, curve: Curves.easeOut) * 0.40;
    final needleColorProgress = evalInterval(
      clampedT,
      0.510,
      0.610,
      curve: Curves.easeOutCubic,
    );
    final ringOpacity = evalInterval(
      clampedT,
      0.480,
      0.600,
      curve: Curves.easeOut,
    );
    final ringGrowth = lerpInterval(
      clampedT,
      0.480,
      0.615,
      0.74,
      1.00,
      curve: Curves.easeOutCubic,
    );
    final compassFaceOpacity = evalInterval(
      clampedT,
      0.500,
      0.615,
      curve: Curves.easeInOut,
    );
    final rippleProgress = evalInterval(
      clampedT,
      0.460,
      0.720,
      curve: Curves.easeOut,
    );

    // Phase G CTA rises in & ambient loops activate.
    final ctaProgress = evalInterval(
      clampedT,
      0.820,
      0.950,
      curve: AppCurves.copyRise,
    );
    final loopIntensity = evalInterval(
      clampedT,
      0.920,
      1.000,
      curve: Curves.easeOut,
    );

    // Phase D (t: 0.540–0.730): Needle spring settle + subtle continuous ambient micro-hover.
    const startDeltaRad = -32.0 * math.pi / 180.0;
    final needleSpringP = evalInterval(
      clampedT,
      0.530,
      0.730,
      curve: AppCurves.needleSpring,
    );
    final ambientHoverRad =
        loopIntensity *
        (2.4 * math.pi / 180.0) *
        math.sin(ambientDriftPhase * math.pi * 2.0);
    final needleAngleDeltaRad =
        startDeltaRad * (1.0 - needleSpringP) + ambientHoverRad;

    final needleSheen = evalEnvelope(clampedT, 0.610, 0.655, 0.680, 0.725);

    final breathEnvelope = evalEnvelope(clampedT, 0.560, 0.620, 0.690, 0.750);
    final ringBreathScale =
        1.0 +
        breathEnvelope * 0.016 * math.sin((clampedT - 0.56) * math.pi * 10);

    final particleOpacity = evalInterval(
      clampedT,
      0.580,
      0.700,
      curve: Curves.easeOut,
    );
    final coralArcOpacity = evalInterval(
      clampedT,
      0.620,
      0.760,
      curve: Curves.easeOut,
    );

    // Phase D/E Hero shrink & continuous compass lift (t: 0.600–0.880).
    final heroShrinkP = evalInterval(
      clampedT,
      0.685,
      0.880,
      curve: AppCurves.sheetSlide,
    );
    final heroHeightRatio =
        1.0 - (1.0 - AppDimensions.heroFinalHeightRatio) * heroShrinkP;
    final heroCornerRadius =
        AppDimensions.heroBottomCornerRadius *
        evalInterval(clampedT, 0.680, 0.740);

    final liftEarly = evalInterval(
      clampedT,
      0.600,
      0.685,
      curve: Curves.easeInOutCubic,
    );
    final liftLate = evalInterval(
      clampedT,
      0.685,
      0.880,
      curve: Curves.easeOutCubic,
    );
    final compassCenterYRatio = 0.500 - 0.130 * liftEarly - 0.100 * liftLate;
    final compassScale = lerpInterval(
      clampedT,
      0.685,
      0.880,
      1.07,
      1.00,
      curve: Curves.easeOutCubic,
    );

    // Phase E copy stagger.
    final eyebrowProgress = evalInterval(
      clampedT,
      0.700,
      0.785,
      curve: AppCurves.copyRise,
    );
    final headlineProgress = evalInterval(
      clampedT,
      0.725,
      0.820,
      curve: AppCurves.copyRise,
    );
    final bodyProgress = evalInterval(
      clampedT,
      0.765,
      0.865,
      curve: AppCurves.copyRise,
    );

    // Phase F Avatars slide in from edges.
    final avatarsProgress = evalInterval(
      clampedT,
      0.780,
      0.930,
      curve: AppCurves.avatarOvershoot,
    );

    return Screen001Snapshot(
      t: clampedT,
      screenScale: screenScale,
      screenOpacity: screenOpacity,
      neumorphicScale: neumorphicScale,
      neumorphicOpacity: neumorphicOpacity,
      ribbonProgress: ribbonProgress,
      ribbonMorph: ribbonMorph,
      ambientSmokeOpacity: ambientSmokeOpacity,
      ringOpacity: ringOpacity,
      ringGrowth: ringGrowth,
      ringBreathScale: ringBreathScale,
      compassFaceOpacity: compassFaceOpacity,
      needleFaintOpacity: needleFaintOpacity,
      needleColorProgress: needleColorProgress,
      needleAngleDeltaRad: needleAngleDeltaRad,
      needleSheen: needleSheen,
      rippleProgress: rippleProgress,
      coralArcOpacity: coralArcOpacity,
      particleOpacity: particleOpacity,
      heroHeightRatio: heroHeightRatio,
      heroCornerRadius: heroCornerRadius,
      compassCenterYRatio: compassCenterYRatio,
      compassScale: compassScale,
      eyebrowProgress: eyebrowProgress,
      headlineProgress: headlineProgress,
      bodyProgress: bodyProgress,
      avatarsProgress: avatarsProgress,
      ctaProgress: ctaProgress,
      buttonGlowPhase: buttonGlowPhase,
      chevronPulsePhase: chevronPulsePhase,
      ambientDriftPhase: ambientDriftPhase,
      loopIntensity: loopIntensity,
    );
  }

  final double t;
  final double screenScale;
  final double screenOpacity;
  final double neumorphicScale;
  final double neumorphicOpacity;
  final double ribbonProgress;
  final double ribbonMorph;
  final double ambientSmokeOpacity;
  final double ringOpacity;
  final double ringGrowth;
  final double ringBreathScale;
  final double compassFaceOpacity;
  final double needleFaintOpacity;
  final double needleColorProgress;
  final double needleAngleDeltaRad;
  final double needleSheen;
  final double rippleProgress;
  final double coralArcOpacity;
  final double particleOpacity;
  final double heroHeightRatio;
  final double heroCornerRadius;
  final double compassCenterYRatio;
  final double compassScale;
  final double eyebrowProgress;
  final double headlineProgress;
  final double bodyProgress;
  final double avatarsProgress;
  final double ctaProgress;
  final double buttonGlowPhase;
  final double chevronPulsePhase;
  final double ambientDriftPhase;
  final double loopIntensity;
}
