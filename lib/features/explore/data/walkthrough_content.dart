import 'dart:math' as math;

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
    this.isDefault = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String pathKey;
  final bool isDefault;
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
    this.fixedOptionOrder = true,
    this.questionId,
    this.wrongAnswerMessage,
    this.keyTakeaway,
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
  final bool fixedOptionOrder;
  final String? questionId;
  final String? wrongAnswerMessage;
  final String? keyTakeaway;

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

  /// Keeps A–D order when [fixedOptionOrder] is true; otherwise returns a
  /// deterministic non-identity permutation seeded by [questionId]/[situation]
  /// while mapping [bestIndex] and [optionJustifications] accurately.
  ScenarioQuestion resolvedOrder() {
    if (fixedOptionOrder || options.length < 2) return this;
    final seedSource = questionId ?? situation;
    var hash = 0;
    for (final unit in seedSource.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    final rng = math.Random(hash == 0 ? 17 : hash);
    final indices = List<int>.generate(options.length, (i) => i);
    indices.shuffle(rng);
    // Guarantee non-identity order when shuffling is enabled.
    var same = true;
    for (var i = 0; i < indices.length; i++) {
      if (indices[i] != i) {
        same = false;
        break;
      }
    }
    if (same && indices.length >= 2) {
      final first = indices.removeAt(0);
      indices.add(first);
    }
    final newOptions = [for (final i in indices) options[i]];
    final newJustifications = [
      for (final i in indices)
        i < optionJustifications.length ? optionJustifications[i] : explanation,
    ];
    final newBestIndex = indices.indexOf(bestIndex);
    return ScenarioQuestion(
      questionIndex: questionIndex,
      situation: situation,
      options: newOptions,
      bestIndex: newBestIndex,
      cheerMessage: cheerMessage,
      explanation: explanation,
      optionJustifications: newJustifications,
      sceneKind: sceneKind,
      fixedOptionOrder: true,
      questionId: questionId,
      wrongAnswerMessage: wrongAnswerMessage,
      keyTakeaway: keyTakeaway,
    );
  }
}

/// Action Plan guidance template loaded for Screens 019–020.
class ActionPlanTemplateSpec {
  const ActionPlanTemplateSpec({
    required this.templateId,
    required this.suggestedAction,
    required this.suggestedTimeframeText,
    required this.achievementValidationExample,
    required this.motivationalMessage,
    this.beforeActionCaption = 'Sketching a small, realistic step to try next',
    this.afterActionCaption = 'Step chosen — ready to put it on your calendar',
    this.recommendedDays = 7,
  });

  final String templateId;
  final String suggestedAction;
  final String suggestedTimeframeText;
  final String achievementValidationExample;
  final String motivationalMessage;
  final String beforeActionCaption;
  final String afterActionCaption;
  final int recommendedDays;
}

/// Completion and task-reminder copy loaded for Screen 021.
class CompletionMessageSpec {
  const CompletionMessageSpec({
    required this.templateId,
    required this.customOnscreenMessage,
    required this.taskSavedWithoutReminderMessage,
    required this.taskSavedWithReminderMessage,
  });

  final String templateId;
  final String customOnscreenMessage;
  final String taskSavedWithoutReminderMessage;
  final String taskSavedWithReminderMessage;
}

