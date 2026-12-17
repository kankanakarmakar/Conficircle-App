import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tour_tokens.dart';
import '../audio/explore_audio_service.dart';
import '../data/walkthrough_content.dart';

/// Imperative controller allowing parent sub-screens (Screens 017, 018, 032–036)
/// to immediately stop active media playback and audio when navigating away.
class MediaHandlerController {
  VoidCallback? _stopCallback;

  void _attach(VoidCallback onStop) {
    _stopCallback = onStop;
  }

  void _detach() {
    _stopCallback = null;
  }

  void stopPlaybackAndAudio() {
    _stopCallback?.call();
  }
}

/// Common Media Handler shared across Screen 017 (Tool), Screen 018
/// (One Small Step), and Screens 032–036 (Article, Quote, Do You Know?,
/// Practical Advice, Story). Renders media controls based purely on
/// [mediaType] and exposes configured [fileUrl] links.
class CommonMediaHandler extends ConsumerStatefulWidget {
  const CommonMediaHandler({
    super.key,
    required this.mediaType,
    required this.title,
    this.accentColor = AppColors.lightBlue,
    this.durationSeconds = 32,
    this.captionCues = const [],
    this.thumbnailOverlay,
    this.fileUrl,
    this.fileLabel,
    this.autoPlay = false,
    this.controller,
  });

  final ResourceMediaType mediaType;
  final String title;
  final Color accentColor;
  final int durationSeconds;
  final List<String> captionCues;
  final String? thumbnailOverlay;
  final String? fileUrl;
  final String? fileLabel;
  final bool autoPlay;
  final MediaHandlerController? controller;

  @override
  ConsumerState<CommonMediaHandler> createState() => _CommonMediaHandlerState();
}

