import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Visual art style mapped to each Level 4 problem tile and Screen 011 hero.
enum ProblemArtStyle {
  signpostDesk,
  calmBreathing,
  teamCommunication,
  confidenceGrowth,
  timeManagement,
  interviewPrep,
  deepFocus,
  habitTracker,
  feedbackTalk,
  boundariesShield,
  clientMeetingPrep,
  seniorPresentation,
  promotionLadder,
  performanceAppraisal,
}

/// Level 4 taxonomy problem statement item displayed on Screen 010 and
/// introduced on Screen 011 before stepping through Screens 012–021.
class Level4Problem {
  const Level4Problem({
    required this.id,
    required this.category,
    required this.statement,
    required this.takeaway,
    required this.durationLabel,
    required this.baseLikes,
    required this.artStyle,
    this.topicIcon = Icons.lightbulb_outline_rounded,
    this.hasScreen012 = true,
    this.problemCode,
    this.level1Area,
    this.level3Area,
    this.problemTitle,
    this.introduction,
    this.goalQuestion = 'What do you want?',
  });

  final String id;
  final String category;
  final String statement;
  final String takeaway;
  final String durationLabel;
  final int baseLikes;
  final ProblemArtStyle artStyle;
  final IconData topicIcon;
  final bool hasScreen012;
  final String? problemCode;
  final String? level1Area;
  final String? level3Area;
  final String? problemTitle;
  final String? introduction;
  final String goalQuestion;

  List<int> get stepNumbers => hasScreen012
      ? const [12, 13, 14, 15, 16, 19, 20, 21]
      : const [13, 14, 15, 16, 19, 20, 21];

  int get totalDots => hasScreen012 ? 7 : 6;

  /// Maps walkthrough route step numbers 1-by-1 onto the 6 or 7 progress dots.
  /// Screens 012..020 step across dots `0..totalDots-1` sequentially; Screen 021
  /// returns `totalDots` so all dots appear completed dark blue.
  int dotIndexForStep(int stepNumber) {
    final base = switch (stepNumber) {
      12 => 0,
      13 => 1,
      14 => 2,
      15 => 3,
      16 || 17 || 18 => 4,
      19 => 5,
      20 => 6,
      _ => 7,
    };
    return hasScreen012 ? base : math.max(0, base - 1);
  }
}

/// Per-problem walkthrough tracking state across Screen 010, Screen 011, and 012–021.
class ProblemProgress {
  const ProblemProgress({
    this.highestDotCompleted = 0,
    this.lastScreenNumber,
    this.hasEverCompleted = false,
  });

  final int highestDotCompleted;
  final int? lastScreenNumber;
  final bool hasEverCompleted;

  ProblemProgress copyWith({
    int? highestDotCompleted,
    int? lastScreenNumber,
    bool clearLastScreen = false,
    bool? hasEverCompleted,
  }) {
    return ProblemProgress(
      highestDotCompleted: highestDotCompleted ?? this.highestDotCompleted,
      lastScreenNumber: clearLastScreen
          ? null
          : (lastScreenNumber ?? this.lastScreenNumber),
      hasEverCompleted: hasEverCompleted ?? this.hasEverCompleted,
    );
  }
}

