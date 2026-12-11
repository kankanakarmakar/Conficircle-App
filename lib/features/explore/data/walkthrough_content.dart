import 'package:material_ui/material_ui.dart';

import 'explore_models.dart';

/// Crisp mini-illustration shown on the right of the Scenario Question card
/// (matching the desk/phone visual style in the Screen 013 UI reference).
enum ScenarioSceneKind {
  buzzingPhoneDesk,
  meetingTable,
  careerCrossroads,
  calmBreathMug,
  calendarBlocks,
  confidenceSteps,
}

/// Goal path option displayed as a radio button on Screen 012 ("What do you want?").
class WalkthroughGoalOption {
  const WalkthroughGoalOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.pathKey,
  });

  final String id;
  final String title;
  final String subtitle;
  final String pathKey;
}

/// Single scenario question shown on Screens 013, 014, and 015 ("Question X of 3").
class ScenarioQuestion {
  const ScenarioQuestion({
    required this.questionIndex,
    required this.situation,
    required this.options,
    required this.bestIndex,
    required this.cheerMessage,
    required this.explanation,
    required this.optionJustifications,
    required this.sceneKind,
  });

  /// 1, 2, or 3
  final int questionIndex;
  final String situation;
  final List<String> options;
  final int bestIndex;
  final String cheerMessage;
  final String explanation;
  final List<String> optionJustifications;
  final ScenarioSceneKind sceneKind;

  /// Returns a specific justification explaining why the user's selected option
  /// is right or why it falls short compared to the best answer.
  String justificationFor(int? selectedIndex) {
    if (selectedIndex == null ||
        selectedIndex < 0 ||
        selectedIndex >= optionJustifications.length) {
      return explanation;
    }
    return optionJustifications[selectedIndex];
  }
}

/// Deterministic, path-aware content provider for Screens 012–015.
abstract final class WalkthroughContentCatalog {
  static List<WalkthroughGoalOption> goalOptionsFor(Level4Problem problem) {
    return switch (problem.category) {
      'Career Direction' => const [
        WalkthroughGoalOption(
          id: 'clarity_strengths',
          title: 'Find roles that match my strengths',
          subtitle:
              'Spot the work that energizes me and fits my natural skills.',
          pathKey: 'strengths',
        ),
        WalkthroughGoalOption(
          id: 'clarity_transition',
          title: 'Plan a confident next career move',
          subtitle: 'Compare options calmly without feeling rushed or stuck.',
          pathKey: 'transition',
        ),
        WalkthroughGoalOption(
          id: 'clarity_mentor',
          title: 'Prepare for a career conversation',
          subtitle: 'Frame clear questions for a manager or mentor check-in.',
          pathKey: 'mentor',
        ),
      ],
      'Leadership & Influence' => const [
        WalkthroughGoalOption(
          id: 'lead_alignment',
          title: 'Align stakeholders without friction',
          subtitle: 'Surface shared goals before debating execution details.',
          pathKey: 'alignment',
        ),
        WalkthroughGoalOption(
          id: 'lead_feedback',
          title: 'Deliver honest feedback constructively',
          subtitle: 'Keep trust high while being direct about impact.',
          pathKey: 'feedback',
        ),
        WalkthroughGoalOption(
          id: 'lead_boundaries',
          title: 'Negotiate scope and timelines clearly',
          subtitle: 'Communicate trade-offs calmly instead of overcommitting.',
          pathKey: 'boundaries',
        ),
      ],
      'Personal Growth' => const [
        WalkthroughGoalOption(
          id: 'growth_confidence',
          title: 'Build steady confidence before big moments',
          subtitle: 'Ground yourself in real wins instead of self-doubt.',
          pathKey: 'confidence',
        ),
        WalkthroughGoalOption(
          id: 'growth_presence',
          title: 'Speak with calmer authority in rooms',
          subtitle: 'Share your point early and concisely.',
          pathKey: 'presence',
        ),
        WalkthroughGoalOption(
          id: 'growth_imposter',
          title: 'Quiet imposter feelings around senior peers',
          subtitle:
              'Treat unfamiliar challenges as learning, not proof of failure.',
          pathKey: 'imposter',
        ),
      ],
      _ => const [
        WalkthroughGoalOption(
          id: 'skills_focus',
          title: 'Protect deep focus from interruptions',
          subtitle: 'Cut notification noise and finish one priority block.',
          pathKey: 'focus',
        ),
        WalkthroughGoalOption(
          id: 'skills_speak',
          title: 'Contribute clearly in meetings and chats',
          subtitle: 'Lead with context, headline, and one concrete ask.',
          pathKey: 'communicate',
        ),
        WalkthroughGoalOption(
          id: 'skills_habits',
          title: 'Lock in a realistic daily routine',
          subtitle: 'Start small enough that consistency beats willpower.',
          pathKey: 'habits',
        ),
      ],
    };
  }

