import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/animation/timeline.dart';
import '../../../../../core/constants/assets.dart';
import '../../../../../core/theme/tour_tokens.dart';

/// Screen 003 hero: uses the transparent Quick Tour 2 illustration asset
/// (`quick_tour_2_scene.png`) scaled cleanly across the bottom of the navy
/// hero panel without any backdrop arch near the character's hair, paired with
/// the animated "One point to raise" starburst speech bubble and pulsing
/// coral "5:00" badge.
class Screen003Hero extends StatelessWidget {
  const Screen003Hero({
    super.key,
    required this.entranceValue,
    required this.idlePulseValue,
  });

  final double entranceValue;
  final double idlePulseValue;

  @override
  Widget build(BuildContext context) {
    final sceneP = evalInterval(
      entranceValue,
      0.0,
      0.52,
      curve: Curves.easeOutCubic,
    );
    final bubbleP = evalInterval(
      entranceValue,
      0.28,
      0.72,
      curve: Curves.easeOutBack,
    );
    final badgeP = evalInterval(
      entranceValue,
      0.44,
      0.90,
      curve: Curves.easeOutBack,
    );
    final tickPulse = math.sin(idlePulseValue * math.pi * 2.0);
    final tickScale = 1.0 + 0.03 * tickPulse;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Opacity(
          opacity: sceneP,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.hardEdge,
            children: [
              // Transparent team-meeting & presenter artwork enlarged cleanly
              // at the bottom of the navy hero panel
              Positioned(
                left: -w * 0.065,
                right: -w * 0.065,
                bottom: 0,
                child: Transform.translate(
                  offset: Offset(0, (1.0 - sceneP) * 14.0),
                  child: Image.asset(
                    AppAssets.quickTour2Scene,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),

              // "One point to raise" starburst speech bubble + overlapping "5:00" pill
              Positioned(
                left: w * 0.04,
                top: h * 0.055,
                child: Opacity(
                  opacity: bubbleP.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.86 + 0.14 * bubbleP,
                    child: SizedBox(
                      width: w * 0.56,
                      height: h * 0.30,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _BubbleStarburstPainter(),
                            ),
                          ),
                          Positioned(
                            left: 8,
                            top: 12,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: TourColors.white,
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: [
                                      BoxShadow(
                                        color: TourColors.inkNavy.withValues(
                                          alpha: 0.22,
                                        ),
                                        blurRadius: 14,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'One point\nto raise',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily:
                                          TourTypography.handwrittenFamily,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      height: 1.02,
                                      color: TourColors.inkNavy,
                                    ),
                                  ),
                                ),
                                Transform.translate(
                                  offset: const Offset(-6, -1),
                                  child: CustomPaint(
                                    size: const Size(16, 12),
                                    painter: _WhiteTailPainter(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            left: w * 0.315,
                            top: h * 0.16,
                            child: Opacity(
                              opacity: badgeP.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: (0.84 + 0.16 * badgeP) * tickScale,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: TourColors.coral,
                                    borderRadius: BorderRadius.circular(13),
                                    boxShadow: [
                                      BoxShadow(
                                        color: TourColors.inkNavy.withValues(
                                          alpha: 0.25,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    '5:00',
                                    style: TextStyle(
                                      fontFamily: TourTypography.sansFamily,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                      color: TourColors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BubbleStarburstPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tickPaint = Paint()
      ..color = TourColors.white.withValues(alpha: 0.90)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final rays = <(Offset, Offset)>[
      (Offset(size.width * 0.12, 8), Offset(size.width * 0.15, 2)),
      (Offset(size.width * 0.28, 6), Offset(size.width * 0.30, 0)),
      (Offset(size.width * 0.56, 7), Offset(size.width * 0.59, 1)),
      (Offset(size.width * 0.72, 11), Offset(size.width * 0.77, 4)),
      (Offset(size.width * 0.80, 22), Offset(size.width * 0.87, 17)),
      (Offset(size.width * 0.83, 36), Offset(size.width * 0.90, 35)),
      (Offset(3, 24), Offset(-3, 20)),
      (Offset(2, 42), Offset(-4, 42)),
    ];

    for (final (a, b) in rays) {
      canvas.drawLine(a, b, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WhiteTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.25, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = TourColors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
