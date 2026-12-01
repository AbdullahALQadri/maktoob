part of 'prompt_review_page.dart';

// =============================================================================
// Prompt card with header chip + body + footer counter
// =============================================================================

class _PromptCard extends StatelessWidget {
  final TextEditingController controller;
  final int charCount;
  final String? version;
  final AppLocalizations? loc;

  const _PromptCard({
    required this.controller,
    required this.charCount,
    required this.version,
    required this.loc,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (charCount / kMaxPromptChars).clamp(0.0, 1.0);
    final draftLabel = loc?.translate('ai_draft_label') ?? 'DRAFT';
    final ver = version ?? '1.0';

    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(
          children: [
            Icon(Icons.edit_outlined,
                color: AppColors.primaryColor, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                loc?.translate('ai_generated_description') ??
                    'وصف الصورة المولد',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.inputFill,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$draftLabel V$ver',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: context.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: context.borderColor),
        const SizedBox(height: 12),
        TextFormField(
          controller: controller,
          maxLines: null,
          minLines: 6,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 14, height: 1.7),
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '$charCount / $kMaxPromptChars',
              style: TextStyle(
                fontSize: 12,
                color: context.iconSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              loc?.translate('ai_char_counter_label') ?? 'حرف',
              style: TextStyle(
                fontSize: 12,
                color: context.iconSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: context.borderColor,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                ),
              ),
            ),
          ],
        ),
      ]),
    );
  }
}

// =============================================================================
// Improvement suggestion chip
// =============================================================================

class _SuggestionChip extends StatelessWidget {
  final ImprovementSuggestion suggestion;
  final bool isApplied;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.suggestion,
    required this.isApplied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isApplied ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isApplied
              ? AppColors.primaryColor.withValues(alpha: 0.06)
              : context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isApplied
                ? AppColors.primaryColor.withValues(alpha: 0.30)
                : context.borderColor,
          ),
        ),
        child: Row(children: [
          Expanded(
            child: Text(
              suggestion.text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isApplied ? context.iconSecondary : null,
              ),
            ),
          ),
          Icon(
            isApplied ? Icons.check_circle : _iconForName(suggestion.icon),
            color: isApplied ? AppColors.primaryColor : context.iconSecondary,
            size: 18,
          ),
        ]),
      ),
    );
  }

  IconData _iconForName(String name) {
    switch (name) {
      case 'palette':
        return Icons.palette_outlined;
      case 'camera':
      case 'camera_alt':
        return Icons.camera_alt_outlined;
      case 'lightbulb':
        return Icons.lightbulb_outlined;
      case 'style':
        return Icons.style_outlined;
      default:
        return Icons.auto_awesome;
    }
  }
}
