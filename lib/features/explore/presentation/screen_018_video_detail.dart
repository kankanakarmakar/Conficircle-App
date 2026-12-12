import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../audio/explore_audio_service.dart';
import '../data/explore_models.dart';
import '../data/walkthrough_content.dart';
import '../widgets/walkthrough_chrome.dart';

/// Screen 018 — Curated YouTube Short video player sub-screen opened from
/// Screen 016.
///
/// Omits walkthrough progress dots per spec, keeps the problem's Like icon
/// visible and synced, provides play/pause/scrubbing/audio controls, and stops
/// playback and audio immediately when the user leaves.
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

class _Screen018VideoDetailState extends ConsumerState<Screen018VideoDetail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _visualController;
  Timer? _ticker;

  double _elapsedSec = 0.0;
  bool _isPlaying = true;
  bool _videoAudioMuted = false;
  int _lastCueIdx = -1;

  static const Color _bgTop = Color(0xFFF1F6FC);
  static const Color _bgBottom = Color(0xFFE7EFFA);

  @override
  void initState() {
    super.initState();
    _visualController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _startTicker();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || !_isPlaying) return;
      final problem = ProblemCatalog.findById(widget.problemId);
      final session =
          ref.read(walkthroughSessionMapProvider)[problem.id] ??
          const WalkthroughSessionState();
      final video = WalkthroughContentCatalog.findVideo(
        problem,
        session.selectedGoalId,
        widget.videoId,
      );
      final maxSec = video.durationSeconds.toDouble();

      setState(() {
        _elapsedSec += 0.1;
        if (_elapsedSec >= maxSec) {
          _elapsedSec = maxSec;
          _isPlaying = false;
          _visualController.stop();
          _stopAudio();
        }
      });

      if (_isPlaying && !_videoAudioMuted) {
        final cueCount = math.max(1, video.captionCues.length);
        final cueIdx = ((_elapsedSec / maxSec) * cueCount).floor().clamp(
          0,
          cueCount - 1,
        );
        if (cueIdx != _lastCueIdx) {
          _lastCueIdx = cueIdx;
          ref.read(exploreAudioProvider)
            ..setMuted(false)
            ..playVideoPulse();
        }
      }
    });
  }

  void _stopPlaybackAndAudio() {
    _isPlaying = false;
    _ticker?.cancel();
    _visualController.stop();
    _stopAudio();
  }

  void _stopAudio() {
    try {
      ref.read(exploreAudioProvider).stop();
    } catch (_) {}
  }

  void _togglePlayPause(double maxSec) {
    setState(() {
      if (_isPlaying) {
        _isPlaying = false;
        _visualController.stop();
        _stopAudio();
      } else {
        if (_elapsedSec >= maxSec - 0.15) {
          _elapsedSec = 0.0;
          _lastCueIdx = -1;
        }
        _isPlaying = true;
        _visualController.repeat();
      }
    });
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
    _ticker?.cancel();
    _visualController.dispose();
    _stopAudio();
    super.dispose();
  }

  String _formatSeconds(double sec) {
    final s = sec.round().clamp(0, 599);
    final mins = s ~/ 60;
    final rem = (s % 60).toString().padLeft(2, '0');
    return '$mins:$rem';
  }

  @override
  Widget build(BuildContext context) {
    final problem = ProblemCatalog.findById(widget.problemId);
    final session =
        ref.watch(walkthroughSessionMapProvider)[problem.id] ??
        const WalkthroughSessionState();
    final video = WalkthroughContentCatalog.findVideo(
      problem,
      session.selectedGoalId,
      widget.videoId,
    );

    final maxSec = video.durationSeconds.toDouble();
    final progress = (_elapsedSec / maxSec).clamp(0.0, 1.0);
    final cueCount = math.max(1, video.captionCues.length);
    final cueIdx = (progress * cueCount).floor().clamp(0, cueCount - 1);

    final likedIds = ref.watch(likedProblemIdsProvider);
    final isLiked = likedIds.contains(problem.id);
    final likeCount = problem.baseLikes + (isLiked ? 1 : 0);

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
                    // Progress dots omitted (`totalDots: 0`), Like badge visible & synced.
                    WalkthroughTopBar(
                      backLabel: 'Back to Tools & Videos',
                      onBack: _goBack,
                      totalDots: 0,
                      isLiked: isLiked,
                      likeCount: likeCount,
                      showLikeCounter: true,
                      onToggleLike: () => ref
                          .read(likedProblemIdsProvider.notifier)
                          .toggle(problem.id),
                    ),
                    const SizedBox(height: 10),

                    // Curated Short player stage
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.nearBlackText,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.nearBlackText.withValues(
                                alpha: 0.18,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Animated Short visual stage
                            AnimatedBuilder(
                              animation: _visualController,
                              builder: (context, _) => CustomPaint(
                                painter: _ShortStagePainter(
                                  phase: _visualController.value,
                                  accent: video.accentColor,
                                  isPlaying: _isPlaying,
                                ),
                              ),
                            ),

                            // Top badge overlay
                            Positioned(
                              top: 14,
                              left: 14,
                              right: 14,
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.coralRed,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.play_arrow_rounded,
                                          size: 14,
                                          color: AppColors.white,
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'SHORTS',
                                          style: TextStyle(
                                            fontFamily:
                                                TourTypography.sansFamily,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.8,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Semantics(
                                    button: true,
                                    label: _videoAudioMuted
                                        ? 'Unmute video audio'
                                        : 'Mute video audio',
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {
                                          _videoAudioMuted = !_videoAudioMuted;
                                        });
                                        if (_videoAudioMuted) _stopAudio();
                                      },
                                      borderRadius: BorderRadius.circular(18),
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: AppColors.white.withValues(
                                            alpha: 0.16,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          _videoAudioMuted
                                              ? Icons.volume_off_rounded
                                              : Icons.volume_up_rounded,
                                          size: 18,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Tap-to-play/pause center button
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (video.thumbnailOverlay != null &&
                                      video.thumbnailOverlay!.isNotEmpty) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white.withValues(
                                          alpha: 0.16,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.white.withValues(
                                            alpha: 0.35,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        video.thumbnailOverlay!,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                  ],
                                  Semantics(
                                    button: true,
                                    label: _isPlaying
                                        ? 'Pause video'
                                        : 'Play video',
                                    child: GestureDetector(
                                      onTap: () => _togglePlayPause(maxSec),
                                      child: Container(
                                        width: 68,
                                        height: 68,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _isPlaying
                                              ? AppColors.white
                                              : AppColors.nearBlackText,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Bottom synced captions + playback scrubber bar
                            Positioned(
                              left: 14,
                              right: 14,
                              bottom: 14,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.nearBlackText.withValues(
                                        alpha: 0.78,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.white.withValues(
                                          alpha: 0.18,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      video.captionCues[cueIdx],
                                      style: const TextStyle(
                                        fontFamily: TourTypography.sansFamily,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        height: 1.35,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () => _togglePlayPause(maxSec),
                                        child: Icon(
                                          _isPlaying
                                              ? Icons
                                                    .pause_circle_filled_rounded
                                              : Icons
                                                    .play_circle_filled_rounded,
                                          size: 28,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _formatSeconds(_elapsedSec),
                                        style: const TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      Expanded(
                                        child: SliderTheme(
                                          data: SliderTheme.of(context).copyWith(
                                            trackHeight: 3.5,
                                            thumbShape:
                                                const RoundSliderThumbShape(
                                                  enabledThumbRadius: 6,
                                                ),
                                            overlayShape:
                                                const RoundSliderOverlayShape(
                                                  overlayRadius: 12,
                                                ),
                                            activeTrackColor:
                                                AppColors.coralRed,
                                            inactiveTrackColor: AppColors.white
                                                .withValues(alpha: 0.28),
                                            thumbColor: AppColors.white,
                                          ),
                                          child: Slider(
                                            value: progress,
                                            onChanged: (v) {
                                              setState(() {
                                                _elapsedSec = v * maxSec;
                                                _lastCueIdx = -1;
                                              });
                                            },
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatSeconds(maxSec),
                                        style: TextStyle(
                                          fontFamily: TourTypography.sansFamily,
                                          fontSize: 11.5,
                                          color: AppColors.white.withValues(
                                            alpha: 0.78,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      video.title,
                      style: const TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.nearBlackText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${video.creator} · ${video.helpsWith}',
                      style: const TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 13,
                        height: 1.38,
                        color: AppColors.darkGreyText,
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

class _ShortStagePainter extends CustomPainter {
  _ShortStagePainter({
    required this.phase,
    required this.accent,
    required this.isPlaying,
  });

  final double phase;
  final Color accent;
  final bool isPlaying;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final grad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.darkBlue,
        accent.withValues(alpha: 0.85),
        AppColors.nearBlackText,
      ],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..shader = grad.createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Subtle animated audio/motion wave bars at lower center behind caption
    final barPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    const count = 11;
    for (var i = 0; i < count; i++) {
      final t = isPlaying
          ? 0.5 + 0.5 * math.sin((phase + i * 0.11) * math.pi * 2.0)
          : 0.25;
      final bh = 18.0 + 44.0 * t;
      final bx = w * 0.15 + i * (w * 0.70 / (count - 1));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(bx, h * 0.48), width: 7, height: bh),
          const Radius.circular(4),
        ),
        barPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ShortStagePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.accent != accent ||
      oldDelegate.isPlaying != isPlaying;
}
