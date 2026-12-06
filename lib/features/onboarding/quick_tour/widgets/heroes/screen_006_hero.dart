import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/animation/timeline.dart';
import '../../../../../core/constants/assets.dart';
import '../../../../../core/theme/tour_tokens.dart';

/// Screen 006 hero: the young professional character waving with a "Hi!" speech
/// bubble on a navy panel with concentric soft circles (`media_1795716011987_f5899b15.jpg`).
class Screen006Hero extends StatelessWidget {
  const Screen006Hero({
    super.key,
    required this.entranceValue,
    required this.idleWaveValue,
  });

  final double entranceValue;
  final double idleWaveValue;

  @override
  Widget build(BuildContext context) {
    final enterP = evalInterval(
      entranceValue,
      0.0,
      0.55,
      curve: Curves.easeOutCubic,
    );
    final bubbleP = evalInterval(
      entranceValue,
      0.25,
      0.72,
      curve: Curves.easeOutBack,
    );
    final bubbleFloatY = math.sin(idleWaveValue * math.pi * 2.0) * 2.5;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Concentric soft navy circles behind character
        CustomPaint(
          size: Size.infinite,
          painter: _ConcentricHeroPainter(progress: enterP),
        ),
        // Character portrait (`avatar_female.png`) centered
        Positioned(
          bottom: 0,
          child: Opacity(
            opacity: enterP,
            child: Transform.translate(
              offset: Offset(0, (1.0 - enterP) * 16),
              child: Image.asset(
                AppAssets.avatarFemale,
                height: 250,
                cacheHeight: 500,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ),
        // "Hi!" speech bubble top-right
        Positioned(
          right: 34,
          top: 44 + bubbleFloatY,
          child: Opacity(
            opacity: bubbleP.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.80 + 0.20 * bubbleP,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: TourColors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: TourColors.inkNavy.withValues(alpha: 0.20),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Hi!',
                      style: TextStyle(
                        fontFamily: TourTypography.handwrittenFamily,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: TourColors.inkNavy,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: CustomPaint(
                      size: const Size(14, 9),
                      painter: _HiTailPainter(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HiTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = TourColors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ConcentricHeroPainter extends CustomPainter {
  _ConcentricHeroPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.52);
    final p = Paint()..style = PaintingStyle.fill;
    for (final factor in const [0.48, 0.36, 0.24]) {
      p.color = TourColors.white.withValues(alpha: 0.055 * progress);
      canvas.drawCircle(center, size.width * factor, p);
    }
  }

  @override
  bool shouldRepaint(covariant _ConcentricHeroPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
