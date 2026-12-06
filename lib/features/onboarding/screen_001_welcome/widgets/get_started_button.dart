import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/primary_pill_button.dart';

/// Animated "Get Started" pill CTA wrapper for Screen 001 (Phase G).
class GetStartedButton extends StatelessWidget {
  const GetStartedButton({
    super.key,
    required this.entranceProgress,
    required this.glowPhase,
    required this.chevronPulsePhase,
    required this.loopIntensity,
    required this.onPressed,
  });

  final double entranceProgress;
  final double glowPhase;
  final double chevronPulsePhase;
  final double loopIntensity;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (entranceProgress <= 0.005) {
      return const SizedBox(height: 56);
    }

    final translateY = (1.0 - entranceProgress) * 28.0;
    return Opacity(
      opacity: entranceProgress.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, translateY),
        child: PrimaryPillButton(
          label: 'Get Started',
          glowPhase: glowPhase,
          chevronPulsePhase: chevronPulsePhase,
          loopIntensity: loopIntensity,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
