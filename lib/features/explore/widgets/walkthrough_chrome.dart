import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../data/walkthrough_content.dart';

/// Shared top bar across Screens 011–022:
/// Back arrow (left), progress dots (center), and an interactive popping
/// top-right Like indicator/counter (right).
class WalkthroughTopBar extends StatelessWidget {
  const WalkthroughTopBar({
    super.key,
    required this.onBack,
    required this.isLiked,
    this.likeCount = 0,
    this.showLikeCounter = true,
    this.showTopRightLike = true,
    this.onToggleLike,
    this.totalDots = 0,
    this.completedDots = 0,
    this.activeDotIndex,
    this.backLabel = 'Back',
  });

  final VoidCallback onBack;
  final bool isLiked;
  final int likeCount;
  final bool showLikeCounter;
  final bool showTopRightLike;
  final VoidCallback? onToggleLike;
  final int totalDots;
  final int completedDots;
  final int? activeDotIndex;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: backLabel,
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(20),
            child: const SizedBox(
              width: 38,
              height: 38,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 23,
                  color: AppColors.nearBlackText,
                ),
              ),
            ),
          ),
        ),
        if (totalDots > 0) ...[
          const Spacer(),
          WalkthroughProgressDots(
            totalDots: totalDots,
            completedDots: completedDots,
            activeDotIndex: activeDotIndex,
          ),
          const Spacer(),
        ] else
          const Spacer(),
        if (showTopRightLike)
          PoppingTopRightLikeBadge(
            isLiked: isLiked,
            likeCount: likeCount,
            showCounter: showLikeCounter,
            onTap: onToggleLike,
          )
        else
          const SizedBox(width: 38, height: 38),
      ],
    );
  }
}

/// Top-right heart badge that pops with a spring animation and radial burst
/// particles when liked, and displays the counter on relevant subsequent screens.
class PoppingTopRightLikeBadge extends StatefulWidget {
  const PoppingTopRightLikeBadge({
    super.key,
    required this.isLiked,
    required this.likeCount,
    this.showCounter = true,
    this.onTap,
  });

  final bool isLiked;
  final int likeCount;
  final bool showCounter;
  final VoidCallback? onTap;

  @override
  State<PoppingTopRightLikeBadge> createState() =>
      _PoppingTopRightLikeBadgeState();
}

class _PoppingTopRightLikeBadgeState extends State<PoppingTopRightLikeBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popController;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void didUpdateWidget(covariant PoppingTopRightLikeBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isLiked && widget.isLiked) {
      _popController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showPillCount = widget.showCounter || widget.isLiked;

    final badge = AnimatedBuilder(
      animation: _popController,
      builder: (context, child) {
        final t = _popController.value;
        final scale = t == 0
            ? 1.0
            : (t < 0.35
                  ? 1.0 + 0.36 * Curves.easeOut.transform(t / 0.35)
                  : 1.36 - 0.36 * Curves.elasticOut.transform((t - 0.35) / 0.65));

        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (_popController.isAnimating)
              Positioned(
                left: -14,
                right: -14,
                top: -14,
                bottom: -14,
                child: CustomPaint(
                  painter: _LikeBurstPainter(progress: t),
                ),
              ),
            Transform.scale(scale: scale, child: child),
          ],
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: showPillCount
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 5)
            : const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: widget.isLiked
              ? AppColors.coralRed.withValues(alpha: 0.13)
              : (showPillCount ? AppColors.white : Colors.transparent),
          borderRadius: BorderRadius.circular(999),
          border: showPillCount
              ? Border.all(
                  color: widget.isLiked
                      ? AppColors.coralRed.withValues(alpha: 0.6)
                      : const Color(0xFFD5DFEF),
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.isLiked
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              size: 20,
              color: widget.isLiked
                  ? AppColors.coralRed
                  : AppColors.nearBlackText,
            ),
            if (showPillCount) ...[
              const SizedBox(width: 5),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: anim,
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Text(
                  '${widget.likeCount}',
                  key: ValueKey<int>(widget.likeCount),
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: widget.isLiked
                        ? AppColors.coralRed
                        : AppColors.nearBlackText,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (widget.onTap == null) return badge;
    return Semantics(
      button: true,
      selected: widget.isLiked,
      label: widget.isLiked ? 'Liked problem' : 'Like problem',
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(999),
        child: badge,
      ),
    );
  }
}

