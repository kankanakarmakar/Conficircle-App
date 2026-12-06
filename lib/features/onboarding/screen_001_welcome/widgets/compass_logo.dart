import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Custom-painted ConfiCircle logo reproducing `conficircle_logo_transparent.svg`
/// directly on a transparent background (no white backing disc).
class CompassLogo extends StatelessWidget {
  const CompassLogo({
    super.key,
    required this.diameter,
    required this.neumorphicScale,
    required this.neumorphicOpacity,
    required this.ringOpacity,
    required this.ringGrowth,
    required this.ringBreathScale,
    required this.compassFaceOpacity,
    required this.needleFaintOpacity,
    required this.needleColorProgress,
    required this.needleAngleDeltaRad,
    required this.needleSheen,
  });

  final double diameter;
  final double neumorphicScale;
  final double neumorphicOpacity;
  final double ringOpacity;
  final double ringGrowth;
  final double ringBreathScale;
  final double compassFaceOpacity;
  final double needleFaintOpacity;
  final double needleColorProgress;
  final double needleAngleDeltaRad;
  final double needleSheen;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: CustomPaint(
          painter: CompassLogoPainter(
            neumorphicScale: neumorphicScale,
            neumorphicOpacity: neumorphicOpacity,
            ringOpacity: ringOpacity,
            ringGrowth: ringGrowth,
            ringBreathScale: ringBreathScale,
            compassFaceOpacity: compassFaceOpacity,
            needleFaintOpacity: needleFaintOpacity,
            needleColorProgress: needleColorProgress,
            needleAngleDeltaRad: needleAngleDeltaRad,
            needleSheen: needleSheen,
          ),
        ),
      ),
    );
  }
}

class CompassLogoPainter extends CustomPainter {
  CompassLogoPainter({
    required this.neumorphicScale,
    required this.neumorphicOpacity,
    required this.ringOpacity,
    required this.ringGrowth,
    required this.ringBreathScale,
    required this.compassFaceOpacity,
    required this.needleFaintOpacity,
    required this.needleColorProgress,
    required this.needleAngleDeltaRad,
    required this.needleSheen,
  });

  final double neumorphicScale;
  final double neumorphicOpacity;
  final double ringOpacity;
  final double ringGrowth;
  final double ringBreathScale;
  final double compassFaceOpacity;
  final double needleFaintOpacity;
  final double needleColorProgress;
  final double needleAngleDeltaRad;
  final double needleSheen;

  static const double _svgCx = 348.5;
  static const double _svgCy = 353.5;
  static const double _svgSpan = 587.0;

  static final Path _leftCUnitPath = _buildUnitPath(_leftCPoints);
  static final Path _rightCUnitPath = _buildUnitPath(_rightCPoints);
  static final Path _needleCoralUnitPath = _buildUnitPath(_needleCoralPoints);
  static final Path _needleBlueUnitPath = _buildUnitPath(_needleBluePoints);

  static Path _buildUnitPath(List<double> coords) {
    final path = Path();
    for (var i = 0; i < coords.length; i += 2) {
      final nx = (coords[i] - _svgCx) / _svgSpan;
      final ny = (coords[i + 1] - _svgCy) / _svgSpan;
      if (i == 0) {
        path.moveTo(nx, ny);
      } else {
        path.lineTo(nx, ny);
      }
    }
    path.close();
    return path;
  }

