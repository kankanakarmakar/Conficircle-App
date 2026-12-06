import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tour_tokens.dart';
import '../audio/intake_audio_service.dart';
import '../data/intake_state.dart';
import '../widgets/intake_shared_widgets.dart';

/// Screen 009 — Full searchable & scrollable list of Level 2 interest areas.
/// Initializes checked items from Screen 008 and returns via "Apply selections"
/// with one synchronized confirmation tone.
class Screen009AllInterests extends ConsumerStatefulWidget {
  const Screen009AllInterests({super.key});

  @override
  ConsumerState<Screen009AllInterests> createState() =>
      _Screen009AllInterestsState();
}

class _Screen009AllInterestsState extends ConsumerState<Screen009AllInterests> {
  final TextEditingController _searchController = TextEditingController();
  late Set<String> _draftSelection;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _draftSelection = Set<String>.from(ref.read(selectedInterestsProvider));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleDraft(String id, IntakeAudioService audio) {
    final wasSelected = _draftSelection.contains(id);
    setState(() {
      if (wasSelected) {
        _draftSelection.remove(id);
      } else {
        _draftSelection.add(id);
      }
    });
    if (wasSelected) {
      audio.playCheckboxDeselect();
    } else {
      audio.playCheckboxSelect();
    }
  }

  void _applySelections(IntakeAudioService audio) {
    if (_draftSelection.isEmpty) return;
    ref.read(selectedInterestsProvider.notifier).applyAll(_draftSelection);
    audio.playApplyConfirmation();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/onboarding/screen-008');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMuted = ref.watch(intakeMutedProvider);
    final audio = ref.read(intakeAudioProvider)..setMuted(isMuted);

    final trimmed = _query.trim().toLowerCase();
    final filtered = kLevel2InterestAreas.where((item) {
      if (trimmed.isEmpty) return true;
      return item.title.toLowerCase().contains(trimmed) ||
          item.category.toLowerCase().contains(trimmed);
    }).toList();

    return IntakeScaffoldFrame(
      progressFraction: 0.78,
      isMuted: isMuted,
      onToggleMute: () {
        ref.read(intakeMutedProvider.notifier).toggle();
        audio.setMuted(!isMuted);
      },
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/onboarding/screen-008');
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                'All interests',
                style: TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  height: 1.12,
                  letterSpacing: -0.4,
                  color: Color(0xFF142447),
                ),
              ),
              const Spacer(),
              Text(
                '${_draftSelection.length} selected',
                style: const TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF214296),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick as many focus areas as you like.',
            style: TextStyle(
              fontFamily: TourTypography.sansFamily,
              fontSize: 14,
              color: Color(0xFF4F6286),
            ),
          ),
          const SizedBox(height: 14),

          // Quick-filter search box above the scrollable list
          Container(
            decoration: BoxDecoration(
              color: TourColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD7E0F0)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF142447).withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              style: const TextStyle(
                fontFamily: TourTypography.sansFamily,
                fontSize: 14.5,
                color: Color(0xFF15213F),
              ),
              decoration: InputDecoration(
                hintText: 'Search interests...',
                hintStyle: const TextStyle(
                  fontFamily: TourTypography.sansFamily,
                  fontSize: 14.5,
                  color: Color(0xFF8A98B2),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: Color(0xFF5D7094),
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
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
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'No matching interests found.',
                          style: TextStyle(
                            fontFamily: TourTypography.sansFamily,
                            fontSize: 14.5,
                            color: Color(0xFF5D7094),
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
                  )
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return IntakeCheckboxCard(
                        label: item.title,
                        tag: item.category,
                        selected: _draftSelection.contains(item.id),
                        onTap: () => _toggleDraft(item.id, audio),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 14),

          IntakePrimaryButton(
            label: 'Apply selections',
            enabled: _draftSelection.isNotEmpty,
            onPressed: () => _applySelections(audio),
          ),
        ],
      ),
    );
  }
}