  static List<ScenarioQuestion> questionsFor(
    Level4Problem problem,
    String? selectedGoalId,
  ) {
    final goals = goalOptionsFor(problem);
    final chosen = goals.firstWhere(
      (g) => g.id == selectedGoalId,
      orElse: () => goals.first,
    );

    if (problem.id == 'l4_improve_focus' ||
        problem.id == 'l4_deep_work_noise' ||
        chosen.pathKey == 'focus') {
      return _focusQuestions();
    }

    if (problem.category == 'Career Direction') {
      return _careerQuestions(chosen.pathKey);
    }
    if (problem.category == 'Leadership & Influence') {
      return _leadershipQuestions(chosen.pathKey);
    }
    if (problem.category == 'Personal Growth') {
      return _confidenceQuestions(chosen.pathKey);
    }
    if (problem.category == 'Personal & Emotional') {
      return _emotionalQuestions();
    }
    return _skillsQuestions(chosen.pathKey);
  }

  static List<ScenarioQuestion> _focusQuestions() {
    return const [
      ScenarioQuestion(
        questionIndex: 1,
        situation: 'You sit down to study and your phone keeps buzzing.',
        options: [
          'Mute the phone and put it in another room.',
          "Keep checking it so you don't miss anything.",
          'Mute it and check it during a scheduled break.',
          'Keep it on the desk but try to ignore it.',
        ],
        bestIndex: 0,
        cheerMessage: 'Spot on! Removing the cue stops willpower drain.',
        explanation: 'Even silent notifications on your desk pull attention away. Placing your phone in another room protects deep focus.',
        optionJustifications: [
          'Spot on! Putting your phone in another room removes the visual and sound trigger completely so your brain stays immersed.',
          'You chose to keep checking it—every glance breaks focus and adds a recovery cost of several minutes, leaving your study fragmented.',
          'Muting for breaks is better than constant checking, yet leaving the phone within arm’s reach still tempts habit-checking; moving it to another room is stronger.',
          'Trying to ignore a phone sitting right on your desk burns willpower continuously—even seeing the screen dims concentration.',
        ],
        sceneKind: ScenarioSceneKind.buzzingPhoneDesk,
      ),
      ScenarioQuestion(
        questionIndex: 2,
        situation: 'Twenty minutes into a complex task, an urgent chat ping tempts you to switch.',
        options: [
          'Drop the task immediately to reply in two seconds.',
          'Jot the ping on a scratchpad and finish your sprint.',
          'Open five tabs so you remember both tasks at once.',
          'Wait until tomorrow morning to touch anything.',
        ],
        bestIndex: 1,
        cheerMessage: 'Great call! Parking the thought keeps your flow intact.',
        explanation: 'Writing down incoming thoughts lets your brain release them without paying the context-switch penalty.',
        optionJustifications: [
          'Dropping deep work mid-thought forces your brain to rebuild context from scratch later, turning a tiny reply into lost momentum.',
          'Great choice! Jotting it down parks the thought safely while keeping your focus sprint unbroken.',
          'Opening extra tabs creates visual clutter and splits your working memory across too many unfinished threads.',
          'Putting everything off until tomorrow creates unnecessary backlog and anxiety instead of finishing your current sprint cleanly.',
        ],
        sceneKind: ScenarioSceneKind.calendarBlocks,
      ),
      ScenarioQuestion(
        questionIndex: 3,
        situation: 'You feel mentally scattered before starting your afternoon priority block.',
        options: [
          'Start answering random emails until motivation appears.',
          'Skip planning and jump into whichever tab is already open.',
          'Write one specific starter outcome before touching the keyboard.',
          'Keep working without breaks for three hours straight.',
        ],
        bestIndex: 2,
        cheerMessage: 'Awesome! A tiny clear target makes starting effortless.',
        explanation: 'Naming one concrete outcome removes ambiguity and helps you build immediate momentum.',
        optionJustifications: [
          'Clearing random emails feels busy, yet it hands your best energy to other people’s priorities instead of your own goal.',
          'Diving into random open tabs amplifies scattered thinking because you have no clear finish line.',
          'Spot on! Defining one crisp starter outcome lowers friction and gets your brain moving in seconds.',
          'Pushing three hours nonstop without direction drains focus faster and usually leads to burnout rather than progress.',
        ],
        sceneKind: ScenarioSceneKind.confidenceSteps,
      ),
    ];
  }