/// Curated Level 4 catalog + deterministic infinite generator for logged-in browsing.
abstract final class ProblemCatalog {
  static const List<Level4Problem> baseProblems = [
    Level4Problem(
      id: 'p001_important_client_meeting',
      problemCode: 'P001',
      level1Area: 'Work & Career',
      category: 'Communication',
      level3Area: 'Managing nervousness in high-stakes work situations',
      problemTitle: 'Preparing for an important client meeting',
      statement: 'I feel nervous before an important client meeting.',
      introduction:
          'Prepare for a client meeting where you want to stay calm and think clearly. Practise what to do before the meeting and how to respond when a question catches you off guard.',
      takeaway:
          'Give yourself a little structure before the call and a moment to think during it.',
      durationLabel: '5 min',
      baseLikes: 264,
      artStyle: ProblemArtStyle.clientMeetingPrep,
      topicIcon: Icons.support_agent_rounded,
      hasScreen012: false,
      goalQuestion: '',
    ),
    Level4Problem(
      id: 'p002_presenting_senior_leaders',
      problemCode: 'P002',
      level1Area: 'Work & Career',
      category: 'Communication',
      level3Area: 'Managing nervousness in high-stakes work situations',
      problemTitle: 'Presenting to senior clients or leaders',
      statement:
          'I am extremely afraid and tremble before presenting in front of senior clients or the leadership team.',
      introduction:
          'Presenting to senior clients or leaders can feel intimidating. Choose what you want to achieve, then practise with workplace scenarios and explore resources that fit your goal.',
      takeaway:
          'A clear goal helps you choose what to practise before your next presentation.',
      durationLabel: '6 min',
      baseLikes: 384,
      artStyle: ProblemArtStyle.seniorPresentation,
      topicIcon: Icons.present_to_all_rounded,
      hasScreen012: true,
      goalQuestion: 'What would you like to achieve?',
    ),
    Level4Problem(
      id: 'p003_preparing_for_promotion',
      problemCode: 'P003',
      level1Area: 'Work & Career',
      category: 'Career Growth',
      level3Area: 'Career progression and performance appraisal',
      problemTitle: 'Preparing for promotion',
      statement: 'I want to be promoted to the next level.',
      introduction:
          'Choose what you want the promotion to make possible. Practise gathering evidence and discussing that goal with your manager.',
      takeaway:
          'Connect the next level to the responsibilities, decisions or outcomes you want to take on.',
      durationLabel: '6 min',
      baseLikes: 342,
      artStyle: ProblemArtStyle.promotionLadder,
      topicIcon: Icons.stairs_rounded,
      hasScreen012: true,
      goalQuestion: 'What would you like to achieve?',
    ),
    Level4Problem(
      id: 'p004_performance_appraisal',
      problemCode: 'P004',
      level1Area: 'Work & Career',
      category: 'Career Growth',
      level3Area: 'Career progression and performance appraisal',
      problemTitle: 'Preparing for a performance appraisal',
      statement: 'I want a better performance appraisal rating.',
      introduction:
          'Prepare to discuss performance and understand how the appraisal may affect pay or a bonus. Focus on the criteria you can check, results you can show and deadlines you can act on.',
      takeaway:
          'Connect evidence to the rating criteria and confirm how compensation decisions are made.',
      durationLabel: '5 min',
      baseLikes: 296,
      artStyle: ProblemArtStyle.performanceAppraisal,
      topicIcon: Icons.fact_check_rounded,
      hasScreen012: false,
      goalQuestion: '',
    ),
    Level4Problem(
      id: 'l4_career_clarity',
      category: 'Career Direction',
      statement:
          'I would like more clarity on how to choose the right job and career for myself.',
      takeaway:
          'Map what energizes you against real role signals before making your next move.',
      durationLabel: '5 min',
      baseLikes: 248,
      artStyle: ProblemArtStyle.signpostDesk,
      topicIcon: Icons.explore_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_manage_stress',
      category: 'Personal & Emotional',
      statement: 'I would like to manage stress more effectively.',
      takeaway: 'Reset your nervous system in under two minutes with a repeatable trigger audit.',
      durationLabel: '4 min',
      baseLikes: 312,
      artStyle: ProblemArtStyle.calmBreathing,
      topicIcon: Icons.spa_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_communication_skills',
      category: 'Skills & Habits',
      statement: 'I would like to improve my overall communication skills.',
      takeaway: 'Lead every update with context, headline, and one clear ask so listeners stay aligned.',
      durationLabel: '6 min',
      baseLikes: 419,
      artStyle: ProblemArtStyle.teamCommunication,
      topicIcon: Icons.forum_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_build_confidence',
      category: 'Personal Growth',
      statement: 'I would like to build greater confidence in myself.',
      takeaway: 'Shift self-doubt by collecting concrete evidence of past wins before high-stakes moments.',
      durationLabel: '5 min',
      baseLikes: 504,
      artStyle: ProblemArtStyle.confidenceGrowth,
      topicIcon: Icons.trending_up_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_time_management',
      category: 'Skills & Habits',
      statement: 'I would like to manage my time more effectively.',
      takeaway: 'Protect your top two focus blocks daily instead of reacting to every inbox ping.',
      durationLabel: '4 min',
      baseLikes: 187,
      artStyle: ProblemArtStyle.timeManagement,
      topicIcon: Icons.event_note_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_interview_prep',
      category: 'Career Direction',
      statement:
          'I would like to prepare effectively for an impactful interview.',
      takeaway: 'Turn three real stories into crisp outcome-first answers interviewers remember.',
      durationLabel: '7 min',
      baseLikes: 362,
      artStyle: ProblemArtStyle.interviewPrep,
      topicIcon: Icons.record_voice_over_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_improve_focus',
      category: 'Skills & Habits',
      statement: 'I would like to improve my focus.',
      takeaway: 'Reduce context switching with single-task sprints and clean stopping cues.',
      durationLabel: '4 min',
      baseLikes: 291,
      artStyle: ProblemArtStyle.deepFocus,
      topicIcon: Icons.center_focus_strong_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_useful_habits',
      category: 'Skills & Habits',
      statement:
          'I would like to build useful habits and maintain them consistently.',
      takeaway: 'Anchor one tiny habit onto an existing daily routine to keep streaks alive.',
      durationLabel: '5 min',
      baseLikes: 336,
      artStyle: ProblemArtStyle.habitTracker,
      topicIcon: Icons.checklist_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_speak_meetings',
      category: 'Skills & Habits',
      statement: 'I get nervous speaking up in group meetings and hesitate to share ideas.',
      takeaway: 'Prepare one concise question or headline before the call to break the silence early.',
      durationLabel: '5 min',
      baseLikes: 445,
      artStyle: ProblemArtStyle.teamCommunication,
      topicIcon: Icons.campaign_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_tough_feedback',
      category: 'Leadership & Influence',
      statement: 'I find it hard to give honest constructive feedback without sounding harsh.',
      takeaway: 'Pair specific observed behavior with shared team impact so feedback lands safely.',
      durationLabel: '6 min',
      baseLikes: 215,
      artStyle: ProblemArtStyle.feedbackTalk,
      topicIcon: Icons.rate_review_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_set_boundaries',
      category: 'Personal & Emotional',
      statement: 'I struggle to say no to extra requests and end up stretched too thin.',
      takeaway: 'Offer a clear trade-off timeline instead of a vague yes when capacity is full.',
      durationLabel: '4 min',
      baseLikes: 378,
      artStyle: ProblemArtStyle.boundariesShield,
      topicIcon: Icons.shield_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_imposter_feelings',
      category: 'Personal Growth',
      statement: 'I feel like an imposter around senior peers even when my work is strong.',
      takeaway:
          'Separate unfamiliarity with a new level from lack of capability.',
      durationLabel: '5 min',
      baseLikes: 488,
      artStyle: ProblemArtStyle.confidenceGrowth,
      topicIcon: Icons.auto_awesome_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_promotion_case',
      category: 'Career Direction',
      statement: 'I want to make a clear, compelling case for a promotion or role growth.',
      takeaway: 'Document measurable business outcomes quarterly rather than waiting for review week.',
      durationLabel: '6 min',
      baseLikes: 267,
      artStyle: ProblemArtStyle.signpostDesk,
      topicIcon: Icons.workspace_premium_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_stakeholder_alignment',
      category: 'Leadership & Influence',
      statement: 'I need practical ways to align stakeholders who disagree on priorities.',
      takeaway: 'Surface shared success metrics first before debating execution trade-offs.',
      durationLabel: '6 min',
      baseLikes: 194,
      artStyle: ProblemArtStyle.teamCommunication,
      topicIcon: Icons.handshake_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_overthinking_decisions',
      category: 'Personal & Emotional',
      statement: 'I overthink important career choices and delay taking the first step.',
      takeaway: 'Run a small reversible experiment whenever perfection stalls movement.',
      durationLabel: '5 min',
      baseLikes: 329,
      artStyle: ProblemArtStyle.calmBreathing,
      topicIcon: Icons.psychology_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_executive_presence',
      category: 'Personal Growth',
      statement: 'I want to project calmer authority and clarity when presenting updates.',
      takeaway: 'Pause for one full breath after your opening headline to invite attention.',
      durationLabel: '5 min',
      baseLikes: 274,
      artStyle: ProblemArtStyle.interviewPrep,
      topicIcon: Icons.co_present_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_procrastination_loop',
      category: 'Skills & Habits',
      statement: 'I keep postponing complex tasks until deadlines create unnecessary stress.',
      takeaway: 'Break ambiguous deliverables into one small ugly first draft.',
      durationLabel: '4 min',
      baseLikes: 356,
      artStyle: ProblemArtStyle.habitTracker,
      topicIcon: Icons.rocket_launch_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_role_transition',
      category: 'Career Direction',
      statement: 'I am stepping into a new team or role and want a confident first 30 days.',
      takeaway:
          'Listen to key partners early and pick one high-trust quick win.',
      durationLabel: '6 min',
      baseLikes: 209,
      artStyle: ProblemArtStyle.signpostDesk,
      topicIcon: Icons.route_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_receive_criticism',
      category: 'Personal & Emotional',
      statement: 'Critical feedback lingers in my head for days and hurts my momentum.',
      takeaway: 'Extract one actionable adjustment from feedback and release the emotional tone.',
      durationLabel: '4 min',
      baseLikes: 281,
      artStyle: ProblemArtStyle.feedbackTalk,
      topicIcon: Icons.balance_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_deep_work_noise',
      category: 'Skills & Habits',
      statement: 'Constant notifications and chat messages break my concentration throughout the day.',
      takeaway: 'Batch message checks so deep thinking stays uninterrupted.',
      durationLabel: '5 min',
      baseLikes: 317,
      artStyle: ProblemArtStyle.deepFocus,
      topicIcon: Icons.notifications_off_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_delegate_work',
      category: 'Leadership & Influence',
      statement: 'I hesitate to delegate tasks because it feels faster to just finish them myself.',
      takeaway: 'Define expected outcomes and checkpoints upfront so ownership transfers cleanly.',
      durationLabel: '5 min',
      baseLikes: 173,
      artStyle: ProblemArtStyle.timeManagement,
      topicIcon: Icons.diversity_3_rounded,
      hasScreen012: true,
    ),
    Level4Problem(
      id: 'l4_networking_awkward',
      category: 'Career Direction',
      statement: 'Reaching out to people outside my team feels awkward and transactional.',
      takeaway: 'Lead with genuine curiosity about a shared problem rather than asking for favors.',
      durationLabel: '4 min',
      baseLikes: 242,
      artStyle: ProblemArtStyle.interviewPrep,
      topicIcon: Icons.hub_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_work_life_switch',
      category: 'Personal & Emotional',
      statement: 'I struggle to switch off mentally after work and feel drained the next morning.',
      takeaway: 'Close each day with a brief shutdown list to park tomorrow’s loose ends.',
      durationLabel: '4 min',
      baseLikes: 398,
      artStyle: ProblemArtStyle.boundariesShield,
      topicIcon: Icons.nights_stay_rounded,
      hasScreen012: false,
    ),
    Level4Problem(
      id: 'l4_negotiate_scope',
      category: 'Leadership & Influence',
      statement: 'I want to negotiate realistic timelines and compensation without feeling guilty.',
      takeaway: 'Anchor requests to concrete value delivered and market benchmarks calmly.',
      durationLabel: '6 min',
      baseLikes: 311,
      artStyle: ProblemArtStyle.confidenceGrowth,
      topicIcon: Icons.gavel_rounded,
      hasScreen012: true,
    ),
  ];

