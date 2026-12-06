import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../../core/animation/curves.dart';
import '../../../../../core/animation/timeline.dart';
import '../../../../../core/constants/assets.dart';
import '../../../../../core/theme/tour_tokens.dart';

/// Screen 004 Decision Helper animated hero matching `ConfiCircle_onboarding.mp4`:
/// - `avatar_male.png` peeking over the top edge of a frosted-glass card
/// - 4 glossy 3D weight bubbles ("Growth" green, "Workload" blue, "Time" pink,
///   "Time" grey) dropping with 80 ms stagger and landing squash
/// - Balance scale tilting with damped spring (`damping: 18, stiffness: 160`)
/// - "Decision" option selected at ~2.2 s with 1.03 scale, green check pulse,
///   radial sparkle burst, star twinkles, and diagonal glass light sweep
/// - Fires 3 timed sound callbacks (`onBubbleLandSound`, `onBeamSettleSound`,
///   `onSparkleSound`) once per entrance pass.
class Screen004Hero extends StatefulWidget {
  const Screen004Hero({
    super.key,
    required this.entranceValue,
    this.onBubbleLandSound,
    this.onBeamSettleSound,
    this.onSparkleSound,
  });

  /// Normalized `[0..1]` over the `3.2 s` Decision Helper timeline.
  final double entranceValue;
  final VoidCallback? onBubbleLandSound;
  final VoidCallback? onBeamSettleSound;
  final VoidCallback? onSparkleSound;

  @override
  State<Screen004Hero> createState() => _Screen004HeroState();
}

class _Screen004HeroState extends State<Screen004Hero> {
  bool _firedPop = false;
  bool _firedTick = false;
  bool _firedSparkle = false;

  static const Curve _beamSpring = DampedSpringCurve(
    damping: 7.4,
    frequency: 11.2,
  );

