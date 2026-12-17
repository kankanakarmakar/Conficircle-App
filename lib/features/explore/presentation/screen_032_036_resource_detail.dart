import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../data/explore_models.dart';
import '../data/walkthrough_content.dart';
import '../widgets/common_media_handler.dart';
import '../widgets/walkthrough_chrome.dart';

/// Detail sub-screens for "You May Like" resource types:
/// - `Screen032` -> Article
/// - `Screen033` -> Quote
/// - `Screen034` -> Do You Know?
/// - `Screen035` -> Practical Advice
/// - `Screen036` -> Story
///
/// Omits progress dots, keeps Back (restoring Screen 016 scroll position) and
/// the problem's Like counter, renders media via [CommonMediaHandler], and
/// stops playback and audio immediately when leaving.
class ScreenResourceDetail extends ConsumerStatefulWidget {
  const ScreenResourceDetail({
    super.key,
    required this.problemId,
    required this.resourceId,
    required this.expectedType,
  });

  final String problemId;
  final String resourceId;
  final ExploreResourceType expectedType;

  @override
  ConsumerState<ScreenResourceDetail> createState() =>
      _ScreenResourceDetailState();
}

class _ScreenResourceDetailState extends ConsumerState<ScreenResourceDetail> {
  final MediaHandlerController _mediaController = MediaHandlerController();

  static const Color _bgTop = Color(0xFFF1F6FC);
  static const Color _bgBottom = Color(0xFFE7EFFA);

  void _stopAllMedia() {
    _mediaController.stopPlaybackAndAudio();
  }

  void _goBack() {
    _stopAllMedia();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/onboarding/walkthrough/${widget.problemId}/16');
    }
  }

  @override
  void dispose() {
    _stopAllMedia();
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
      widget.resourceId,
    );
    final effectiveType = widget.expectedType;

    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);

    return PopScope(
      onPopInvokedWithResult: (_, _) => _stopAllMedia(),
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
                        color: effectiveType.badgeBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            effectiveType.icon,
                            size: 14,
                            color: effectiveType.accentColor,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            effectiveType.displayLabel.toUpperCase(),
                            style: TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color: effectiveType.accentColor,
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
                        fontSize: 22,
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
                        fontSize: 13.8,
                        height: 1.4,
                        color: AppColors.darkGreyText,
                      ),
                    ),
                    const SizedBox(height: 14),

                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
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
                                controller: _mediaController,
                              ),
                              const SizedBox(height: 14),
                            ],

                            _buildBodyByType(effectiveType, item),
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

  Widget _buildBodyByType(
    ExploreResourceType type,
    ExploreResourceItem item,
  ) {
    final body = item.content?.trim() ?? '';
    final highlight = item.highlightText?.trim() ?? '';

    switch (type) {
      case ExploreResourceType.quote:
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF173883), Color(0xFF2B52A8)],
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkBlue.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.format_quote_rounded,
                size: 34,
                color: TourColors.sparkleGold,
              ),
              const SizedBox(height: 8),
              Text(
                body.isNotEmpty ? body : item.description,
                style: const TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 17.5,
                  fontWeight: FontWeight.w600,
                  height: 1.44,
                  color: AppColors.white,
                ),
              ),
              if (highlight.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  '— $highlight',
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ],
          ),
        );

      case ExploreResourceType.doYouKnow:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE1F5EE),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF9AD9C2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.lightbulb_rounded,
                        size: 18,
                        color: Color(0xFF0E7C66),
                      ),
                      SizedBox(width: 7),
                      Text(
                        'KEY INSIGHT',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 10.8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: Color(0xFF0E7C66),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    highlight.isNotEmpty ? highlight : item.description,
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 15.2,
                      fontWeight: FontWeight.w700,
                      height: 1.36,
                      color: Color(0xFF103E34),
                    ),
                  ),
                ],
              ),
            ),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 12),
              _whiteReadingCard(title: 'Why this matters', body: body),
            ],
          ],
        );

      case ExploreResourceType.practicalAdvice:
        final lines = body
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (highlight.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECE8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF5B6AA)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.tips_and_updates_rounded,
                      size: 18,
                      color: AppColors.coralRed,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        highlight,
                        style: const TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 13.6,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: AppColors.nearBlackText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (lines.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFDCE5F4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PRACTICAL POINTERS',
                      style: TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < lines.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      Text(
                        lines[i],
                        style: const TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 14,
                          height: 1.4,
                          color: AppColors.nearBlackText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );

      case ExploreResourceType.story:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _whiteReadingCard(
              title: 'Real-world story',
              body: body.isNotEmpty ? body : item.description,
            ),
            if (highlight.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBEFE4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAC7A5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WHAT SHIFTED',
                      style: TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: Color(0xFF9C4D14),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      highlight,
                      style: const TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 13.6,
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                        color: AppColors.nearBlackText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );

      case ExploreResourceType.article:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (highlight.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F2FB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC5DCF6)),
                ),
                child: Text(
                  highlight,
                  style: const TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.38,
                    color: AppColors.darkBlue,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            _whiteReadingCard(
              title: 'Full read',
              body: body.isNotEmpty ? body : item.description,
            ),
          ],
        );
    }
  }

  Widget _whiteReadingCard({required String title, required String body}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE5F4)),
        boxShadow: [
          BoxShadow(
            color: AppColors.nearBlackText.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontFamily: TourTypography.sansFamily,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: AppColors.darkBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontFamily: TourTypography.sansFamily,
              fontSize: 14.2,
              height: 1.48,
              color: AppColors.nearBlackText,
            ),
          ),
        ],
      ),
    );
  }
}