  // Exact path vertices from conficircle_logo_transparent.svg
  static const List<double> _leftCPoints = [
    340,
    60,
    314,
    61,
    294,
    64,
    274,
    70,
    270,
    70,
    241,
    81,
    215,
    94,
    186,
    113,
    164,
    131,
    139,
    156,
    128,
    169,
    109,
    196,
    100,
    211,
    84,
    244,
    76,
    266,
    76,
    269,
    74,
    272,
    70,
    291,
    68,
    295,
    68,
    300,
    66,
    305,
    66,
    311,
    64,
    318,
    63,
    340,
    62,
    341,
    62,
    362,
    63,
    363,
    64,
    386,
    68,
    410,
    70,
    414,
    70,
    418,
    78,
    446,
    87,
    469,
    101,
    497,
    113,
    517,
    134,
    545,
    154,
    567,
    173,
    584,
    187,
    595,
    220,
    616,
    240,
    626,
    269,
    637,
    292,
    643,
    320,
    647,
    327,
    647,
    327,
    646,
    315,
    635,
    309,
    625,
    305,
    611,
    305,
    596,
    311,
    578,
    317,
    569,
    329,
    557,
    303,
    552,
    291,
    548,
    261,
    534,
    248,
    526,
    231,
    513,
    201,
    483,
    180,
    453,
    165,
    422,
    157,
    397,
    153,
    378,
    152,
    360,
    151,
    359,
    151,
    333,
    152,
    332,
    153,
    315,
    157,
    296,
    159,
    292,
    159,
    288,
    169,
    262,
    185,
    233,
    195,
    219,
    220,
    192,
    248,
    171,
    275,
    157,
    296,
    149,
    312,
    145,
    317,
    145,
    323,
    143,
    352,
    141,
    368,
    135,
    375,
    130,
    384,
    120,
    389,
    109,
    390,
    98,
    387,
    86,
    383,
    80,
    375,
    72,
    363,
    65,
  ];

  static const List<double> _rightCPoints = [
    401,
    63,
    389,
    63,
    398,
    72,
    404,
    83,
    407,
    93,
    407,
    109,
    404,
    119,
    397,
    131,
    382,
    145,
    401,
    149,
    404,
    151,
    415,
    154,
    445,
    169,
    465,
    183,
    479,
    195,
    502,
    220,
    518,
    243,
    531,
    269,
    539,
    292,
    546,
    328,
    547,
    357,
    546,
    358,
    546,
    372,
    542,
    396,
    540,
    400,
    540,
    404,
    536,
    418,
    530,
    434,
    522,
    451,
    512,
    468,
    491,
    495,
    465,
    519,
    447,
    532,
    433,
    540,
    405,
    552,
    381,
    558,
    362,
    560,
    351,
    564,
    336,
    574,
    329,
    583,
    324,
    594,
    323,
    607,
    325,
    617,
    330,
    627,
    343,
    639,
    357,
    645,
    369,
    647,
    387,
    646,
    411,
    642,
    441,
    633,
    462,
    624,
    481,
    614,
    507,
    597,
    529,
    579,
    553,
    555,
    569,
    536,
    588,
    509,
    597,
    494,
    611,
    465,
    623,
    432,
    628,
    413,
    633,
    386,
    634,
    368,
    635,
    367,
    635,
    321,
    634,
    320,
    631,
    291,
    623,
    258,
    621,
    255,
    621,
    252,
    615,
    236,
    601,
    207,
    576,
    169,
    561,
    151,
    538,
    128,
    517,
    111,
    499,
    99,
    467,
    82,
    450,
    75,
    419,
    66,
  ];

  static const List<double> _needleCoralPoints = [
    473,
    215,
    314,
    310,
    377,
    367,
    382,
    373,
    384,
    373,
  ];

  static const List<double> _needleBluePoints = [
    381,
    373,
    317,
    314,
    313,
    312,
    224,
    470,
    347,
    395,
    379,
    377,
    381,
    375,
  ];

  final Paint _shadowPaint = Paint()..style = PaintingStyle.fill;
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8;
  final Paint _unitRimPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.0045;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final baseRadius = size.width * 0.5;

    // 1. Soft neumorphic circle (Phase A -> C).
    if (neumorphicOpacity > 0.005) {
      final nr = baseRadius * 0.90 * neumorphicScale;
      _shadowPaint.color = AppColors.nearBlackText.withValues(
        alpha: 0.34 * neumorphicOpacity,
      );
      canvas.drawCircle(center + const Offset(6, 10), nr * 1.03, _shadowPaint);

      _fillPaint.color = AppColors.darkBlue.withValues(
        alpha: neumorphicOpacity,
      );
      canvas.drawCircle(center, nr, _fillPaint);

      _strokePaint.color = AppColors.lightBlue.withValues(
        alpha: 0.48 * neumorphicOpacity,
      );
      canvas.drawCircle(center, nr - 1.0, _strokePaint);
    }

