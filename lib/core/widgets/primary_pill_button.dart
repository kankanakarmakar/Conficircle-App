import 'package:material_ui/material_ui.dart';

import '../constants/dimensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Reusable pill CTA button strictly using ConfiCircle brand colours:
/// `#15213F` fill, `#FFFFFF` label/chevron, `#F2432C` -> `#4475D7` border & glow.
class PrimaryPillButton extends StatelessWidget {
  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.glowPhase = 0.0,
    this.chevronPulsePhase = 0.0,
    this.loopIntensity = 1.0,
  });

  final String label;
  final VoidCallback onPressed;
  final double glowPhase;
  final double chevronPulsePhase;
  final double loopIntensity;

  @override
  Widget build(BuildContext context) {
    final pulseWave = 0.5 + 0.5 * (1.0 - (2.0 * (glowPhase - 0.5)).abs());
    final glowBoost = 0.72 + 0.28 * pulseWave * loopIntensity;
    final chevronPulse =
        0.5 + 0.5 * (1.0 - (2.0 * (chevronPulsePhase - 0.5)).abs());

    final midStop = (0.50 + 0.12 * (pulseWave - 0.5) * loopIntensity).clamp(
      0.32,
      0.68,
    );

    return Semantics(
      button: true,
      label: label,
      child: Container(
        width: AppDimensions.pillButtonWidth,
        height: AppDimensions.pillButtonHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            AppDimensions.pillButtonHeight / 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.coralRed.withValues(alpha: 0.36 * glowBoost),
              blurRadius: 12,
              offset: const Offset(-6, 3),
            ),
            BoxShadow(
              color: AppColors.lightBlue.withValues(alpha: 0.36 * glowBoost),
              blurRadius: 12,
              offset: const Offset(6, 3),
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: const [AppColors.coralRed, AppColors.lightBlue],
            stops: [0.0, midStop],
          ),
        ),
        padding: const EdgeInsets.all(AppDimensions.pillButtonBorderWidth),
        child: Material(
          color: AppColors.nearBlackText,
          borderRadius: BorderRadius.circular(
            (AppDimensions.pillButtonHeight -
                    AppDimensions.pillButtonBorderWidth * 2) /
                2,
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(
              (AppDimensions.pillButtonHeight -
                      AppDimensions.pillButtonBorderWidth * 2) /
                  2,
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 26, right: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.buttonLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ChevronCircle(pulse: chevronPulse * loopIntensity),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChevronCircle extends StatelessWidget {
  const _ChevronCircle({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    final ringAlpha = 0.14 + 0.14 * pulse;
    final coreScale = 0.92 + 0.14 * pulse;

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white.withValues(alpha: ringAlpha),
      ),
      child: Center(
        child: Transform.scale(
          scale: coreScale,
          child: Icon(
            Icons.chevron_right_rounded,
            size: 19,
            color: AppColors.white.withValues(alpha: 0.88 + 0.12 * pulse),
          ),
        ),
      ),
    );
  }
}