  static const List<
    ({String category, String prefix, ProblemArtStyle style, IconData icon})
  >
  _infiniteTemplates = [
    (
      category: 'Career Direction',
      prefix: 'I want practical clarity on navigating',
      style: ProblemArtStyle.signpostDesk,
      icon: Icons.explore_rounded,
    ),
    (
      category: 'Personal & Emotional',
      prefix: 'I want a steadier way to stay calm during',
      style: ProblemArtStyle.calmBreathing,
      icon: Icons.spa_rounded,
    ),
    (
      category: 'Skills & Habits',
      prefix: 'I want to build a sharper daily habit for',
      style: ProblemArtStyle.habitTracker,
      icon: Icons.checklist_rounded,
    ),
    (
      category: 'Personal Growth',
      prefix: 'I want to grow stronger confidence around',
      style: ProblemArtStyle.confidenceGrowth,
      icon: Icons.trending_up_rounded,
    ),
    (
      category: 'Leadership & Influence',
      prefix: 'I want to influence decisions more clearly during',
      style: ProblemArtStyle.teamCommunication,
      icon: Icons.forum_rounded,
    ),
    (
      category: 'Skills & Habits',
      prefix: 'I want to protect deep focus while handling',
      style: ProblemArtStyle.deepFocus,
      icon: Icons.center_focus_strong_rounded,
    ),
  ];