class _CommonMediaHandlerState extends ConsumerState<CommonMediaHandler>
    with SingleTickerProviderStateMixin {
  late final AnimationController _visualController;
  Timer? _ticker;
  Timer? _loadingTimer;

  bool _isLoadingMedia = false;
  bool _isPlaying = false;
  bool _mediaMuted = false;
  double _elapsedSec = 0.0;
  int _lastCueIdx = -1;

  @override
  void initState() {
    super.initState();
    _visualController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    widget.controller?._attach(stopAll);
    _initializeMedia();
  }

  void _initializeMedia() {
    if (widget.mediaType == ResourceMediaType.video ||
        widget.mediaType == ResourceMediaType.audio) {
      _isLoadingMedia = true;
      _loadingTimer = Timer(const Duration(milliseconds: 140), () {
        if (!mounted) return;
        setState(() => _isLoadingMedia = false);
        if (widget.autoPlay) {
          _startPlayback();
        }
      });
    }
  }

  void _startPlayback() {
    final maxSec = math.max(1, widget.durationSeconds).toDouble();
    if (_elapsedSec >= maxSec - 0.15) {
      _elapsedSec = 0.0;
      _lastCueIdx = -1;
    }
    _isPlaying = true;
    _visualController.repeat();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || !_isPlaying) return;
      setState(() {
        _elapsedSec += 0.1;
        if (_elapsedSec >= maxSec) {
          _elapsedSec = maxSec;
          _isPlaying = false;
          _visualController.stop();
          _ticker?.cancel();
          _stopAudio();
        }
      });

      if (_isPlaying && !_mediaMuted) {
        final cueCount = math.max(1, widget.captionCues.length);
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

  void _togglePlayPause() {
    setState(() {
      if (_isPlaying) {
        _isPlaying = false;
        _ticker?.cancel();
        _visualController.stop();
        _stopAudio();
      } else {
        _startPlayback();
      }
    });
  }

  void stopAll() {
    _loadingTimer?.cancel();
    _ticker?.cancel();
    _isPlaying = false;
    _visualController.stop();
    _stopAudio();
  }

  void _stopAudio() {
    try {
      ref.read(exploreAudioProvider).stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    widget.controller?._detach();
    _loadingTimer?.cancel();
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

  Future<void> _openConfiguredFileOrLink() async {
    final url = widget.fileUrl;
    if (url == null || url.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Resource link ready & copied: $url'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasFileLink = widget.fileUrl != null && widget.fileUrl!.isNotEmpty;
    if (widget.mediaType == ResourceMediaType.none && !hasFileLink) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.mediaType == ResourceMediaType.video) _buildVideoStage(),
        if (widget.mediaType == ResourceMediaType.audio) _buildAudioPlayer(),
        if (widget.mediaType == ResourceMediaType.image) _buildImagePreview(),
        if (hasFileLink) ...[
          if (widget.mediaType != ResourceMediaType.none &&
              widget.mediaType != ResourceMediaType.documentLink)
            const SizedBox(height: 10),
          _buildDocumentLinkCard(),
        ],
      ],
    );
  }

  Widget _buildVideoStage() {
    final maxSec = math.max(1, widget.durationSeconds).toDouble();
    final progress = (_elapsedSec / maxSec).clamp(0.0, 1.0);
    final cueCount = math.max(1, widget.captionCues.length);
    final cueIdx = (progress * cueCount).floor().clamp(0, cueCount - 1);

    return AspectRatio(
      aspectRatio: 16 / 10,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: _visualController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _MediaWaveStagePainter(
                    phase: _visualController.value,
                    accent: widget.accentColor,
                    isPlaying: _isPlaying,
                  ),
                );
              },
            ),
            if (_isLoadingMedia)
              Container(
                color: AppColors.darkBlue.withValues(alpha: 0.45),
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.white,
                  ),
                ),
              )
            else ...[
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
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
                            size: 13,
                            color: AppColors.white,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'VIDEO',
                            style: TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.thumbnailOverlay != null &&
                        widget.thumbnailOverlay!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            widget.thumbnailOverlay!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        setState(() => _mediaMuted = !_mediaMuted);
                        if (_mediaMuted) _stopAudio();
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _mediaMuted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          size: 16,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: InkWell(
                  onTap: _togglePlayPause,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.24),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 32,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.captionCues.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCC0D1834),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          widget.captionCues[cueIdx],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 11.8,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        InkWell(
                          onTap: _togglePlayPause,
                          child: Icon(
                            _isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_filled_rounded,
                            size: 24,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatSeconds(_elapsedSec),
                          style: const TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 5,
                              ),
                              overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 10,
                              ),
                              activeTrackColor: AppColors.coralRed,
                              inactiveTrackColor: AppColors.white.withValues(
                                alpha: 0.3,
                              ),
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
                            fontSize: 11,
                            color: AppColors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAudioPlayer() {
    final maxSec = math.max(1, widget.durationSeconds).toDouble();
    final progress = (_elapsedSec / maxSec).clamp(0.0, 1.0);
    final cueCount = math.max(1, widget.captionCues.length);
    final cueIdx = (progress * cueCount).floor().clamp(0, cueCount - 1);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkBlue, widget.accentColor],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: _isLoadingMedia
          ? const SizedBox(
              height: 54,
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.white,
                  ),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: _togglePlayPause,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: AppColors.darkBlue,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.thumbnailOverlay ?? 'Audio reflection',
                            style: const TextStyle(
                              fontFamily: TourTypography.sansFamily,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                          if (widget.captionCues.isNotEmpty)
                            Text(
                              widget.captionCues[cueIdx],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 11.4,
                                color: AppColors.white.withValues(alpha: 0.85),
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() => _mediaMuted = !_mediaMuted);
                        if (_mediaMuted) _stopAudio();
                      },
                      icon: Icon(
                        _mediaMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        size: 20,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      _formatSeconds(_elapsedSec),
                      style: const TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 11,
                        color: AppColors.white,
                      ),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 5,
                          ),
                          activeTrackColor: AppColors.coralRed,
                          inactiveTrackColor: AppColors.white.withValues(
                            alpha: 0.3,
                          ),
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
                        fontSize: 11,
                        color: AppColors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFE7EFFC),
            widget.accentColor.withValues(alpha: 0.14),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD2E0F5)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.image_outlined,
              size: 26,
              color: widget.accentColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.thumbnailOverlay ?? widget.title,
                  style: const TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 13.8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlackText,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Visual guide preview',
                  style: TextStyle(
                    fontFamily: TourTypography.sansFamily,
                    fontSize: 11.8,
                    color: AppColors.darkGreyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentLinkCard() {
    return InkWell(
      onTap: _openConfiguredFileOrLink,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFCDE0F8)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFE7EFFC),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.description_outlined,
                size: 20,
                color: AppColors.darkBlue,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.fileLabel ?? 'Open configured resource link',
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkBlue,
                    ),
                  ),
                  Text(
                    widget.fileUrl!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 11.2,
                      color: AppColors.darkGreyText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: AppColors.darkBlue,
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaWaveStagePainter extends CustomPainter {
  _MediaWaveStagePainter({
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

    final barPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    const count = 11;
    for (var i = 0; i < count; i++) {
      final t = isPlaying
          ? 0.5 + 0.5 * math.sin((phase + i * 0.11) * math.pi * 2.0)
          : 0.25;
      final bh = 14.0 + 36.0 * t;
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
  bool shouldRepaint(covariant _MediaWaveStagePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.accent != accent ||
      oldDelegate.isPlaying != isPlaying;
}
