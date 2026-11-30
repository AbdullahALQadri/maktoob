part of 'prompt_review_page.dart';

/// The description under review and its suggestions.
extension _PromptReviewBody on _PromptReviewPageState {
  Widget _buildBody(BuildContext ctx, AiDesignState state, AppLocalizations? loc) {
    final isGenerating = state is AiImageGenerating;
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // AI enhancement info banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.18),
            ),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline,
                color: AppColors.primaryColor, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc?.translate('ai_enhancement_banner_title') ??
                        'تم تحسين الوصف',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc?.translate('ai_enhancement_banner_body') ??
                        'لقد قمنا بتحويل أفكارك إلى وصف تفصيلي. يمكنك التعديل عليه للحصول على أدق النتائج الممكنة.',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.brandInk.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // Prompt card
        _PromptCard(
          controller: _ctrl,
          charCount: _charCount,
          version: widget.promptVersion,
          loc: loc,
        ),
        const SizedBox(height: 20),

        // When Hermes returned refinement suggestions the user iterates through
        // them (below) and we keep a single clean action. When it returned NONE
        // (a Hermes/connection failure, or the user simply isn't happy) we also
        // surface a "regenerate prompt" button so they are never stuck.
        if (widget.improvementSuggestions.isEmpty)
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: !isGenerating ? () => Navigator.of(ctx).pop() : null,
                    icon: Icon(Icons.refresh_rounded,
                        color: AppColors.primaryColor, size: 18),
                    label: Text(
                      loc?.translate('ai_regenerate_prompt') ?? 'أعد توليد النص',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primaryColor, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: !isGenerating
                        ? () => ctx.read<AiDesignCubit>().confirmGenerate(
                              widget.imageId,
                              _ctrl.text.trim(),
                            )
                        : null,
                    icon: const Icon(Icons.auto_awesome,
                        color: Colors.white, size: 18),
                    label: Text(
                      loc?.translate('ai_generate_image_btn') ?? 'توليد الصورة',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      disabledBackgroundColor: context.borderColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: !isGenerating
                  ? () => ctx.read<AiDesignCubit>().confirmGenerate(
                        widget.imageId,
                        _ctrl.text.trim(),
                      )
                  : null,
              icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
              label: Text(
                loc?.translate('ai_generate_image_btn') ?? 'توليد الصورة',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                disabledBackgroundColor: context.borderColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),

        if (widget.improvementSuggestions.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text(
            loc?.translate('ai_improvement_suggestions') ?? 'مقترحات للتحسين',
            style: TextStyle(
              fontSize: 13,
              color: context.iconSecondary,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < widget.improvementSuggestions.length; i++) ...[
            _SuggestionChip(
              suggestion: widget.improvementSuggestions[i],
              isApplied: _appliedSuggestions.contains(i),
              onTap: () =>
                  _applySuggestion(i, widget.improvementSuggestions[i]),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ]),
    );
  }
}
