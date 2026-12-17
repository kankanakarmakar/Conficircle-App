import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../../onboarding/intake/data/intake_state.dart';
import '../audio/explore_audio_service.dart';
import '../data/explore_models.dart';
import '../data/walkthrough_content.dart';
import '../widgets/common_media_handler.dart';
import '../widgets/walkthrough_chrome.dart';

/// Screen 018 — One Small Step Sub-screen opened from Screen 016.
///
/// Displays the resource's title, description, available content, visually
/// emphasized small achievable action, and associated media/controls via the
/// shared [CommonMediaHandler] based on `MediaType`. Omits progress dots,
/// keeps Back & Like visible, stops playback and audio when leaving, and
/// preserves Screen 016 scroll position and step progress.
class Screen018VideoDetail extends ConsumerStatefulWidget {
  const Screen018VideoDetail({
    super.key,
    required this.problemId,
    required this.videoId,
  });

  final String problemId;
  final String videoId;

  @override
  ConsumerState<Screen018VideoDetail> createState() =>
      _Screen018VideoDetailState();
}

class _Screen018VideoDetailState extends ConsumerState<Screen018VideoDetail> {
  final MediaHandlerController _mediaController = MediaHandlerController();
  bool _stepMarked = false;

  static const Color _bgTop = Color(0xFFF1F6FC);
  static const Color _bgBottom = Color(0xFFE7EFFA);

  void _stopPlaybackAndAudio() {
    _mediaController.stopPlaybackAndAudio();
  }

  void _goBack() {
    _stopPlaybackAndAudio();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/onboarding/walkthrough/${widget.problemId}/16');
    }
  }

  @override
  void dispose() {
    _stopPlaybackAndAudio();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final session =
        ref.watch(walkthroughSessionMapProvider)[problem.id] ??
        const WalkthroughSessionState();
    final item = WalkthroughContentCatalog.findResourceItem(
      problem,
      session.selectedGoalId,
      widget.videoId,
    );

    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);

    final smallActionText = (item.highlightText != null &&
            item.highlightText!.trim().isNotEmpty)
        ? item.highlightText!.trim()
        : item.description;

    return PopScope(
      onPopInvokedWithResult: (_, _) => _stopPlaybackAndAudio(),
      child: PhoneViewportShell(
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
                    // Progress dots omitted (`totalDots: 0`); Like stays visible.
                    WalkthroughTopBar(
                      backLabel: 'Back to Practical Tools & You May Like',
                      onBack: _goBack,
                      totalDots: 0,
                      isLiked: isLiked,
                      likeCount: likeCount,
                      showLikeCounter: true,
                      onToggleLike: () => ref
                          .read(likedProblemIdsProvider.notifier)
                          .toggle(problem.id),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ExploreResourceType.oneSmallStep.badgeBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            ExploreResourceType.oneSmallStep.icon,
                            size: 14,
                            color: ExploreResourceType.oneSmallStep.accentColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'ONE SMALL STEP',
                            style: TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color:
                                  ExploreResourceType.oneSmallStep.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      item.title,
                      style: const TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 21.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        letterSpacing: -0.4,
                        color: AppColors.nearBlackText,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 13.6,
                        height: 1.38,
                        color: AppColors.darkGreyText,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Highlighted Small Achievable Action card
                            InkWell(
                              onTap: () {
                                final isMuted = ref.read(intakeMutedProvider);
                                (ref.read(
                                  exploreAudioProvider,
                                )..setMuted(isMuted)).playSelectTick();
                                HapticFeedback.selectionClick();
                                setState(() => _stepMarked = !_stepMarked);
                              },
                              borderRadius: BorderRadius.circular(18),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: _stepMarked
                                      ? const Color(0xFFE3F4EC)
                                      : const Color(0xFFE5F0FE),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: _stepMarked
                                        ? const Color(0xFF77CCA0)
                                        : AppColors.lightBlue
                                            .withValues(alpha: 0.65),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: _stepMarked
                                            ? const Color(0xFF1B7A4B)
                                            : AppColors.darkBlue,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        _stepMarked
                                            ? Icons.check_rounded
                                            : Icons.bolt_rounded,
                                        size: 20,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 11),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _stepMarked
                                                ? 'STEP MARKED READY'
                                                : 'SMALL STEP TO TRY NEXT',
                                            style: TextStyle(
                                              fontFamily:
                                                  TourTypography.sansFamily,
                                              fontSize: 10.2,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.0,
                                              color: _stepMarked
                                                  ? const Color(0xFF1B7A4B)
                                                  : AppColors.darkBlue,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            smallActionText,
                                            style: const TextStyle(
                                              fontFamily:
                                                  TourTypography.sansFamily,
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              height: 1.35,
                                              color: AppColors.nearBlackText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Common Media Handler (Video / Audio / Image / Link / None)
                            if (item.mediaType != ResourceMediaType.none ||
                                (item.fileUrl != null &&
                                    item.fileUrl!.isNotEmpty)) ...[
                              CommonMediaHandler(
                                mediaType: item.mediaType,
                                title: item.title,
                                accentColor: item.accentColor,
                                durationSeconds: item.mediaDurationSeconds,
                                captionCues: item.captionCues,
                                thumbnailOverlay: item.thumbnailOverlay,
                                fileUrl: item.fileUrl,
                                fileLabel: item.fileLabel,
                                autoPlay:
                                    item.mediaType == ResourceMediaType.video,
                                controller: _mediaController,
                              ),
                              const SizedBox(height: 12),
                            ],

                            if (item.content != null &&
                                item.content!.trim().isNotEmpty &&
                                item.mediaType == ResourceMediaType.none)
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFFDCE5F4),
                                  ),
                                ),
                                child: Text(
                                  item.content!,
                                  style: const TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 13.8,
                                    height: 1.44,
                                    color: AppColors.nearBlackText,
                                  ),
                                ),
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
      ),
    );
  }
}