  static List<ScenarioQuestion> _careerQuestions(String pathKey) {
    final q1Situation = switch (pathKey) {
      'transition' => 'You feel restless in your current role and keep browsing random job boards late at night.',
      'mentor' => 'You booked a chat with a senior mentor and want guidance on your next career step.',
      _ => 'You have two competing job offers or role paths and feel stuck comparing titles.',
    };

    return [
      ScenarioQuestion(
        questionIndex: 1,
        situation: q1Situation,
        options: [
          'List three real weekly tasks that energized you and compare each path against them.',
          'Pick whichever title sounds most impressive to acquaintances.',
          'Wait passively until your next annual performance review.',
          'Apply to twenty unrelated roles tonight to see what sticks.',
        ],
        bestIndex: 0,
        cheerMessage: 'Nicely done! Energy signals beat guesswork.',
        explanation: 'Tracking which concrete tasks give you energy reveals real fit far better than job titles alone.',
        optionJustifications: [
          'Great choice! Anchoring on tasks that actually energize you reveals genuine role fit instead of surface appeal.',
          'Choosing solely by how impressive a title sounds often leads to daily work that drains you once the novelty fades.',
          'Waiting passively until an annual review delays clarity and leaves your career direction up to chance.',
          'Spray-and-pray applying without clear criteria creates overwhelm and weak applications.',
        ],
        sceneKind: ScenarioSceneKind.careerCrossroads,
      ),
      const ScenarioQuestion(
        questionIndex: 2,
        situation: 'A role description lists ten skills, and you only feel strong in seven of them.',
        options: [
          'Close the tab because you do not match 100% of the list.',
          'Map concrete examples for your seven strengths and name how you learn fast on the remaining three.',
          'Exaggerate your experience on the three missing items.',
          'Wait another year before applying anywhere.',
        ],
        bestIndex: 1,
        cheerMessage: 'Strong mindset! Evidence + curiosity wins interviews.',
        explanation: 'Most role specs are wishlists. Leading with proof of your strengths and a clear learning plan stands out.',
        optionJustifications: [
          'Closing the tab disqualifies you prematurely—job specs are wishlists, and strong candidates rarely tick 100% on day one.',
          'Spot on! Concrete wins on your core seven plus honesty and a fast-learning plan build immediate credibility.',
          'Exaggerating missing skills quickly unravels in technical or behavioral follow-up questions and hurts trust.',
          'Waiting a full year keeps you stuck unnecessarily when you already meet most of the core criteria.',
        ],
        sceneKind: ScenarioSceneKind.confidenceSteps,
      ),
      const ScenarioQuestion(
        questionIndex: 3,
        situation: 'You want honest insight into what a target team or role actually feels like day-to-day.',
        options: [
          'Guess based solely on the company homepage.',
          'Ask a cold contact for a job referral in the very first message.',
          'Ask someone in that role one specific question about their typical week.',
          'Avoid reaching out so you never feel awkward.',
        ],
        bestIndex: 2,
        cheerMessage: 'Spot on! Specific curiosity builds genuine connections.',
        explanation: 'People gladly respond to thoughtful, low-friction questions about their real work rather than generic favors.',
        optionJustifications: [
          'Marketing homepages highlight polished branding, not the real day-to-day workflows or team culture.',
          'Asking a stranger for a referral upfront feels transactional and puts pressure on them before any rapport exists.',
          'Awesome! A specific, thoughtful question about their real week is easy to answer and builds authentic rapport.',
          'Avoiding outreach keeps you guessing in the dark when one friendly question could save months of trial and error.',
        ],
        sceneKind: ScenarioSceneKind.meetingTable,
      ),
    ];
  }