    // 2. Exact transparent two facing C's from conficircle_logo_transparent.svg (no white disc).
    final logoScale = size.width * ringBreathScale * ringGrowth;
    if (ringOpacity > 0.005) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(logoScale);

      // Soft drop shadow behind the two C's.
      _shadowPaint.color = AppColors.nearBlackText.withValues(
        alpha: 0.34 * ringOpacity,
      );
      canvas.save();
      canvas.translate(0.006, 0.014);
      canvas.drawPath(_leftCUnitPath, _shadowPaint);
      canvas.drawPath(_rightCUnitPath, _shadowPaint);
      canvas.restore();

      // Left C: strictly #F2432C Coral-Red.
      _fillPaint.color = AppColors.coralRed.withValues(alpha: ringOpacity);
      canvas.drawPath(_leftCUnitPath, _fillPaint);

      // Right C: strictly #173883 Dark Blue + subtle #4475D7/#FFFFFF edge rim for crispness.
      _fillPaint.color = AppColors.darkBlue.withValues(alpha: ringOpacity);
      canvas.drawPath(_rightCUnitPath, _fillPaint);

      _unitRimPaint.color = AppColors.white.withValues(
        alpha: 0.32 * ringOpacity,
      );
      canvas.drawPath(_rightCUnitPath, _unitRimPaint);

      canvas.restore();
    }

    // 3. Split diamond needle from conficircle_logo_transparent.svg.
    final needleAlpha = math
        .max(needleFaintOpacity, needleColorProgress)
        .clamp(0.0, 1.0);
    if (needleAlpha > 0.005) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(logoScale);
      if (needleAngleDeltaRad.abs() > 0.0005) {
        canvas.rotate(needleAngleDeltaRad);
      }

      _shadowPaint.color = AppColors.nearBlackText.withValues(
        alpha: 0.30 * needleAlpha * needleColorProgress,
      );
      canvas.save();
      canvas.translate(0.006, 0.012);
      canvas.drawPath(_needleCoralUnitPath, _shadowPaint);
      canvas.drawPath(_needleBlueUnitPath, _shadowPaint);
      canvas.restore();

      final coralColor =
          Color.lerp(
            AppColors.lightBlue,
            AppColors.coralRed,
            needleColorProgress,
          ) ??
          AppColors.coralRed;
      final blueColor =
          Color.lerp(
            AppColors.lightBlue,
            AppColors.darkBlue,
            needleColorProgress,
          ) ??
          AppColors.darkBlue;

      _fillPaint.color = coralColor.withValues(alpha: needleAlpha);
      canvas.drawPath(_needleCoralUnitPath, _fillPaint);

      _fillPaint.color = blueColor.withValues(alpha: needleAlpha);
      canvas.drawPath(_needleBlueUnitPath, _fillPaint);

      _unitRimPaint.color = AppColors.white.withValues(
        alpha: 0.32 * needleAlpha * needleColorProgress,
      );
      canvas.drawPath(_needleBlueUnitPath, _unitRimPaint);

      if (needleSheen > 0.01) {
        _fillPaint.color = AppColors.white.withValues(
          alpha: 0.35 * needleSheen,
        );
        canvas.drawPath(_needleCoralUnitPath, _fillPaint);
        canvas.drawPath(_needleBlueUnitPath, _fillPaint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CompassLogoPainter oldDelegate) {
    return oldDelegate.neumorphicScale != neumorphicScale ||
        oldDelegate.neumorphicOpacity != neumorphicOpacity ||
        oldDelegate.ringOpacity != ringOpacity ||
        oldDelegate.ringGrowth != ringGrowth ||
        oldDelegate.ringBreathScale != ringBreathScale ||
        oldDelegate.compassFaceOpacity != compassFaceOpacity ||
        oldDelegate.needleFaintOpacity != needleFaintOpacity ||
        oldDelegate.needleColorProgress != needleColorProgress ||
        oldDelegate.needleAngleDeltaRad != needleAngleDeltaRad ||
        oldDelegate.needleSheen != needleSheen;
  }
}
