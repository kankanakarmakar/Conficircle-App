import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_colors.dart';

/// Emotion state driven by user answer feedback on walkthrough question screens.
enum AvatarEmotion { neutral, happy, sad }

/// Circular ConfiCircle companion avatar (female or male counterpart) that
/// swaps between the dedicated neutral, happy, and sad portrait assets with
/// an interactive pop-up animation and reaction particles.
class EmotionalAvatar extends StatefulWidget {
  const EmotionalAvatar({
    super.key,
    required this.emotion,
    this.useMale = false,
    this.size = 64,
  });

  final AvatarEmotion emotion;
  final bool useMale;
  final double size;

  @override
  State<EmotionalAvatar> createState() => _EmotionalAvatarState();
}

class _EmotionalAvatarState extends State<EmotionalAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    if (widget.emotion != AvatarEmotion.neutral) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant EmotionalAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emotion != widget.emotion &&
        widget.emotion != AvatarEmotion.neutral) {
      _controller.forward(from: 0);
    } else if (widget.emotion == AvatarEmotion.neutral) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _resolveAsset() {
    if (widget.useMale) {
      return switch (widget.emotion) {
        AvatarEmotion.happy => AppAssets.avatarMaleHappy,
        AvatarEmotion.sad => AppAssets.avatarMaleSad,
        AvatarEmotion.neutral => AppAssets.avatarMale,
      };
    }
    return switch (widget.emotion) {
      AvatarEmotion.happy => AppAssets.avatarFemaleHappy,
      AvatarEmotion.sad => AppAssets.avatarFemaleSad,
      AvatarEmotion.neutral => AppAssets.avatarFemale,
    };
  }

  @override
  Widget build(BuildContext context) {
    final asset = _resolveAsset();

    final ringColor = switch (widget.emotion) {
      AvatarEmotion.happy => AppColors.lightBlue,
      AvatarEmotion.sad => AppColors.coralRed.withValues(alpha: 0.78),
      AvatarEmotion.neutral => AppColors.darkBlue,
    };

    final backdropColor = switch (widget.emotion) {
      AvatarEmotion.happy => AppColors.darkBlue,
      AvatarEmotion.sad => const Color(0xFF39465E),
      AvatarEmotion.neutral => AppColors.darkBlue,
    };

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        double offsetY = 0;
        double scale = 1.0;
        double angle = 0;

        if (widget.emotion == AvatarEmotion.happy) {
          final pop = t < 0.32
              ? 1.0 + 0.22 * Curves.easeOut.transform(t / 0.32)
              : 1.22 - 0.22 * Curves.elasticOut.transform((t - 0.32) / 0.68);
          final bounce = math.sin(t * math.pi * 2.5) * (1.0 - t);
          offsetY = -6.5 * bounce.abs();
          scale = pop;
          angle = -0.05 * math.sin(t * math.pi * 2.0) * (1.0 - t * 0.5);
        } else if (widget.emotion == AvatarEmotion.sad) {
          final pop = t < 0.28
              ? 1.0 + 0.14 * Curves.easeOut.transform(t / 0.28)
              : 1.14 - 0.16 * Curves.easeOutCubic.transform((t - 0.28) / 0.72);
          offsetY = 3.5 * Curves.easeOutCubic.transform(t);
          scale = pop;
          angle = 0.055 * math.sin(t * math.pi * 0.7);
        }

        return Transform.translate(
          offset: Offset(0, offsetY),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: SizedBox(
        width: widget.size + 14,
        height: widget.size + 12,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (widget.emotion != AvatarEmotion.neutral)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    painter: _ReactionBurstPainter(
                      progress: _controller.value,
                      isHappy: widget.emotion == AvatarEmotion.happy,
                    ),
                  ),
                ),
              ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: backdropColor,
                border: Border.all(color: ringColor, width: 2.4),
                boxShadow: [
                  BoxShadow(
                    color: (widget.emotion == AvatarEmotion.happy
                            ? AppColors.lightBlue
                            : (widget.emotion == AvatarEmotion.sad
                                  ? AppColors.coralRed
                                  : AppColors.nearBlackText))
                        .withValues(
                          alpha: widget.emotion == AvatarEmotion.neutral
                              ? 0.14
                              : 0.30,
                        ),
                    blurRadius: widget.emotion == AvatarEmotion.neutral ? 6 : 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.90, end: 1.0).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Image.asset(
                    asset,
                    key: ValueKey<String>(asset),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    cacheWidth: 256,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactionBurstPainter extends CustomPainter {
  _ReactionBurstPainter({required this.progress, required this.isHappy});

  final double progress;
  final bool isHappy;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1.0 - progress * 0.45).clamp(0.25, 1.0);
    final burst = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;

    final rays = isHappy
        ? <(double angle, Color color, double radius)>[
            (-math.pi * 0.80, AppColors.coralRed, 3.6),
            (-math.pi * 0.20, AppColors.lightBlue, 3.4),
            (math.pi * 0.85, AppColors.lightBlue, 3.0),
            (-math.pi * 0.50, AppColors.darkBlue, 3.0),
            (math.pi * 0.15, AppColors.coralRed, 2.8),
          ]
        : <(double angle, Color color, double radius)>[
            (-math.pi * 0.75, AppColors.darkGreyText, 2.6),
            (-math.pi * 0.25, AppColors.coralRed, 2.6),
            (math.pi * 0.80, AppColors.lightBlue, 2.4),
          ];

    for (final r in rays) {
      final dist = size.width * (0.43 + 0.11 * burst);
      final pos = Offset(
        cx + math.cos(r.$1) * dist,
        cy + math.sin(r.$1) * dist,
      );
      canvas.drawCircle(
        pos,
        r.$3 * (0.6 + 0.4 * burst),
        Paint()..color = r.$2.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ReactionBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHappy != isHappy;
}
