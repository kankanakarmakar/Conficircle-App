import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../data/explore_models.dart';

/// Screen 022 — Contribution screen opened from Screen 011's discreet
/// "Have a helpful approach to share?" link, maintaining the same Like state.
class Screen022Contribute extends ConsumerStatefulWidget {
  const Screen022Contribute({super.key, required this.problemId});

  final String problemId;

  @override
  ConsumerState<Screen022Contribute> createState() =>
      _Screen022ContributeState();
}

class _Screen022ContributeState extends ConsumerState<Screen022Contribute> {
  final TextEditingController _controller = TextEditingController();
  bool _submitted = false;

  static const Color _bgTop = Color(0xFFF1F5FB);
  static const Color _bgBottom = Color(0xFFE5ECF7);
  static const Color _brandBlue = Color(0xFF214296);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);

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
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/onboarding/screen-011/${problem.id}');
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
                      const Spacer(),
                      InkWell(
                        onTap: () => ref
                            .read(likedProblemIdsProvider.notifier)
                            .toggle(problem.id),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isLiked
                                ? TourColors.coral.withValues(alpha: 0.12)
                                : TourColors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isLiked
                                  ? TourColors.coral
                                  : const Color(0xFFD7E0F0),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 16,
                                color: isLiked
                                    ? TourColors.coral
                                    : const Color(0xFF566B92),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '$likeCount',
                                style: TextStyle(
                                  fontFamily: TourTypography.sansFamily,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isLiked
                                      ? TourColors.coral
                                      : const Color(0xFF283B63),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'SCREEN 022 · SHARE APPROACH',
                    style: TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: _brandBlue,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Have a helpful approach to share?',
                    style: TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF142447),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    problem.statement,
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 14,
                      color: Color(0xFF4F6286),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLines: 6,
                      onChanged: (_) {
                        if (_submitted) setState(() => _submitted = false);
                      },
                      decoration: InputDecoration(
                        hintText: 'Share a practical tip or small step that worked for you...',
                        filled: true,
                        fillColor: TourColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFDCE5F4),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFFDCE5F4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_submitted)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Thank you! Your approach has been noted locally.',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1F7A49),
                        ),
                      ),
                    ),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TourColors.heroNavy,
                        foregroundColor: TourColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(27),
                        ),
                      ),
                      onPressed: () {
                        setState(() => _submitted = true);
                      },
                      child: const Text(
                        'Submit Approach',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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