/// Deterministic, path-aware content provider for Screens 012–015.
abstract final class WalkthroughContentCatalog {
  static List<WalkthroughGoalOption> goalOptionsFor(Level4Problem problem) {
    if (problem.id == 'p001_important_client_meeting') {
      return const [
        WalkthroughGoalOption(
          id: 'L4G-P001-01',
          title:
              'I want to feel calm enough to listen, think clearly, and respond during the meeting.',
          subtitle: 'Feel calm and focused',
          pathKey: 'p001_g01',
          isDefault: true,
        ),
      ];
    }

    if (problem.id == 'p002_presenting_senior_leaders') {
      return const [
        WalkthroughGoalOption(
          id: 'L4G-P002-01',
          title: 'I want to come across as confident when I present to senior clients or the leadership team.',
          subtitle: 'Make a confident impression',
          pathKey: 'p002_g01',
        ),
        WalkthroughGoalOption(
          id: 'L4G-P002-02',
          title: 'I’m comfortable presenting on some topics. I want to feel more confident when I present on topics that currently make me nervous.',
          subtitle: 'Feel comfortable presenting on a wider range of topics',
          pathKey: 'p002_g02',
          isDefault: true,
        ),
        WalkthroughGoalOption(
          id: 'L4G-P002-03',
          title: 'I want to become a highly skilled presenter because it will help me grow in my career.',
          subtitle: 'Develop presentation skills for career growth',
          pathKey: 'p002_g03',
        ),
      ];
    }

    if (problem.id == 'p003_preparing_for_promotion') {
      return const [
        WalkthroughGoalOption(
          id: 'L4G-P003-01',
          title:
              'I’m already handling responsibilities that go beyond my current role. I want my title and level to reflect the work I’m doing.',
          subtitle: 'Get recognised for work already being done',
          pathKey: 'p003_g01',
          isDefault: true,
        ),
        WalkthroughGoalOption(
          id: 'L4G-P003-02',
          title:
              'I want more authority to make decisions about the work I’m responsible for.',
          subtitle: 'Have more say in decisions',
          pathKey: 'p003_g02',
        ),
        WalkthroughGoalOption(
          id: 'L4G-P003-03',
          title:
              'I want my work to influence priorities and improve outcomes beyond my immediate team.',
          subtitle: 'Make a wider impact',
          pathKey: 'p003_g03',
        ),
      ];
    }

    if (problem.id == 'p004_performance_appraisal') {
      return const [
        WalkthroughGoalOption(
          id: 'L4G-P004-01',
          title:
              'I want a rating that puts me in a better position for a pay increase or performance bonus.',
          subtitle: 'Improve my compensation',
          pathKey: 'p004_g01',
          isDefault: true,
        ),
      ];
    }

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
    final defaultGoal = goals.firstWhere(
      (g) => g.isDefault,
      orElse: () => goals.first,
    );
    final chosen = goals.firstWhere(
      (g) => g.id == selectedGoalId,
      orElse: () => defaultGoal,
    );

    if (problem.id == 'p001_important_client_meeting') {
      return _p001Questions()
          .map((q) => q.resolvedOrder())
          .toList(growable: false);
    }

    if (problem.id == 'p002_presenting_senior_leaders') {
      return _p002Questions(chosen.id)
          .map((q) => q.resolvedOrder())
          .toList(growable: false);
    }

    if (problem.id == 'p003_preparing_for_promotion') {
      return _p003Questions(chosen.id)
          .map((q) => q.resolvedOrder())
          .toList(growable: false);
    }

    if (problem.id == 'p004_performance_appraisal') {
      return _p004Questions()
          .map((q) => q.resolvedOrder())
          .toList(growable: false);
    }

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

  static List<ScenarioQuestion> _p002Questions(String goalMappingId) {
    return switch (goalMappingId) {
      'L4G-P002-01' => const [
        ScenarioQuestion(
          questionIndex: 1,
          questionId: 'Q-P002-01',
          situation: 'Senior clients are waiting to decide whether to approve a pilot. Your hands are shaking as you start. Which opening is most likely to convey confidence?',
          options: [
            'Start with the project history so there is time to settle in.',
            'Pause, look up and state the decision and your recommendation.',
            'Read the first slide exactly as written to avoid missing anything.',
            'Tell the audience how much work went into preparing the slides.',
          ],
          bestIndex: 1,
          cheerMessage: 'Great choice!',
          explanation: 'A pause and a clear recommendation show that you know where the conversation is going.',
          wrongAnswerMessage: 'Try an opening that tells the audience what decision is needed and where you stand.',
          keyTakeaway: 'Start with the decision and a clear recommendation.',
          optionJustifications: [
            'Try an opening that tells the audience what decision is needed and where you stand.',
            'A pause and a clear recommendation show that you know where the conversation is going.',
            'Try an opening that tells the audience what decision is needed and where you stand.',
            'Try an opening that tells the audience what decision is needed and where you stand.',
          ],
          sceneKind: ScenarioSceneKind.meetingTable,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 2,
          questionId: 'Q-P002-02',
          situation: 'Halfway through a leadership presentation, you lose your place. What is the clearest way to recover?',
          options: [
            'Repeat the last section from the start to find your place.',
            'Keep speaking while looking for the next point.',
            'Ask someone else to take over the next part.',
            'Pause, glance at your notes and state the next point in a short sentence.',
          ],
          bestIndex: 3,
          cheerMessage: 'Well handled!',
          explanation: 'A short pause gives you time to recover and helps listeners follow the next point.',
          wrongAnswerMessage: 'Give yourself a moment to find the next point before speaking again.',
          keyTakeaway: 'Use a pause and a short sentence to regain your place.',
          optionJustifications: [
            'Give yourself a moment to find the next point before speaking again.',
            'Give yourself a moment to find the next point before speaking again.',
            'Give yourself a moment to find the next point before speaking again.',
            'A short pause gives you time to recover and helps listeners follow the next point.',
          ],
          sceneKind: ScenarioSceneKind.confidenceSteps,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 3,
          questionId: 'Q-P002-03',
          situation: 'A senior client asks for a number you haven’t verified. Which response is most likely to build confidence in your judgement?',
          options: [
            'State what you can confirm and say when you’ll follow up with the number.',
            'Give a rough range without explaining where it came from.',
            'Show a related figure and leave the original question open.',
            'Ask to return to the question at the end, without checking who has the number.',
          ],
          bestIndex: 0,
          cheerMessage: 'Spot on!',
          explanation:
              'You give the client something reliable and a clear follow-up.',
          wrongAnswerMessage: 'A confident response can acknowledge a gap and give a specific commitment.',
          keyTakeaway: 'Communicate uncertainty with a clear follow-up.',
          optionJustifications: [
            'You give the client something reliable and a clear follow-up.',
            'A confident response can acknowledge a gap and give a specific commitment.',
            'A confident response can acknowledge a gap and give a specific commitment.',
            'A confident response can acknowledge a gap and give a specific commitment.',
          ],
          sceneKind: ScenarioSceneKind.meetingTable,
          fixedOptionOrder: true,
        ),
      ],
      'L4G-P002-03' => const [
        ScenarioQuestion(
          questionIndex: 1,
          questionId: 'Q-P002-07',
          situation: 'You want your presentation skills to help you take on more responsibility. What is the best first step for the next month?',
          options: [
            'Volunteer for every presentation opportunity without a practice focus.',
            'Choose one skill to improve and use it in two upcoming presentations.',
            'Start by redesigning all your slide templates.',
            'Collect general feedback at the end of the month.',
          ],
          bestIndex: 1,
          cheerMessage: 'Strong plan!',
          explanation: 'Practising one skill in real presentations gives you a way to see progress.',
          wrongAnswerMessage: 'Choose a specific capability and give yourself real opportunities to practise it.',
          keyTakeaway:
              'Build one presentation skill through repeated practice.',
          optionJustifications: [
            'Choose a specific capability and give yourself real opportunities to practise it.',
            'Practising one skill in real presentations gives you a way to see progress.',
            'Choose a specific capability and give yourself real opportunities to practise it.',
            'Choose a specific capability and give yourself real opportunities to practise it.',
          ],
          sceneKind: ScenarioSceneKind.careerCrossroads,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 2,
          questionId: 'Q-P002-08',
          situation: 'After a presentation, your colleague says, “That went well.” What follow-up would give you the most useful feedback?',
          options: [
            '“Which slide looked the most polished?”',
            '“Did I sound more confident than other presenters?”',
            '“What was my main recommendation, and where did I lose your attention?”',
            '“Would you give me an overall rating?”',
          ],
          bestIndex: 2,
          cheerMessage: 'Smart question!',
          explanation: 'This gives you evidence about what landed and what to change next time.',
          wrongAnswerMessage:
              'Ask a question that gives you an example you can act on.',
          keyTakeaway: 'Ask for feedback on a specific outcome or behaviour.',
          optionJustifications: [
            'Ask a question that gives you an example you can act on.',
            'Ask a question that gives you an example you can act on.',
            'This gives you evidence about what landed and what to change next time.',
            'Ask a question that gives you an example you can act on.',
          ],
          sceneKind: ScenarioSceneKind.meetingTable,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 3,
          questionId: 'Q-P002-09',
          situation: 'You’ve practised opening with the decision in two internal meetings. What next step would best support your career goal?',
          options: [
            'Use the skill in a higher-stakes update and ask for feedback on how clearly the decision came across.',
            'Keep rehearsing the same two openings until you can repeat them exactly.',
            'Add more slides to show that you can cover a larger topic.',
            'Wait until your next formal review to ask for another presentation opportunity.',
          ],
          bestIndex: 0,
          cheerMessage: 'Great step forward!',
          explanation: 'Applying the skill in a new setting helps you check whether it transfers.',
          wrongAnswerMessage: 'Look for a new opportunity to apply the skill and gather specific feedback.',
          keyTakeaway:
              'Use a more demanding setting to test and improve a skill.',
          optionJustifications: [
            'Applying the skill in a new setting helps you check whether it transfers.',
            'Look for a new opportunity to apply the skill and gather specific feedback.',
            'Look for a new opportunity to apply the skill and gather specific feedback.',
            'Look for a new opportunity to apply the skill and gather specific feedback.',
          ],
          sceneKind: ScenarioSceneKind.confidenceSteps,
          fixedOptionOrder: true,
        ),
      ],
      _ => const [
        ScenarioQuestion(
          questionIndex: 1,
          questionId: 'Q-P002-04',
          situation: 'You present product updates comfortably, but a finance slide makes you nervous. What would help you identify where to focus your practice?',
          options: [
            'Rehearse the product update a few more times.',
            'Spend the same amount of practice time on each slide.',
            'Note which finance points or likely questions you find hardest to explain.',
            'Ask a colleague to present the finance slide before identifying what worries you.',
          ],
          bestIndex: 2,
          cheerMessage: 'Exactly right!',
          explanation: 'Identifying the difficult points makes the next practice session more useful.',
          wrongAnswerMessage: 'Start with the specific topic, concept or question that makes the presentation harder.',
          keyTakeaway: 'Identify what makes a particular topic difficult.',
          optionJustifications: [
            'Start with the specific topic, concept or question that makes the presentation harder.',
            'Start with the specific topic, concept or question that makes the presentation harder.',
            'Identifying the difficult points makes the next practice session more useful.',
            'Start with the specific topic, concept or question that makes the presentation harder.',
          ],
          sceneKind: ScenarioSceneKind.calendarBlocks,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 2,
          questionId: 'Q-P002-05',
          situation: 'You understand the main idea of an unfamiliar topic, but you worry about explaining it to senior colleagues. What is your best next step?',
          options: [
            'Practise a plain-language explanation with a knowledgeable colleague and ask where it needs clarification.',
            'Add technical terms so the slides sound more authoritative.',
            'Memorise the full script before checking whether the explanation is clear.',
            'Reduce the slide detail without practising how to explain the topic.',
          ],
          bestIndex: 0,
          cheerMessage: 'Great choice!',
          explanation: 'A colleague can help you check both the accuracy and clarity of your explanation.',
          wrongAnswerMessage: 'Test your explanation with someone who can spot gaps before the presentation.',
          keyTakeaway: 'Practise the topic in plain language and check your understanding.',
          optionJustifications: [
            'A colleague can help you check both the accuracy and clarity of your explanation.',
            'Test your explanation with someone who can spot gaps before the presentation.',
            'Test your explanation with someone who can spot gaps before the presentation.',
            'Test your explanation with someone who can spot gaps before the presentation.',
          ],
          sceneKind: ScenarioSceneKind.meetingTable,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 3,
          questionId: 'Q-P002-06',
          situation: 'A first rehearsal on an unfamiliar topic felt difficult, but you explained the opening clearly. What is a useful next practice step?',
          options: [
            'Switch to a topic that you already find easy.',
            'Repeat the full deck exactly the same way every time.',
            'Jump to a full rehearsal with the senior audience.',
            'Rehearse the difficult section with a colleague and invite one follow-up question.',
          ],
          bestIndex: 3,
          cheerMessage: 'Well done!',
          explanation:
              'You build on what worked and add one manageable challenge.',
          wrongAnswerMessage: 'Build on the first rehearsal by increasing the difficulty in a specific way.',
          keyTakeaway: 'Add one new challenge at a time.',
          optionJustifications: [
            'Build on the first rehearsal by increasing the difficulty in a specific way.',
            'Build on the first rehearsal by increasing the difficulty in a specific way.',
            'Build on the first rehearsal by increasing the difficulty in a specific way.',
            'You build on what worked and add one manageable challenge.',
          ],
          sceneKind: ScenarioSceneKind.confidenceSteps,
          fixedOptionOrder: true,
        ),
      ],
    };
  }

  static List<ScenarioQuestion> _p001Questions() {
    return const [
      ScenarioQuestion(
        questionIndex: 1,
        questionId: 'Q-P001-01',
        situation:
            'The client call begins in ten minutes. You keep jumping between slides, emails and notes. What would help you settle and focus?',
        options: [
          'Review every slide in order, including the backup slides.',
          'Open the last email thread and reread the full exchange.',
          'Write down the decision needed, one key fact and one question, then close unrelated tabs.',
          'Run through your whole update aloud at meeting speed.',
        ],
        bestIndex: 2,
        cheerMessage: 'Great choice!',
        explanation:
            'A short reference card gives your attention somewhere useful to return.',
        wrongAnswerMessage:
            'Consider what this situation calls for. Prepare the few cues that help you listen and respond.',
        keyTakeaway: 'Prepare the few cues that help you listen and respond.',
        optionJustifications: [
          'Consider what this situation calls for. Prepare the few cues that help you listen and respond.',
          'Consider what this situation calls for. Prepare the few cues that help you listen and respond.',
          'A short reference card gives your attention somewhere useful to return.',
          'Consider what this situation calls for. Prepare the few cues that help you listen and respond.',
        ],
        sceneKind: ScenarioSceneKind.calendarBlocks,
        fixedOptionOrder: false,
      ),
      ScenarioQuestion(
        questionIndex: 2,
        questionId: 'Q-P001-02',
        situation:
            'The client raises a concern while you’re still thinking about your opening. What should you do first?',
        options: [
          'Pause and check your understanding by restating the concern briefly.',
          'Deliver your opening first so the planned agenda stays on track.',
          'Answer the concern that seems most likely and refine the answer if needed.',
          'Ask to cover all concerns together at the end.',
        ],
        bestIndex: 0,
        cheerMessage: 'Well handled!',
        explanation:
            'Restating the concern gives you time to think and checks that you heard it correctly.',
        wrongAnswerMessage:
            'Consider what this situation calls for. Listen, pause and confirm the concern before responding.',
        keyTakeaway:
            'Listen, pause and confirm the concern before responding.',
        optionJustifications: [
          'Restating the concern gives you time to think and checks that you heard it correctly.',
          'Consider what this situation calls for. Listen, pause and confirm the concern before responding.',
          'Consider what this situation calls for. Listen, pause and confirm the concern before responding.',
          'Consider what this situation calls for. Listen, pause and confirm the concern before responding.',
        ],
        sceneKind: ScenarioSceneKind.meetingTable,
        fixedOptionOrder: false,
      ),
      ScenarioQuestion(
        questionIndex: 3,
        questionId: 'Q-P001-03',
        situation:
            'The client asks for an exact delivery date that hasn’t been confirmed. What response keeps the conversation on track?',
        options: [
          'Share the current target date and move on before the client asks for details.',
          'Ask a teammate to give their best estimate on the call.',
          'Say you need to check and switch to another topic.',
          'Explain what is confirmed, what still needs checking and when you’ll update them.',
        ],
        bestIndex: 3,
        cheerMessage: 'Spot on!',
        explanation: 'The client gets a useful answer and a clear next step.',
        wrongAnswerMessage:
            'Consider what this situation calls for. Separate confirmed information from the follow-up.',
        keyTakeaway: 'Separate confirmed information from the follow-up.',
        optionJustifications: [
          'Consider what this situation calls for. Separate confirmed information from the follow-up.',
          'Consider what this situation calls for. Separate confirmed information from the follow-up.',
          'Consider what this situation calls for. Separate confirmed information from the follow-up.',
          'The client gets a useful answer and a clear next step.',
        ],
        sceneKind: ScenarioSceneKind.confidenceSteps,
        fixedOptionOrder: true,
      ),
    ];
  }

  static List<ScenarioQuestion> _p003Questions(String goalMappingId) {
    return switch (goalMappingId) {
      'L4G-P003-02' => const [
        ScenarioQuestion(
          questionIndex: 1,
          questionId: 'Q-P003-04',
          situation:
              'You’re held responsible for delivery, but routine trade-offs need your manager’s approval. What should you raise first?',
          options: [
            'Ask whether a new title would make the approval process faster.',
            'Create an extra approval meeting so all trade-offs can be discussed together.',
            'Bring examples of the decisions that stall and propose which ones you could own within clear limits.',
            'Ask the manager to delegate all decisions about the project for the next month.',
          ],
          bestIndex: 2,
          cheerMessage: 'Great choice!',
          explanation:
              'Specific examples and boundaries make it easier to agree on real decision authority.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Name the decisions and limits you want to own.',
          keyTakeaway: 'Name the decisions and limits you want to own.',
          optionJustifications: [
            'Consider what this situation calls for. Name the decisions and limits you want to own.',
            'Consider what this situation calls for. Name the decisions and limits you want to own.',
            'Specific examples and boundaries make it easier to agree on real decision authority.',
            'Consider what this situation calls for. Name the decisions and limits you want to own.',
          ],
          sceneKind: ScenarioSceneKind.careerCrossroads,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 2,
          questionId: 'Q-P003-05',
          situation:
              'Your manager is open to a trial but worried about cost overruns. What would make the proposal clearer?',
          options: [
            'Agree which decisions you can make, when to escalate, and when to review the trial.',
            'Ask to own decisions but keep reporting exactly as it is.',
            'Offer to report all decisions at the end of the trial.',
            'Start with decisions outside the budget so the concern can be revisited later.',
          ],
          bestIndex: 0,
          cheerMessage: 'Well handled!',
          explanation:
              'Limits, escalation and a review date give both sides a way to assess the trial.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Agree the boundary and escalation rule before exercising authority.',
          keyTakeaway:
              'Agree the boundary and escalation rule before exercising authority.',
          optionJustifications: [
            'Limits, escalation and a review date give both sides a way to assess the trial.',
            'Consider what this situation calls for. Agree the boundary and escalation rule before exercising authority.',
            'Consider what this situation calls for. Agree the boundary and escalation rule before exercising authority.',
            'Consider what this situation calls for. Agree the boundary and escalation rule before exercising authority.',
          ],
          sceneKind: ScenarioSceneKind.calendarBlocks,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 3,
          questionId: 'Q-P003-06',
          situation:
              'During the trial, a decision would exceed the agreed cost limit. What should you do?',
          options: [
            'Choose the option first and ask for approval after it is in motion.',
            'Pass the choice to another team that has budget responsibility.',
            'Wait until the next scheduled review so you can present the complete case.',
            'Escalate promptly with the options, your recommendation and the trade-off.',
          ],
          bestIndex: 3,
          cheerMessage: 'Spot on!',
          explanation:
              'You respect the agreed limits while still taking ownership of the recommendation.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Escalate exceptions with a clear recommendation.',
          keyTakeaway:
              'Escalate exceptions with a clear recommendation.',
          optionJustifications: [
            'Consider what this situation calls for. Escalate exceptions with a clear recommendation.',
            'Consider what this situation calls for. Escalate exceptions with a clear recommendation.',
            'Consider what this situation calls for. Escalate exceptions with a clear recommendation.',
            'You respect the agreed limits while still taking ownership of the recommendation.',
          ],
          sceneKind: ScenarioSceneKind.meetingTable,
          fixedOptionOrder: true,
        ),
      ],
      'L4G-P003-03' => const [
        ScenarioQuestion(
          questionIndex: 1,
          questionId: 'Q-P003-07',
          situation:
              'Your team improved a process and two other teams face a similar problem. What would help extend the impact?',
          options: [
            'Publish your process as a standard and ask the other teams to adopt it.',
            'Speak with both teams about their needs and invite one to test the useful parts.',
            'Present your team’s results to leadership before checking whether the process fits elsewhere.',
            'Offer to run the full process yourself for the other teams.',
          ],
          bestIndex: 1,
          cheerMessage: 'Strong plan!',
          explanation:
              'Understanding the other teams’ needs makes a pilot more relevant and easier to own together.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Check shared needs before proposing a wider rollout.',
          keyTakeaway: 'Check shared needs before proposing a wider rollout.',
          optionJustifications: [
            'Consider what this situation calls for. Check shared needs before proposing a wider rollout.',
            'Understanding the other teams’ needs makes a pilot more relevant and easier to own together.',
            'Consider what this situation calls for. Check shared needs before proposing a wider rollout.',
            'Consider what this situation calls for. Check shared needs before proposing a wider rollout.',
          ],
          sceneKind: ScenarioSceneKind.meetingTable,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 2,
          questionId: 'Q-P003-08',
          situation:
              'A leader asks why a cross-team pilot should get time next quarter. What should you bring?',
          options: [
            'A count of teams who were invited to discuss the pilot.',
            'A detailed schedule for organisation-wide rollout.',
            'The shared problem, one expected outcome, early evidence and the decision you need.',
            'A summary of how much effort your team has put in so far.',
          ],
          bestIndex: 2,
          cheerMessage: 'Smart move!',
          explanation:
              'A clear outcome and decision help leaders assess whether the work should be a priority.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Connect the proposal to a shared outcome and a specific decision.',
          keyTakeaway:
              'Connect the proposal to a shared outcome and a specific decision.',
          optionJustifications: [
            'Consider what this situation calls for. Connect the proposal to a shared outcome and a specific decision.',
            'Consider what this situation calls for. Connect the proposal to a shared outcome and a specific decision.',
            'A clear outcome and decision help leaders assess whether the work should be a priority.',
            'Consider what this situation calls for. Connect the proposal to a shared outcome and a specific decision.',
          ],
          sceneKind: ScenarioSceneKind.confidenceSteps,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 3,
          questionId: 'Q-P003-09',
          situation:
              'A pilot helped one team, but the other team saw little change. What is the best next step?',
          options: [
            'Compare the two settings, identify what affected the result and propose an adjusted test.',
            'Roll out only to teams that resemble the first team.',
            'Combine the results into a single average for the next presentation.',
            'Repeat the pilot exactly as designed across both teams for longer.',
          ],
          bestIndex: 0,
          cheerMessage: 'Great insight!',
          explanation:
              'The difference shows where the approach may need adapting before it can work more broadly.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Use differences in outcomes to guide the next test.',
          keyTakeaway: 'Use differences in outcomes to guide the next test.',
          optionJustifications: [
            'The difference shows where the approach may need adapting before it can work more broadly.',
            'Consider what this situation calls for. Use differences in outcomes to guide the next test.',
            'Consider what this situation calls for. Use differences in outcomes to guide the next test.',
            'Consider what this situation calls for. Use differences in outcomes to guide the next test.',
          ],
          sceneKind: ScenarioSceneKind.careerCrossroads,
          fixedOptionOrder: true,
        ),
      ],
      _ => const [
        ScenarioQuestion(
          questionIndex: 1,
          questionId: 'Q-P003-01',
          situation:
              'You’ve coordinated two projects that are usually led by someone at the next level. What evidence would make the strongest case?',
          options: [
            'A list of meetings you attended on both projects.',
            'Two examples linking your ownership and results to published next-level expectations.',
            'Positive comments from colleagues without the context in which they were made.',
            'A comparison with the workload of someone already at the next level.',
          ],
          bestIndex: 1,
          cheerMessage: 'Great choice!',
          explanation:
              'Ownership and outcomes make the case easier to assess against the role criteria.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Tie each example to a specific next-level expectation.',
          keyTakeaway:
              'Tie each example to a specific next-level expectation.',
          optionJustifications: [
            'Consider what this situation calls for. Tie each example to a specific next-level expectation.',
            'Ownership and outcomes make the case easier to assess against the role criteria.',
            'Consider what this situation calls for. Tie each example to a specific next-level expectation.',
            'Consider what this situation calls for. Tie each example to a specific next-level expectation.',
          ],
          sceneKind: ScenarioSceneKind.careerCrossroads,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 2,
          questionId: 'Q-P003-02',
          situation:
              'Your manager says the extra responsibilities counted as temporary cover. What is the most useful follow-up?',
          options: [
            'Ask what would demonstrate sustained ownership and agree when to review the evidence.',
            'Present the examples again with more detail about the time each took.',
            'Ask whether the cover can be included as a positive note in your current review.',
            'Offer to take on another project immediately and revisit the topic after it ends.',
          ],
          bestIndex: 0,
          cheerMessage: 'Well handled!',
          explanation:
              'This clarifies the distinction your manager is making and gives you a way to demonstrate sustained scope.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Clarify what sustained next-level work would look like.',
          keyTakeaway: 'Clarify what sustained next-level work would look like.',
          optionJustifications: [
            'This clarifies the distinction your manager is making and gives you a way to demonstrate sustained scope.',
            'Consider what this situation calls for. Clarify what sustained next-level work would look like.',
            'Consider what this situation calls for. Clarify what sustained next-level work would look like.',
            'Consider what this situation calls for. Clarify what sustained next-level work would look like.',
          ],
          sceneKind: ScenarioSceneKind.meetingTable,
          fixedOptionOrder: false,
        ),
        ScenarioQuestion(
          questionIndex: 3,
          questionId: 'Q-P003-03',
          situation:
              'A project result came from a team effort, but you coordinated delivery. How should you describe it in the promotion discussion?',
          options: [
            'Describe the shared result and leave your individual role for a later conversation.',
            'Focus on the amount of time you spent coordinating.',
            'Use the project title and the number of teams involved as the evidence.',
            'State the team outcome, your specific decisions and what those decisions contributed.',
          ],
          bestIndex: 3,
          cheerMessage: 'Spot on!',
          explanation:
              'The account gives colleagues credit and makes your contribution visible.',
          wrongAnswerMessage:
              'Consider what this situation calls for. Separate the team outcome from the responsibility you held.',
          keyTakeaway:
              'Separate the team outcome from the responsibility you held.',
          optionJustifications: [
            'Consider what this situation calls for. Separate the team outcome from the responsibility you held.',
            'Consider what this situation calls for. Separate the team outcome from the responsibility you held.',
            'Consider what this situation calls for. Separate the team outcome from the responsibility you held.',
            'The account gives colleagues credit and makes your contribution visible.',
          ],
          sceneKind: ScenarioSceneKind.confidenceSteps,
          fixedOptionOrder: true,
        ),
      ],
    };
  }

  static List<ScenarioQuestion> _p004Questions() {
    return const [
      ScenarioQuestion(
        questionIndex: 1,
        questionId: 'Q-P004-01',
        situation:
            'You want a stronger rating to support a pay increase, but you don’t know how the company makes either decision. What should you do first?',
        options: [
          'Ask what rating normally leads to the pay increase you want.',
          'Use last year’s pay outcomes as the main guide for this year.',
          'Confirm the rating criteria, how ratings affect pay or bonuses, and when decisions are made.',
          'Focus on delivering one more project and ask about the rules at the review.',
        ],
        bestIndex: 2,
        cheerMessage: 'Great choice!',
        explanation:
            'You can prepare for the criteria and deadlines that actually apply.',
        wrongAnswerMessage:
            'Consider what this situation calls for. Check both the rating criteria and the compensation process.',
        keyTakeaway:
            'Check both the rating criteria and the compensation process.',
        optionJustifications: [
          'Consider what this situation calls for. Check both the rating criteria and the compensation process.',
          'Consider what this situation calls for. Check both the rating criteria and the compensation process.',
          'You can prepare for the criteria and deadlines that actually apply.',
          'Consider what this situation calls for. Check both the rating criteria and the compensation process.',
        ],
        sceneKind: ScenarioSceneKind.calendarBlocks,
        fixedOptionOrder: false,
      ),
      ScenarioQuestion(
        questionIndex: 2,
        questionId: 'Q-P004-02',
        situation:
            'Your self-review is due tomorrow. Which evidence best supports a discussion about a stronger rating?',
        options: [
          'Results from the review period tied to agreed goals, with your contribution and credible evidence.',
          'Your biggest recent achievement, even if it sits outside the agreed goals.',
          'The amount of time you put into high-pressure work this year.',
          'Your future plans for taking on more challenging work.',
        ],
        bestIndex: 0,
        cheerMessage: 'Well handled!',
        explanation:
            'Relevant results and clear ownership give the manager evidence they can use.',
        wrongAnswerMessage:
            'Consider what this situation calls for. Link results to the expectations for the current review period.',
        keyTakeaway:
            'Link results to the expectations for the current review period.',
        optionJustifications: [
          'Relevant results and clear ownership give the manager evidence they can use.',
          'Consider what this situation calls for. Link results to the expectations for the current review period.',
          'Consider what this situation calls for. Link results to the expectations for the current review period.',
          'Consider what this situation calls for. Link results to the expectations for the current review period.',
        ],
        sceneKind: ScenarioSceneKind.confidenceSteps,
        fixedOptionOrder: false,
      ),
      ScenarioQuestion(
        questionIndex: 3,
        questionId: 'Q-P004-03',
        situation:
            'Your manager says the rating is final and a pay decision will follow later. What is the most useful next question?',
        options: [
          '“Can we agree now that this rating will get me a raise?”',
          '“Could we reopen the rating because the pay decision is still pending?”',
          '“What did others get paid at the same rating last year?”',
          '“What factors still affect the pay decision, when will it be made, and is any information needed from me?”',
        ],
        bestIndex: 3,
        cheerMessage: 'Spot on!',
        explanation:
            'You establish what is still open and when there will be an answer.',
        wrongAnswerMessage:
            'Consider what this situation calls for. Separate the closed rating decision from the remaining pay process.',
        keyTakeaway:
            'Separate the closed rating decision from the remaining pay process.',
        optionJustifications: [
          'Consider what this situation calls for. Separate the closed rating decision from the remaining pay process.',
          'Consider what this situation calls for. Separate the closed rating decision from the remaining pay process.',
          'Consider what this situation calls for. Separate the closed rating decision from the remaining pay process.',
          'You establish what is still open and when there will be an answer.',
        ],
        sceneKind: ScenarioSceneKind.meetingTable,
        fixedOptionOrder: true,
      ),
    ];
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

  static ({
    List<ToolResource> tools,
    List<VideoResource> videos,
    List<ExploreResourceItem> youMayLike,
  }) resourcesFor(
    Level4Problem problem,
    String? selectedGoalId,
  ) {
    final goals = goalOptionsFor(problem);
    final defaultGoal = goals.firstWhere(
      (g) => g.isDefault,
      orElse: () => goals.first,
    );
    final chosen = goals.firstWhere(
      (g) => g.id == selectedGoalId,
      orElse: () => defaultGoal,
    );

    final ({List<ToolResource> tools, List<VideoResource> videos}) base;
    if (problem.id == 'p001_important_client_meeting') {
      base = _p001Resources();
    } else if (problem.id == 'p002_presenting_senior_leaders') {
      base = _p002Resources(chosen.id);
    } else if (problem.id == 'p003_preparing_for_promotion') {
      base = _p003Resources(chosen.id);
    } else if (problem.id == 'p004_performance_appraisal') {
      base = _p004Resources();
    } else if (problem.id == 'l4_improve_focus' ||
        problem.id == 'l4_deep_work_noise' ||
        chosen.pathKey == 'focus') {
      base = _focusLegacyResources();
    } else if (problem.category == 'Career Direction') {
      base = _careerLegacyResources();
    } else {
      base = _generalLegacyResources();
    }

    final excludedIds = base.tools.map((t) => t.id).toSet();
    final recommended = _buildYouMayLike(
      problem: problem,
      videos: base.videos,
      excludeIds: excludedIds,
    );
    return (
      tools: base.tools,
      videos: base.videos,
      youMayLike: recommended,
    );
  }

  static List<ExploreResourceItem> _buildYouMayLike({
    required Level4Problem problem,
    required List<VideoResource> videos,
    required Set<String> excludeIds,
  }) {
    final items = <ExploreResourceItem>[];
    var order = 1;

    // 1. Mapped One Small Step / Short video resources
    for (final v in videos) {
      if (excludeIds.contains(v.id)) continue;
      items.add(
        ExploreResourceItem(
          id: v.id,
          resourceType: ExploreResourceType.oneSmallStep,
          mediaType: ResourceMediaType.video,
          title: v.title,
          description: v.helpsWith,
          highlightText: v.captionCues.isNotEmpty
              ? v.captionCues.last.replaceFirst(RegExp(r'^\d+:\d+\s*—\s*'), '')
              : v.helpsWith,
          content: v.captionCues.join('\n'),
          thumbnailOverlay: v.thumbnailOverlay,
          accentColor: v.accentColor,
          displayOrder: order++,
          mediaDurationSeconds: v.durationSeconds,
          captionCues: v.captionCues,
        ),
      );
    }

    // 2. Recommended resources mapped to parent Level 3 Problem Area
    final areaKey = problem.level3Area ?? problem.category;
    for (final extra in _level3RecommendedPool(areaKey)) {
      if (excludeIds.contains(extra.id) ||
          items.any((existing) => existing.id == extra.id)) {
        continue;
      }
      items.add(extra.copyWith(displayOrder: order++));
    }

    items.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    return items;
  }

  static List<ExploreResourceItem> _level3RecommendedPool(String areaKey) {
    if (areaKey == 'Managing nervousness in high-stakes work situations') {
      return const [
        ExploreResourceItem(
          id: 'L3-001-ARTICLE-01',
          resourceType: ExploreResourceType.article,
          mediaType: ResourceMediaType.image,
          title: 'Why pre-call structure calms adrenaline',
          description:
              'A 2-minute card reduces working-memory overload before high-stakes conversations.',
          highlightText:
              'Clarity before the room fills lowers cognitive load during tough questions.',
          content:
              'When stakes rise, working memory narrows. Writing three anchors—your meeting decision, one verified fact, and one clarifying question—prevents mental scrambling when you are put on the spot.\n\nInstead of rereading dozens of slides, return to those three cues, exhale slowly, and answer one point at a time.',
          thumbnailOverlay: '3-cue focus reset',
          accentColor: Color(0xFF214296),
          displayOrder: 10,
        ),
        ExploreResourceItem(
          id: 'L3-001-QUOTE-01',
          resourceType: ExploreResourceType.quote,
          mediaType: ResourceMediaType.audio,
          title: 'Pause before you answer',
          description:
              'Short reminder on trading rushed defensive speed for calm authority.',
          highlightText: 'Susan Cain · Preparation & Presence',
          content:
              '“Confidence is not speaking first or fastest; it is trusting a brief silence long enough to say what you truly mean.”',
          thumbnailOverlay: 'Calm silence builds trust',
          accentColor: Color(0xFF173883),
          displayOrder: 11,
          mediaDurationSeconds: 24,
          captionCues: [
            '0:00 — Silence feels longer inside your head than it sounds in the room.',
            '0:12 — One quiet breath signals steady judgement before your opening sentence.',
          ],
        ),
        ExploreResourceItem(
          id: 'L3-001-DYK-01',
          resourceType: ExploreResourceType.doYouKnow,
          mediaType: ResourceMediaType.none,
          title: 'A 2-second pause barely registers to listeners',
          description:
              'Speakers overestimate how awkward short thinking pauses sound on calls.',
          highlightText:
              'Listeners rate a calm 2-second pause before an answer as thoughtful and confident, rather than hesitant.',
          content:
              'Under pressure, one second can feel like five inside your own head. Yet listeners need a beat to shift attention toward your answer. Taking one deliberate breath before responding keeps your tone steady and helps you verify the real question being asked.',
          accentColor: Color(0xFF0E7C66),
          displayOrder: 12,
        ),
        ExploreResourceItem(
          id: 'L3-001-ADVICE-01',
          resourceType: ExploreResourceType.practicalAdvice,
          mediaType: ResourceMediaType.documentLink,
          title: 'How to close an unknown answer cleanly',
          description:
              'Three practical rules when a senior client asks for unverified numbers.',
          highlightText:
              'Acknowledge what is confirmed, name the gap plainly, and commit to a time.',
          content:
              '1. State clearly what you have verified right now.\n2. Name the exact figure or detail still being checked without guessing.\n3. Give a concrete update time (for example, "by 4 PM today") and follow through.',
          fileUrl: 'https://conficircle.app/guides/unknown-answer-playbook',
          fileLabel: 'Open Unknown Answer Reference Card',
          accentColor: Color(0xFFF2432C),
          displayOrder: 13,
        ),
        ExploreResourceItem(
          id: 'L3-001-STORY-01',
          resourceType: ExploreResourceType.story,
          mediaType: ResourceMediaType.none,
          title: 'How Aarav handled a surprise board question',
          description:
              'Real story of slowing down after losing focus on slide three.',
          highlightText:
              'Replacing improvisation with one clarifying question turned a tense moment collaborative.',
          content:
              'Minutes before a quarterly client review, Aarav noticed his hands shaking while cycling across six open tabs. He wrote three lines on an index card and closed every extra window.\n\nMidway through, a VP challenged a delivery estimate. Instead of rushing a guess, Aarav paused, restated the concern to check scope, shared what was confirmed, and promised the exact revised date by 5 PM. After the call, the client thanked him for his steadiness.',
          accentColor: Color(0xFF4475D7),
          displayOrder: 14,
        ),
      ];
    }

    if (areaKey == 'Career progression and performance appraisal') {
      return const [
        ExploreResourceItem(
          id: 'L3-002-ARTICLE-01',
          resourceType: ExploreResourceType.article,
          mediaType: ResourceMediaType.image,
          title: 'Connecting project wins to level criteria',
          description:
              'Turn everyday delivery notes into promotion-ready ownership examples.',
          highlightText:
              'Managers calibrate faster when evidence is mapped directly to published expectations.',
          content:
              'Strong work often stays invisible during reviews when described purely by effort or hours. Pair every milestone with the specific decision you owned, what changed for the business, and how long you held that scope.',
          thumbnailOverlay: 'Evidence -> Level criteria',
          accentColor: Color(0xFF214296),
          displayOrder: 10,
        ),
        ExploreResourceItem(
          id: 'L3-002-QUOTE-01',
          resourceType: ExploreResourceType.quote,
          mediaType: ResourceMediaType.none,
          title: 'Make ownership visible',
          description:
              'Perspective on distinguishing effort from next-level scope.',
          highlightText: 'Career Calibration Principle',
          content:
              '“Effort explains how hard you worked; decisions and outcomes show what level you are already operating at.”',
          accentColor: Color(0xFF173883),
          displayOrder: 11,
        ),
        ExploreResourceItem(
          id: 'L3-002-DYK-01',
          resourceType: ExploreResourceType.doYouKnow,
          mediaType: ResourceMediaType.none,
          title: 'Rating and pay cycles often run separately',
          description:
              'Clarifying compensation mechanics early avoids surprises after appraisal week.',
          highlightText:
              'In many organisations, performance ratings lock first while bonus and pay bands are decided separately.',
          content:
              'Asking early how criteria translate into ratings—and when pay decisions get finalised—lets you contribute useful context before deadlines close instead of revisiting finished ratings later.',
          accentColor: Color(0xFF0E7C66),
          displayOrder: 12,
        ),
        ExploreResourceItem(
          id: 'L3-002-ADVICE-01',
          resourceType: ExploreResourceType.practicalAdvice,
          mediaType: ResourceMediaType.documentLink,
          title: 'Framing a bounded decision-rights trial',
          description:
              'Practical template for proposing autonomy with clear escalation guardrails.',
          highlightText:
              'Define the recurring decision, budget/risk guardrail, and 4-week review date.',
          content:
              '1. Bring 2–3 recurring trade-offs that slowed delivery last month.\n2. Propose clear limits you can own independently.\n3. Agree the exact escalation rule if costs or dates shift.',
          fileUrl: 'https://conficircle.app/guides/decision-rights-trial',
          fileLabel: 'Open Decision-Rights Worksheet',
          accentColor: Color(0xFFF2432C),
          displayOrder: 13,
        ),
        ExploreResourceItem(
          id: 'L3-002-STORY-01',
          resourceType: ExploreResourceType.story,
          mediaType: ResourceMediaType.none,
          title: 'When "temporary cover" became sustained scope',
          description:
              'How Meera turned six months of project coordination into a promotion roadmap.',
          highlightText:
              'Asking what sustained ownership looks like turned a vague deferral into a concrete plan.',
          content:
              'When Meera asked about next-level promotion, her manager called her recent lead work "temporary cover." Instead of arguing hours, Meera asked which two responsibilities would prove sustained ownership and set a 6-week check-in.\n\nBringing clear metrics plus a shared partner-team pilot at that check-in gave her manager everything needed for calibration.',
          accentColor: Color(0xFF4475D7),
          displayOrder: 14,
        ),
      ];
    }

    return const [
      ExploreResourceItem(
        id: 'L3-GEN-ARTICLE-01',
        resourceType: ExploreResourceType.article,
        mediaType: ResourceMediaType.image,
        title: 'Why small repeatable habits beat willpower',
        description:
            'Design friction out of your environment before trying harder.',
        highlightText:
            'Visible cues and low-friction openings build lasting momentum.',
        content:
            'High performers rarely rely on raw willpower alone. By pairing a clear 5-minute starter outcome with a distraction-free workspace, you lower the activation energy required to make steady daily progress.',
        thumbnailOverlay: 'Frictionless starts',
        accentColor: Color(0xFF214296),
        displayOrder: 10,
      ),
      ExploreResourceItem(
        id: 'L3-GEN-QUOTE-01',
        resourceType: ExploreResourceType.quote,
        mediaType: ResourceMediaType.none,
        title: 'Direction before speed',
        description: 'Short prompt on intentional focus.',
        highlightText: 'ConfiCircle Reflection',
        content:
            '“Clarity on one meaningful step today beats rushing through ten urgent distractions.”',
        accentColor: Color(0xFF173883),
        displayOrder: 11,
      ),
      ExploreResourceItem(
        id: 'L3-GEN-DYK-01',
        resourceType: ExploreResourceType.doYouKnow,
        mediaType: ResourceMediaType.none,
        title: 'Attention residue lasts up to 15 minutes',
        description:
            'Even quick message glances split your working memory afterward.',
        highlightText:
            'Batching message replies preserves deeper reasoning without hurting team responsiveness.',
        content:
            'Every time you switch mid-task to check an alert, part of your attention lingers on the message long after returning. Jotting alerts on a scratchpad keeps your train of thought unbroken.',
        accentColor: Color(0xFF0E7C66),
        displayOrder: 12,
      ),
      ExploreResourceItem(
        id: 'L3-GEN-ADVICE-01',
        resourceType: ExploreResourceType.practicalAdvice,
        mediaType: ResourceMediaType.none,
        title: 'Run a 7-day low-risk test first',
        description:
            'Borrow one real task or shadow one conversation before committing.',
        highlightText:
            'Real daily feedback tells you far more than titles or assumptions.',
        content:
            '1. Pick one skill or responsibility to test this week.\n2. Notice what energizes vs drains you afterward.\n3. Use those notes to steer your next mentor conversation.',
        accentColor: Color(0xFFF2432C),
        displayOrder: 13,
      ),
      ExploreResourceItem(
        id: 'L3-GEN-STORY-01',
        resourceType: ExploreResourceType.story,
        mediaType: ResourceMediaType.none,
        title: 'One curiosity coffee that clarified two job paths',
        description:
            'How asking a single specific question replaced weeks of overthinking.',
        highlightText:
            'Real day-to-day stories beat comparing job descriptions late at night.',
        content:
            'Stuck between two offers, Riya messaged a product lead with one specific question about what surprised them most in their typical week. That 15-minute chat revealed which daily problems matched what actually energized her.',
        accentColor: Color(0xFF4475D7),
        displayOrder: 14,
      ),
    ];
  }

  static ({List<ToolResource> tools, List<VideoResource> videos})
  _focusLegacyResources() {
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
          ToolResource(
            id: 'tool_shutdown_ritual',
            title: 'Clean Task Handoff Card',
            helpsWith: 'Lets you close one focus block cleanly with the exact next line ready.',
            durationLabel: '2 min tool',
            icon: Icons.bookmark_added_outlined,
            steps: [
              'Write the exact next micro-action before stepping away.',
              'Close unused tabs so tomorrow starts friction-free.',
              'Mark today’s finished priority visibly.',
            ],
            practiceHint: 'Write tomorrow’s first 5-minute starter action...',
            templateExample: 'Open draft intro paragraph and add Q2 metric.',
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
          VideoResource(
            id: 'vid_batch_messages',
            title: 'Two Chat Windows Beat Constant Pings',
            helpsWith: 'Shows how batching chat replies protects 90 minutes of calm concentration.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 39,
            accentColor: Color(0xFF4475D7),
            captionCues: [
              '0:00 — Open notifications fragment focus every 6 minutes.',
              '0:13 — Set two predictable reply checkpoints.',
              '0:27 — Let teammates know when urgent calls reach you.',
            ],
          ),
        ],
      );
  }

  static ({List<ToolResource> tools, List<VideoResource> videos})
  _careerLegacyResources() {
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
          ToolResource(
            id: 'tool_career_criteria',
            title: '3-Filter Next Role Scorecard',
            helpsWith: 'Clarifies your top non-negotiables across growth, scope, and daily pace.',
            durationLabel: '3 min tool',
            icon: Icons.checklist_rtl_rounded,
            steps: [
              'Pick three conditions you need in your next chapter.',
              'Score any option honestly from 1 to 5 on each filter.',
              'Spot the one missing criterion to ask about next.',
            ],
            practiceHint: 'List your top 3 criteria for a rewarding role...',
            templateExample: '1. Clear ownership 2. Collaborative product team 3. Visible impact.',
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
          VideoResource(
            id: 'vid_role_stories',
            title: 'Turn Daily Wins into Career Evidence',
            helpsWith: 'Shows how to connect everyday impact to clear next-role stories.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 37,
            accentColor: Color(0xFFF2432C),
            captionCues: [
              '0:00 — Collect 3 problems you solved smoothly this quarter.',
              '0:12 — Write the before, action, and measurable shift.',
              '0:25 — Spot the strengths you want to multiply next.',
            ],
          ),
          VideoResource(
            id: 'vid_low_risk_shadow',
            title: 'Test a New Path in One Afternoon',
            helpsWith: 'Shows how small project collaborations test role fit without quitting.',
            creator: 'ConfiCircle Shorts',
            durationSeconds: 41,
            accentColor: Color(0xFF4475D7),
            captionCues: [
              '0:00 — Borrow a tiny piece of work from a nearby team.',
              '0:14 — Notice what feels natural vs forced.',
              '0:28 — Use real experience to steer your next conversation.',
            ],
          ),
        ],
      );
  }