  static const List<String> _infiniteTopics = [
    'cross-functional roadmap reviews',
    'unclear manager expectations',
    'high-visibility sprint demos',
    'ambiguous new project briefs',
    'peer disagreements on strategy',
    'quarterly career growth check-ins',
    'competing urgent stakeholder requests',
    'recovering momentum after a setback',
    'preparing executive summary slides',
    'building trust with remote teammates',
    'stepping up into stretch leadership',
    'handling unexpected deadline shifts',
  ];

  /// Returns `count` Level 4 taxonomy problems (infinitely extensible when logged in).
  static List<Level4Problem> buildCatalogUpTo(int count) {
    final result = <Level4Problem>[];
    for (var i = 0; i < count; i++) {
      result.add(byIndex(i));
    }
    return result;
  }

  static Level4Problem byIndex(int index) {
    if (index < baseProblems.length) {
      return baseProblems[index];
    }
    final offset = index - baseProblems.length;
    final tpl = _infiniteTemplates[offset % _infiniteTemplates.length];
    final topic = _infiniteTopics[(offset * 5 + 3) % _infiniteTopics.length];
    final cycle = (offset ~/ _infiniteTopics.length) + 2;
    final suffix = cycle > 2 ? ' (Part $cycle)' : '';
    return Level4Problem(
      id: 'l4_inf_$index',
      category: tpl.category,
      statement: '${tpl.prefix} $topic$suffix.',
      takeaway:
          'Identify the smallest controllable action for $topic and test it before your next check-in.',
      durationLabel: '${4 + (index % 3)} min',
      baseLikes: 120 + ((index * 37) % 290),
      artStyle: tpl.style,
      topicIcon: tpl.icon,
      hasScreen012: index.isEven,
    );
  }

