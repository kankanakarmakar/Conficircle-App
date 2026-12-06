import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'get_started_button.dart';

/// White bottom sheet holding the headline, body copy, and "Get Started" CTA.
class WelcomeSheet extends StatelessWidget {
  const WelcomeSheet({
    super.key,
    required this.eyebrowProgress,
    required this.headlineProgress,
    required this.bodyProgress,
    required this.ctaProgress,
    required this.buttonGlowPhase,
    required this.chevronPulsePhase,
    required this.loopIntensity,
    required this.onGetStarted,
  });

  final double eyebrowProgress;
  final double headlineProgress;
  final double bodyProgress;
  final double ctaProgress;
  final double buttonGlowPhase;
  final double chevronPulsePhase;
  final double loopIntensity;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.sheetBackground,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const Spacer(flex: 11),
            _StaggeredSlideFade(
              progress: headlineProgress,
              offsetY: 22,
              child: const Text(
                'Welcome to\nConfiCircle.',
                textAlign: TextAlign.center,
                style: AppTypography.displayHeadline,
              ),
            ),
            const SizedBox(height: 18),
            _StaggeredSlideFade(
              progress: bodyProgress,
              offsetY: 20,
              child: const Text(
                'A place to take practical steps\ntoward improving your career\nand life.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyRegular,
              ),
            ),
            const Spacer(flex: 12),
            GetStartedButton(
              entranceProgress: ctaProgress,
              glowPhase: buttonGlowPhase,
              chevronPulsePhase: chevronPulsePhase,
              loopIntensity: loopIntensity,
              onPressed: onGetStarted,
            ),
            const Spacer(flex: 10),
          ],
        ),
      ),
    );
  }
}

class _StaggeredSlideFade extends StatelessWidget {
  const _StaggeredSlideFade({
    required this.progress,
    required this.offsetY,
    required this.child,
  });

  final double progress;
  final double offsetY;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = progress.clamp(0.0, 1.0);
    if (p >= 0.999) return child;
    return Opacity(
      opacity: p,
      child: Transform.translate(
        offset: Offset(0, (1.0 - p) * offsetY),
        child: child,
      ),
    );
  }
}
