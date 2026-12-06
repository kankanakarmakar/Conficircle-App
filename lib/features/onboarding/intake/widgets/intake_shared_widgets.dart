import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tour_tokens.dart';
import '../../../../core/widgets/phone_viewport_shell.dart';

/// Shared cool slate-blue scaffold frame for onboarding intake screens
/// (`Screen007`, `Screen008`, `Screen009`, `Screen010`).
class IntakeScaffoldFrame extends StatelessWidget {
  const IntakeScaffoldFrame({
    super.key,
    required this.progressFraction,
    required this.onBack,
    required this.child,
    this.isMuted = false,
    this.onToggleMute,
  });

  final double progressFraction;
  final VoidCallback? onBack;
  final Widget child;
  final bool isMuted;
  final VoidCallback? onToggleMute;

  static const Color bgTop = Color(0xFFF1F5FB);
  static const Color bgBottom = Color(0xFFE5ECF7);
  static const Color brandBlue = Color(0xFF214296);

  @override
  Widget build(BuildContext context) {
    return PhoneViewportShell(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bgTop, bgBottom],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (onBack != null)
                        Semantics(
                          button: true,
                          label: 'Back',
                          child: InkWell(
                            onTap: onBack,
                            borderRadius: BorderRadius.circular(22),
                            child: const SizedBox(
                              width: 40,
                              height: 40,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 24,
                                  color: brandBlue,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 40),
                      const SizedBox(width: 6),
                      Container(
                        width: 68,
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: AnimatedFractionallySizedBox(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            widthFactor: progressFraction.clamp(0.08, 1.0),
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: brandBlue,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCBD5E6),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const Spacer(),
                      if (onToggleMute != null)
                        Semantics(
                          button: true,
                          label: isMuted
                              ? 'Unmute sound effects'
                              : 'Mute sound effects',
                          child: InkWell(
                            onTap: onToggleMute,
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: TourColors.white.withValues(alpha: 0.72),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFD6E0F0),
                                ),
                              ),
                              child: Icon(
                                isMuted
                                    ? Icons.volume_off_rounded
                                    : Icons.volume_up_rounded,
                                size: 17,
                                color: brandBlue,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable multi-select card with trailing square checkbox matching Screen 007.
class IntakeCheckboxCard extends StatelessWidget {
  const IntakeCheckboxCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.tag,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    const activeBlue = Color(0xFF214296);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF6F9FF) : TourColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? activeBlue : const Color(0xFFE3EAF5),
            width: selected ? 1.6 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF142447).withValues(alpha: 0.055),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 14)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            height: 1.32,
                            color: Color(0xFF15213F),
                          ),
                        ),
                        if (tag != null) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFDDE7FA)
                                  : const Color(0xFFEEF2F8),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tag!,
                              style: TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: selected
                                    ? activeBlue
                                    : const Color(0xFF5D6E8F),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: selected ? activeBlue : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: selected ? activeBlue : const Color(0xFF9BA8BE),
                        width: 1.6,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: TourColors.white,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary bottom CTA pill (`Next`, `Apply selections`) that stays muted while
/// inactive, briefly brightens when `enabled` transitions from `false` to `true`,
/// and returns cleanly to its inactive slate style when deselected to `false`.
class IntakePrimaryButton extends StatefulWidget {
  const IntakePrimaryButton({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  State<IntakePrimaryButton> createState() => _IntakePrimaryButtonState();
}

class _IntakePrimaryButtonState extends State<IntakePrimaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _brightenController;

  static const Color _mutedBlueGrey = Color(0xFF8C9AB0);
  static const Color _brightNavy = Color(0xFF3461D1);

  @override
  void initState() {
    super.initState();
    _brightenController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void didUpdateWidget(covariant IntakePrimaryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.enabled && widget.enabled) {
      _brightenController.forward(from: 0.0);
    } else if (oldWidget.enabled && !widget.enabled) {
      _brightenController.stop();
      _brightenController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _brightenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.label,
      child: AnimatedBuilder(
        animation: _brightenController,
        builder: (context, _) {
          final t = _brightenController.value;
          // Bell-shaped brief brighten flash peaking at ~30% then settling cleanly.
          final flash = widget.enabled
              ? (t <= 0.30 ? t / 0.30 : (1.0 - t) / 0.70).clamp(0.0, 1.0)
              : 0.0;
          final fillColor = widget.enabled
              ? Color.lerp(TourColors.heroNavy, _brightNavy, flash * 0.88)!
              : _mutedBlueGrey;
          final scale = widget.enabled ? (1.0 + 0.015 * flash) : 1.0;

          return Transform.scale(
            scale: scale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: double.infinity,
              height: 54,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(27),
                boxShadow: widget.enabled
                    ? [
                        BoxShadow(
                          color: Color.lerp(
                            TourColors.heroNavy,
                            _brightNavy,
                            flash,
                          )!.withValues(alpha: 0.24 + 0.28 * flash),
                          blurRadius: 14 + 12 * flash,
                          spreadRadius: flash * 1.5,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(27),
                  onTap: widget.enabled ? widget.onPressed : null,
                  child: Center(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: widget.enabled
                            ? TourColors.white
                            : TourColors.white.withValues(alpha: 0.72),
                      ),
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
