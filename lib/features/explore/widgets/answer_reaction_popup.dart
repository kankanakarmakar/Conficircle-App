import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import 'emotional_avatar.dart';

/// Immersive full-phone-framed reaction overlay shown immediately when a user
/// selects an answer on scenario questions (`Screen013`–`Screen015`), featuring
/// a large animated Happy or Sad ConfiCircle avatar popping above the card.
class AnswerReactionPopup extends StatefulWidget {
  const AnswerReactionPopup({
    super.key,
    required this.reactionKey,
    required this.isCorrect,
    required this.useMale,
    required this.headline,
    required this.justification,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    required this.onReviewOptions,
  });

  final String reactionKey;
  final bool isCorrect;
  final bool useMale;
  final String headline;
  final String justification;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final VoidCallback onReviewOptions;

  @override
  State<AnswerReactionPopup> createState() => _AnswerReactionPopupState();
}

class _AnswerReactionPopupState extends State<AnswerReactionPopup>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..forward();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant AnswerReactionPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reactionKey != widget.reactionKey) {
      _enterController.forward(from: 0);
      _burstController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _enterController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHappy = widget.isCorrect;
    final accentColor = isHappy ? AppColors.lightBlue : AppColors.coralRed;
    final tintColor = isHappy
        ? const Color(0xFFEDF5FF)
        : const Color(0xFFFFF2F0);

    return AnimatedBuilder(
      animation: Listenable.merge([_enterController, _burstController]),
      builder: (context, _) {
        final fadeT = Curves.easeOutCubic.transform(_enterController.value);
        final cardScale =
            0.74 + 0.26 * Curves.easeOutBack.transform(_enterController.value);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Frosted navy scrim covering the walkthrough screen
            GestureDetector(
              onTap: widget.onReviewOptions,
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 6.5 * fadeT,
                  sigmaY: 6.5 * fadeT,
                ),
                child: Container(
                  color: const Color(0xFF0E1B3B)
                      .withValues(alpha: 0.56 * fadeT),
                ),
              ),
            ),

            // Centered immersive reaction modal card
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Opacity(
                  opacity: fadeT.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: cardScale,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        // Card body
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: accentColor.withValues(alpha: 0.55),
                              width: 2.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.28),
                                blurRadius: 28,
                                offset: const Offset(0, 14),
                              ),
                              BoxShadow(
                                color: const Color(0xFF0E1B3B)
                                    .withValues(alpha: 0.24),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(26),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Subtle tinted top arch band behind avatar base
                                Container(
                                  width: double.infinity,
                                  height: 82,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [tintColor, AppColors.white],
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    22,
                                    6,
                                    22,
                                    20,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Status chip badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isHappy
                                              ? AppColors.darkBlue
                                              : AppColors.coralRed,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isHappy
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                        .lightbulb_outline_rounded,
                                              size: 14,
                                              color: AppColors.white,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              isHappy
                                                  ? 'Spot on!'
                                                  : 'Learning moment',
                                              style: const TextStyle(
                                                fontFamily:
                                                    TourTypography.sansFamily,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.3,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),

                                      Text(
                                        widget.headline,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          height: 1.18,
                                          color: isHappy
                                              ? AppColors.nearBlackText
                                              : AppColors.coralRed,
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      Text(
                                        widget.justification,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 14,
                                          height: 1.42,
                                          color: Color(0xFF3E4E6C),
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // Primary CTA button
                                      SizedBox(
                                        width: double.infinity,
                                        height: 50,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.darkBlue,
                                            foregroundColor: AppColors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(25),
                                            ),
                                          ),
                                          onPressed: widget.onPrimaryAction,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                widget.primaryActionLabel,
                                                style: const TextStyle(
                                                  fontFamily:
                                                      TourTypography.sansFamily,
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),

                                      TextButton(
                                        onPressed: widget.onReviewOptions,
                                        child: const Text(
                                          'Review options',
                                          style: TextStyle(
                                            fontFamily:
                                                TourTypography.sansFamily,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF5A6D8F),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Large open Happy / Sad portrait overflowing top edge (no dark circle)
                        Positioned(
                          top: -86,
                          child: SizedBox(
                            width: 224,
                            height: 176,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: _PopupAuraPainter(
                                      progress: _burstController.value,
                                      isHappy: isHappy,
                                    ),
                                  ),
                                ),
                                EmotionalAvatar(
                                  emotion: isHappy
                                      ? AvatarEmotion.happy
                                      : AvatarEmotion.sad,
                                  useMale: widget.useMale,
                                  size: 148,
                                  openPortrait: true,
                                ),
                              ],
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
        );
      },
    );
  }
}

class _PopupAuraPainter extends CustomPainter {
  _PopupAuraPainter({required this.progress, required this.isHappy});

  final double progress;
  final bool isHappy;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.56);
    final burst = Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final fade = (1.0 - progress * 0.65).clamp(0.22, 1.0);

    // Soft pastel glow behind open portrait (zero dark frame)
    canvas.drawCircle(
      c,
      64,
      Paint()
        ..color = (isHappy ? const Color(0xFFDCEBFF) : const Color(0xFFFFE5E0))
            .withValues(alpha: 0.72),
    );

    // Expanding subtle celebratory / empathy halo ring
    canvas.drawCircle(
      c,
      64 + 18 * burst,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * (1.0 - burst * 0.5)
        ..color = (isHappy ? AppColors.lightBlue : AppColors.coralRed)
            .withValues(alpha: 0.35 * (1.0 - burst)),
    );

    if (isHappy) {
      const confetti =
          <(double angle, double radiusMul, Color color, double r)>[
            (-math.pi * 0.85, 0.44, AppColors.coralRed, 5.2),
            (-math.pi * 0.65, 0.49, AppColors.lightBlue, 4.4),
            (-math.pi * 0.36, 0.50, Color(0xFFF6C445), 5.0),
            (-math.pi * 0.16, 0.44, AppColors.coralRed, 4.6),
            (math.pi * 0.10, 0.47, AppColors.lightBlue, 4.2),
            (math.pi * 0.88, 0.46, Color(0xFFF6C445), 4.8),
          ];
      for (final item in confetti) {
        final dist = size.width * (0.36 + item.$2 * 0.16 * burst);
        final pos =
            c + Offset(math.cos(item.$1) * dist, math.sin(item.$1) * dist);
        canvas.drawCircle(
          pos,
          item.$4 * (0.65 + 0.35 * (1.0 - burst * 0.3)),
          Paint()..color = item.$3.withValues(alpha: fade),
        );
      }
    } else {
      const droplets = <(double angle, Color color, double r)>[
        (-math.pi * 0.78, AppColors.coralRed, 4.0),
        (-math.pi * 0.22, AppColors.lightBlue, 3.8),
        (math.pi * 0.14, AppColors.coralRed, 3.4),
        (math.pi * 0.84, AppColors.darkGreyText, 3.6),
      ];
      for (final d in droplets) {
        final dist = size.width * (0.38 + 0.08 * burst);
        final pos = c + Offset(math.cos(d.$1) * dist, math.sin(d.$1) * dist);
        canvas.drawCircle(
          pos,
          d.$3,
          Paint()..color = d.$2.withValues(alpha: fade * 0.78),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PopupAuraPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHappy != isHappy;
}
