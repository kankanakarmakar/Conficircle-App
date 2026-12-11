import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/animation/timeline.dart';
import '../../../../../core/constants/assets.dart';
import '../../../../../core/theme/tour_tokens.dart';

/// Screen 002 hero: rich flat-vector Quick Tour 1 scene showing a subtle halo
/// backdrop, 3-layer stacked paper cards with a mini avatar + dark speech
/// bubble ("I get nervous in meetings"), curved coral arrow leading into the
/// handwritten note ("Start with one small step."), illustrated step rows, and
/// a pulsing coral tap-circle at the bottom.
class Screen002Hero extends StatelessWidget {
  const Screen002Hero({
    super.key,
    required this.entranceValue,
    required this.idlePulseValue,
  });

  final double entranceValue;
  final double idlePulseValue;

  @override
  Widget build(BuildContext context) {
    final cardP = evalInterval(
      entranceValue,
      0.0,
      0.48,
      curve: Curves.easeOutCubic,
    );
    final bubbleP = evalInterval(
      entranceValue,
      0.24,
      0.68,
      curve: Curves.easeOutBack,
    );
    final noteP = evalInterval(
      entranceValue,
      0.48,
      0.92,
      curve: Curves.easeOut,
    );
    final pulseWave = 0.5 + 0.5 * math.sin(idlePulseValue * math.pi * 2.0);
    final gentleFloat = math.sin(idlePulseValue * math.pi * 2.0) * 2.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Subtle concentric halo + soft floating dots so navy backdrop feels alive
        CustomPaint(
          size: Size.infinite,
          painter: _BackdropAmbiencePainter(pulse: pulseWave),
        ),

        // Enlarged stacked paper cards
        Positioned(
          top: 52,
          bottom: 50,
          child: Transform.translate(
            offset: Offset(0, (1.0 - cardP) * 18 + gentleFloat * 0.5),
            child: Opacity(
              opacity: cardP,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Transform.rotate(
                    angle: -0.075,
                    child: const _PaperCard(
                      width: 248,
                      height: 312,
                      color: Color(0xFFDBE4F5),
                    ),
                  ),
                  Transform.rotate(
                    angle: 0.055,
                    child: const _PaperCard(
                      width: 254,
                      height: 316,
                      color: Color(0xFFEDF2FC),
                    ),
                  ),

                  // Front interactive problem-to-step card
                  Container(
                    width: 262,
                    height: 322,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    decoration: BoxDecoration(
                      color: TourColors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: TourColors.inkNavy.withValues(alpha: 0.24),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: 226,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Dark speech bubble with mini portrait avatar
                            Opacity(
                              opacity: bubbleP.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: 0.88 + 0.12 * bubbleP,
                                child: const _SpeechBubbleDark(
                                  text: 'I get nervous\nin meetings',
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Illustrated mini step-card + curved coral arrow + handwritten note
                            Opacity(
                              opacity: noteP,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE7EFFC),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFD0DEF5),
                                      ),
                                    ),
                                    child: CustomPaint(
                                      painter: _FirstStepBadgePainter(),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 22,
                                    height: 34,
                                    child: CustomPaint(
                                      painter: _CurvedArrowPainter(
                                        progress: noteP,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Expanded(
                                    child: Text(
                                      'Start with\none small step.',
                                      style: TextStyle(
                                        fontFamily:
                                            TourTypography.handwrittenFamily,
                                        fontSize: 20.5,
                                        fontWeight: FontWeight.w600,
                                        height: 1.08,
                                        color: TourColors.inkNavy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Illustrated practical action checklist preview rows
                            Opacity(
                              opacity: noteP,
                              child: const Column(
                                children: [
                                  _ActionPreviewRow(
                                    label: 'Jot 1 question to ask',
                                    badgeColor: TourColors.coral,
                                    checked: true,
                                    widthFraction: 0.88,
                                  ),
                                  SizedBox(height: 8),
                                  _ActionPreviewRow(
                                    label: 'Take 1 steady breath',
                                    badgeColor: Color(0xFF5FC3C9),
                                    checked: false,
                                    widthFraction: 0.78,
                                  ),
                                  SizedBox(height: 8),
                                  _ActionPreviewRow(
                                    label: 'Speak early in first 5 min',
                                    badgeColor: TourColors.heroNavy,
                                    checked: false,
                                    widthFraction: 0.92,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Coral pulsing tap-circle at bottom of panel
        Positioned(
          bottom: 10,
          child: Opacity(
            opacity: noteP,
            child: SizedBox(
              width: 62,
              height: 62,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: 0.85 + 0.36 * pulseWave,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: TourColors.coral.withValues(
                          alpha: 0.28 * (1.0 - pulseWave * 0.45),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: TourColors.coral,
                      boxShadow: [
                        BoxShadow(
                          color: TourColors.coral.withValues(alpha: 0.42),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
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

class _BackdropAmbiencePainter extends CustomPainter {
  _BackdropAmbiencePainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.48);
    final glowP = Paint()..style = PaintingStyle.fill;

    glowP.color = const Color(0xFF28489F).withValues(alpha: 0.46);
    canvas.drawCircle(center, size.width * 0.43, glowP);
    glowP.color = const Color(0xFF3155B5).withValues(alpha: 0.24);
    canvas.drawCircle(center, size.width * 0.32, glowP);

    // Subtle floating sparkles/dots around upper margins
    final dotP = Paint()
      ..color = TourColors.white.withValues(alpha: 0.16 + 0.12 * pulse);
    const pts = [
      Offset(0.14, 0.18),
      Offset(0.86, 0.24),
      Offset(0.11, 0.68),
      Offset(0.89, 0.72),
    ];
    for (final pt in pts) {
      canvas.drawCircle(
        Offset(size.width * pt.dx, size.height * pt.dy),
        3.0,
        dotP,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropAmbiencePainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
    );
  }
}

class _SpeechBubbleDark extends StatelessWidget {
  const _SpeechBubbleDark({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
          decoration: BoxDecoration(
            color: TourColors.inkNavy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFDCE7FA),
                  border: Border.all(color: TourColors.coral, width: 1.5),
                ),
                child: ClipOval(
                  child: Transform.scale(
                    scale: 1.25,
                    alignment: const Alignment(0.0, -0.4),
                    child: Image.asset(
                      AppAssets.avatarFemale,
                      fit: BoxFit.cover,
                      cacheHeight: 120,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontFamily: TourTypography.handwrittenFamily,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.12,
                    color: TourColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 28),
          child: CustomPaint(
            size: const Size(14, 9),
            painter: _BubbleTailPainter(color: TourColors.inkNavy),
          ),
        ),
      ],
    );
  }
}

class _FirstStepBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Tiny illustrated rising stair steps + glowing lightbulb dot
    final stepP = Paint()
      ..color = TourColors.heroNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final stair = Path()
      ..moveTo(w * 0.20, h * 0.74)
      ..lineTo(w * 0.38, h * 0.74)
      ..lineTo(w * 0.38, h * 0.56)
      ..lineTo(w * 0.58, h * 0.56)
      ..lineTo(w * 0.58, h * 0.38)
      ..lineTo(w * 0.78, h * 0.38);
    canvas.drawPath(stair, stepP);

    final dotP = Paint()..color = TourColors.coral;
    canvas.drawCircle(Offset(w * 0.72, h * 0.24), 4.5, dotP);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CurvedArrowPainter extends CustomPainter {
  _CurvedArrowPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = TourColors.coral.withValues(alpha: progress.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.15)
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.65,
        size.width * 0.90,
        size.height * 0.55,
      );
    canvas.drawPath(path, p);
    canvas.drawLine(
      Offset(size.width * 0.68, size.height * 0.38),
      Offset(size.width * 0.92, size.height * 0.55),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.75),
      Offset(size.width * 0.92, size.height * 0.55),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CurvedArrowPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ActionPreviewRow extends StatelessWidget {
  const _ActionPreviewRow({
    required this.label,
    required this.badgeColor,
    required this.checked,
    required this.widthFraction,
  });

  final String label;
  final Color badgeColor;
  final bool checked;
  final double widthFraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: TourColors.offWhite,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: checked ? badgeColor : Colors.transparent,
              border: Border.all(color: badgeColor, width: 1.7),
            ),
            child: checked
                ? const Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: TourColors.white,
                  )
                : null,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: TourTypography.sansFamily,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: TourColors.inkNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  _BubbleTailPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.7, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