  static Level4Problem findById(String id) {
    for (final p in baseProblems) {
      if (p.id == id) return p;
    }
    if (id.startsWith('l4_inf_')) {
      final parsed = int.tryParse(id.substring('l4_inf_'.length));
      if (parsed != null && parsed >= baseProblems.length) {
        return byIndex(parsed);
      }
    }
    return baseProblems.first;
  }
}

class IsLoggedInNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void logIn() => state = true;
  void logOut() => state = false;
  void toggle() => state = !state;
}

class LikedProblemsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String problemId) {
    final next = Set<String>.from(state);
    if (!next.remove(problemId)) {
      next.add(problemId);
    }
    state = next;
  }
}

class ProblemProgressNotifier extends Notifier<Map<String, ProblemProgress>> {
  @override
  Map<String, ProblemProgress> build() => <String, ProblemProgress>{};

  /// Reopening a completed tile starts a fresh attempt while retaining its
  /// completion record (`hasEverCompleted`).
  void prepareFreshAttemptIfCompleted(String problemId) {
    final current = state[problemId];
    if (current == null || !current.hasEverCompleted) return;
    if (current.highestDotCompleted == 0 && current.lastScreenNumber == null) {
      return;
    }
    state = {
      ...state,
      problemId: current.copyWith(
        highestDotCompleted: 0,
        clearLastScreen: true,
        hasEverCompleted: true,
      ),
    };
  }

  void recordStepVisited({
    required String problemId,
    required int dotIndexCompleted,
    required int screenNumber,
  }) {
    final current = state[problemId] ?? const ProblemProgress();
    final nextHighest = dotIndexCompleted > current.highestDotCompleted
        ? dotIndexCompleted
        : current.highestDotCompleted;
    state = {
      ...state,
      problemId: current.copyWith(
        highestDotCompleted: nextHighest,
        lastScreenNumber: screenNumber,
      ),
    };
  }

  void markCompleted({required String problemId, required int totalDots}) {
    final current = state[problemId] ?? const ProblemProgress();
    state = {
      ...state,
      problemId: current.copyWith(
        highestDotCompleted: totalDots,
        lastScreenNumber: 21,
        hasEverCompleted: true,
      ),
    };
  }
}

class PendingTileCompletionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setPending(String problemId) => state = problemId;
  void clear() => state = null;
}

class ExploreCatalogCountNotifier extends Notifier<int> {
  @override
  int build() => 6;

  void loadNextBatch(bool isLoggedIn) {
    final next = state + 6;
    state = isLoggedIn ? next : (next > 20 ? 20 : next);
  }

  void ensureLoggedInBuffer() {
    if (state < 24) state = 24;
  }
}

class ExploreScrollOffsetNotifier extends Notifier<double> {
  @override
  double build() => 0.0;

  void save(double offset) => state = offset;
}

/// Persisted interactive choices & reveal state for a problem's walkthrough
/// across Screens 012–021 so navigating Back to Screen 011 retains state.
class WalkthroughSessionState {
  const WalkthroughSessionState({
    this.selectedGoalId,
    this.goalConfirmed = false,
    this.selectedOptionByStep = const <int, int>{},
    this.checkedSteps = const <int>{},
    this.actionWhat = '',
    this.actionDate,
    this.actionTimeLabel = '3:00 PM',
    this.actionSuccess = '',
    this.reminderEnabled = false,
    this.taskSaved = false,
    this.savedConfirmationMessage,
  });

  final String? selectedGoalId;
  final bool goalConfirmed;
  final Map<int, int> selectedOptionByStep;
  final Set<int> checkedSteps;
  final String actionWhat;
  final DateTime? actionDate;
  final String? actionTimeLabel;
  final String actionSuccess;
  final bool reminderEnabled;
  final bool taskSaved;
  final String? savedConfirmationMessage;

  WalkthroughSessionState copyWith({
    String? selectedGoalId,
    bool? goalConfirmed,
    Map<int, int>? selectedOptionByStep,
    Set<int>? checkedSteps,
    String? actionWhat,
    DateTime? actionDate,
    bool clearActionDate = false,
    String? actionTimeLabel,
    bool clearActionTime = false,
    String? actionSuccess,
    bool? reminderEnabled,
    bool? taskSaved,
    String? savedConfirmationMessage,
    bool clearSavedConfirmation = false,
  }) {
    return WalkthroughSessionState(
      selectedGoalId: selectedGoalId ?? this.selectedGoalId,
      goalConfirmed: goalConfirmed ?? this.goalConfirmed,
      selectedOptionByStep: selectedOptionByStep ?? this.selectedOptionByStep,
      checkedSteps: checkedSteps ?? this.checkedSteps,
      actionWhat: actionWhat ?? this.actionWhat,
      actionDate: clearActionDate ? null : (actionDate ?? this.actionDate),
      actionTimeLabel: clearActionTime
          ? null
          : (actionTimeLabel ?? this.actionTimeLabel),
      actionSuccess: actionSuccess ?? this.actionSuccess,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      taskSaved: taskSaved ?? this.taskSaved,
      savedConfirmationMessage: clearSavedConfirmation
          ? null
          : (savedConfirmationMessage ?? this.savedConfirmationMessage),
    );
  }
}