  static ({List<ToolResource> tools, List<VideoResource> videos})
  _generalLegacyResources() {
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
        ToolResource(
          id: 'tool_evidence_bank',
          title: 'Daily Wins Evidence Bank',
          helpsWith: 'Logs concrete proof of strengths so imposter doubts stay grounded.',
          durationLabel: '2 min tool',
          icon: Icons.auto_awesome_outlined,
          steps: [
            'Write one problem you handled well this week.',
            'Note the exact skill or prep that made it work.',
            'Re-read it 5 minutes before any high-stakes call.',
          ],
          practiceHint: 'Record one recent win you are proud of...',
          templateExample:
              'Aligned two teams cleanly by summarizing the single tradeoff.',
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
        VideoResource(
          id: 'vid_reframe_nerves',
          title: 'Calm Nerves in Under 60 Seconds',
          helpsWith: 'Shows a fast breath + anchor cue before stepping into a group call.',
          creator: 'ConfiCircle Shorts',
          durationSeconds: 34,
          accentColor: Color(0xFF4475D7),
          captionCues: [
            '0:00 — Nerves often signal that the conversation matters.',
            '0:11 — Pick your opening sentence before joining the room.',
            '0:23 — Deliver it slowly and let the discussion flow.',
          ],
        ),
      ],
    );
  }

  static ActionPlanTemplateSpec actionPlanSpecFor(
    Level4Problem problem,
    String? selectedGoalId,
  ) {
    final goals = goalOptionsFor(problem);
    final defaultGoal = goals.firstWhere(
      (g) => g.isDefault,
      orElse: () => goals.first,
    );
    final chosen = goals.firstWhere(
      (g) => g.id == selectedGoalId,
      orElse: () => defaultGoal,
    );

    if (problem.id == 'p001_important_client_meeting') {
      return const ActionPlanTemplateSpec(
        templateId: 'APT-P001-01',
        suggestedAction:
            'Prepare a three-line focus card and practise answering one client question.',
        suggestedTimeframeText:
            'Before my next client meeting. If none is scheduled, rehearse within seven days.',
        achievementValidationExample:
            'I have a written objective, fact and question, and I have practised pausing and answering one question aloud.',
        motivationalMessage:
            'A few well-chosen cues give you something to return to when the meeting moves quickly.',
        beforeActionCaption:
            'Reviewing notes before planning client meeting preparation',
        afterActionCaption:
            'Writing your next step for client meeting preparation',
        recommendedDays: 7,
      );
    }

    if (problem.id == 'p002_presenting_senior_leaders') {
      return switch (chosen.id) {
        'L4G-P002-01' => const ActionPlanTemplateSpec(
          templateId: 'APT-P002-01',
          suggestedAction:
              'Rehearse a 20-second opening for my next senior presentation.',
          suggestedTimeframeText:
              'Before my next senior presentation. If one is not scheduled, practise within the next seven days.',
          achievementValidationExample:
              'I can state the decision and my recommendation in 20 seconds. A colleague who hears it can repeat both back.',
          motivationalMessage:
              'A short rehearsal gives you a clear first line to come back to, even when you’re nervous.',
          beforeActionCaption: 'Preparing a cue card before a client meeting',
          afterActionCaption:
              'Rehearsing your opening aloud with one colleague',
          recommendedDays: 7,
        ),
        'L4G-P002-03' => const ActionPlanTemplateSpec(
          templateId: 'APT-P002-03',
          suggestedAction:
              'Choose one presentation skill to practise in my next two work presentations and ask for specific feedback.',
          suggestedTimeframeText:
              'Over the next 30 days. Choose a date for the first practice in that period.',
          achievementValidationExample:
              'I’ve practised the same skill in two presentations and recorded one piece of feedback and one improvement I made.',
          motivationalMessage:
              'Working on one skill across two presentations gives you a way to see what’s improving.',
          beforeActionCaption:
              'Choosing one development skill and two practice moments',
          afterActionCaption:
              'Recording specific feedback and one clear change to try',
          recommendedDays: 30,
        ),
        _ => const ActionPlanTemplateSpec(
          templateId: 'APT-P002-02',
          suggestedAction:
              'Practise a plain-language explanation of one topic I currently find hard to present.',
          suggestedTimeframeText:
              'Within the next seven days, before presenting that topic to a senior audience.',
          achievementValidationExample:
              'I can explain the topic in one minute and answer one follow-up question from a colleague.',
          motivationalMessage:
              'Start with one challenging topic. A small practice step is enough to find out what to work on next.',
          beforeActionCaption: 'Spotting one unfamiliar point on your slide',
          afterActionCaption:
              'Explaining the point clearly and fielding a question',
          recommendedDays: 7,
        ),
      };
    }

    if (problem.id == 'p003_preparing_for_promotion') {
      return switch (chosen.id) {
        'L4G-P003-02' => const ActionPlanTemplateSpec(
          templateId: 'APT-P003-02',
          suggestedAction:
              'Propose a trial for owning one recurring delivery decision within agreed limits.',
          suggestedTimeframeText: 'At my next one-to-one or within two weeks.',
          achievementValidationExample:
              'My manager and I have recorded the decision, limits, escalation rule and a review date.',
          motivationalMessage:
              'Start with one decision you can own clearly and deliver on consistently.',
          beforeActionCaption:
              'Reviewing notes before planning decision authority',
          afterActionCaption:
              'Writing the next step for decision authority on your plan card',
          recommendedDays: 14,
        ),
        'L4G-P003-03' => const ActionPlanTemplateSpec(
          templateId: 'APT-P003-03',
          suggestedAction:
              'Discuss one cross-team problem with a partner team and propose a small pilot.',
          suggestedTimeframeText: 'Within the next two weeks.',
          achievementValidationExample:
              'A partner team and I have written down the shared problem, one outcome to track and the next step for a pilot.',
          motivationalMessage:
              'A small shared test gives you evidence you can use in a wider decision.',
          beforeActionCaption: 'Reviewing notes before planning cross-team pilot',
          afterActionCaption:
              'Writing the next step for cross-team pilot on your plan card',
          recommendedDays: 14,
        ),
        _ => const ActionPlanTemplateSpec(
          templateId: 'APT-P003-01',
          suggestedAction:
              'Bring two examples of sustained next-level ownership to my next one-to-one.',
          suggestedTimeframeText: 'At my next one-to-one or within two weeks.',
          achievementValidationExample:
              'I have discussed both examples and recorded which responsibilities count towards the next level and what evidence is still needed.',
          motivationalMessage:
              'Two well-chosen examples make it easier to have a concrete conversation about your role.',
          beforeActionCaption:
              'Reviewing notes before planning promotion evidence',
          afterActionCaption:
              'Writing the next step for promotion evidence on your plan card',
          recommendedDays: 14,
        ),
      };
    }

    if (problem.id == 'p004_performance_appraisal') {
      return const ActionPlanTemplateSpec(
        templateId: 'APT-P004-01',
        suggestedAction:
            'Prepare three evidence-backed results and ask how ratings inform pay or bonus decisions.',
        suggestedTimeframeText:
            'Before submitting my self-review or attending my appraisal.',
        achievementValidationExample:
            'I have documented three results against review criteria and recorded how and when the pay or bonus decision will be made.',
        motivationalMessage:
            'Clear evidence and a timeline give you a practical way to prepare for both conversations.',
        beforeActionCaption:
            'Reviewing notes before planning appraisal preparation',
        afterActionCaption:
            'Writing the next step for appraisal preparation on your plan card',
        recommendedDays: 7,
      );
    }

    if (problem.id == 'l4_promotion_case' ||
        (problem.category == 'Leadership & Influence' &&
            chosen.pathKey == 'lead_ownership')) {
      return const ActionPlanTemplateSpec(
        templateId: 'APT-P003-01',
        suggestedAction: 'Bring two examples of sustained next-level ownership to my next one-to-one.',
        suggestedTimeframeText: 'At my next one-to-one or within two weeks.',
        achievementValidationExample: 'I have discussed both examples and recorded which responsibilities count towards the next level and what evidence is still needed.',
        motivationalMessage: 'Two well-chosen examples make it easier to have a concrete conversation about your role.',
        beforeActionCaption:
            'Reviewing recent ownership notes for your next check-in',
        afterActionCaption:
            'Mapping clear promotion evidence onto your plan card',
        recommendedDays: 14,
      );
    }

    if (problem.id == 'l4_stakeholder_alignment' ||
        problem.category == 'Leadership & Influence') {
      return const ActionPlanTemplateSpec(
        templateId: 'APT-P003-03',
        suggestedAction: 'Discuss one cross-team problem with a partner team and propose a small pilot.',
        suggestedTimeframeText: 'Within the next two weeks.',
        achievementValidationExample: 'A partner team and I have written down the shared problem, one outcome to track and the next step for a pilot.',
        motivationalMessage: 'A small shared test gives you evidence you can use in a wider decision.',
        beforeActionCaption: 'Framing one shared cross-team problem cleanly',
        afterActionCaption: 'Agreeing on one pilot metric and next test step',
        recommendedDays: 14,
      );
    }

    if (problem.id == 'l4_communication_skills' ||
        problem.id == 'l4_speak_meetings') {
      return const ActionPlanTemplateSpec(
        templateId: 'APT-P001-01',
        suggestedAction: 'Prepare a three-line focus card and practise answering one client question.',
        suggestedTimeframeText: 'Before my next client meeting. If none is scheduled, rehearse within seven days.',
        achievementValidationExample: 'I have a written objective, fact and question, and I have practised pausing and answering one question aloud.',
        motivationalMessage: 'A few well-chosen cues give you something to return to when the meeting moves quickly.',
        beforeActionCaption: 'Reviewing meeting notes to pick your key point',
        afterActionCaption:
            'Rehearsing your focus cue aloud before the room fills',
        recommendedDays: 7,
      );
    }

    if (problem.category == 'Career Direction') {
      return const ActionPlanTemplateSpec(
        templateId: 'APT-CAREER-01',
        suggestedAction: 'Reach out to one peer or mentor to test a role question and reflect on what energized you this week.',
        suggestedTimeframeText:
            'Within the next seven days, before scheduling your next check-in.',
        achievementValidationExample: 'I have completed one 15-minute chat and written down two insights about what kind of work fits me best.',
        motivationalMessage: 'Clear evidence and a timeline give you a practical way to explore your next step calmly.',
        beforeActionCaption: 'Jotting one question before reaching out',
        afterActionCaption:
            'Turning one conversation into clearer career direction',
        recommendedDays: 7,
      );
    }

    return const ActionPlanTemplateSpec(
      templateId: 'APT-GENERAL-01',
      suggestedAction: 'Practise one small concrete step during my next workday and note how it went.',
      suggestedTimeframeText: 'Within the next seven days, choosing a calm day and time that fits your week.',
      achievementValidationExample: 'I completed the step once, noticed what helped most, and recorded one tiny adjustment for next time.',
      motivationalMessage: 'One small focused step builds real momentum without feeling overwhelming.',
      beforeActionCaption: 'Reviewing notes before planning your next step',
      afterActionCaption: 'Locking in your concrete step and success check',
      recommendedDays: 7,
    );
  }

  static CompletionMessageSpec? completionSpecFor(
    Level4Problem problem,
    String? selectedGoalId,
  ) {
    final goals = goalOptionsFor(problem);
    final defaultGoal = goals.firstWhere(
      (g) => g.isDefault,
      orElse: () => goals.first,
    );
    final chosen = goals.firstWhere(
      (g) => g.id == selectedGoalId,
      orElse: () => defaultGoal,
    );

    if (problem.id == 'p001_important_client_meeting') {
      return const CompletionMessageSpec(
        templateId: 'APT-P001-01',
        customOnscreenMessage:
            'Save this next step as a personal task if you’d like to follow up on your client meeting preparation.',
        taskSavedWithoutReminderMessage: 'Your task is saved.',
        taskSavedWithReminderMessage: 'Your task and reminder are saved.',
      );
    }

    if (problem.id == 'p002_presenting_senior_leaders') {
      return switch (chosen.id) {
        'L4G-P002-01' => const CompletionMessageSpec(
          templateId: 'APT-P002-01',
          customOnscreenMessage:
              'Save your opening rehearsal as a task if you’d like to come back to it before the presentation.',
          taskSavedWithoutReminderMessage:
              'Your opening rehearsal task is saved.',
          taskSavedWithReminderMessage:
              'Your opening rehearsal task and reminder are saved.',
        ),
        'L4G-P002-03' => const CompletionMessageSpec(
          templateId: 'APT-P002-03',
          customOnscreenMessage:
              'Save your next presentation practice as a task if you’d like to track it alongside your other actions.',
          taskSavedWithoutReminderMessage:
              'Your presentation practice task is saved.',
          taskSavedWithReminderMessage:
              'Your presentation practice task and reminder are saved.',
        ),
        _ => const CompletionMessageSpec(
          templateId: 'APT-P002-02',
          customOnscreenMessage:
              'Save your topic practice as a task and add a reminder if you’d like a prompt before the rehearsal.',
          taskSavedWithoutReminderMessage: 'Your topic practice task is saved.',
          taskSavedWithReminderMessage:
              'Your topic practice task and reminder are saved.',
        ),
      };
    }

    if (problem.id == 'p003_preparing_for_promotion') {
      return switch (chosen.id) {
        'L4G-P003-02' => const CompletionMessageSpec(
          templateId: 'APT-P003-02',
          customOnscreenMessage:
              'Save this next step as a personal task if you’d like to follow up on your decision authority.',
          taskSavedWithoutReminderMessage: 'Your task is saved.',
          taskSavedWithReminderMessage: 'Your task and reminder are saved.',
        ),
        'L4G-P003-03' => const CompletionMessageSpec(
          templateId: 'APT-P003-03',
          customOnscreenMessage:
              'Save this next step as a personal task if you’d like to follow up on your cross-team pilot.',
          taskSavedWithoutReminderMessage: 'Your task is saved.',
          taskSavedWithReminderMessage: 'Your task and reminder are saved.',
        ),
        _ => const CompletionMessageSpec(
          templateId: 'APT-P003-01',
          customOnscreenMessage:
              'Save this next step as a personal task if you’d like to follow up on your promotion evidence.',
          taskSavedWithoutReminderMessage: 'Your task is saved.',
          taskSavedWithReminderMessage: 'Your task and reminder are saved.',
        ),
      };
    }

    if (problem.id == 'p004_performance_appraisal') {
      return const CompletionMessageSpec(
        templateId: 'APT-P004-01',
        customOnscreenMessage:
            'Save this next step as a personal task if you’d like to follow up on your appraisal preparation.',
        taskSavedWithoutReminderMessage: 'Your task is saved.',
        taskSavedWithReminderMessage: 'Your task and reminder are saved.',
      );
    }

    return null;
  }

  static ({List<ToolResource> tools, List<VideoResource> videos})
  _p001Resources() {
    const focusCardTool = ToolResource(
      id: 'T-P001-01',
      title: 'Client Meeting Focus Card',
      helpsWith: 'Prepare a short reference for the upcoming conversation.',
      durationLabel: '2 min tool',
      icon: Icons.style_rounded,
      steps: [
        'Write the meeting objective, one confirmed fact and one question.',
        'Keep the card next to your notes.',
      ],
      practiceHint: 'Draft your objective, confirmed fact, and question...',
      templateExample:
          'Objective: Agree Q3 launch scope | Fact: Pilot metrics up 14% | Question: What rollout date fits operations best?',
      expectedOutcome: 'A card with three cues to refer to during the call.',
    );

    const pausePracticeTool = ToolResource(
      id: 'T-P001-02',
      title: 'Pause and Respond Practice Card',
      helpsWith: 'Practise responding to an unexpected question.',
      durationLabel: '3 min tool',
      icon: Icons.question_answer_outlined,
      steps: [
        'Ask a colleague to pose one likely client question.',
        'Pause, restate it and answer what is confirmed.',
        'Give a follow-up time if a detail needs checking.',
      ],
      practiceHint: 'Note your pause + restatement opener...',
      templateExample:
          'Let me check I caught that — you are asking about security sign-off timing. Delivery prep is done; I will confirm the QA date by 4 PM.',
      expectedOutcome: 'One practised response to an unexpected question.',
    );

    const threeCuesVideo = VideoResource(
      id: 'V-P001-01',
      title: 'Prepare three cues before a client call',
      helpsWith:
          'Demonstrate turning a busy set of notes into a meeting objective, key fact and helpful question.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 34,
      accentColor: Color(0xFF4475D7),
      thumbnailOverlay: 'Three cues before the call',
      captionCues: [
        '0:00 — Close scattered slides and email threads.',
        '0:11 — Pick one objective, one confirmed fact, and one question.',
        '0:23 — Keep those three cues beside your notes during the call.',
      ],
    );

    const pauseClarifyVideo = VideoResource(
      id: 'V-P001-02',
      title: 'Pause and clarify a client question',
      helpsWith:
          'Show a short pause, a check for understanding and a direct response in a simulated meeting.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 32,
      accentColor: Color(0xFF173883),
      thumbnailOverlay: 'Pause and clarify',
      captionCues: [
        '0:00 — Pause calmly when a tough client question arrives.',
        '0:10 — Restate the concern briefly to check understanding.',
        '0:22 — Separate confirmed facts from follow-up commitments.',
      ],
    );

    return const (
      tools: [focusCardTool, pausePracticeTool],
      videos: [threeCuesVideo, pauseClarifyVideo],
    );
  }

  static ({List<ToolResource> tools, List<VideoResource> videos})
  _p002Resources(String goalMappingId) {
    const cueCardTool = ToolResource(
      id: 'T-P002-01',
      title: 'Confident Delivery Cue Card',
      helpsWith: 'Prepare the opening, a recovery line, and a response for an unknown answer.',
      durationLabel: '3 min tool',
      icon: Icons.style_rounded,
      steps: [
        'Write the first sentence and mark where to pause.',
        'Add a short line to restart if you lose your place and a sentence for promising a timed follow-up.',
        'Rehearse each once.',
      ],
      practiceHint: 'Draft your opening sentence, recovery line, and follow-up promise...',
      templateExample: 'Opening: "The decision needed today is..." | Recovery: "Let me pause and highlight the next point."',
      expectedOutcome:
          'A cue card with three lines you can use in the next presentation.',
    );

    const rehearsalFeedbackTool = ToolResource(
      id: 'T-P002-02',
      title: 'Presentation Rehearsal and Feedback Card',
      helpsWith: 'Give a colleague a clear focus for a short rehearsal.',
      durationLabel: '4 min tool',
      icon: Icons.fact_check_outlined,
      steps: [
        'Name one skill to practise.',
        'Present for two minutes and ask the colleague what they heard as the main point and what change would help.',
        'Repeat using one adjustment.',
      ],
      practiceHint: 'Name the one skill and question for your colleague...',
      templateExample: 'Skill: Lead with the decision. Ask: "What recommendation stood out most?"',
      expectedOutcome: 'One piece of specific feedback and a second rehearsal with an improvement.',
    );

    const topicConfidenceMapTool = ToolResource(
      id: 'T-P002-03',
      title: 'Topic Confidence Map',
      helpsWith: 'Pinpoint the topics that trigger nervousness and decide what to practise.',
      durationLabel: '4 min tool',
      icon: Icons.map_outlined,
      steps: [
        'List three topics you might present.',
        'Mark what feels clear and what is difficult to explain.',
        'Choose one difficult point and write a plain-language explanation for a practice run.',
      ],
      practiceHint:
          'Note one difficult topic and your plain-language summary...',
      templateExample: 'Finance assumptions: explain revenue sensitivity in two plain sentences.',
      expectedOutcome: 'One priority topic and a short explanation to test with a colleague.',
    );

    const topicPracticeLadderTool = ToolResource(
      id: 'T-P002-04',
      title: 'Topic Practice Ladder',
      helpsWith: 'Plan a few practice steps that build towards presenting an unfamiliar topic.',
      durationLabel: '3 min tool',
      icon: Icons.stairs_rounded,
      steps: [
        'Start with a one-minute private rehearsal.',
        'Repeat for one colleague and invite a follow-up question.',
        'Then try the revised explanation in a low-stakes team update.',
      ],
      practiceHint: 'Plan your three progressive practice moments...',
      templateExample: 'Step 1: Solo 1-min run | Step 2: Colleague Q&A | Step 3: Team standup.',
      expectedOutcome:
          'Three specific practice steps for one challenging topic.',
    );

    const skillGrowthTrackerTool = ToolResource(
      id: 'T-P002-05',
      title: 'Presentation Skill Growth Tracker',
      helpsWith:
          'Track a chosen presentation skill across upcoming opportunities.',
      durationLabel: '4 min tool',
      icon: Icons.trending_up_rounded,
      steps: [
        'Pick one skill and note two occasions to use it.',
        'After each, record feedback and one change you made.',
        'Note what you’ll try in a more demanding presentation.',
      ],
      practiceHint: 'Choose one skill and two upcoming sessions to log...',
      templateExample: 'Skill: Pausing before tough questions — try in Tuesday sync and Friday client review.',
      expectedOutcome: 'A short record of practice, feedback and progress on one career-relevant skill.',
    );

    const lookConfidentVideo = VideoResource(
      id: 'V-P002-01',
      title: 'Look confident in the first 20 seconds',
      helpsWith: 'Show a speaker pause, look up and open with the audience’s decision and a clear recommendation.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 32,
      accentColor: Color(0xFF4475D7),
      thumbnailOverlay: 'Start with the decision',
      captionCues: [
        '0:00 — Pause for one calm breath and look up before speaking.',
        '0:10 — Open with the audience’s decision first, not slide history.',
        '0:22 — State your clear recommendation in one steady sentence.',
      ],
    );

    const recoverPlaceVideo = VideoResource(
      id: 'V-P002-02',
      title: 'Recover when you lose your place',
      helpsWith: 'Show a presenter pause, check a cue card and continue with a short sentence.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 28,
      accentColor: Color(0xFF173883),
      thumbnailOverlay: 'Pause and reset',
      captionCues: [
        '0:00 — Losing your train of thought happens to experienced speakers.',
        '0:10 — Pause cleanly instead of filling the gap or restarting.',
        '0:19 — Check your cue card and deliver the next short sentence.',
      ],
    );

    const nervousTopicVideo = VideoResource(
      id: 'V-P002-03',
      title: 'Find the bit of the topic that makes you nervous',
      helpsWith: 'Show a speaker marking the points and questions that are hardest to explain on an unfamiliar slide.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 35,
      accentColor: Color(0xFFF2432C),
      thumbnailOverlay: 'What feels hardest to explain?',
      captionCues: [
        '0:00 — Highlight the exact slide points that trigger nerves.',
        '0:12 — Write down the one follow-up question you worry about.',
        '0:24 — Focus rehearsal there instead of rereading easy slides.',
      ],
    );

    const threeStepVideo = VideoResource(
      id: 'V-P002-04',
      title: 'Practise an unfamiliar topic in three steps',
      helpsWith: 'Show a short solo run, a rehearsal with a colleague and a low-stakes team explanation.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 38,
      accentColor: Color(0xFF4475D7),
      thumbnailOverlay: 'Build confidence step by step',
      captionCues: [
        '0:00 — Step 1: One-minute plain-language solo run.',
        '0:13 — Step 2: Test clarity with one trusted colleague.',
        '0:26 — Step 3: Present it once in a low-stakes team update.',
      ],
    );

    const feedbackGrowthVideo = VideoResource(
      id: 'V-P002-05',
      title: 'Turn presentation feedback into career growth',
      helpsWith: 'Show a presenter selecting one skill, asking for specific feedback and applying it in the next meeting.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 36,
      accentColor: Color(0xFF173883),
      thumbnailOverlay: 'Practise one skill at a time',
      captionCues: [
        '0:00 — Pick one observable presentation skill to focus on.',
        '0:12 — Ask what recommendation landed and where attention dipped.',
        '0:24 — Apply one concrete adjustment in your very next update.',
      ],
    );

    return switch (goalMappingId) {
      'L4G-P002-01' => const (
        tools: [cueCardTool, rehearsalFeedbackTool],
        videos: [lookConfidentVideo, recoverPlaceVideo],
      ),
      'L4G-P002-03' => const (
        tools: [skillGrowthTrackerTool, rehearsalFeedbackTool],
        videos: [feedbackGrowthVideo, lookConfidentVideo],
      ),
      _ => const (
        tools: [topicConfidenceMapTool, topicPracticeLadderTool],
        videos: [nervousTopicVideo, threeStepVideo],
      ),
    };
  }

  static ({List<ToolResource> tools, List<VideoResource> videos})
  _p003Resources(String goalMappingId) {
    const scopeEvidenceTool = ToolResource(
      id: 'T-P003-01',
      title: 'Role Scope Evidence Sheet',
      helpsWith: 'Link existing responsibilities to next-level expectations.',
      durationLabel: '4 min tool',
      icon: Icons.assignment_turned_in_outlined,
      steps: [
        'For two examples, record the expectation, what you owned, how long you held it and the outcome.',
        'Note where evidence is still thin.',
      ],
      practiceHint: 'Map one ownership example to next-level expectations...',
      templateExample:
          'Q2 Onboarding Redesign | Owned cross-team delivery for 4 months | Reduced drop-off by 18%.',
      expectedOutcome:
          'Two examples ready for a level-calibration conversation.',
    );

    const recognitionPlannerTool = ToolResource(
      id: 'T-P003-02',
      title: 'Recognition Conversation Planner',
      helpsWith: 'Prepare a focused discussion about role level.',
      durationLabel: '3 min tool',
      icon: Icons.forum_outlined,
      steps: [
        'Write an opener and select two examples.',
        'Ask which next-level expectations still need to be demonstrated.',
        'Add a follow-up date.',
      ],
      practiceHint: 'Write your level-calibration opener and question...',
      templateExample:
          'I have coordinated two senior-level projects this quarter—which expectations still need sustained evidence before calibration?',
      expectedOutcome:
          'A short agenda and one question that invites specific feedback.',
    );

    const decisionRightsTool = ToolResource(
      id: 'T-P003-03',
      title: 'Decision Rights Map',
      helpsWith:
          'Clarify who owns recurring decisions and where approvals slow the work.',
      durationLabel: '3 min tool',
      icon: Icons.account_tree_outlined,
      steps: [
        'List three decisions.',
        'Identify the current owner, proposed owner, limit and escalation rule for each.',
      ],
      practiceHint: 'List one stalled decision and your proposed limit...',
      templateExample:
          'Vendor copy tweaks (<\$500) | Proposed owner: Me | Escalate if launch date shifts.',
      expectedOutcome: 'One well-defined decision to propose owning.',
    );

    const delegationTrialTool = ToolResource(
      id: 'T-P003-04',
      title: 'Delegation Trial Card',
      helpsWith:
          'Plan a pilot for taking ownership of a recurring decision.',
      durationLabel: '3 min tool',
      icon: Icons.rule_folder_outlined,
      steps: [
        'Write the decision, guardrails, reporting plan and review date.',
        'Agree the pilot with the current decision owner.',
      ],
      practiceHint: 'Draft your guardrails and review date...',
      templateExample:
          'Decision: Sprint scope swaps | Guardrail: Within existing FTE | Review: In 4 weeks.',
      expectedOutcome: 'A proposal for a bounded decision-rights trial.',
    );

    const crossTeamMapTool = ToolResource(
      id: 'T-P003-05',
      title: 'Cross-Team Impact Map',
      helpsWith:
          'Identify who could benefit and which shared result matters.',
      durationLabel: '3 min tool',
      icon: Icons.hub_outlined,
      steps: [
        'List the teams affected, their needs, and a shared outcome.',
        'Pick the smallest test to run with one team.',
      ],
      practiceHint: 'Name one partner team and shared outcome...',
      templateExample:
          'Support + Onboarding | Shared outcome: Cut repeat ticket handoffs by 20% in a 2-week pilot.',
      expectedOutcome: 'One pilot opportunity with a clear cross-team outcome.',
    );

    const pilotOutcomeReviewTool = ToolResource(
      id: 'T-P003-06',
      title: 'Pilot Outcome Review',
      helpsWith: 'Summarise the evidence a leader needs for a broader decision.',
      durationLabel: '4 min tool',
      icon: Icons.summarize_outlined,
      steps: [
        'Record the starting point and results by team.',
        'Note what differed and the decision needed for the next test.',
      ],
      practiceHint: 'Summarise your pilot delta and leadership ask...',
      templateExample:
          'Team A cut handoffs 24%; Team B stayed flat due to tooling gap | Ask: Approve 2-week adjusted test.',
      expectedOutcome:
          'A short evidence summary that supports a clear decision.',
    );

    const showOwnedVideo = VideoResource(
      id: 'V-P003-01',
      title: 'Show what you owned and what changed',
      helpsWith:
          'Demonstrate turning a project summary into evidence of sustained next-level responsibilities.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 36,
      accentColor: Color(0xFF4475D7),
      thumbnailOverlay: 'Show scope and outcome',
      captionCues: [
        '0:00 — Pair what the team delivered with the decisions you owned.',
        '0:12 — Connect each project to published next-level expectations.',
        '0:24 — Highlight measurable impact and sustained duration.',
      ],
    );

    const discussLevelVideo = VideoResource(
      id: 'V-P003-02',
      title: 'Discuss a level that matches your work',
      helpsWith:
          'Role-play a discussion about which responsibilities meet next-level expectations and which need more evidence.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 38,
      accentColor: Color(0xFF173883),
      thumbnailOverlay: 'Ask for level calibration',
      captionCues: [
        '0:00 — Distinguish temporary cover from sustained next-level scope.',
        '0:13 — Ask where evidence is clear and what still needs proof.',
        '0:26 — Leave the 1:1 with a concrete review checkpoint.',
      ],
    );

    const ownDecisionVideo = VideoResource(
      id: 'V-P003-03',
      title: 'Ask to own a specific decision',
      helpsWith:
          'Compare a vague request for more authority with a proposal for one decision and a defined boundary.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 34,
      accentColor: Color(0xFFF2432C),
      thumbnailOverlay: 'Name the decision',
      captionCues: [
        '0:00 — Replace "give me more autonomy" with one concrete decision.',
        '0:11 — Name clear limits and when you will escalate.',
        '0:23 — Set a fair date to review how the trial worked.',
      ],
    );

    const escalateDecisionVideo = VideoResource(
      id: 'V-P003-04',
      title: 'Escalate a decision without losing ownership',
      helpsWith:
          'Show how to bring options and a recommendation when a decision exceeds agreed limits.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 33,
      accentColor: Color(0xFF4475D7),
      thumbnailOverlay: 'Bring a recommendation',
      captionCues: [
        '0:00 — Spot early when a choice crosses agreed budget or risk limits.',
        '0:11 — Present two clear options and the exact trade-off.',
        '0:22 — Lead with your recommendation while respecting the guardrail.',
      ],
    );

    const sharedPilotVideo = VideoResource(
      id: 'V-P003-05',
      title: 'Turn a team improvement into a shared pilot',
      helpsWith:
          'Show how to find a partner team and define a shared outcome before testing a change.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 35,
      accentColor: Color(0xFF173883),
      thumbnailOverlay: 'Start with a shared outcome',
      captionCues: [
        '0:00 — Check partner teams’ real friction before proposing standards.',
        '0:12 — Co-design one shared metric for a small pilot.',
        '0:24 — Compare how different contexts change the outcome.',
      ],
    );

    const widerImpactVideo = VideoResource(
      id: 'V-P003-06',
      title: 'Present the case for wider impact',
      helpsWith:
          'Demonstrate a one-minute update covering the shared problem, evidence and decision requested.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 32,
      accentColor: Color(0xFFF2432C),
      thumbnailOverlay: 'Make one clear request',
      captionCues: [
        '0:00 — State the shared problem across teams cleanly.',
        '0:11 — Show early pilot evidence and key differences.',
        '0:22 — End with the exact next-step decision leaders need to make.',
      ],
    );

    return switch (goalMappingId) {
      'L4G-P003-02' => const (
        tools: [decisionRightsTool, delegationTrialTool],
        videos: [ownDecisionVideo, escalateDecisionVideo],
      ),
      'L4G-P003-03' => const (
        tools: [crossTeamMapTool, pilotOutcomeReviewTool],
        videos: [sharedPilotVideo, widerImpactVideo],
      ),
      _ => const (
        tools: [scopeEvidenceTool, recognitionPlannerTool],
        videos: [showOwnedVideo, discussLevelVideo],
      ),
    };
  }

  static ({List<ToolResource> tools, List<VideoResource> videos})
  _p004Resources() {
    const appraisalEvidenceTool = ToolResource(
      id: 'T-P004-01',
      title: 'Appraisal Evidence Sheet',
      helpsWith:
          'Organise outcomes against the criteria for the current review.',
      durationLabel: '4 min tool',
      icon: Icons.fact_check_outlined,
      steps: [
        'List three agreed goals, the result and supporting evidence for each, and what you contributed.',
        'Identify any gap worth raising before the deadline.',
      ],
      practiceHint: 'Document one goal, result, and your contribution...',
      templateExample:
          'Goal: Cut deploy time | Result: Down 35% across Q1–Q2 | Contribution: Built automated smoke checks.',
      expectedOutcome:
          'A short evidence summary ready for the self-review or appraisal.',
    );

    const payChecklistTool = ToolResource(
      id: 'T-P004-02',
      title: 'Rating and Pay Discussion Checklist',
      helpsWith:
          'Prepare questions about the decisions and timing that affect compensation.',
      durationLabel: '3 min tool',
      icon: Icons.checklist_rtl_rounded,
      steps: [
        'Check the review criteria, who decides pay or bonuses, the link to rating, and the relevant dates.',
        'Bring unanswered questions to the review.',
      ],
      practiceHint: 'Note the pay criteria and dates to confirm...',
      templateExample:
          '1. Review band weighting | 2. Calibration deadline | 3. Factors still open before comp cycle closes.',
      expectedOutcome:
          'A checklist of confirmed rules and questions to discuss with the manager.',
    );

    const appraisalCaseVideo = VideoResource(
      id: 'V-P004-01',
      title: 'Build an evidence-led appraisal case',
      helpsWith:
          'Show how to turn a work outcome into evidence tied to an agreed review criterion.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 36,
      accentColor: Color(0xFF4475D7),
      thumbnailOverlay: 'Link evidence to the rating',
      captionCues: [
        '0:00 — Anchor self-review bullets to agreed goals first.',
        '0:12 — Pair each measurable outcome with your specific ownership.',
        '0:24 — Surface gaps early while there is still time to act.',
      ],
    );

    const payBonusVideo = VideoResource(
      id: 'V-P004-02',
      title: 'Ask how a rating affects pay or bonus',
      helpsWith:
          'Role-play asking about rating criteria, pay factors and decision timing without assuming a particular outcome.',
      creator: 'ConfiCircle Shorts',
      durationSeconds: 34,
      accentColor: Color(0xFF173883),
      thumbnailOverlay: 'Check the pay process',
      captionCues: [
        '0:00 — Separate the final rating conversation from compensation timing.',
        '0:11 — Ask which factors influence pay or bonus beyond rating.',
        '0:23 — Confirm the decision timeline and whether more context helps.',
      ],
    );

    return const (
      tools: [appraisalEvidenceTool, payChecklistTool],
      videos: [appraisalCaseVideo, payBonusVideo],
    );
  }

  static ToolResource findTool(
    Level4Problem problem,
    String? selectedGoalId,
    String toolId,
  ) {
    final bundle = resourcesFor(problem, selectedGoalId);
    for (final t in bundle.tools) {
      if (t.id == toolId) return t;
    }
    for (final item in bundle.youMayLike) {
      if (item.id == toolId && item.toolDetail != null) {
        return item.toolDetail!;
      }
    }
    return bundle.tools.first;
  }

  static VideoResource findVideo(
    Level4Problem problem,
    String? selectedGoalId,
    String videoId,
  ) {
    final list = resourcesFor(problem, selectedGoalId).videos;
    return list.firstWhere((v) => v.id == videoId, orElse: () => list.first);
  }

  static ExploreResourceItem findResourceItem(
    Level4Problem problem,
    String? selectedGoalId,
    String resourceId,
  ) {
    final bundle = resourcesFor(problem, selectedGoalId);
    for (final item in bundle.youMayLike) {
      if (item.id == resourceId) return item;
    }
    for (final t in bundle.tools) {
      if (t.id == resourceId) {
        return ExploreResourceItem.fromTool(t);
      }
    }
    if (bundle.youMayLike.isNotEmpty) {
      return bundle.youMayLike.first;
    }
    return ExploreResourceItem.fromTool(bundle.tools.first);
  }
}

