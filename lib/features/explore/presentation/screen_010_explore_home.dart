import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/tour_tokens.dart';
import '../../../core/widgets/phone_viewport_shell.dart';
import '../../onboarding/intake/data/intake_state.dart';
import '../audio/explore_audio_service.dart';
import '../data/explore_models.dart';
import '../widgets/problem_illustration.dart';

/// Screen 010 — Home: What would you like to explore?
///
/// Displays a searchable 2-column grid of Level 4 taxonomy problem tiles with
/// an animated ConfiCircle guide, like counts (read-only), greyed-out completed
/// tiles (which remain tappable), infinite scrolling when logged in, and
/// Screen 024 login gating after 20 scrolled tiles or 2 completed tiles when
/// logged out.
class Screen010ExploreHome extends ConsumerStatefulWidget {
  const Screen010ExploreHome({super.key});

  @override
  ConsumerState<Screen010ExploreHome> createState() =>
      _Screen010ExploreHomeState();
}

class _Screen010ExploreHomeState extends ConsumerState<Screen010ExploreHome>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final AnimationController _guideBobController;
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  bool _triggeredScrollLoginGate = false;
  String? _newlyCompletedHighlightId;

  static const Color _bgTop = Color(0xFFF1F5FB);
  static const Color _bgBottom = Color(0xFFE5ECF7);
  static const Color _brandBlue = Color(0xFF214296);

  @override
  void initState() {
    super.initState();
    final savedOffset = ref.read(exploreScrollOffsetProvider);
    _scrollController = ScrollController(initialScrollOffset: savedOffset)
      ..addListener(_onScroll);
    _guideBobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handlePendingCompletion();
    });
  }

  void _handlePendingCompletion() {
    if (!mounted) return;
    final pendingId = ref.read(pendingTileCompletionIdProvider);
    if (pendingId == null) return;

    ref.read(pendingTileCompletionIdProvider.notifier).clear();
    final isMuted = ref.read(intakeMutedProvider);
    final audio = ref.read(exploreAudioProvider)..setMuted(isMuted);
    audio.playCompletionChime();
    HapticFeedback.lightImpact();

    setState(() {
      _newlyCompletedHighlightId = pendingId;
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          _newlyCompletedHighlightId = null;
        });
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    ref
        .read(exploreScrollOffsetProvider.notifier)
        .save(_scrollController.offset);

    final pos = _scrollController.position;
    final isLoggedIn = ref.read(isLoggedInProvider);

    if (isLoggedIn) {
      if (pos.pixels >= pos.maxScrollExtent - 280) {
        ref.read(exploreCatalogCountProvider.notifier).loadNextBatch(true);
      }
    } else {
      // Logged-out user reaches end after 20 tiles: reveal / prompt Screen 024.
      if (_query.trim().isEmpty &&
          pos.maxScrollExtent > 120 &&
          pos.pixels >= pos.maxScrollExtent - 24 &&
          !_triggeredScrollLoginGate) {
        _triggeredScrollLoginGate = true;
        context.push('/onboarding/screen-024').then((_) {
          if (mounted) {
            _triggeredScrollLoginGate = false;
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _guideBobController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTileTap(Level4Problem problem) {
    final isMuted = ref.read(intakeMutedProvider);
    final audio = ref.read(exploreAudioProvider)..setMuted(isMuted);
    audio.playForwardTone();

    final isLoggedIn = ref.read(isLoggedInProvider);
    final progressMap = ref.read(problemProgressMapProvider);
    final isCompleted = progressMap[problem.id]?.hasEverCompleted ?? false;
    final completedCount = progressMap.values
        .where((p) => p.hasEverCompleted)
        .length;

    // Logged-out rule: ask to login after 2 tiles greyed out on clicking 3rd uncompleted tile.
    if (!isLoggedIn && !isCompleted && completedCount >= 2) {
      context.push('/onboarding/screen-024');
      return;
    }

    // Reopening a completed tile starts a fresh attempt while retaining its completion record.
    if (isCompleted) {
      ref
          .read(problemProgressMapProvider.notifier)
          .prepareFreshAttemptIfCompleted(problem.id);
      ref.read(walkthroughSessionMapProvider.notifier).resetSession(problem.id);
    }

    context.push('/onboarding/screen-011/${problem.id}');
  }

  @override
  Widget build(BuildContext context) {
    // Re-check pending completion when returning via GoRouter pop.
    ref.listen<String?>(pendingTileCompletionIdProvider, (_, next) {
      if (next != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handlePendingCompletion();
        });
      }
    });

    final isLoggedIn = ref.watch(isLoggedInProvider);
    final loadedCount = ref.watch(exploreCatalogCountProvider);
    final progressMap = ref.watch(problemProgressMapProvider);
    final likedIds = ref.watch(likedProblemIdsProvider);
    final isMuted = ref.watch(intakeMutedProvider);
    final audio = ref.read(exploreAudioProvider)..setMuted(isMuted);

    // Ensure at least 20 tiles when logged out, or infinite expandable buffer when logged in.
    final effectiveCount = isLoggedIn
        ? (loadedCount < 18 ? 18 : loadedCount)
        : 20;
    final allItems = ProblemCatalog.buildCatalogUpTo(effectiveCount);

    final q = _query.trim().toLowerCase();
    final visibleItems = q.isEmpty
        ? allItems
        : allItems
              .where(
                (p) =>
                    p.statement.toLowerCase().contains(q) ||
                    p.category.toLowerCase().contains(q) ||
                    (p.problemTitle?.toLowerCase().contains(q) ?? false) ||
                    (p.level1Area?.toLowerCase().contains(q) ?? false) ||
                    (p.level3Area?.toLowerCase().contains(q) ?? false),
              )
              .toList();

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
            child: Column(
              children: [
                // Fixed top nav bar: Back, progress indicator, Login state pill, Mute
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 2),
                  child: Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Back',
                        child: InkWell(
                          onTap: () => context.go('/onboarding/screen-008'),
                          borderRadius: BorderRadius.circular(20),
                          child: const SizedBox(
                            width: 34,
                            height: 34,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                size: 22,
                                color: _brandBlue,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 72,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 58,
                            height: 5,
                            decoration: BoxDecoration(
                              color: _brandBlue,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Semantics(
                        button: true,
                        label: isLoggedIn
                            ? 'Logged in account status'
                            : 'Guest mode, tap to log in',
                        child: InkWell(
                          onTap: () {
                            if (isLoggedIn) {
                              ref.read(isLoggedInProvider.notifier).logOut();
                            } else {
                              context.push('/onboarding/screen-024');
                            }
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isLoggedIn
                                  ? const Color(0xFFDDF3E6)
                                  : TourColors.white.withValues(alpha: 0.78),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isLoggedIn
                                    ? const Color(0xFF8BD3A8)
                                    : const Color(0xFFD5DFEF),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isLoggedIn
                                      ? Icons.verified_user_rounded
                                      : Icons.lock_outline_rounded,
                                  size: 13,
                                  color: isLoggedIn
                                      ? const Color(0xFF1F7A49)
                                      : _brandBlue,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isLoggedIn ? 'Member' : 'Guest',
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: isLoggedIn
                                        ? const Color(0xFF1F7A49)
                                        : _brandBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          ref.read(intakeMutedProvider.notifier).toggle();
                          audio.setMuted(!isMuted);
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: TourColors.white.withValues(alpha: 0.75),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFD5DFEF)),
                          ),
                          child: Icon(
                            isMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            size: 17,
                            color: _brandBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      // Greeting header with prominent gap before the pinned search bar
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'HOME',
                                      style: TextStyle(
                                        fontFamily: TourTypography.sansFamily,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.4,
                                        color: Color(0xFF566B92),
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'What would you\nlike to explore?',
                                      style: TextStyle(
                                        fontFamily: TourTypography.sansFamily,
                                        fontSize: 20.5,
                                        fontWeight: FontWeight.w700,
                                        height: 1.18,
                                        letterSpacing: -0.35,
                                        color: Color(0xFF142447),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 96,
                                height: 76,
                                child: AnimatedBuilder(
                                  animation: _guideBobController,
                                  builder: (context, child) {
                                    final bob =
                                        (_guideBobController.value - 0.5) * 3.0;
                                    return Transform.translate(
                                      offset: Offset(0, bob),
                                      child: child,
                                    );
                                  },
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        left: -2,
                                        top: 4,
                                        child: CustomPaint(
                                          size: const Size(16, 16),
                                          painter: _GuideRaysPainter(),
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: ClipPath(
                                          clipper: _SoftGuideClipper(),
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
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Fixed / pinned search bar — stays visible at the top at all scroll positions
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _PinnedSearchHeaderDelegate(
                          controller: _searchController,
                          query: _query,
                          onChanged: (v) => setState(() => _query = v),
                          onClear: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                      ),

                      // Problem tiles grid (minimum 6 boxes visible at a glance in 2x3)
                      if (visibleItems.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 42,
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'No matching problem statements found.',
                                  style: TextStyle(
                                    fontFamily: TourTypography.sansFamily,
                                    fontSize: 14.5,
                                    color: Color(0xFF566B92),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                  child: const Text('Clear search'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                  childAspectRatio: 0.94,
                                ),
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final problem = visibleItems[index];
                              final prog = progressMap[problem.id];
                              final isCompleted =
                                  prog?.hasEverCompleted ?? false;
                              final isLiked = likedIds.contains(problem.id);
                              final likeCount =
                                  problem.baseLikes + (isLiked ? 1 : 0);

                              return _ProblemTile(
                                problem: problem,
                                likeCount: likeCount,
                                isLikedByUser: isLiked,
                                isCompletedGrey: isCompleted,
                                justCompletedPulse:
                                    _newlyCompletedHighlightId == problem.id,
                                onTap: () => _onTileTap(problem),
                              );
                            }, childCount: visibleItems.length),
                          ),
                        ),

                      // Logged-out 20-tile lock banner OR logged-in infinite scroll loader
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                          child: !isLoggedIn && q.isEmpty
                              ? _LoggedOutTeaserFooter(
                                  onLoginPressed: () =>
                                      context.push('/onboarding/screen-024'),
                                )
                              : isLoggedIn && q.isEmpty
                              ? Column(
                                  children: [
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: _brandBlue,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Loading more Level 4 topics (${visibleItems.length} loaded)...',
                                          style: const TextStyle(
                                            fontFamily:
                                                TourTypography.sansFamily,
                                            fontSize: 12.5,
                                            color: Color(0xFF566B92),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                )
                              : const SizedBox(height: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProblemTile extends StatefulWidget {
  const _ProblemTile({
    required this.problem,
    required this.likeCount,
    required this.isLikedByUser,
    required this.isCompletedGrey,
    required this.justCompletedPulse,
    required this.onTap,
  });

  final Level4Problem problem;
  final int likeCount;
  final bool isLikedByUser;
  final bool isCompletedGrey;
  final bool justCompletedPulse;
  final VoidCallback onTap;

  @override
  State<_ProblemTile> createState() => _ProblemTileState();
}

class _ProblemTileState extends State<_ProblemTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final grey = widget.isCompletedGrey;
    final scale = _pressed ? 0.96 : (widget.justCompletedPulse ? 1.03 : 1.0);

    return Semantics(
      button: true,
      label: widget.problem.statement,
      child: AnimatedScale(
        scale: scale,
        duration: Duration(milliseconds: widget.justCompletedPulse ? 240 : 90),
        curve: Curves.easeOutCubic,
        child: Listener(
          onPointerDown: (_) => setState(() => _pressed = true),
          onPointerUp: (_) => setState(() => _pressed = false),
          onPointerCancel: (_) => setState(() => _pressed = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              decoration: BoxDecoration(
                color: grey ? const Color(0xFFE3E7EF) : TourColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.justCompletedPulse
                      ? TourColors.coral
                      : (grey
                            ? const Color(0xFFC8D0DE)
                            : const Color(0xFFE2E9F5)),
                  width: widget.justCompletedPulse ? 1.8 : 1.0,
                ),
                boxShadow: grey
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF142447)
                              .withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Category badge (top-left) + read-only Like count (top-right)
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: grey
                                  ? const Color(0xFFD2D8E3)
                                  : const Color(0xFFE8EFFA),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              widget.problem.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: TourTypography.sansFamily,
                                fontSize: 9.8,
                                fontWeight: FontWeight.w600,
                                color: grey
                                    ? const Color(0xFF5D6778)
                                    : const Color(0xFF214296),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (grey) ...[
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: Color(0xFF5D6778),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Icon(
                        widget.isLikedByUser
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 12.5,
                        color: grey
                            ? const Color(0xFF7B8597)
                            : (widget.isLikedByUser
                                  ? TourColors.coral
                                  : const Color(0xFF7C8AA4)),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${widget.likeCount}',
                        style: TextStyle(
                          fontFamily: TourTypography.sansFamily,
                          fontSize: 10.8,
                          fontWeight: FontWeight.w600,
                          color: grey
                              ? const Color(0xFF7B8597)
                              : const Color(0xFF566B92),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ProblemIllustration(
                            style: widget.problem.artStyle,
                            desaturated: grey,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: grey
                                  ? const Color(0xFFD5DCE8)
                                  : const Color(0xFFEEF4FD),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: grey
                                    ? const Color(0xFFBFC7D6)
                                    : const Color(0xFFD4E2F7),
                              ),
                            ),
                            child: Icon(
                              widget.problem.topicIcon,
                              size: 13.5,
                              color: grey
                                  ? const Color(0xFF5D6778)
                                  : const Color(0xFF173883),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.problem.statement,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: TourTypography.sansFamily,
                      fontSize: 12.2,
                      fontWeight: FontWeight.w600,
                      height: 1.24,
                      color: grey
                          ? const Color(0xFF5B6576)
                          : const Color(0xFF15213F),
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

class _LoggedOutTeaserFooter extends StatelessWidget {
  const _LoggedOutTeaserFooter({required this.onLoginPressed});

  final VoidCallback onLoginPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Blurred teaser tiles behind login card matching Screen 024 preview
        Opacity(
          opacity: 0.45,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: TourColors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      color: TourColors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 34),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                decoration: BoxDecoration(
                  color: TourColors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF142447).withValues(alpha: 0.10),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Log in to keep exploring',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF142447),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Create a free account to unlock infinite Level 4 topics and save your progress.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: TourTypography.sansFamily,
                        fontSize: 13.5,
                        height: 1.38,
                        color: Color(0xFF4F6286),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF152447),
                          foregroundColor: TourColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(23),
                          ),
                        ),
                        onPressed: onLoginPressed,
                        child: const Text('Log in / Unlock All'),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -26,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: TourColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF214296),
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF142447).withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Color(0xFF214296),
                    size: 26,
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

class _GuideRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF214296)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.18),
      Offset(size.width * 0.56, 0),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.44, size.height * 0.45),
      Offset(size.width * 0.10, size.height * 0.25),
      p,
    );
    canvas.drawLine(
      Offset(size.width * 0.36, size.height * 0.78),
      Offset(0, size.height * 0.80),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PinnedSearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PinnedSearchHeaderDelegate({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  double get minExtent => 58;

  @override
  double get maxExtent => 58;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isPinned = shrinkOffset > 0 || overlapsContent;
    return Container(
      color: const Color(0xFFF1F5FB),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: TourColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isPinned ? const Color(0xFFC8D6EE) : const Color(0xFFE0E8F5),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF142447)
                  .withValues(alpha: isPinned ? 0.09 : 0.05),
              blurRadius: isPinned ? 12 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(
            fontFamily: TourTypography.sansFamily,
            fontSize: 14,
            color: Color(0xFF15213F),
          ),
          decoration: InputDecoration(
            hintText: 'Search problem statements',
            hintStyle: const TextStyle(
              fontFamily: TourTypography.sansFamily,
              fontSize: 14,
              color: Color(0xFF8C99B0),
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0xFF4D6084),
            ),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    onPressed: onClear,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF5D7094),
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedSearchHeaderDelegate oldDelegate) =>
      oldDelegate.query != query || oldDelegate.controller != controller;
}

class _SoftGuideClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.86)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.04,
        0,
        size.height * 0.86,
      )
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldDelegate) => false;
}
