import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Draws the 2 clean thin concentric rings around the compass (Phases C–G) plus
/// the soft glowing coral arc highlight on the upper-right inner ring.
class RippleRingsLayer extends StatelessWidget {
  const RippleRingsLayer({
    super.key,
    required this.compassCenter,
    required this.compassRadius,
    required this.rippleProgress,
    required this.coralArcOpacity,
    required this.ambientDriftPhase,
  });

  final Offset compassCenter;
  final double compassRadius;
  final double rippleProgress;
  final double coralArcOpacity;
  final double ambientDriftPhase;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: RippleRingsPainter(
          compassCenter: compassCenter,
          compassRadius: compassRadius,
          rippleProgress: rippleProgress,
          coralArcOpacity: coralArcOpacity,
          ambientDriftPhase: ambientDriftPhase,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class RippleRingsPainter extends CustomPainter {
  RippleRingsPainter({
    required this.compassCenter,
    required this.compassRadius,
    required this.rippleProgress,
    required this.coralArcOpacity,
    required this.ambientDriftPhase,
  });

  final Offset compassCenter;
  final double compassRadius;
  final double rippleProgress;
  final double coralArcOpacity;
  final double ambientDriftPhase;

  final Paint _ringPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  final Paint _coralHaloPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 6.2;

  final Paint _coralCorePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.6;

  @override
  void paint(Canvas canvas, Size size) {
    if (rippleProgress <= 0.001) return;

    final breath = math.sin(ambientDriftPhase * math.pi * 2.0);
    final introAlpha = rippleProgress.clamp(0.0, 1.0);

    final expandOffset = (1.0 - introAlpha) * -0.18;
    final r1 = compassRadius * (1.30 + expandOffset + 0.015 * breath);
    final r2 = compassRadius * (1.72 + expandOffset + 0.020 * breath);

    _ringPaint.color = AppColors.rippleStroke.withValues(
      alpha: (0.28 + 0.06 * breath) * introAlpha,
    );
    canvas.drawCircle(compassCenter, r1, _ringPaint);

    _ringPaint.color = AppColors.rippleStroke.withValues(
      alpha: (0.18 + 0.05 * breath) * introAlpha,
    );
    canvas.drawCircle(compassCenter, r2, _ringPaint);

    // Gentle expanding ambient ripple pulse that stays alive smoothly.
    final pulseT = rippleProgress < 0.98 ? rippleProgress : ambientDriftPhase;
    final pulseRadius = compassRadius * (1.08 + pulseT * 0.65);
    final pulseAlpha = (1.0 - pulseT) * 0.18 * introAlpha;
    if (pulseAlpha > 0.004) {
      _ringPaint.color = AppColors.rippleStroke.withValues(alpha: pulseAlpha);
      canvas.drawCircle(compassCenter, pulseRadius, _ringPaint);
    }

    if (coralArcOpacity > 0.005) {
      final arcRect = Rect.fromCircle(center: compassCenter, radius: r1);
      final sweepDrift = 0.24 * math.sin(ambientDriftPhase * math.pi * 2.0);
      final startAngle = (-78.0 * math.pi / 180.0) + sweepDrift;
      const sweepAngle = 48.0 * math.pi / 180.0;

      // Dual-stroke soft coral glow without MaskFilter.blur.
      _coralHaloPaint.shader = ui.Gradient.sweep(
        compassCenter,
        <Color>[
          AppColors.coralArcHighlight.withValues(alpha: 0.0),
          AppColors.coralArcHighlight.withValues(alpha: 0.24 * coralArcOpacity),
          AppColors.coralArcHighlight.withValues(alpha: 0.0),
        ],
        const <double>[0.0, 0.5, 1.0],
        TileMode.clamp,
        startAngle,
        startAngle + sweepAngle,
      );
      canvas.drawArc(arcRect, startAngle, sweepAngle, false, _coralHaloPaint);

      _coralCorePaint.shader = ui.Gradient.sweep(
        compassCenter,
        <Color>[
          AppColors.coralRed.withValues(alpha: 0.0),
          AppColors.coralRed.withValues(alpha: 0.80 * coralArcOpacity),
          AppColors.coralRed.withValues(alpha: 0.0),
        ],
        const <double>[0.0, 0.5, 1.0],
        TileMode.clamp,
        startAngle,
        startAngle + sweepAngle,
      );
      canvas.drawArc(arcRect, startAngle, sweepAngle, false, _coralCorePaint);
    }
  }

  @override
  bool shouldRepaint(covariant RippleRingsPainter oldDelegate) {
    return oldDelegate.compassCenter != compassCenter ||
        oldDelegate.compassRadius != compassRadius ||
        oldDelegate.rippleProgress != rippleProgress ||
        oldDelegate.coralArcOpacity != coralArcOpacity ||
        oldDelegate.ambientDriftPhase != ambientDriftPhase;
  }
}