class WalkthroughSessionMapNotifier
    extends Notifier<Map<String, WalkthroughSessionState>> {
  @override
  Map<String, WalkthroughSessionState> build() =>
      <String, WalkthroughSessionState>{};

  void selectGoal(String problemId, String goalId) {
    final current = state[problemId] ?? const WalkthroughSessionState();
    final goalChanged = current.selectedGoalId != goalId;
    state = {
      ...state,
      problemId: current.copyWith(
        selectedGoalId: goalId,
        // Changing path resets question progress for the new path.
        selectedOptionByStep: goalChanged
            ? const <int, int>{}
            : current.selectedOptionByStep,
        checkedSteps: goalChanged ? const <int>{} : current.checkedSteps,
      ),
    };
  }

  void confirmGoal(String problemId) {
    final current = state[problemId] ?? const WalkthroughSessionState();
    state = {...state, problemId: current.copyWith(goalConfirmed: true)};
  }

  void selectAnswer({
    required String problemId,
    required int stepNumber,
    required int optionIndex,
  }) {
    final current = state[problemId] ?? const WalkthroughSessionState();
    if (current.checkedSteps.contains(stepNumber)) return;
    state = {
      ...state,
      problemId: current.copyWith(
        selectedOptionByStep: {
          ...current.selectedOptionByStep,
          stepNumber: optionIndex,
        },
      ),
    };
  }

  void checkAnswer({required String problemId, required int stepNumber}) {
    final current = state[problemId] ?? const WalkthroughSessionState();
    if (!current.selectedOptionByStep.containsKey(stepNumber)) return;
    state = {
      ...state,
      problemId: current.copyWith(
        checkedSteps: {...current.checkedSteps, stepNumber},
      ),
    };
  }

  void updateActionPlan({
    required String problemId,
    String? actionWhat,
    DateTime? actionDate,
    bool clearActionDate = false,
    String? actionTimeLabel,
    bool clearActionTime = false,
    String? actionSuccess,
  }) {
    final current = state[problemId] ?? const WalkthroughSessionState();
    state = {
      ...state,
      problemId: current.copyWith(
        actionWhat: actionWhat,
        actionDate: actionDate,
        clearActionDate: clearActionDate,
        actionTimeLabel: actionTimeLabel,
        clearActionTime: clearActionTime,
        actionSuccess: actionSuccess,
      ),
    };
  }

  void setReminderEnabled({required String problemId, required bool enabled}) {
    final current = state[problemId] ?? const WalkthroughSessionState();
    state = {...state, problemId: current.copyWith(reminderEnabled: enabled)};
  }

  void markTaskSaved({
    required String problemId,
    required String confirmationMessage,
  }) {
    final current = state[problemId] ?? const WalkthroughSessionState();
    state = {
      ...state,
      problemId: current.copyWith(
        taskSaved: true,
        savedConfirmationMessage: confirmationMessage,
      ),
    };
  }

  void clearSavedConfirmation(String problemId) {
    final current = state[problemId];
    if (current == null || current.savedConfirmationMessage == null) return;
    state = {
      ...state,
      problemId: current.copyWith(clearSavedConfirmation: true),
    };
  }

  void resetSession(String problemId) {
    if (!state.containsKey(problemId)) return;
    final next = Map<String, WalkthroughSessionState>.from(state)
      ..remove(problemId);
    state = next;
  }
}

/// Randomly selects either the female or male ConfiCircle avatar once per user
/// session and keeps that single avatar consistent across all walkthrough steps.
class UserAvatarGenderNotifier extends Notifier<bool> {
  @override
  bool build() => math.Random().nextBool();
}

final userIsMaleAvatarProvider =
    NotifierProvider<UserAvatarGenderNotifier, bool>(
      UserAvatarGenderNotifier.new,
    );

final walkthroughSessionMapProvider =
    NotifierProvider<
      WalkthroughSessionMapNotifier,
      Map<String, WalkthroughSessionState>
    >(WalkthroughSessionMapNotifier.new);

final isLoggedInProvider = NotifierProvider<IsLoggedInNotifier, bool>(
  IsLoggedInNotifier.new,
);

final likedProblemIdsProvider =
    NotifierProvider<LikedProblemsNotifier, Set<String>>(
      LikedProblemsNotifier.new,
    );

final problemProgressMapProvider =
    NotifierProvider<ProblemProgressNotifier, Map<String, ProblemProgress>>(
      ProblemProgressNotifier.new,
    );

final pendingTileCompletionIdProvider =
    NotifierProvider<PendingTileCompletionNotifier, String?>(
      PendingTileCompletionNotifier.new,
    );

final exploreCatalogCountProvider =
    NotifierProvider<ExploreCatalogCountNotifier, int>(
      ExploreCatalogCountNotifier.new,
    );

class ToolsScrollOffsetNotifier extends Notifier<Map<String, double>> {
  @override
  Map<String, double> build() => <String, double>{};

  void save(String problemId, double offset) {
    state = {...state, problemId: offset};
  }
}

final exploreScrollOffsetProvider =
    NotifierProvider<ExploreScrollOffsetNotifier, double>(
      ExploreScrollOffsetNotifier.new,
    );

final toolsScrollOffsetProvider =
    NotifierProvider<ToolsScrollOffsetNotifier, Map<String, double>>(
      ToolsScrollOffsetNotifier.new,
    );
