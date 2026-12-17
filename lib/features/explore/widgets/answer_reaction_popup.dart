import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';

/// Non-blocking, auto-dismissing celebration flashcard overlay shown briefly
/// (~1.65s) when the user selects the right answer on scenario questions
/// (`Screen013`–`Screen015`). Contains celebratory flashcard writings only — no
/// avatar portrait and no navigation buttons.
class RightAnswerFlashcardOverlay extends StatefulWidget {
  const RightAnswerFlashcardOverlay({
    super.key,
    required this.flashcardKey,
    required this.headline,
    required this.subtitle,
    required this.onDismissed,
  });

  final String flashcardKey;
  final String headline;
  final String subtitle;
  final VoidCallback onDismissed;

  @override
  State<RightAnswerFlashcardOverlay> createState() =>
      _RightAnswerFlashcardOverlayState();
}

class _RightAnswerFlashcardOverlayState
    extends State<RightAnswerFlashcardOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    )..addStatusListener(_onStatus);
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      widget.onDismissed();
    }
  }

  @override
  void didUpdateWidget(covariant RightAnswerFlashcardOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flashcardKey != widget.flashcardKey) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;

          // Fade in quickly (0..0.16), hold crisply, then fade out gracefully (0.78..1.0).
          final double opacity;
          if (t < 0.16) {
            opacity = Curves.easeOutCubic.transform(t / 0.16);
          } else if (t > 0.78) {
            opacity = 1.0 - Curves.easeInCubic.transform((t - 0.78) / 0.22);
          } else {
            opacity = 1.0;
          }

          // Pop scale in with subtle celebratory float.
          final double scale;
          if (t < 0.22) {
            scale = 0.66 + 0.34 * Curves.easeOutBack.transform(t / 0.22);
          } else if (t > 0.78) {
            scale =
                1.0 - 0.06 * Curves.easeInCubic.transform((t - 0.78) / 0.22);
          } else {
            scale = 1.0;
          }

          final floatDy = -12.0 * math.sin((t.clamp(0.0, 1.0)) * math.pi * 0.5);

          return Center(
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, floatDy),
                child: Transform.scale(
                  scale: scale,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: 300,
                      maxWidth: 348,
                      minHeight: 196,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        // Radial golden/coral sparkle burst behind flashcard
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _SparkleFlashPainter(progress: t),
                          ),
                        ),

                        // Compact celebratory flashcard writing (no nav buttons)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 18,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xF5173883), Color(0xF22750AE)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: TourColors.sparkleGold.withValues(
                                alpha: 0.78,
                              ),
                              width: 1.8,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.darkBlue.withValues(
                                  alpha: 0.34,
                                ),
                                blurRadius: 26,
                                offset: const Offset(0, 10),
                              ),
                              BoxShadow(
                                color: TourColors.sparkleGold.withValues(
                                  alpha: 0.26,
                                ),
                                blurRadius: 18,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 22,
                                    color: TourColors.sparkleGold,
                                  ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          widget.headline,
                                          maxLines: 1,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontFamily: TourTypography
                                                .handwrittenFamily,
                                            fontSize: 36,
                                            fontWeight: FontWeight.w700,
                                            height: 1.05,
                                            color: AppColors.white,
                                            shadows: [
                                              Shadow(
                                                color: Color(0x550B1633),
                                                blurRadius: 8,
                                                offset: Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 20,
                                    color: AppColors.coralRed,
                                  ),
                                ],
                              ),
                              if (widget.subtitle.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  widget.subtitle,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white.withValues(
                                      alpha: 0.94,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SparkleFlashPainter extends CustomPainter {
  _SparkleFlashPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final burst = Curves.easeOutCubic.transform(
      (progress * 1.35).clamp(0.0, 1.0),
    );
    final particleAlpha = progress < 0.72
        ? 0.92
        : (1.0 - (progress - 0.72) / 0.28).clamp(0.0, 1.0) * 0.92;

    // Expanding warm golden celebration ring
    if (burst < 0.95) {
      canvas.drawCircle(
        c,
        74 + 54 * burst,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6 * (1.0 - burst * 0.7)
          ..color = TourColors.sparkleGold.withValues(
            alpha: (0.42 * (1.0 - burst)).clamp(0.0, 1.0),
          ),
      );
    }

    const specs =
        <(double angle, double radiusMul, Color color, double size, bool star)>[
          (-math.pi * 0.90, 0.44, TourColors.sparkleGold, 7.0, true),
          (-math.pi * 0.74, 0.48, AppColors.coralRed, 4.6, false),
          (-math.pi * 0.54, 0.42, TourColors.sparkleGold, 6.2, true),
          (-math.pi * 0.30, 0.46, AppColors.lightBlue, 4.8, false),
          (-math.pi * 0.12, 0.49, TourColors.sparkleGold, 7.5, true),
          (math.pi * 0.10, 0.48, AppColors.coralRed, 4.8, false),
          (math.pi * 0.32, 0.43, TourColors.sparkleGold, 6.4, true),
          (math.pi * 0.62, 0.45, AppColors.lightBlue, 4.5, false),
          (math.pi * 0.84, 0.47, TourColors.sparkleGold, 6.8, true),
          (math.pi * 0.96, 0.42, AppColors.coralRed, 4.4, false),
        ];

    for (final s in specs) {
      final distX = size.width * (0.31 + s.$2 * 0.20 * burst);
      final distY = size.height * (0.28 + s.$2 * 0.22 * burst);
      final pos = Offset(
        c.dx + math.cos(s.$1) * distX,
        c.dy + math.sin(s.$1) * distY,
      );
      final paint = Paint()..color = s.$3.withValues(alpha: particleAlpha);

      if (s.$5) {
        final twinkle =
            0.75 + 0.35 * math.sin(progress * math.pi * 5.0 + s.$1 * 2.0);
        _drawFourPointStar(canvas, pos, s.$4 * twinkle, paint);
      } else {
        canvas.drawCircle(pos, s.$4 * (0.85 + 0.2 * burst), paint);
      }
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final inner = radius * 0.34;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + inner, center.dy - inner)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + inner, center.dy + inner)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - inner, center.dy + inner)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - inner, center.dy - inner)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparkleFlashPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
