part of 'ai_design_page.dart';

// =============================================================================
// Mood tags row
// =============================================================================

class _MoodTagsRow extends StatelessWidget {
  final List<String> tagKeys;
  final List<String> selected;
  final ValueChanged<String> onToggle;
  final AppLocalizations? loc;

  const _MoodTagsRow({
    required this.tagKeys,
    required this.selected,
    required this.onToggle,
    required this.loc,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final key in tagKeys)
          _MoodChip(
            label: loc?.translate('ai_mood_tag_$key') ?? key,
            isSelected: selected.contains(key),
            onTap: () => onToggle(key),
          ),
        _MoodChip(
          label: loc?.translate('ai_mood_tag_add') ?? '+ إضافة طابع',
          isSelected: false,
          onTap: () {},
        ),
      ],
    );
  }
}

class _MoodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.10)
              : context.inputFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor.withValues(alpha: 0.40)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.primaryColor : context.iconSecondary,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Sticky bottom generate button
// =============================================================================

class _BottomGenerateBar extends StatelessWidget {
  final AiDesignState state;
  final VoidCallback onGenerate;

  const _BottomGenerateBar({required this.state, required this.onGenerate});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final ready = state is AiDesignReady ? state as AiDesignReady : null;
    // Each event has its own designs (the server counts); none left → no button.
    final allowance = ready?.allowance;
    final usedUp = allowance?.isUsedUp ?? false;
    final canGenerate = ready != null &&
        !ready.isGenerating &&
        !usedUp &&
        ready.activeTab == 1 &&
        (ready.freeformPromptText.trim().isNotEmpty ||
            ready.selectedImageId != null ||
            ready.selectedMoodTags.isNotEmpty);

    final String? allowanceLine = allowance == null
        ? null
        : usedUp
            ? (allowance.poolReached
                ? loc?.translate('ai_designs_unpaid_limit')
                : loc?.translate('ai_designs_used_up'))
            : (loc?.translate('ai_designs_left') ?? '')
                .replaceAll('{left}', '${allowance.designsLeft}')
                .replaceAll('{limit}', '${allowance.designsLimit}');

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 20, 14),
      decoration: BoxDecoration(
        color: context.cardBg,
        border: Border.all(color: context.borderColor),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (allowanceLine != null && allowanceLine.isNotEmpty) ...[
            Text(
              allowanceLine,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: usedUp ? AppColors.amber700 : context.iconSecondary,
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: canGenerate ? onGenerate : null,
              icon: const Icon(Icons.brush_outlined, color: Colors.white),
              label: Text(
                loc?.translate('ai_generate_design_btn') ?? 'صمّم لي',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                disabledBackgroundColor: context.borderColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