class _LikeBurstPainter extends CustomPainter {
  _LikeBurstPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    if (alpha <= 0.01) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final radius = 12.0 + 18.0 * Curves.easeOutCubic.transform(progress);

    for (var i = 0; i < 8; i++) {
      final angle = (math.pi * 2 / 8) * i;
      final pos = Offset(
        cx + math.cos(angle) * radius,
        cy + math.sin(angle) * radius,
      );
      final color = i.isEven ? AppColors.coralRed : AppColors.lightBlue;
      canvas.drawCircle(
        pos,
        2.6 * (1.0 - progress * 0.6),
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LikeBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Dedicated bottom-left "Like" button placed directly to the left of the
/// Continue/Next button on Screen 011. Plays a popping heart & burst particle
/// animation when tapped while syncing the top-right counter badge.
class InteractiveLikeButton extends StatefulWidget {
  const InteractiveLikeButton({
    super.key,
    required this.isLiked,
    required this.onTap,
  });

  final bool isLiked;
  final VoidCallback onTap;

  @override
  State<InteractiveLikeButton> createState() => _InteractiveLikeButtonState();
}

class _InteractiveLikeButtonState extends State<InteractiveLikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void didUpdateWidget(covariant InteractiveLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isLiked && widget.isLiked) {
      _burstController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.isLiked,
      label: widget.isLiked ? 'Unlike problem' : 'Like problem',
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(27),
        child: AnimatedBuilder(
          animation: _burstController,
          builder: (context, child) {
            final t = _burstController.value;
            final heartScale = t == 0
                ? 1.0
                : (t < 0.35
                      ? 1.0 + 0.42 * Curves.easeOut.transform(t / 0.35)
                      : 1.42 -
                            0.42 *
                                Curves.elasticOut.transform((t - 0.35) / 0.65));
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (_burstController.isAnimating)
                  Positioned(
                    left: -14,
                    right: -14,
                    top: -22,
                    bottom: -10,
                    child: CustomPaint(
                      painter: _LikeBurstPainter(progress: t),
                    ),
                  ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: widget.isLiked
                        ? AppColors.coralRed.withValues(alpha: 0.12)
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(27),
                    border: Border.all(
                      color: widget.isLiked
                          ? AppColors.coralRed
                          : const Color(0xFFD0DBEE),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (widget.isLiked
                                    ? AppColors.coralRed
                                    : AppColors.nearBlackText)
                                .withValues(alpha: 0.09),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.scale(
                        scale: heartScale,
                        child: Icon(
                          widget.isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 21,
                          color: widget.isLiked
                              ? AppColors.coralRed
                              : AppColors.darkBlue,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        widget.isLiked ? 'Liked' : 'Like',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: widget.isLiked
                              ? AppColors.coralRed
                              : AppColors.darkBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Progress indicator dots matching the reference screenshots:
/// - Completed steps: filled dark blue (`#173883`)
/// - Active step: light blue (`#4475D7`) with soft translucent halo ring
/// - Upcoming steps: soft grey (`#D2D8E4`)
class WalkthroughProgressDots extends StatelessWidget {
  const WalkthroughProgressDots({
    super.key,
    required this.totalDots,
    required this.completedDots,
    this.activeDotIndex,
  });

  final int totalDots;
  final int completedDots;
  final int? activeDotIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalDots, (i) {
        final isCompleted = i < completedDots;
        final isActive = activeDotIndex == i && !isCompleted;

        if (isActive) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightBlue.withValues(alpha: 0.24),
              ),
              child: Center(
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.lightBlue,
                  ),
                ),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3.5),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 8.5,
            height: 8.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? AppColors.darkBlue
                  : const Color(0xFFD2D8E4),
            ),
          ),
        );
      }),
    );
  }
}

/// Crisp mini-illustration drawn on the right of the Scenario Question card.
class ScenarioSceneIllustration extends StatelessWidget {
  const ScenarioSceneIllustration({super.key, required this.kind});

  final ScenarioSceneKind kind;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 54,
      child: ClipRect(
        child: CustomPaint(painter: _ScenarioMiniPainter(kind: kind)),
      ),
    );
  }
}

class _ScenarioMiniPainter extends CustomPainter {
  _ScenarioMiniPainter({required this.kind});