/// Resource type mapped to its dedicated Screen destination regardless of MediaType.
enum ExploreResourceType {
  tool,
  oneSmallStep,
  article,
  quote,
  doYouKnow,
  practicalAdvice,
  story,
}

extension ExploreResourceTypeInfo on ExploreResourceType {
  String get routePrefix => switch (this) {
    ExploreResourceType.tool => '/onboarding/screen-017',
    ExploreResourceType.oneSmallStep => '/onboarding/screen-018',
    ExploreResourceType.article => '/onboarding/screen-032',
    ExploreResourceType.quote => '/onboarding/screen-033',
    ExploreResourceType.doYouKnow => '/onboarding/screen-034',
    ExploreResourceType.practicalAdvice => '/onboarding/screen-035',
    ExploreResourceType.story => '/onboarding/screen-036',
  };

  String get displayLabel => switch (this) {
    ExploreResourceType.tool => 'Tool',
    ExploreResourceType.oneSmallStep => 'One Small Step',
    ExploreResourceType.article => 'Article',
    ExploreResourceType.quote => 'Quote',
    ExploreResourceType.doYouKnow => 'Do You Know?',
    ExploreResourceType.practicalAdvice => 'Practical Advice',
    ExploreResourceType.story => 'Story',
  };

  IconData get icon => switch (this) {
    ExploreResourceType.tool => Icons.build_circle_outlined,
    ExploreResourceType.oneSmallStep => Icons.directions_run_rounded,
    ExploreResourceType.article => Icons.article_outlined,
    ExploreResourceType.quote => Icons.format_quote_rounded,
    ExploreResourceType.doYouKnow => Icons.lightbulb_outline_rounded,
    ExploreResourceType.practicalAdvice => Icons.tips_and_updates_outlined,
    ExploreResourceType.story => Icons.auto_stories_outlined,
  };

