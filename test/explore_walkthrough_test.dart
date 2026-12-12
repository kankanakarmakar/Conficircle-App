import 'package:conficircle/features/explore/data/explore_models.dart';
import 'package:conficircle/features/explore/presentation/screen_010_explore_home.dart';
import 'package:conficircle/features/explore/presentation/screen_011_problem_intro.dart';
import 'package:conficircle/features/explore/presentation/screen_017_tool_detail.dart';
import 'package:conficircle/features/explore/presentation/screen_018_video_detail.dart';
import 'package:conficircle/features/explore/presentation/screen_022_contribute.dart';
import 'package:conficircle/features/explore/presentation/walkthrough_step_screen.dart';
import 'package:conficircle/features/explore/widgets/answer_reaction_popup.dart';
import 'package:conficircle/features/explore/widgets/emotional_avatar.dart';
import 'package:conficircle/features/explore/widgets/walkthrough_chrome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _buildExploreRouter() {
  return GoRouter(
    initialLocation: '/onboarding/screen-010',
    routes: [
      GoRoute(
        path: '/onboarding/screen-010',
        builder: (_, _) => const Screen010ExploreHome(),
      ),
      GoRoute(
        path: '/onboarding/screen-011/:problemId',
        builder: (_, state) => Screen011ProblemIntro(
          problemId: state.pathParameters['problemId'] ?? 'l4_career_clarity',
        ),
      ),
      GoRoute(
        path: '/onboarding/walkthrough/:problemId/:step',
        builder: (_, state) => WalkthroughStepScreen(
          problemId: state.pathParameters['problemId'] ?? 'l4_career_clarity',
          stepNumber: int.tryParse(state.pathParameters['step'] ?? '12') ?? 12,
        ),
      ),
      GoRoute(
        path: '/onboarding/screen-017/:problemId/:toolId',
        builder: (_, state) => Screen017ToolDetail(
          problemId: state.pathParameters['problemId'] ?? 'l4_career_clarity',
          toolId: state.pathParameters['toolId'] ?? 'tool_energy_audit',
        ),
      ),
      GoRoute(
        path: '/onboarding/screen-018/:problemId/:videoId',
        builder: (_, state) => Screen018VideoDetail(
          problemId: state.pathParameters['problemId'] ?? 'l4_career_clarity',
          videoId: state.pathParameters['videoId'] ?? 'vid_task_clues',
        ),
      ),
      GoRoute(
        path: '/onboarding/screen-022/:problemId',
        builder: (_, state) => Screen022Contribute(
          problemId: state.pathParameters['problemId'] ?? 'l4_career_clarity',
        ),
      ),
    ],
  );
}

