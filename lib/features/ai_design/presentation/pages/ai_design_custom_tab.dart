part of 'ai_design_page.dart';

/// The tab where the host describes the design.
extension _AiDesignCustomTab on _AiDesignPageState {
  /// Tab 2 — custom design: the user's words (+ optional inspiration).
  Widget _buildCustomTab(
      BuildContext ctx, AiDesignReady s, AppLocalizations? loc) {
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.mdl, 0, AppSpacing.mdl, AppSpacing.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          loc?.translate('ai_custom_hint') ??
              'صف بكلمات قليلة ما تحب، ونصمم لك غلافاً خاصاً بذوقك',
          style: TextStyle(fontSize: 13, color: context.iconSecondary),
        ),
        const SizedBox(height: AppSpacing.smd),
        TextFormField(
          controller: _freeformCtrl,
          maxLines: 5,
          minLines: 3,
          onChanged: (v) =>
              ctx.read<AiDesignCubit>().updateFreeformPrompt(v),
          decoration: InputDecoration(
            hintText: loc?.translate('ai_freeform_hint') ??
                'مثال: دعوة زفاف فاخرة...',
            filled: true,
            fillColor: context.inputFill,
            border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.smd),
        _MoodTagsRow(
          tagKeys: _AiDesignPageState._moodTagKeys,
          selected: s.selectedMoodTags,
          loc: loc,
          onToggle: (tag) => ctx.read<AiDesignCubit>().toggleMoodTag(tag),
        ),
        if (s.galleryImages.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            loc?.translate('ai_custom_inspired_label') ??
                'مستوحى من قالب (اختياري)',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: s.galleryImages.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, i) {
                final img = s.galleryImages[i];
                final selected = img.id == s.selectedImageId;
                return GestureDetector(
                  onTap: () => ctx.read<AiDesignCubit>().selectImage(img),
                  child: Container(
                    width: 68,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(
                        color: selected
                            ? AppColors.primaryColor
                            : context.borderColor,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: CachedNetworkImage(
                      imageUrl: img.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) =>
                          const ColoredBox(color: AppColors.gray100),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        _buildSharedForm(ctx, s, loc),
        const SizedBox(height: AppSpacing.lg),
      ]),
    );
  }

  Widget _buildSharedForm(
      BuildContext ctx, AiDesignReady s, AppLocalizations? loc) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        loc?.translate('ai_extra_details') ?? 'تفاصيل إضافية',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 16),
      Text(
        loc?.translate('ai_event_title_label') ?? 'ما هو عنوان الحدث؟',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: context.iconSecondary,
        ),
      ),
      const SizedBox(height: 8),
      TextFormField(
        initialValue: widget.eventTitle,
        onChanged: (v) =>
            ctx.read<AiDesignCubit>().updateFormValue('event_title', v),
        decoration: InputDecoration(
          hintText: loc?.translate('ai_event_title_hint') ?? 'مثال: حفل تخرج 2024',
          filled: true,
          fillColor: context.inputFill,
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      // Dynamic fields (kept for backward compatibility with backend forms)
      if (s.formFields.isNotEmpty) ...[
        const SizedBox(height: 16),
        AiFormFieldsWidget(
          fields: s.formFields,
          values: s.formValues,
          onChanged: (e) =>
              ctx.read<AiDesignCubit>().updateFormValue(e.key, e.value),
        ),
      ],
      if (s.generationError != null) ...[
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _localizeError(s.generationError!, loc),
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ]),
        ),
      ],
    ]);
  }
}