  Color get accentColor => switch (this) {
    ExploreResourceType.tool => const Color(0xFF173883),
    ExploreResourceType.oneSmallStep => const Color(0xFF2B62D6),
    ExploreResourceType.article => const Color(0xFF1E4C9A),
    ExploreResourceType.quote => const Color(0xFF5A43B5),
    ExploreResourceType.doYouKnow => const Color(0xFF0E7C66),
    ExploreResourceType.practicalAdvice => const Color(0xFFE04832),
    ExploreResourceType.story => const Color(0xFFB35C1E),
  };

  Color get badgeBackground => switch (this) {
    ExploreResourceType.tool => const Color(0xFFE7EFFC),
    ExploreResourceType.oneSmallStep => const Color(0xFFE3F0FE),
    ExploreResourceType.article => const Color(0xFFE6EEFA),
    ExploreResourceType.quote => const Color(0xFFEEEAFC),
    ExploreResourceType.doYouKnow => const Color(0xFFE1F5EE),
    ExploreResourceType.practicalAdvice => const Color(0xFFFDECE8),
    ExploreResourceType.story => const Color(0xFFFBEFE4),
  };
}

/// Underlying media format handled uniformly by CommonMediaHandler.
enum ResourceMediaType {
  none,
  video,
  audio,
  image,
  documentLink,
}