  @override
  void didUpdateWidget(covariant Screen004Hero oldWidget) {
    super.didUpdateWidget(oldWidget);
    final tSec = widget.entranceValue * 3.2;
    if (widget.entranceValue < oldWidget.entranceValue) {
      _firedPop = false;
      _firedTick = false;
      _firedSparkle = false;
    }
    if (!_firedPop && tSec >= 0.58) {
      _firedPop = true;
      widget.onBubbleLandSound?.call();
    }
    if (!_firedTick && tSec >= 1.38) {
      _firedTick = true;
      widget.onBeamSettleSound?.call();
    }
    if (!_firedSparkle && tSec >= 2.35) {
      _firedSparkle = true;
      widget.onSparkleSound?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.entranceValue.clamp(0.0, 1.0);
    final sec = v * 3.2;

    // 0.0–0.3s: card fade/scale 0.98 -> 1.0
    final cardEnter = evalInterval(sec, 0.0, 0.32, curve: Curves.easeOutCubic);
    final cardScale = 0.98 + 0.02 * cardEnter;

    // 1.2–2.0s: beam tilts left (-8 deg) then settles near level (-2.2 deg)
    final beamP = evalInterval(sec, 1.15, 2.05, curve: _beamSpring);
    final beamPeak = evalEnvelope(sec, 1.10, 1.45, 1.60, 2.10);
    final beamAngle = (-0.032 * beamP) - (0.075 * beamPeak);

    // 2.2–2.8s: Decision selection + sparkle burst + light sweep
    final selectP = evalInterval(sec, 2.20, 2.65, curve: Curves.easeOutCubic);
    final burstP = evalInterval(sec, 2.22, 2.85, curve: Curves.easeOut);
    final sweepP = evalInterval(sec, 2.25, 2.95, curve: Curves.easeInOut);

    return Opacity(
      opacity: cardEnter,
      child: Transform.scale(
        scale: cardScale,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Peeking young man behind top edge of frosted-glass card
            Positioned(
              top: 12,
              child: Image.asset(
                AppAssets.avatarMale,
                width: 96,
                height: 96,
                cacheWidth: 256,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),

            // Frosted-glass "Decision Helper" card
            Positioned(
              left: 16,
              right: 16,
              top: 76,
              bottom: 30,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: TourColors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: TourColors.white.withValues(alpha: 0.30),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          TourColors.white.withValues(alpha: 0.20),
                          TourColors.white.withValues(alpha: 0.10),
                        ],
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Subtle warm coral glow under title matching video
                        Positioned(
                          top: 18,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 80,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    TourColors.coral.withValues(alpha: 0.38),
                                    TourColors.coral.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                          child: Column(
                            children: [
                              // Card header
                              Row(
                                children: [
                                  const SizedBox(width: 28),
                                  const Expanded(
                                    child: Text(
                                      'Decision Helper',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: TourTypography.sansFamily,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        color: TourColors.white,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: TourColors.white.withValues(
                                        alpha: 0.16,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      size: 15,
                                      color: TourColors.white,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Scale & dropping bubbles zone
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, c) {
                                    return Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.bottomCenter,
                                      children: [
                                        // Tilting balance scale
                                        Positioned.fill(
                                          child: CustomPaint(
                                            painter: _ScalePainter(
                                              beamAngle: beamAngle,
                                            ),
                                          ),
                                        ),
                                        // 4 weight bubbles with 80ms stagger
                                        _WeightBubble(
                                          sec: sec,
                                          dropStart: 0.20,
                                          dropEnd: 0.85,
                                          label: 'Growth',
                                          color: TourColors.bubbleGreen,
                                          textColor: TourColors.inkNavy,
                                          targetLeft: c.maxWidth * 0.08,
                                          targetBottom: 24 - beamAngle * 95,
                                          diameter: 46,
                                        ),
                                        _WeightBubble(
                                          sec: sec,
                                          dropStart: 0.28,
                                          dropEnd: 0.94,
                                          label: 'Workload',
                                          color: TourColors.bubbleBlue,
                                          textColor: TourColors.inkNavy,
                                          targetLeft: c.maxWidth * 0.21,
                                          targetBottom: 56 - beamAngle * 65,
                                          diameter: 34,
                                          fontSize: 7.5,
                                        ),
                                        _WeightBubble(
                                          sec: sec,
                                          dropStart: 0.36,
                                          dropEnd: 1.04,
                                          label: 'Time',
                                          color: TourColors.bubblePink,
                                          textColor: TourColors.inkNavy,
                                          targetLeft: c.maxWidth * 0.28,
                                          targetBottom: 24 - beamAngle * 42,
                                          diameter: 42,
                                        ),
                                        _WeightBubble(
                                          sec: sec,
                                          dropStart: 0.44,
                                          dropEnd: 1.15,
                                          label: 'Time',
                                          color: TourColors.bubbleGrey,
                                          textColor: TourColors.inkNavy,
                                          targetLeft: c.maxWidth * 0.72,
                                          targetBottom: 26 + beamAngle * 80,
                                          diameter: 46,
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Two white option cards side by side
                              Row(
                                children: [
                                  Expanded(
                                    child: Transform.scale(
                                      scale: 1.0 + 0.03 * selectP,
                                      child: _OptionCard(
                                        title: 'Decision',
                                        subtitle: 'matters to you',
                                        isSelected: selectP > 0.1,
                                        burstProgress: burstP,
                                        iconWidget: _DecisionIcon(
                                          pulse: selectP,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: _OptionCard(
                                      title: 'Workload',
                                      subtitle: 'depends on what matters',
                                      isSelected: false,
                                      burstProgress: 0.0,
                                      iconWidget: _WorkloadIcon(),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Diagonal light sweep across glass card
                        if (sweepP > 0.01 && sweepP < 0.99)
                          IgnorePointer(
                            child: CustomPaint(
                              painter: _LightSweepPainter(progress: sweepP),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Peeking hands gripping top edge of glass card
            Positioned(
              top: 70,
              child: SizedBox(
                width: 92,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [_PeekingHand(), _PeekingHand()],
                ),
              ),
            ),

            // Tiny 4-segment indicator at bottom of hero panel
            Positioned(
              bottom: 10,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SegmentDot(active: true),
                  const SizedBox(width: 5),
                  _SegmentDot(active: false),
                  const SizedBox(width: 5),
                  _SegmentDot(active: false),
                  const SizedBox(width: 5),
                  _SegmentDot(active: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeekingHand extends StatelessWidget {
  const _PeekingHand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (_) => Container(
          width: 6,
          height: 11,
          margin: const EdgeInsets.symmetric(horizontal: 0.8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3C3A3),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: TourColors.inkNavy.withValues(alpha: 0.25),
              width: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeightBubble extends StatelessWidget {
  const _WeightBubble({
    required this.sec,
    required this.dropStart,
    required this.dropEnd,
    required this.label,
    required this.color,
    required this.textColor,
    required this.targetLeft,
    required this.targetBottom,
    required this.diameter,
    this.fontSize = 10.5,
  });

  final double sec;
  final double dropStart;
  final double dropEnd;
  final String label;
  final Color color;
  final Color textColor;
  final double targetLeft;
  final double targetBottom;
  final double diameter;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = evalInterval(sec, dropStart, dropEnd, curve: Curves.easeOutCubic);
    if (p <= 0.005) return const SizedBox.shrink();

    final squash = evalEnvelope(
      sec,
      dropEnd - 0.12,
      dropEnd,
      dropEnd + 0.05,
      dropEnd + 0.18,
    );
    final sx = 1.0 + 0.12 * squash;
    final sy = 1.0 - 0.12 * squash;
    final currentBottom = targetBottom + (1.0 - p) * 125.0;

    return Positioned(
      left: targetLeft,
      bottom: currentBottom,
      child: Opacity(
        opacity: (p * 2.2).clamp(0.0, 1.0),
        child: Transform.scale(
          scaleX: sx,
          scaleY: sy,
          child: Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.32, -0.35),
                radius: 0.9,
                colors: [TourColors.white.withValues(alpha: 0.92), color],
              ),
              boxShadow: [
                BoxShadow(
                  color: TourColors.inkNavy.withValues(alpha: 0.22),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                style: TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScalePainter extends CustomPainter {
  _ScalePainter({required this.beamAngle});

  final double beamAngle;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final pivotY = size.height - 20.0;

    // Tilting beam + scale trays
    canvas.save();
    canvas.translate(cx, pivotY);
    canvas.rotate(beamAngle);

    final beamPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(-size.width * 0.42, 0),
        Offset(size.width * 0.42, 0),
        [
          TourColors.white.withValues(alpha: 0.85),
          TourColors.white.withValues(alpha: 0.55),
        ],
      );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.84,
          height: 6,
        ),
        const Radius.circular(3),
      ),
      beamPaint,
    );

    final trayPaint = Paint()..color = TourColors.white.withValues(alpha: 0.24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-size.width * 0.39, -9, size.width * 0.31, 5),
        const Radius.circular(3),
      ),
      trayPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, -9, size.width * 0.31, 5),
        const Radius.circular(3),
      ),
      trayPaint,
    );
    canvas.restore();

    // Central pivot stand
    final standPath = Path()
      ..moveTo(cx - 14, size.height - 2)
      ..lineTo(cx + 14, size.height - 2)
      ..lineTo(cx + 5, pivotY - 8)
      ..quadraticBezierTo(cx, pivotY - 12, cx - 5, pivotY - 8)
      ..close();
    canvas.drawPath(
      standPath,
      Paint()..color = const Color(0xFFB5C4DB).withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      Offset(cx, pivotY),
      3.0,
      Paint()..color = TourColors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _ScalePainter oldDelegate) =>
      oldDelegate.beamAngle != beamAngle;
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.burstProgress,
    required this.iconWidget,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final double burstProgress;
  final Widget iconWidget;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: TourColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected
              ? TourColors.bubbleGreenDeep.withValues(alpha: 0.65)
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: TourColors.bubbleGreen.withValues(alpha: 0.45),
              blurRadius: 14,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (burstProgress > 0.01 && burstProgress < 0.98)
            Positioned.fill(
              child: CustomPaint(
                painter: _SparkleBurstPainter(progress: burstProgress),
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: TourColors.inkNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 11,
                  color: TourColors.slate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DecisionIcon extends StatelessWidget {
  const _DecisionIcon({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    final badgeScale = 1.0 + 0.18 * math.sin(pulse * math.pi);
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: TourColors.chipBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFF6B8CE6),
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 14,
              color: TourColors.white,
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Transform.scale(
              scale: badgeScale,
              child: Container(
                width: 11,
                height: 11,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: TourColors.bubbleGreenDeep,
                ),
                child: const Icon(
                  Icons.check,
                  size: 8,
                  color: TourColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkloadIcon extends StatelessWidget {
  const _WorkloadIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: TourColors.chipBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.tune_rounded,
        size: 20,
        color: TourColors.heroNavy,
      ),
    );
  }
}

class _SparkleBurstPainter extends CustomPainter {
  _SparkleBurstPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, 20);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    final colors = [
      TourColors.sparkleGold,
      TourColors.coral,
      TourColors.bubbleGreenDeep,
      TourColors.bubbleBlue,
    ];
    final rayPaint = Paint()
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    const count = 8;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2.0;
      final innerR = 12 + progress * 14;
      final outerR = innerR + 10;
      rayPaint.color = colors[i % colors.length].withValues(alpha: alpha);
      canvas.drawLine(
        center + Offset(math.cos(angle) * innerR, math.sin(angle) * innerR),
        center + Offset(math.cos(angle) * outerR, math.sin(angle) * outerR),
        rayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _LightSweepPainter extends CustomPainter {
  _LightSweepPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final x = -size.width * 0.4 + progress * size.width * 1.8;
    final p = Paint()
      ..shader = ui.Gradient.linear(
        Offset(x - 60, 0),
        Offset(x + 60, size.height),
        [
          TourColors.white.withValues(alpha: 0.0),
          TourColors.white.withValues(alpha: 0.24),
          TourColors.white.withValues(alpha: 0.0),
        ],
        const [0.0, 0.5, 1.0],
      );
    canvas.drawRect(Offset.zero & size, p);
  }

  @override
  bool shouldRepaint(covariant _LightSweepPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SegmentDot extends StatelessWidget {
  const _SegmentDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: active ? 16 : 12,
      height: 4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: active
            ? TourColors.white
            : TourColors.white.withValues(alpha: 0.35),
      ),
    );
  }
}
