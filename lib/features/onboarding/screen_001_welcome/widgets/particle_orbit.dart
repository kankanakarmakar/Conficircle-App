import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Delicate dotted particle arcs curving softly along the top warm plume and
/// bottom cyan plume (matching `f_065` & `f_096`).
class ParticleOrbitLayer extends StatelessWidget {
  const ParticleOrbitLayer({
    super.key,
    required this.compassCenter,
    required this.compassRadius,
    required this.opacity,
    required this.ambientDriftPhase,
  });

  final Offset compassCenter;
  final double compassRadius;
  final double opacity;
  final double ambientDriftPhase;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: ParticleOrbitPainter(
          compassCenter: compassCenter,
          compassRadius: compassRadius,
          opacity: opacity,
          ambientDriftPhase: ambientDriftPhase,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class ParticleOrbitPainter extends CustomPainter {
  ParticleOrbitPainter({
    required this.compassCenter,
    required this.compassRadius,
    required this.opacity,
    required this.ambientDriftPhase,
  });

  final Offset compassCenter;
  final double compassRadius;
  final double opacity;
  final double ambientDriftPhase;

  static const int _topCount = 15;
  static const int _bottomCount = 17;
  static const int _total = _topCount + _bottomCount;

  static final Float64List _angles = _buildAngles();
  static final Float64List _radii = _buildRadii();
  static final Float64List _sizes = _buildSizes();
  static final Int32List _isWarm = _buildWarmFlags();

  static Float64List _buildAngles() {
    final list = Float64List(_total);
    var idx = 0;
    for (var i = 0; i < _topCount; i++) {
      final u = i / (_topCount - 1);
      list[idx++] = (-96.0 + u * 64.0) * math.pi / 180.0;
    }
    for (var i = 0; i < _bottomCount; i++) {
      final u = i / (_bottomCount - 1);
      list[idx++] = (54.0 + u * 80.0) * math.pi / 180.0;
    }
    return list;
  }

  static Float64List _buildRadii() {
    final list = Float64List(_total);
    var idx = 0;
    for (var i = 0; i < _topCount; i++) {
      final u = i / (_topCount - 1);
      final arch = math.sin(u * math.pi);
      list[idx++] = 1.08 + arch * 0.11;
    }
    for (var i = 0; i < _bottomCount; i++) {
      final u = i / (_bottomCount - 1);
      final arch = math.sin(u * math.pi);
      list[idx++] = 1.06 + arch * 0.12;
    }
    return list;
  }

  static Float64List _buildSizes() {
    final list = Float64List(_total);
    var idx = 0;
    for (var i = 0; i < _topCount; i++) {
      final u = i / (_topCount - 1);
      list[idx++] = 0.75 + 0.90 * math.sin(u * math.pi);
    }
    for (var i = 0; i < _bottomCount; i++) {
      final u = i / (_bottomCount - 1);
      list[idx++] = 0.80 + 1.15 * math.sin(u * math.pi);
    }
    return list;
  }

  static Int32List _buildWarmFlags() {
    final list = Int32List(_total);
    for (var i = 0; i < _total; i++) {
      list[i] = i < _topCount ? 1 : 0;
    }
    return list;
  }

  final Paint _dotPaint = Paint()..style = PaintingStyle.fill;
  final Paint _wispPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.7;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0.005) return;

    final phaseShift = ambientDriftPhase * math.pi * 2.0;

    for (var i = 0; i < _total; i++) {
      final orbitDrift = math.sin(phaseShift + i * 0.35) * 0.045;
      final angle = _angles[i] + orbitDrift;
      final radius =
          compassRadius * (_radii[i] + 0.025 * math.cos(phaseShift + i * 0.45));
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);
      final cx = compassCenter.dx + cosA * radius;
      final cy = compassCenter.dy + sinA * radius;
      final twinkle = 0.55 + 0.45 * math.sin(phaseShift * 2.0 + i * 0.75);

      final baseColor = _isWarm[i] == 1
          ? AppColors.coralRed
          : AppColors.lightBlue;

      if (i.isEven) {
        final innerR = compassRadius * 1.01;
        _wispPaint.color = baseColor.withValues(
          alpha: (0.14 * twinkle * opacity).clamp(0.0, 1.0),
        );
        canvas.drawLine(
          Offset(
            compassCenter.dx + cosA * innerR,
            compassCenter.dy + sinA * innerR,
          ),
          Offset(cx, cy),
          _wispPaint,
        );
      }

      _dotPaint.color = baseColor.withValues(
        alpha: (0.76 * twinkle * opacity).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(cx, cy), _sizes[i], _dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticleOrbitPainter oldDelegate) {
    return oldDelegate.compassCenter != compassCenter ||
        oldDelegate.compassRadius != compassRadius ||
        oldDelegate.opacity != opacity ||
        oldDelegate.ambientDriftPhase != ambientDriftPhase;
  }
}
