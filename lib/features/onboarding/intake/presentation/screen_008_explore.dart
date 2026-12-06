import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/assets.dart';
import '../../../../core/theme/tour_tokens.dart';
import '../audio/intake_audio_service.dart';
import '../data/intake_state.dart';
import '../widgets/intake_shared_widgets.dart';

/// Screen 008 — Short list of Level 2 interest areas (`Grow in my career`,
/// `Build my confidence`, `Communicate more effectively`, `Become more
/// influential`) asked directly by the ConfiCircle avatar in a conversational
/// speech-bubble header, plus any extra areas applied from Screen 009, an
/// "Explore more options" button, and an active/inactive "Next" CTA.
class Screen008Explore extends ConsumerWidget {
  const Screen008Explore({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIds = ref.watch(selectedInterestsProvider);
    final isMuted = ref.watch(intakeMutedProvider);
    final audio = ref.read(intakeAudioProvider)..setMuted(isMuted);

    // Core 4 items always appear first; any extra areas selected via Screen 009
    // immediately appear below them with their checkboxes checked.
    final visibleItems = [
      ...kLevel2InterestAreas.where((item) => item.isCoreShortList),
      ...kLevel2InterestAreas.where(
        (item) => !item.isCoreShortList && selectedIds.contains(item.id),
      ),
    ];

    final canContinue = selectedIds.isNotEmpty;

    return IntakeScaffoldFrame(
      progressFraction: 0.78,
      isMuted: isMuted,
      onToggleMute: () {
        ref.read(intakeMutedProvider.notifier).toggle();
        audio.setMuted(!isMuted);
      },
      onBack: () => context.go('/onboarding/screen-007'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),

          // Avatar asking the question via a crisp white speech bubble
          const _AvatarPromptHeader(),
          const SizedBox(height: 18),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < visibleItems.length; i++) ...[
                    IntakeCheckboxCard(
                      label: visibleItems[i].title,
                      tag: visibleItems[i].isCoreShortList
                          ? null
                          : visibleItems[i].category,
                      selected: selectedIds.contains(visibleItems[i].id),
                      onTap: () {
                        final id = visibleItems[i].id;
                        final wasSelected = selectedIds.contains(id);
                        ref.read(selectedInterestsProvider.notifier).toggle(id);
                        if (wasSelected) {
                          audio.playCheckboxDeselect();
                        } else {
                          audio.playCheckboxSelect();
                        }
                      },
                    ),
                    const SizedBox(height: 11),
                  ],
                  const SizedBox(height: 2),
                  _ExploreMoreButton(
                    extraSelectedCount: kLevel2InterestAreas
                        .where(
                          (item) =>
                              !item.isCoreShortList &&
                              selectedIds.contains(item.id),
                        )
                        .length,
                    onPressed: () => context.push('/onboarding/screen-009'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          IntakePrimaryButton(
            label: 'Next',
            enabled: canContinue,
            onPressed: () => context.go('/onboarding/screen-010'),
          ),
        ],
      ),
    );
  }
}

class _AvatarPromptHeader extends StatelessWidget {
  const _AvatarPromptHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Full transparent ConfiCircle character portrait (no circle crop)
        SizedBox(
          width: 104,
          height: 116,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 4,
                child: CustomPaint(
                  size: const Size(20, 20),
                  painter: _LeftAccentRaysPainter(),
                ),
              ),
              Positioned.fill(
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

        // Left-pointing speech tail + crisp question bubble
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Transform.translate(
                offset: const Offset(1.5, -4),
                child: CustomPaint(
                  size: const Size(11, 16),
                  painter: _SpeechLeftTailPainter(),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
                  decoration: BoxDecoration(
                    color: TourColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE0E8F6)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF142447).withValues(alpha: 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'What would you\nlike to explore?',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          letterSpacing: -0.3,
                          color: Color(0xFF142447),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Choose one or more interest areas to personalize your experience.',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 12.8,
                          fontWeight: FontWeight.w400,
                          height: 1.35,
                          color: Color(0xFF4F6286),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SoftOvalBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.05,
        0,
        size.height * 0.86,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldDelegate) => false;
}

class _SpeechLeftTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(0, size.height * 0.50)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = TourColors.white);

    final border = Paint()
      ..color = const Color(0xFFE0E8F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(0, size.height * 0.5),
      border,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height),
      border,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LeftAccentRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF214296)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.15),
      Offset(size.width * 0.56, 0),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.42, size.height * 0.42),
      Offset(size.width * 0.08, size.height * 0.20),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.34, size.height * 0.76),
      Offset(0, size.height * 0.78),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ExploreMoreButton extends StatelessWidget {
  const _ExploreMoreButton({
    required this.extraSelectedCount,
    required this.onPressed,
  });

  final int extraSelectedCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const brandBlue = Color(0xFF214296);

    return Semantics(
      button: true,
      label: 'Explore more options',
      child: Material(
        color: TourColors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFC5D3EC), width: 1.3),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE4ECFA),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    size: 19,
                    color: brandBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    extraSelectedCount > 0
                        ? 'Explore more options ($extraSelectedCount added)'
                        : 'Explore more options',
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: brandBlue,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: brandBlue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