/// Unified resource item rendered in "You May Like" and detail Screens 018 & 032–036.
class ExploreResourceItem {
  const ExploreResourceItem({
    required this.id,
    required this.resourceType,
    required this.mediaType,
    required this.title,
    required this.description,
    this.highlightText,
    this.content,
    this.thumbnailOverlay,
    this.accentColor = const Color(0xFF4475D7),
    this.displayOrder = 1,
    this.fileUrl,
    this.fileLabel,
    this.mediaDurationSeconds = 32,
    this.captionCues = const [],
    this.toolDetail,
  });

  final String id;
  final ExploreResourceType resourceType;
  final ResourceMediaType mediaType;
  final String title;
  final String description;
  final String? highlightText;
  final String? content;
  final String? thumbnailOverlay;
  final Color accentColor;
  final int displayOrder;
  final String? fileUrl;
  final String? fileLabel;
  final int mediaDurationSeconds;
  final List<String> captionCues;
  final ToolResource? toolDetail;

  ExploreResourceItem copyWith({int? displayOrder}) {
    return ExploreResourceItem(
      id: id,
      resourceType: resourceType,
      mediaType: mediaType,
      title: title,
      description: description,
      highlightText: highlightText,
      content: content,
      thumbnailOverlay: thumbnailOverlay,
      accentColor: accentColor,
      displayOrder: displayOrder ?? this.displayOrder,
      fileUrl: fileUrl,
      fileLabel: fileLabel,
      mediaDurationSeconds: mediaDurationSeconds,
      captionCues: captionCues,
      toolDetail: toolDetail,
    );
  }