  final ScenarioSceneKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.44),
        width: w * 0.86,
        height: h * 0.72,
      ),
      Paint()..color = const Color(0xFFE1EEFA),
    );

    final deskLine = Paint()
      ..color = AppColors.darkBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    switch (kind) {
      case ScenarioSceneKind.buzzingPhoneDesk:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.08, h * 0.64, w * 0.84, 5),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFFD5B48E),
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.14, h * 0.69, 4, h * 0.24),
          Paint()..color = const Color(0xFFC39C74),
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.58, h * 0.69, w * 0.28, h * 0.22),
          Paint()..color = const Color(0xFFD5B48E),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.14, h * 0.54, 18, 5),
            const Radius.circular(1.5),
          ),
          Paint()..color = AppColors.coralRed,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.15, h * 0.48, 16, 5),
            const Radius.circular(1.5),
          ),
          Paint()..color = AppColors.lightBlue,
        );
        canvas.save();
        canvas.translate(w * 0.68, h * 0.36);
        canvas.rotate(0.24);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 15, height: 24),
            const Radius.circular(3),
          ),
          Paint()..color = AppColors.nearBlackText,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 11, height: 18),
            const Radius.circular(1.5),
          ),
          Paint()..color = const Color(0xFFD5E6FA),
        );
        canvas.restore();
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.84, h * 0.32),
            width: 10,
            height: 16,
          ),
          -0.8,
          1.6,
          false,
          deskLine,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.34),
            width: 10,
            height: 16,
          ),
          2.3,
          1.6,
          false,
          deskLine,
        );

      case ScenarioSceneKind.meetingTable:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * 0.64, w * 0.76, 8),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFFD5B48E),
        );
        for (final x in [0.28, 0.50, 0.72]) {
          canvas.drawCircle(
            Offset(w * x, h * 0.42),
            7,
            Paint()..color = x == 0.50 ? AppColors.coralRed : AppColors.darkBlue,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(w * x, h * 0.56),
                width: 14,
                height: 11,
              ),
              const Radius.circular(4),
            ),
            Paint()
              ..color = x == 0.50 ? AppColors.lightBlue : AppColors.darkBlue,
          );
        }

      case ScenarioSceneKind.careerCrossroads:
        canvas.drawLine(
          Offset(w * 0.50, h * 0.18),
          Offset(w * 0.50, h * 0.86),
          Paint()
            ..color = AppColors.nearBlackText
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.22, h * 0.26, w * 0.36, 10),
            const Radius.circular(3),
          ),
          Paint()..color = AppColors.lightBlue,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.42, h * 0.44, w * 0.38, 10),
            const Radius.circular(3),
          ),
          Paint()..color = AppColors.coralRed,
        );

      case ScenarioSceneKind.calmBreathMug:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.32, h * 0.48, 22, 20),
            const Radius.circular(4),
          ),
          Paint()..color = AppColors.darkBlue,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.67, h * 0.58),
            width: 10,
            height: 11,
          ),
          -1.4,
          2.8,
          false,
          deskLine,
        );
        for (var i = 0; i < 2; i++) {
          final sx = w * (0.42 + i * 0.14);
          final p = Path()
            ..moveTo(sx, h * 0.42)
            ..quadraticBezierTo(sx - 4, h * 0.32, sx + 2, h * 0.22);
          canvas.drawPath(p, deskLine..color = AppColors.lightBlue);
        }

      case ScenarioSceneKind.calendarBlocks:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.20, h * 0.22, w * 0.60, h * 0.58),
            const Radius.circular(6),
          ),
          Paint()..color = AppColors.white,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.20, h * 0.22, w * 0.60, 11),
            const Radius.circular(6),
          ),
          Paint()..color = AppColors.darkBlue,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.27, h * 0.46, w * 0.22, 10),
            const Radius.circular(3),
          ),
          Paint()..color = AppColors.lightBlue,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.53, h * 0.58, w * 0.20, 10),
            const Radius.circular(3),
          ),
          Paint()..color = AppColors.coralRed,
        );

      case ScenarioSceneKind.confidenceSteps:
        for (var i = 0; i < 3; i++) {
          final bw = 11.0;
          final bh = 12.0 + i * 10.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.22 + i * 15, h * 0.78 - bh, bw, bh),
              const Radius.circular(3),
            ),
            Paint()
              ..color = i == 2 ? AppColors.coralRed : AppColors.lightBlue,
          );
        }
    }
  }

  @override
  bool shouldRepaint(covariant _ScenarioMiniPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