  static List<ScenarioQuestion> _leadershipQuestions(String pathKey) {
    final q1Situation = switch (pathKey) {
      'feedback' => 'A teammate rushed a shared deliverable and missed key edge cases before review.',
      'boundaries' => 'A stakeholder drops an urgent extra request on your desk right before end-of-day.',
      _ => 'Two partner teams disagree sharply on what should ship first next sprint.',
    };

    return [
      ScenarioQuestion(
        questionIndex: 1,
        situation: q1Situation,
        options: [
          'Say yes immediately and work past midnight to avoid conflict.',
          'Share the observed impact calmly and align on one shared priority or trade-off.',
          'Stay silent in the meeting and vent privately afterward.',
          'Escalate immediately without talking directly first.',
        ],
        bestIndex: 1,
        cheerMessage:
            'Great leadership! Clarity and calm trade-offs build trust.',
        explanation: 'Anchoring on observable impact and shared goals keeps the conversation constructive instead of personal.',
        optionJustifications: [
          'Saying yes unconditionally hides real capacity limits and leads to burnout or missed quality on existing work.',
          'Spot on! Addressing observable impact and agreeing on a clear trade-off keeps trust high and expectations realistic.',
          'Staying silent leaves misalignment unresolved and creates hidden resentment afterward.',
          'Escalating before speaking directly often triggers defensiveness and damages peer trust.',
        ],
        sceneKind: ScenarioSceneKind.meetingTable,
      ),
      const ScenarioQuestion(
        questionIndex: 2,
        situation: 'During a tense alignment meeting, voices start talking over each other.',
        options: [
          'Jump in louder so your point wins the room.',
          'Check out of the conversation and mute your mic.',
          'Summarize both viewpoints in one sentence and ask which success metric matters most.',
          'End the call abruptly without next steps.',
        ],
        bestIndex: 2,
        cheerMessage: 'Spot on! Naming the shared metric resets the room.',
        explanation: 'Reflecting both sides briefly lowers defensiveness and turns debate back into problem-solving.',
        optionJustifications: [
          'Raising your voice escalates tension and makes people defend positions instead of listening.',
          'Checking out leaves the disagreement spinning without helping the team reach a clear decision.',
          'Great move! Summarizing both viewpoints shows fairness and refocuses everyone on the shared outcome.',
          'Ending abruptly leaves frustration unresolved and forces extra follow-up meetings.',
        ],
        sceneKind: ScenarioSceneKind.careerCrossroads,
      ),
      const ScenarioQuestion(
        questionIndex: 3,
        situation: 'You need your manager to decide between two competing priorities on your plate.',
        options: [
          'Send a clear note showing both items, effort required, and your recommended order.',
          'Try to squeeze both in quietly and hope quality holds up.',
          'Ask "What should I do?" with zero context.',
          'Drop the older project without telling anyone.',
        ],
        bestIndex: 0,
        cheerMessage:
            'Awesome! Bringing a recommendation makes decisions easy.',
        explanation: 'Presenting clear options plus your recommendation respects everyone’s time and builds executive trust.',
        optionJustifications: [
          'Spot on! Laying out trade-offs plus your recommendation makes it effortless for your manager to unblock you.',
          'Trying to quietly do everything usually compromises quality on both deliverables and hides real workload risks.',
          'Asking with zero context forces your manager to do all the sorting work before they can even give an answer.',
          'Silently dropping an older commitment catches stakeholders off guard and erodes reliability.',
        ],
        sceneKind: ScenarioSceneKind.calendarBlocks,
      ),
    ];
  }

  static List<ScenarioQuestion> _confidenceQuestions(String pathKey) {
    final q1Situation = switch (pathKey) {
      'presence' => 'You have a sharp point during a team review, and the discussion is about to move on.',
      'imposter' => 'You are invited to a room of senior leaders and immediately wonder if you belong.',
      _ => 'Before a high-stakes presentation, self-doubt starts replaying past mistakes.',
    };

    return [
      ScenarioQuestion(
        questionIndex: 1,
        situation: q1Situation,
        options: [
          'Write down two recent wins and one clear headline you want the room to hear.',
          'Wait until the very last second to speak, or stay quiet.',
          'Apologize in advance before sharing your idea.',
          'Memorize every single word like a rigid script.',
        ],
        bestIndex: 0,
        cheerMessage:
            'Brilliant! Grounding in real evidence calms nerves fast.',
        explanation: 'Evidence of past execution reminds your brain of your capability and keeps your opening crisp.',
        optionJustifications: [
          'Great choice! Grounding in concrete past wins plus one crisp headline steady nerves and command attention.',
          'Waiting too long lets the agenda move past your point, leaving you frustrated after the call.',
          'Pre-apologizing ("Sorry, this might be dumb...") weakens your valid insight before anyone hears it.',
          'Memorizing a rigid word-for-word script makes you freeze if someone asks an unexpected question.',
        ],
        sceneKind: ScenarioSceneKind.confidenceSteps,
      ),
      const ScenarioQuestion(
        questionIndex: 2,
        situation: 'A senior colleague asks a tough follow-up question you do not know offhand.',
        options: [
          'Bluff an answer quickly so you do not look unprepared.',
          'Freeze and apologize repeatedly for missing it.',
          'Pause, acknowledge the great question, and share when you will follow up with data.',
          'Change the subject to an unrelated slide.',
        ],
        bestIndex: 2,
        cheerMessage:
            'Composure wins! Honest follow-through signals authority.',
        explanation: 'Calmly owning what you will verify shows far more confidence and credibility than guessing.',
        optionJustifications: [
          'Bluffing risks giving inaccurate information and undermines trust when the facts are checked later.',
          'Over-apologizing magnifies a normal gap instead of showing steady leadership under pressure.',
          'Spot on! Owning what you’ll verify calmly signals maturity and builds trust with senior peers.',
          'Dodging to an unrelated slide feels evasive and leaves the key question unanswered.',
        ],
        sceneKind: ScenarioSceneKind.meetingTable,
      ),
      const ScenarioQuestion(
        questionIndex: 3,
        situation: 'After a meeting wraps up, you replay one small stumble over and over.',
        options: [
          'Keep replaying it all evening as proof you are behind.',
          'Note one concrete tweak for next time and two things that went well.',
          'Decide never to volunteer for visible updates again.',
          'Ask everyone on the team if they noticed your mistake.',
        ],
        bestIndex: 1,
        cheerMessage:
            'Great balance! Learn the lesson, release the rumination.',
        explanation: 'Pairing one actionable tweak with what worked turns post-meeting self-criticism into steady growth.',
        optionJustifications: [
          'Ruminating magnifies a minor slip into a false story about your overall capability.',
          'Awesome! Capturing one tweak plus two wins turns self-critique into balanced, practical growth.',
          'Pulling back from future updates shrinks your visibility and reinforces avoidance.',
          'Polls about minor stumbles draw unnecessary attention to something teammates likely barely noticed.',
        ],
        sceneKind: ScenarioSceneKind.calmBreathMug,
      ),
    ];
  }

