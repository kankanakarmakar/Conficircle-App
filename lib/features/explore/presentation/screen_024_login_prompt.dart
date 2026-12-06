import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../data/explore_models.dart';

/// Screen 024 — Ask to Login prompt reached when a logged-out user scrolls past
/// 20 tiles on Screen 010 or taps a 3rd tile after 2 tiles have turned grey.
class Screen024LoginPrompt extends ConsumerWidget {
  const Screen024LoginPrompt({super.key});

  static const Color _bgTop = Color(0xFFF1F5FB);
  static const Color _bgBottom = Color(0xFFE5ECF7);
  static const Color _brandBlue = Color(0xFF214296);

  void _completeLogin(BuildContext context, WidgetRef ref) {
    ref.read(isLoggedInProvider.notifier).logIn();
    ref.read(exploreCatalogCountProvider.notifier).ensureLoggedInBuffer();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/onboarding/screen-010');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PhoneViewportShell(
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgTop, _bgBottom],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    button: true,
                    label: 'Back',
                    child: InkWell(
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/onboarding/screen-010');
                        }
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 24,
                            color: _brandBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Avatar standing neatly beside & above the floating login card
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        right: 12,
                        top: -112,
                        width: 128,
                        height: 120,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: 0,
                              top: 12,
                              child: CustomPaint(
                                size: const Size(22, 22),
                                painter: _LoginRaysPainter(),
                              ),
                            ),
                            Positioned.fill(
                              child: Image.asset(
                                AppAssets.avatarFemale,
                                fit: BoxFit.contain,
                                alignment: Alignment.bottomCenter,
                                cacheWidth: 460,
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(22, 46, 22, 24),
                        decoration: BoxDecoration(
                          color: TourColors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF142447)
                                  .withValues(alpha: 0.11),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Log in to keep exploring',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: Color(0xFF142447),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Create a free account to unlock more problems and save your progress.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 14.5,
                                height: 1.42,
                                color: Color(0xFF4F6286),
                              ),
                            ),
                            const SizedBox(height: 22),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF152447),
                                  foregroundColor: TourColors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                onPressed: () => _completeLogin(context, ref),
                                child: const Text(
                                  'Log in',
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF142447),
                                  side: const BorderSide(
                                    color: Color(0xFF1F3878),
                                    width: 1.4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                                onPressed: () => _completeLogin(context, ref),
                                child: const Text(
                                  'Create account',
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: -32,
                        left: 42,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: TourColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF214296),
                              width: 2.6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF142447)
                                    .withValues(alpha: 0.14),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.lock_rounded,
                            size: 30,
                            color: Color(0xFF214296),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF214296)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.18),
      Offset(size.width * 0.54, 0),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.44, size.height * 0.44),
      Offset(size.width * 0.10, size.height * 0.24),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.34, size.height * 0.78),
      Offset(0, size.height * 0.80),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
