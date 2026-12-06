import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/assets.dart';
import '../../../../core/theme/tour_tokens.dart';
import '../audio/intake_audio_service.dart';
import '../data/intake_state.dart';
import '../widgets/intake_shared_widgets.dart';

enum _BringReasonIcon { puzzle, target, signpost, compass }

class _ReasonOption {
  const _ReasonOption({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final _BringReasonIcon icon;
}

const List<_ReasonOption> _reasonOptions = [
  _ReasonOption(
    id: 'solve_problem',
    label: "I want to find a solution to a problem I'm facing.",
    icon: _BringReasonIcon.puzzle,
  ),
  _ReasonOption(
    id: 'achieve_goal',
    label: 'I want to find ways to achieve a goal.',
    icon: _BringReasonIcon.target,
  ),
  _ReasonOption(
    id: 'feel_stuck',
    label: "I feel stuck and want to understand what's holding me back and how to move forward.",
    icon: _BringReasonIcon.signpost,
  ),
  _ReasonOption(
    id: 'exploring',
    label: "I'm just exploring.",
    icon: _BringReasonIcon.compass,
  ),
];

/// Screen 007 — Multi-select onboarding goal screen reached from Screen 006
/// ("Start Exploring"), handing off to Screen 008 ("What would you like to explore?").
class Screen007BringsYou extends ConsumerWidget {
  const Screen007BringsYou({super.key});

  static const Color _brandBlue = Color(0xFF214296);
  static const Color _subtitleSlate = Color(0xFF4F6286);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIds = ref.watch(selectedReasonsProvider);
    final isMuted = ref.watch(intakeMutedProvider);
    final audio = ref.read(intakeAudioProvider)..setMuted(isMuted);
    final canContinue = selectedIds.isNotEmpty;

    return IntakeScaffoldFrame(
      progressFraction: 0.48,
      isMuted: isMuted,
      onToggleMute: () {
        ref.read(intakeMutedProvider.notifier).toggle();
        audio.setMuted(!isMuted);
      },
      onBack: () => context.go('/onboarding/screen-006'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header copy on left + curved-bottom character portrait on right
          SizedBox(
            height: 150,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned(
                  left: 0,
                  top: 8,
                  right: 132,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What brings\nyou to\nConfiCircle?',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          height: 1.12,
                          letterSpacing: -0.4,
                          color: Color(0xFF142447),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Select all that apply.',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: _subtitleSlate,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: -2,
                  top: 0,
                  bottom: 0,
                  width: 144,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        right: 2,
                        top: 2,
                        child: CustomPaint(
                          size: const Size(24, 24),
                          painter: _SparkAccentPainter(),
                        ),
                      ),
                      Positioned.fill(
                        top: 6,
                        child: ClipPath(
                          clipper: _SoftOvalBottomClipper(),
                          child: Image.asset(
                            AppAssets.avatarFemale,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                            cacheWidth: 460,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Selectable reason cards
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  for (var i = 0; i < _reasonOptions.length; i++) ...[
                    IntakeCheckboxCard(
                      label: _reasonOptions[i].label,
                      selected: selectedIds.contains(_reasonOptions[i].id),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8EFFA),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: CustomPaint(
                            size: const Size(24, 24),
                            painter: _OptionIconPainter(
                              icon: _reasonOptions[i].icon,
                            ),
                          ),
                        ),
                      ),
                      onTap: () {
                        final id = _reasonOptions[i].id;
                        final wasSelected = selectedIds.contains(id);
                        ref.read(selectedReasonsProvider.notifier).toggle(id);
                        if (wasSelected) {
                          audio.playCheckboxDeselect();
                        } else {
                          audio.playCheckboxSelect();
                        }
                      },
                    ),
                    if (i < _reasonOptions.length - 1)
                      const SizedBox(height: 11),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          const Row(
            children: [
              SizedBox(
                width: 19,
                height: 19,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _brandBlue,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      'i',
                      style: TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: TourColors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'You can change this later.',
                style: TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  color: _subtitleSlate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          IntakePrimaryButton(
            label: 'Next',
            enabled: canContinue,
            onPressed: () => context.go('/onboarding/screen-008'),
          ),
        ],
      ),
    );
  }
}

class _SparkAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF214296)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.15, size.height * 0.45),
      Offset(size.width * 0.35, size.height * 0.05),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.36, size.height * 0.62),
      Offset(size.width * 0.78, size.height * 0.30),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.44, size.height * 0.85),
      Offset(size.width * 0.94, size.height * 0.82),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SoftOvalBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.84)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.06,
        0,
        size.height * 0.84,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldDelegate) => false;
}