  static List<ScenarioQuestion> _emotionalQuestions() {
    return const [
      ScenarioQuestion(
        questionIndex: 1,
        situation: 'Your inbox spikes right as you are wrapping up for the day, and tension rises fast.',
        options: [
          'Take two slow exhales and tag only what truly cannot wait until tomorrow.',
          'Answer everything frantically with short, tense messages.',
          'Close your laptop in frustration without checking what is urgent.',
          'Skip dinner and clear every single unread thread tonight.',
        ],
        bestIndex: 0,
        cheerMessage: 'Well handled! A calm reset restores clear judgment.',
        explanation: 'Slowing your exhale lowers stress arousal so you can separate genuine urgency from noise.',
        optionJustifications: [
          'Spot on! Slowing your breath lowers stress arousal so you triage calmly instead of reacting in panic.',
          'Sending rushed, tense replies often creates misunderstandings that require extra cleanup tomorrow.',
          'Shutting down without triaging leaves genuine blockers unchecked and increases overnight worry.',
          'Sacrificing rest to empty every thread trains stakeholders to expect instant late-night responses.',
        ],
        sceneKind: ScenarioSceneKind.calmBreathMug,
      ),
      ScenarioQuestion(
        questionIndex: 2,
        situation: 'Critical feedback lands harder than expected and hurts your momentum.',
        options: [
          'Read the feedback ten times and assume the worst about yourself.',
          'Fire back a defensive reply immediately.',
          'Separate the emotional tone from one specific, testable adjustment.',
          'Ignore the feedback completely and change nothing.',
        ],
        bestIndex: 2,
        cheerMessage: 'Smart move! Actionable signal beats emotional noise.',
        explanation: 'Extracting one clear adjustment lets you grow from the note without carrying unnecessary self-blame.',
        optionJustifications: [
          'Re-reading harsh phrasing spirals into self-blame instead of helping you spot what is actually useful.',
          'Replying defensively while heated escalates conflict before you have processed the core point.',
          'Great approach! Extracting one concrete adjustment lets you improve without absorbing the sting.',
          'Ignoring all feedback throws away useful clues that could make your next deliverable stronger.',
        ],
        sceneKind: ScenarioSceneKind.confidenceSteps,
      ),
      ScenarioQuestion(
        questionIndex: 3,
        situation: 'A teammate asks you to take on extra work when your plate is already at capacity.',
        options: [
          'Say "Sure, no problem" and sacrifice your sleep.',
          'Respond warmly with your current priorities and offer a realistic slot tomorrow.',
          'Ignore the message hoping they ask someone else.',
          'Say no abruptly without explanation.',
        ],
        bestIndex: 1,
        cheerMessage:
            'Spot on! Respectful trade-offs protect both quality and trust.',
        explanation: 'Sharing capacity transparently lets teammates collaborate on timing without burning you out.',
        optionJustifications: [
          'Overcommitting quietly harms your wellbeing and puts your existing deadlines at risk.',
          'Great choice! Sharing your current priorities warmly keeps trust high while protecting your capacity.',
          'Ignoring the request leaves your teammate blocked and unsure whether you saw it.',
          'An abrupt refusal without context can feel dismissive when a brief trade-off solves it smoothly.',
        ],
        sceneKind: ScenarioSceneKind.calendarBlocks,
      ),
    ];
  }