void main() {
  testWidgets(
    'Screen 010 on iPhone 16 has neat heading gap, no overlap, pinned search, and 6 visible cards',
    (tester) async {
      // iPhone 16 logical dimensions
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: _buildExploreRouter()),
        ),
      );
      await tester.pump();

      final headingRect = tester.getRect(
        find.text('What would you\nlike to explore?'),
      );
      final searchField = find.byType(TextField);
      final searchRect = tester.getRect(searchField);
      expect(searchRect.top - headingRect.bottom, greaterThanOrEqualTo(10));

      var visibleTileCount = 0;
      for (var i = 0; i < 6; i++) {
        final finder = find.text(ProblemCatalog.baseProblems[i].statement);
        if (finder.evaluate().isNotEmpty) {
          final box = tester.getRect(finder);
          if (box.bottom <= 852) {
            visibleTileCount++;
          }
        }
      }
      expect(visibleTileCount, greaterThanOrEqualTo(6));
      expect(find.text('5 min'), findsNothing);
      expect(find.text('4 min'), findsNothing);

      // Unique topic icons present on Screen 010 cards
      expect(find.byIcon(Icons.explore_rounded), findsOneWidget);
      expect(find.byIcon(Icons.spa_rounded), findsOneWidget);
      expect(find.byIcon(Icons.forum_rounded), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
      await tester.pump();

      final searchRectAfterScroll = tester.getRect(searchField);
      expect(searchRectAfterScroll.top, greaterThanOrEqualTo(0));
      expect(searchRectAfterScroll.bottom, lessThan(200));
    },
  );

  testWidgets(
    'Screen 012 bottom-right Like pops top-right counter and hides on subsequent screens with Happy/Sad avatars',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: _buildExploreRouter()),
        ),
      );
      await tester.pump();

      // Open Career Clarity (hasScreen012 == true)
      await tester.tap(
        find.text(
          'I would like more clarity on how to choose the right job and career for myself.',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Screen011ProblemIntro), findsOneWidget);
      expect(find.text('5 min'), findsNothing);
      expect(find.byIcon(Icons.schedule_rounded), findsNothing);

      // Screen 011 has InteractiveLikeButton to the exact left of Next/Continue, separated cleanly
      final likeBtn = find.byType(InteractiveLikeButton);
      final nextBtn = find.text('Next');
      expect(likeBtn, findsOneWidget);
      expect(nextBtn, findsOneWidget);
      final likeRect = tester.getRect(likeBtn);
      final nextRect = tester.getRect(nextBtn);
      expect(likeRect.right, lessThan(nextRect.left));
      expect((likeRect.center.dy - nextRect.center.dy).abs(), lessThan(8));

      // Tapping bottom-left Like button updates top-right counter (248 -> 249)
      expect(
        find.descendant(
          of: find.byType(WalkthroughTopBar),
          matching: find.text('248'),
        ),
        findsOneWidget,
      );
      await tester.tap(likeBtn);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(WalkthroughTopBar),
          matching: find.text('249'),
        ),
        findsOneWidget,
      );

      // Open Screen 012 ("What do you want?") — no Like button inside nested module
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(find.text('What do you want?'), findsOneWidget);
      expect(find.byType(InteractiveLikeButton), findsNothing);
      expect(
        find.descendant(
          of: find.byType(WalkthroughTopBar),
          matching: find.text('249'),
        ),
        findsOneWidget,
      );

      final s12Avatar = tester.widget<EmotionalAvatar>(
        find.byType(EmotionalAvatar).first,
      );

      await tester.tap(find.text('Find roles that match my strengths'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Single-tap immediate evaluation on Screen 013 ("Question 1 of 3"): no "Check answer" button
      expect(find.text('Question 1 of 3'), findsOneWidget);
      expect(find.text('Check answer'), findsNothing);
      expect(find.text('Female guide'), findsNothing);
      expect(find.text('Male guide'), findsNothing);
      expect(find.byType(InteractiveLikeButton), findsNothing);
      expect(
        find.descendant(
          of: find.byType(WalkthroughTopBar),
          matching: find.text('249'),
        ),
        findsOneWidget,
      );

      final optBFinder = find.textContaining('Pick whichever title');
      final optDFinder = find.textContaining('Apply to twenty unrelated');
      final optABeforeTop = tester
          .getTopLeft(find.textContaining('List three real weekly tasks'))
          .dy;
      final optDBeforeBottom = tester.getBottomLeft(optDFinder).dy;

      // Tap wrong option B directly -> NO avatar popup; inline Sad feedback appears right away
      await tester.tap(optBFinder);
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.byType(RightAnswerFlashcardOverlay), findsNothing);
      expect(find.text('Review options'), findsNothing);

      // Options remain anchored (not pushed upwards or shifted)
      final optAAfterTop = tester
          .getTopLeft(find.textContaining('List three real weekly tasks'))
          .dy;
      expect((optAAfterTop - optABeforeTop).abs(), lessThan(2.0));

      final q1Avatar = tester.widget<EmotionalAvatar>(
        find.byType(EmotionalAvatar).first,
      );
      expect(q1Avatar.emotion, AvatarEmotion.sad);
      expect(q1Avatar.useMale, s12Avatar.useMale);
      expect(find.text('Your choice'), findsOneWidget);
      expect(find.text('Best answer'), findsOneWidget);

      final justificationFinder = find.textContaining(
        'Choosing solely by how impressive a title sounds',
      );
      expect(justificationFinder, findsOneWidget);
      // Justification appears downward below Option D
      expect(
        tester.getTopLeft(justificationFinder).dy,
        greaterThan(optDBeforeBottom),
      );

      // Tap Back to Screen 011 and verify reveal state is retained on Continue
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(Screen011ProblemIntro), findsOneWidget);
      expect(find.text('5 min'), findsNothing);
      expect(find.byIcon(Icons.schedule_rounded), findsNothing);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 3'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      // Advance to Screen 014 ("Question 2 of 3"): single-tap best option -> celebratory flashcard appears then auto-dismisses
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 of 3'), findsOneWidget);
      expect(find.byType(InteractiveLikeButton), findsNothing);
      await tester.tap(find.textContaining('Map concrete examples'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(RightAnswerFlashcardOverlay), findsOneWidget);
      expect(find.text('Very Good!'), findsOneWidget);
      expect(find.text('Next Question'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1600));
      expect(find.byType(RightAnswerFlashcardOverlay), findsNothing);

      final q2Avatar = tester.widget<EmotionalAvatar>(
        find.byType(EmotionalAvatar).first,
      );
      expect(q2Avatar.emotion, AvatarEmotion.happy);
      expect(q2Avatar.useMale, s12Avatar.useMale);

      // Advance to Screen 015 ("Question 3 of 3"): single-tap option C -> celebration auto-fades, tap bottom Next
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Question 3 of 3'), findsOneWidget);
      await tester.tap(find.textContaining('Ask someone in that role'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(RightAnswerFlashcardOverlay), findsOneWidget);
      expect(find.text("You're Doing Great!"), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1600));
      expect(find.byType(RightAnswerFlashcardOverlay), findsNothing);

      // Advance from Screen 015 to Screen 016 ("Tools & Videos") via bottom Next
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Tools & Videos'), findsOneWidget);

      // Open Tool Sub-screen (Screen 017) -> omits progress dots, keeps Like visible
      await tester.tap(find.text('Work Energy Audit Matrix'));
      await tester.pumpAndSettle();
      expect(find.byType(Screen017ToolDetail), findsOneWidget);
      expect(find.byType(WalkthroughProgressDots), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Tools & Videos'), findsOneWidget);

      // Open Video Sub-screen (Screen 018) -> omits progress dots, stops on Back
      await tester.tap(find.text('Read Your Calendar for Career Clues'));
      await tester.pumpAndSettle();
      expect(find.byType(Screen018VideoDetail), findsOneWidget);
      expect(find.byType(WalkthroughProgressDots), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Tools & Videos'), findsOneWidget);

      // Continue from Screen 016 -> Screen 019 ("Build Your Action Plan")
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Build Your Action Plan'), findsOneWidget);
      expect(find.byType(InteractiveLikeButton), findsNothing);
      await tester.enterText(
        find.byType(TextField).first,
        'Message one mentor for a 15-minute chat',
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Screen 020 ("Review Your Action Plan")
      expect(find.text('Review Your\nAction Plan'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Screen 021 -> Finish back to Screen 011 -> Finish & Return to Screen 010
      expect(find.text('Complete Screen021'), findsOneWidget);
      await tester.tap(find.text('Complete Screen021'));
      await tester.pumpAndSettle();
      expect(find.text('Finish & Return'), findsOneWidget);

      await tester.tap(find.text('Finish & Return'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 950));
      expect(find.byType(Screen010ExploreHome), findsOneWidget);
    },
  );

  testWidgets(
    'P002 walkthrough renders workbook copy across Screen 011 to 021 including shuffled options, resources, plan guidance, and task+reminder save',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: _buildExploreRouter()),
        ),
      );
      await tester.pump();

      // P002 sits at Display Order 2 on Screen 010
      final p002Statement = find.text(
        'I am extremely afraid and tremble before presenting in front of senior clients or the leadership team.',
      );
      expect(p002Statement, findsOneWidget);
      await tester.tap(p002Statement);
      await tester.pumpAndSettle();

      // Screen 011 shows Introduction + Key Takeaway + 7 dots
      expect(find.byType(Screen011ProblemIntro), findsOneWidget);
      expect(
        find.text(
          'Presenting to senior clients or leaders can feel intimidating. Choose what you want to achieve, then practise with workplace scenarios and explore resources that fit your goal.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'A clear goal helps you choose what to practise before your next presentation.',
        ),
        findsOneWidget,
      );

      // Next -> Screen 012 ("What would you like to achieve?") with default P002-G02 selected
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('What would you like to achieve?'), findsOneWidget);

      // Select P002-G01 ("Make a confident impression") and continue to Q1
      await tester.tap(
        find.text(
          'I want to come across as confident when I present to senior clients or the leadership team.',
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Q1 (Q-P002-01) best answer -> brief Awesome! flashcard, no nav buttons on flashcard
      expect(find.text('Question 1 of 3'), findsOneWidget);
      await tester.tap(
        find.text(
          'Pause, look up and state the decision and your recommendation.',
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(RightAnswerFlashcardOverlay), findsOneWidget);
      expect(find.text('Awesome!'), findsOneWidget);
      expect(find.text('Next Question'), findsNothing);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Q2 (Q-P002-02)
      expect(find.text('Question 2 of 3'), findsOneWidget);
      await tester.tap(
        find.text(
          'Pause, glance at your notes and state the next point in a short sentence.',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Q3 (Q-P002-03, Fixed Option Order = true -> Option A)
      expect(find.text('Question 3 of 3'), findsOneWidget);
      await tester.tap(
        find.text(
          'State what you can confirm and say when you’ll follow up with the number.',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Screen 016 -> 4 tools + 4 videos in 2x2 grid format
      expect(find.text('Confident Delivery Cue Card'), findsOneWidget);
      expect(
        find.text('Presentation Rehearsal and Feedback Card'),
        findsOneWidget,
      );
      expect(find.text('Topic Confidence Map'), findsOneWidget);
      expect(find.text('Presentation Skill Growth Tracker'), findsOneWidget);
      expect(
        find.text('Look confident in the first 20 seconds'),
        findsOneWidget,
      );
      expect(find.text('Recover when you lose your place'), findsOneWidget);
      expect(
        find.text('Find the bit of the topic that makes you nervous'),
        findsOneWidget,
      );
      expect(
        find.text('Turn presentation feedback into career growth'),
        findsOneWidget,
      );
      // All 4 tools & 4 videos fit on one screen (bottom tile is above Next button)
      final lastVideoBottom = tester
          .getBottomLeft(
            find.text('Turn presentation feedback into career growth'),
          )
          .dy;
      final nextTop = tester.getTopLeft(find.text('Next')).dy;
      expect(lastVideoBottom, lessThan(nextTop));

      // Verify Tool sub-screen shows Expected Outcome
      await tester.tap(find.text('Confident Delivery Cue Card'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'A cue card with three lines you can use in the next presentation.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Verify Video sub-screen displays Thumbnail Overlay pill
      await tester.tap(find.text('Look confident in the first 20 seconds'));
      await tester.pumpAndSettle();
      expect(find.text('Start with the decision'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Screen 019 -> Interactive Before -> After Action Plan flow (zero IDs shown)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('PLANNING YOUR NEXT STEP'), findsOneWidget);
      expect(
        find.text(
          'A short rehearsal gives you a clear first line to come back to, even when you’re nervous.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.textContaining('Suggested: Rehearse a 20-second'));
      await tester.pumpAndSettle();
      expect(find.text('ACTION SET'), findsOneWidget);
      await tester.tap(find.text('Within 7 days'));
      await tester.pump();
      await tester.tap(find.textContaining('Use example: I can state'));
      await tester.pump();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Screen 020 -> Interactive Review & Readiness check -> Screen 021
      expect(find.text('Review Your\nAction Plan'), findsOneWidget);
      await tester.tap(find.text('This plan feels realistic and ready to try'));
      await tester.pump();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Screen 021 -> custom message + toggle reminder + sign-in dialog + confirmation back on Screen 011
      expect(
        find.text(
          'Save your opening rehearsal as a task if you’d like to come back to it before the presentation.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.tap(find.text('Sign in & Save as a task'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in & Save'), findsOneWidget);
      await tester.tap(find.text('Sign in & Save'));
      await tester.pumpAndSettle();

      expect(find.byType(Screen011ProblemIntro), findsOneWidget);
      expect(
        find.text('Your opening rehearsal task and reminder are saved.'),
        findsOneWidget,
      );
      expect(find.text('Finish & Return'), findsOneWidget);
    },
  );
}