class _OptionIconPainter extends CustomPainter {
  _OptionIconPainter({required this.icon});

  final _BringReasonIcon icon;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF273E6D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillSoft = Paint()
      ..color = const Color(0xFFD0DEF4)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    switch (icon) {
      case _BringReasonIcon.puzzle:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.32, h * 0.32),
            const Radius.circular(2),
          ),
          fillSoft,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.52, h * 0.52, w * 0.32, h * 0.32),
            const Radius.circular(2),
          ),
          fillSoft,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.68),
            const Radius.circular(3),
          ),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.50, h * 0.16),
          Offset(w * 0.50, h * 0.84),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.16, h * 0.50),
          Offset(w * 0.84, h * 0.50),
          stroke,
        );
        canvas.drawCircle(Offset(w * 0.65, h * 0.50), 2.5, fillSoft);
        canvas.drawCircle(Offset(w * 0.65, h * 0.50), 2.5, stroke);

      case _BringReasonIcon.target:
        final c = Offset(w * 0.46, h * 0.54);
        canvas.drawCircle(c, w * 0.34, fillSoft);
        canvas.drawCircle(c, w * 0.34, stroke);
        canvas.drawCircle(c, w * 0.21, stroke);
        canvas.drawCircle(
          c,
          w * 0.08,
          Paint()..color = const Color(0xFF273E6D),
        );
        canvas.drawLine(c, Offset(w * 0.88, h * 0.14), stroke);
        canvas.drawLine(
          Offset(w * 0.78, h * 0.12),
          Offset(w * 0.88, h * 0.14),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.88, h * 0.14),
          Offset(w * 0.90, h * 0.24),
          stroke,
        );

      case _BringReasonIcon.signpost:
        canvas.drawLine(
          Offset(w * 0.50, h * 0.16),
          Offset(w * 0.50, h * 0.88),
          stroke,
        );
        canvas.drawLine(
          Offset(w * 0.34, h * 0.88),
          Offset(w * 0.66, h * 0.88),
          stroke,
        );
        final topSign = Path()
          ..moveTo(w * 0.22, h * 0.26)
          ..lineTo(w * 0.74, h * 0.26)
          ..lineTo(w * 0.84, h * 0.35)
          ..lineTo(w * 0.74, h * 0.44)
          ..lineTo(w * 0.22, h * 0.44)
          ..close();
        canvas.drawPath(topSign, fillSoft);
        canvas.drawPath(topSign, stroke);

        final bottomSign = Path()
          ..moveTo(w * 0.78, h * 0.52)
          ..lineTo(w * 0.26, h * 0.52)
          ..lineTo(w * 0.16, h * 0.61)
          ..lineTo(w * 0.26, h * 0.70)
          ..lineTo(w * 0.78, h * 0.70)
          ..close();
        canvas.drawPath(bottomSign, fillSoft);
        canvas.drawPath(bottomSign, stroke);

      case _BringReasonIcon.compass:
        final c = Offset(w * 0.5, h * 0.5);
        canvas.drawCircle(c, w * 0.38, fillSoft);
        canvas.drawCircle(c, w * 0.38, stroke);
        final ne =
            c +
            Offset(math.cos(-math.pi / 4) * 5.2, math.sin(-math.pi / 4) * 5.2);
        final sw =
            c +
            Offset(
              math.cos(3 * math.pi / 4) * 5.2,
              math.sin(3 * math.pi / 4) * 5.2,
            );
        final side1 =
            c +
            Offset(math.cos(math.pi / 4) * 2.1, math.sin(math.pi / 4) * 2.1);
        final side2 =
            c +
            Offset(
              math.cos(-3 * math.pi / 4) * 2.1,
              math.sin(-3 * math.pi / 4) * 2.1,
            );
        final needle = Path()
          ..moveTo(ne.dx, ne.dy)
          ..lineTo(side1.dx, side1.dy)
          ..lineTo(sw.dx, sw.dy)
          ..lineTo(side2.dx, side2.dy)
          ..close();
        canvas.drawPath(needle, Paint()..color = const Color(0xFF273E6D));
    }
  }

  @override
  bool shouldRepaint(covariant _OptionIconPainter oldDelegate) =>
      oldDelegate.icon != icon;
}