  static List<ScenarioQuestion> _skillsQuestions(String pathKey) {
    final q1Situation = switch (pathKey) {
      'communicate' =>
        'You need to update your team on a blocker during a quick standup.',
      'habits' => 'You missed yesterday’s routine and feel tempted to abandon the habit altogether.',
      _ => 'Your calendar is packed with meetings and your most important deliverable has no slot.',
    };

    return [
      ScenarioQuestion(
        questionIndex: 1,
        situation: q1Situation,
        options: [
          'Open with a one-sentence headline, key context, and the exact decision needed.',
          'Walk chronologically through every detail from the past three days.',
          'Wait until Friday to mention the blocker.',
          'Hope someone guesses what you need.',
        ],
        bestIndex: 0,
        cheerMessage: 'Crisp and clear! Headlines help everyone move faster.',
        explanation: 'Leading with the headline and ask respects attention and gets blockers resolved immediately.',
        optionJustifications: [
          'Spot on! Opening with the headline and exact ask helps teammates act immediately without confusion.',
          'A long chronological backstory buries the actual blocker until everyone has tuned out.',
          'Waiting until Friday lets a small blocker turn into a missed milestone.',
          'Hoping others guess what you need leaves everyone unclear on next ownership.',
        ],
        sceneKind: ScenarioSceneKind.meetingTable,
      ),
      const ScenarioQuestion(
        questionIndex: 2,
        situation: 'A big project feels overwhelming, so you keep putting off the very first step.',
        options: [
          'Wait for a completely free four-hour block next week.',
          'Start with a messy starter outline attached to your morning routine.',
          'Reorganize your folder colors instead of drafting.',
          'Tell yourself you work better under last-minute panic.',
        ],
        bestIndex: 1,
        cheerMessage: 'Great start! Small anchors beat waiting for perfection.',
        explanation: 'Shrink the first step and attach it to an existing cue so starting becomes automatic.',
        optionJustifications: [
          'Waiting for a mythical four-hour free block usually keeps big projects stuck indefinitely.',
          'Awesome! A messy starter outline anchored to a daily cue beats procrastination right away.',
          'Busywork like tidying folders feels productive while avoiding the real core task.',
          'Relying on last-minute panic spikes stress and leaves zero room for thoughtful review.',
        ],
        sceneKind: ScenarioSceneKind.calendarBlocks,
      ),
      const ScenarioQuestion(
        questionIndex: 3,
        situation: 'You notice your afternoon energy dipping right before your last focused task.',
        options: [
          'Keep scrolling social feeds at your desk.',
          'Take a brief walk or water break, then knock out one defined micro-step.',
          'Open five unrelated tabs at once.',
          'Skip your break and force through unfocused.',
        ],
        bestIndex: 1,
        cheerMessage:
            'Awesome finish! A brief reset + micro-step wins the day.',
        explanation: 'A short physical reset clears mental fatigue far better than passive scrolling.',
        optionJustifications: [
          'Scrolling feeds floods your brain with extra stimulation and leaves you even more drained.',
          'Spot on! Stepping away briefly plus tackling one clear micro-step restores energy fast.',
          'Opening five unrelated tabs scatters attention even further when energy is already low.',
          'Forcing through depleted focus produces slow, error-prone work.',
        ],
        sceneKind: ScenarioSceneKind.buzzingPhoneDesk,
      ),
    ];
  }

