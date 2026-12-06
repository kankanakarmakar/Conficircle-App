import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tour_tokens.dart';

/// Uniform 4-step Quick Tour footer progress indicator.
///
/// Renders 4 evenly spaced dot stations joined by a subtle dashed curve:
/// - Stations before [stepNumber] are shown as completed navy dots.
/// - Station [stepNumber] (`1..4`) is highlighted in coral with a soft halo
///   and centered crisp white step number (`1`, `2`, `3`, or `4`).
/// - Remaining upcoming stations appear as subtle slate-grey dots.
class WaveProgressIndicator extends StatelessWidget {
  const WaveProgressIndicator({
    super.key,
    required this.stepNumber,
    required this.progress,
  });

  final int stepNumber;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      width: double.infinity,
      child: CustomPaint(
        painter: _UniformStepDotsPainter(stepNumber: stepNumber.clamp(1, 4)),
      ),
    );
  }
}

class _UniformStepDotsPainter extends CustomPainter {
  _UniformStepDotsPainter({required this.stepNumber});

  final int stepNumber;

  final Paint _baseDashPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round
    ..color = TourColors.borderLight;

  final Paint _completedLinePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round
    ..color = TourColors.heroNavy.withValues(alpha: 0.42);

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    const totalSteps = 4;
    const leftX = 18.0;
    final rightX = math.max(leftX + 90.0, size.width - 18.0);
    final span = rightX - leftX;
    final midY = size.height * 0.5;
    const amp = 3.5;

    double waveY(double u) => midY - math.sin(u * math.pi * 2.0) * amp;
    Offset stationAt(int i) {
      final u = i / (totalSteps - 1);
      return Offset(leftX + span * u, waveY(u));
    }

    // Subtle dashed connector across all 4 uniform stations.
    const segmentSamples = 36;
    for (var i = 0; i < totalSteps - 1; i++) {
      final uStart = i / (totalSteps - 1);
      final uEnd = (i + 1) / (totalSteps - 1);
      final isDoneSegment = i < stepNumber - 1;

      if (isDoneSegment) {
        final path = Path()..moveTo(leftX + span * uStart, waveY(uStart));
        for (var s = 1; s <= segmentSamples ~/ 3; s++) {
          final u = uStart + (uEnd - uStart) * (s / (segmentSamples ~/ 3));
          path.lineTo(leftX + span * u, waveY(u));
        }
        canvas.drawPath(path, _completedLinePaint);
      } else {
        for (var d = 0; d < 5; d++) {
          final a = uStart + (uEnd - uStart) * (d * 2 / 10.0);
          final b = uStart + (uEnd - uStart) * ((d * 2 + 1) / 10.0);
          canvas.drawLine(
            Offset(leftX + span * a, waveY(a)),
            Offset(leftX + span * b, waveY(b)),
            _baseDashPaint,
          );
        }
      }
    }

    // Draw the 4 uniform dot stations.
    for (var i = 0; i < totalSteps; i++) {
      final pos = stationAt(i);
      final step = i + 1;

      if (step == stepNumber) {
        // Active station: soft coral outer glow + vibrant coral dot + crisp number
        _fillPaint.color = TourColors.coral.withValues(alpha: 0.22);
        canvas.drawCircle(pos, 15.5, _fillPaint);

        _fillPaint.color = TourColors.coral;
        canvas.drawCircle(pos, 11.0, _fillPaint);

        final tp = TextPainter(
          text: TextSpan(
            text: '$step',
            style: const TextStyle(
              fontFamily: TourTypography.sansFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: TourColors.white,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(pos.dx - tp.width * 0.5, pos.dy - tp.height * 0.5),
        );
      } else if (step < stepNumber) {
        // Completed earlier station: solid navy dot with subtle halo
        _fillPaint.color = TourColors.heroNavy.withValues(alpha: 0.14);
        canvas.drawCircle(pos, 8.5, _fillPaint);

        _fillPaint.color = TourColors.heroNavy;
        canvas.drawCircle(pos, 5.5, _fillPaint);
      } else {
        // Upcoming station: crisp neutral grey dot
        _fillPaint.color = TourColors.borderLight;
        canvas.drawCircle(pos, 5.0, _fillPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _UniformStepDotsPainter oldDelegate) =>
      oldDelegate.stepNumber != stepNumber;
}
