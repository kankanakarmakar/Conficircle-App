import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Metadata for a Level 2 ConfiCircle interest area.
class InterestArea {
  const InterestArea({
    required this.id,
    required this.title,
    required this.category,
    this.isCoreShortList = false,
  });

  final String id;
  final String title;
  final String category;
  final bool isCoreShortList;
}

/// Curated + dummy Level 2 interest areas for Screens 008 and 009.
const List<InterestArea> kLevel2InterestAreas = [
  InterestArea(
    id: 'grow_career',
    title: 'Grow in my career',
    category: 'Career',
    isCoreShortList: true,
  ),
  InterestArea(
    id: 'build_confidence',
    title: 'Build my confidence',
    category: 'Confidence',
    isCoreShortList: true,
  ),
  InterestArea(
    id: 'communicate_effectively',
    title: 'Communicate more effectively',
    category: 'Communication',
    isCoreShortList: true,
  ),
  InterestArea(
    id: 'become_influential',
    title: 'Become more influential',
    category: 'Influence',
    isCoreShortList: true,
  ),
  InterestArea(
    id: 'speak_meetings',
    title: 'Speak up clearly in meetings',
    category: 'Communication',
  ),
  InterestArea(
    id: 'overcome_imposter',
    title: 'Overcome imposter feelings',
    category: 'Confidence',
  ),
  InterestArea(
    id: 'manage_stakeholders',
    title: 'Manage stakeholder expectations',
    category: 'Influence',
  ),
  InterestArea(
    id: 'role_transition',
    title: 'Navigate a role transition',
    category: 'Career',
  ),
  InterestArea(
    id: 'prepare_promotion',
    title: 'Prepare for a promotion',
    category: 'Career',
  ),
  InterestArea(
    id: 'difficult_conversations',
    title: 'Handle difficult conversations',
    category: 'Communication',
  ),
  InterestArea(
    id: 'healthy_boundaries',
    title: 'Set healthier boundaries at work',
    category: 'Wellbeing',
  ),
  InterestArea(
    id: 'tough_feedback',
    title: 'Give and receive tough feedback',
    category: 'Leadership',
  ),
  InterestArea(
    id: 'executive_presence',
    title: 'Build executive presence',
    category: 'Influence',
  ),
  InterestArea(
    id: 'long_term_direction',
    title: 'Clarify my long-term direction',
    category: 'Career',
  ),
  InterestArea(
    id: 'lead_small_team',
    title: 'Lead a project or small team',
    category: 'Leadership',
  ),
  InterestArea(
    id: 'calm_under_pressure',
    title: 'Stay calm under pressure',
    category: 'Confidence',
  ),
];

class SelectedReasonsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.remove(id)) {
      next.add(id);
    }
    state = next;
  }

  void clear() => state = <String>{};
}

class SelectedInterestsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String id) {
    final next = Set<String>.from(state);
    if (!next.remove(id)) {
      next.add(id);
    }
    state = next;
  }

  void applyAll(Set<String> ids) {
    state = Set<String>.from(ids);
  }

  void clear() => state = <String>{};
}

class IntakeMuteNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final selectedReasonsProvider =
    NotifierProvider<SelectedReasonsNotifier, Set<String>>(
      SelectedReasonsNotifier.new,
    );

final selectedInterestsProvider =
    NotifierProvider<SelectedInterestsNotifier, Set<String>>(
      SelectedInterestsNotifier.new,
    );

final intakeMutedProvider = NotifierProvider<IntakeMuteNotifier, bool>(
  IntakeMuteNotifier.new,
);