  static ({List<ToolResource> tools, List<VideoResource> videos}) resourcesFor(
    Level4Problem problem,
    String? selectedGoalId,
  ) {
    final goals = goalOptionsFor(problem);
    final chosen = goals.firstWhere(
      (g) => g.id == selectedGoalId,
      orElse: () => goals.first,
    );

    if (problem.id == 'l4_improve_focus' ||
        problem.id == 'l4_deep_work_noise' ||
        chosen.pathKey == 'focus') {
      return const (
        tools: [
          ToolResource(
            id: 'tool_distraction_lock',
            title: '25-Minute Sprint Card',
            helpsWith: 'Helps you lock in one clear task and silence chat & phone triggers before starting.',
            durationLabel: '2 min tool',
            icon: Icons.timer_outlined,
            steps: [
              'Write one single concrete outcome for the next 25 minutes.',
              'Put your phone in another room or Do Not Disturb mode.',
              'Keep a blank scratchpad beside you to park sudden stray thoughts.',
            ],
            practiceHint: 'Type the single task you want to finish next...',
            templateExample: 'Draft the 3-bullet update without opening Slack.',
          ),
          ToolResource(
            id: 'tool_context_park',
            title: 'Distraction Parking Pad',
            helpsWith: 'Lets you capture mid-task requests in seconds without derailing your current flow.',
            durationLabel: '1 min tool',
            icon: Icons.edit_note_rounded,
            steps: [
              'Pause for 2 seconds when an alert pulls your eyes.',
              'Jot only the name + topic on one line so your brain stops holding it.',
              'Return cleanly until the sprint timer chimes.',
            ],
            practiceHint: 'List one interruption you can park until 4:00 PM...',
            templateExample: 'Reply to Priya about staging links after sprint.',
          ),
          ToolResource(
            id: 'tool_energy_reset',
            title: '90-Second Energy Reset',
            helpsWith: 'Clears afternoon mental fog fast so you finish important work cleanly.',
            durationLabel: '2 min tool',
            icon: Icons.bolt_rounded,
            steps: [
              'Stand up away from your screen and roll your shoulders back.',
              'Drink a glass of water and pick one tiny starter line.',
              'Start a 10-minute gentle warm-up block.',
            ],
            practiceHint: 'Note your go-to physical reset trigger...',
            templateExample:
                'Step onto the balcony for 90s before deck polish.',
          ),
        ],
        videos: [
          VideoResource(
            id: 'vid_phone_cue',
            title: 'How Out-of-Sight Doubles Focus',
            helpsWith: 'Shows a quick desk-layout swap that cuts unconscious phone pickups in half.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 42,
            accentColor: Color(0xFF4475D7),
            captionCues: [
              '0:00 — Even a face-down phone steals subtle attention.',
              '0:14 — Move it 6 feet away before opening your doc.',
              '0:28 — Your brain settles into flow 2x faster.',
            ],
          ),
          VideoResource(
            id: 'vid_parking_thoughts',
            title: 'The 5-Second Thought Parking Trick',
            helpsWith: 'Demonstrates how to write down interruptions without losing your train of thought.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 38,
            accentColor: Color(0xFF173883),
            captionCues: [
              '0:00 — Switching tabs costs up to 15 minutes of recovery.',
              '0:12 — Write a 4-word reminder instead of replying right away.',
              '0:26 — Batch responses when your sprint ends.',
            ],
          ),
          VideoResource(
            id: 'vid_micro_start',
            title: 'Beat Procrastination with a 2-Min Entry',
            helpsWith: 'Teaches a low-friction opening move when a task feels too heavy to begin.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 45,
            accentColor: Color(0xFFF2432C),
            captionCues: [
              '0:00 — Big ambiguous goals trigger avoidance.',
              '0:15 — Shrink the start to a 2-minute ugly draft.',
              '0:30 — Momentum creates clarity once you begin.',
            ],
          ),
        ],
      );
    }

    if (problem.category == 'Career Direction') {
      return const (
        tools: [
          ToolResource(
            id: 'tool_energy_audit',
            title: 'Work Energy Audit Matrix',
            helpsWith: 'Helps you spot which daily tasks give you energy vs silently drain you.',
            durationLabel: '3 min tool',
            icon: Icons.tune_rounded,
            steps: [
              'List 3 tasks from the past week that flew by effortlessly.',
              'Note 2 tasks you kept postponing and why they drained you.',
              'Circle the shared pattern pointing to your next ideal role.',
            ],
            practiceHint:
                'Name one task this week that gave you real energy...',
            templateExample: 'Mapping messy user feedback into a crisp spec.',
          ),
          ToolResource(
            id: 'tool_coffee_ask',
            title: '3-Line Peer Chat Outreach',
            helpsWith: 'Gives you a warm, non-awkward message template to ask someone about their role.',
            durationLabel: '2 min tool',
            icon: Icons.chat_bubble_outline_rounded,
            steps: [
              'Pick one person doing work you are curious about.',
              'Reference one specific project of theirs you appreciated.',
              'Ask a single focused 15-minute question.',
            ],
            practiceHint: 'Draft your first curiosity outreach line...',
            templateExample: 'Hi Maya — loved how you ran the Q3 launch review. Could I ask 2 quick questions about PMM?',
          ),
          ToolResource(
            id: 'tool_role_experiment',
            title: '7-Day Low-Risk Role Test',
            helpsWith: 'Helps you test a career hypothesis in small steps before making a big jump.',
            durationLabel: '2 min tool',
            icon: Icons.science_outlined,
            steps: [
              'Pick one skill from your target role to volunteer on this week.',
              'Shadow one meeting or review one real artifact.',
              'Write down whether you want more or less of that work.',
            ],
            practiceHint: 'Write your small 7-day career test...',
            templateExample:
                'Volunteer to co-present Friday customer insights.',
          ),
        ],
        videos: [
          VideoResource(
            id: 'vid_task_clues',
            title: 'Read Your Calendar for Career Clues',
            helpsWith: 'Reveals how two weeks of calendar events point toward the right role fit.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 44,
            accentColor: Color(0xFF4475D7),
            captionCues: [
              '0:00 — Job titles lie; daily tasks tell the truth.',
              '0:15 — Color-code last week by energy gained vs drained.',
              '0:30 — Look for roles centered on your green blocks.',
            ],
          ),
          VideoResource(
            id: 'vid_mentor_questions',
            title: '3 Questions That Unlock Honest Advice',
            helpsWith: 'Helps you get specific real-world answers instead of generic career tips.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 40,
            accentColor: Color(0xFF173883),
            captionCues: [
              '0:00 — Skip "what is your day like?"',
              '0:13 — Ask "what part of this role surprised you most?"',
              '0:27 — Follow up on skills that actually move the needle.',
            ],
          ),
        ],
      );
    }

    return const (
      tools: [
        ToolResource(
          id: 'tool_headline_builder',
          title: '1-Sentence Headline Builder',
          helpsWith: 'Helps you open any meeting or update with crisp context and a clear ask.',
          durationLabel: '2 min tool',
          icon: Icons.record_voice_over_outlined,
          steps: [
            'Context: State the goal or ticket in under 8 words.',
            'Signal: Share the single biggest blocker or update.',
            'Ask: Name the exact decision or feedback needed today.',
          ],
          practiceHint: 'Write your one-sentence opening headline...',
          templateExample: 'API auth is ready, blocked on QA sign-off — need approval today.',
        ),
        ToolResource(
          id: 'tool_pause_anchor',
          title: 'Confident 2-Second Pause Cue',
          helpsWith: 'Helps you slow down rushed speech and sound calm under tough questions.',
          durationLabel: '2 min tool',
          icon: Icons.self_improvement_rounded,
          steps: [
            'Drop your shoulders and exhale silently before answering.',
            'Count "one, two" mentally to organize your first phrase.',
            'Deliver one headline sentence first, then pause.',
          ],
          practiceHint: 'Note your anchor phrase when caught off guard...',
          templateExample:
              'Great question — here is how I would frame it first:',
        ),
        ToolResource(
          id: 'tool_prep_checklist',
          title: 'Pre-Meeting Win Card',
          helpsWith: 'Prepares one thoughtful contribution in 3 minutes so speaking up feels natural.',
          durationLabel: '3 min tool',
          icon: Icons.fact_check_outlined,
          steps: [
            'Read the agenda goal and identify one open decision.',
            'Jot a single question or supporting data point.',
            'Share your point within the first 10 minutes.',
          ],
          practiceHint: 'Jot the point you want to raise next...',
          templateExample:
              'Ask whether onboarding copy can ship behind a toggle.',
        ),
      ],
      videos: [
        VideoResource(
          id: 'vid_standup_formula',
          title: '30-Second Blocker Update Formula',
          helpsWith: 'Walks through a fast structure so teammates listen and act immediately.',
          creator: 'ConfiCircle Shorts',
          durationSeconds: 36,
          accentColor: Color(0xFF4475D7),
          captionCues: [
            '0:00 — Lead with the outcome impact, not every debug step.',
            '0:12 — Name who you need help from explicitly.',
            '0:24 — Save deep technical details for a thread after.',
          ],
        ),
        VideoResource(
          id: 'vid_confident_pause',
          title: 'Why a 2-Second Pause Builds Authority',
          helpsWith: 'Shows how pausing before speaking makes ideas land with more confidence.',
          creator: 'ConfiCircle Shorts',
          durationSeconds: 45,
          accentColor: Color(0xFF173883),
          captionCues: [
            '0:00 — Rushing signals nervousness even when you are right.',
            '0:15 — Breathe once, then start with your headline.',
            '0:32 — Watch the room lean in when you slow down.',
          ],
        ),
        VideoResource(
          id: 'vid_pushback_script',
          title: 'Friendly Pushback Without Friction',
          helpsWith: 'Models calm phrases for protecting priorities when scope creeps.',
          creator: 'ConfiCircle Shorts',
          durationSeconds: 48,
          accentColor: Color(0xFFF2432C),
          captionCues: [
            '0:00 — Acknowledge the priority before naming the trade-off.',
            '0:16 — "Yes, if we shift X to next week—does that work?"',
            '0:34 — Shared choices preserve trust and focus.',
          ],
        ),
      ],
    );
  }

