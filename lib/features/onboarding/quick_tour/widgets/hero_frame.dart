import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tour_tokens.dart';

/// Shared rounded navy hero panel (`radius: 28`, filling ~58% height) with
/// subtle top-right mute/bell toggle and optional subtle "Skip" chip.
class HeroFrame extends StatelessWidget {
  const HeroFrame({
    super.key,
    required this.child,
    required this.isMuted,
    required this.onToggleMute,
    this.onSkip,
    this.entranceProgress = 1.0,
  });

  final Widget child;
  final bool isMuted;
  final VoidCallback onToggleMute;
  final VoidCallback? onSkip;
  final double entranceProgress;

  @override
  Widget build(BuildContext context) {
    final p = entranceProgress.clamp(0.0, 1.0);
    final scale = 0.98 + 0.02 * p;

    return Opacity(
      opacity: p,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [TourColors.heroNavy, TourColors.heroNavyDark],
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              Positioned(
                top: 10,
                right: 12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onSkip != null)
                      _SubtleHeroChip(
                        label: 'Skip',
                        semanticLabel: 'Skip tour',
                        onTap: onSkip!,
                      ),
                    const SizedBox(width: 6),
                    _CircleIconChip(
                      icon: isMuted
                          ? Icons.notifications_off_outlined
                          : Icons.notifications_none_rounded,
                      semanticLabel: isMuted
                          ? 'Unmute tour sounds'
                          : 'Mute tour sounds',
                      onTap: onToggleMute,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubtleHeroChip extends StatelessWidget {
  const _SubtleHeroChip({
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Listener(
        onPointerDown: (_) => onTap(),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: TourColors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: TourColors.white.withValues(alpha: 0.24),
                  ),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: TourColors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleIconChip extends StatelessWidget {
  const _CircleIconChip({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TourColors.white.withValues(alpha: 0.14),
                border: Border.all(
                  color: TourColors.white.withValues(alpha: 0.22),
                ),
              ),
              child: Icon(icon, size: 18, color: TourColors.white),
            ),
          ),
        ),
      ),
    );
  }
}