  factory ExploreResourceItem.fromTool(ToolResource tool) {
    return ExploreResourceItem(
      id: tool.id,
      resourceType: ExploreResourceType.tool,
      mediaType: tool.mediaType,
      title: tool.title,
      description: tool.helpsWith,
      highlightText: tool.expectedOutcome,
      content: tool.content,
      thumbnailOverlay: tool.thumbnailLabel,
      accentColor: tool.mediaAccentColor,
      displayOrder: tool.displayOrder,
      fileUrl: tool.fileUrl,
      fileLabel: tool.fileLabel,
      mediaDurationSeconds: tool.mediaDurationSeconds,
      captionCues: tool.mediaCaptionCues,
      toolDetail: tool,
    );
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
    this.expectedOutcome,
    this.content,
    this.mediaType = ResourceMediaType.none,
    this.fileUrl,
    this.fileLabel,
    this.mediaDurationSeconds = 30,
    this.mediaCaptionCues = const [],
    this.mediaAccentColor = const Color(0xFF4475D7),
    this.thumbnailLabel,
    this.displayOrder = 1,
  });

  final String id;
  final String title;
  final String helpsWith;
  final String durationLabel;
  final IconData icon;
  final List<String> steps;
  final String practiceHint;
  final String templateExample;
  final String? expectedOutcome;
  final String? content;
  final ResourceMediaType mediaType;
  final String? fileUrl;
  final String? fileLabel;
  final int mediaDurationSeconds;
  final List<String> mediaCaptionCues;
  final Color mediaAccentColor;
  final String? thumbnailLabel;
  final int displayOrder;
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
    this.thumbnailOverlay,
  });

  final String id;
  final String title;
  final String helpsWith;
  final String creator;
  final int durationSeconds;
  final Color accentColor;
  final List<String> captionCues;
  final String? thumbnailOverlay;
}