  static ToolResource findTool(
    Level4Problem problem,
    String? selectedGoalId,
    String toolId,
  ) {
    final list = resourcesFor(problem, selectedGoalId).tools;
    return list.firstWhere((t) => t.id == toolId, orElse: () => list.first);
  }

  static VideoResource findVideo(
    Level4Problem problem,
    String? selectedGoalId,
    String videoId,
  ) {
    final list = resourcesFor(problem, selectedGoalId).videos;
    return list.firstWhere((v) => v.id == videoId, orElse: () => list.first);
  }
}

/// Practical interactive tool displayed on Screen 016 and opened on Screen 017.
class ToolResource {
  const ToolResource({
    required this.id,
    required this.title,
    required this.helpsWith,
    required this.durationLabel,
    required this.icon,
    required this.steps,
    required this.practiceHint,
    required this.templateExample,
  });

  final String id;
  final String title;
  final String helpsWith;
  final String durationLabel;
  final IconData icon;
  final List<String> steps;
  final String practiceHint;
  final String templateExample;
}

/// Curated YouTube Short item displayed on Screen 016 and played on Screen 018.
class VideoResource {
  const VideoResource({
    required this.id,
    required this.title,
    required this.helpsWith,
    required this.creator,
    required this.durationSeconds,
    required this.accentColor,
    required this.captionCues,
  });

  final String id;
  final String title;
  final String helpsWith;
  final String creator;
  final int durationSeconds;
  final Color accentColor;
  final List<String> captionCues;
}
