part of 'ai_design_page.dart';

/// The ready designs and the host's own picture.
extension _AiDesignOtherTabs on _AiDesignPageState {
  /// Tab 1 — ready template: tap one to preview it with the event's texts.
  Widget _buildTemplateTab(
      BuildContext ctx, AiDesignReady s, AppLocalizations? loc) {
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.mdl, 0, AppSpacing.mdl, AppSpacing.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          loc?.translate('ai_template_hint') ??
              'اختر قالباً وسنضع بيانات مناسبتك عليه مباشرة',
          style: TextStyle(fontSize: 13, color: context.iconSecondary),
        ),
        const SizedBox(height: AppSpacing.smd),
        if (s.galleryImages.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.xl),
              child: Text(
                loc?.translate('ai_gallery_empty') ?? 'لا توجد تصاميم متاحة',
                style: TextStyle(color: context.iconSecondary),
              ),
            ),
          )
        else
          AiImageGrid(
            images: s.galleryImages,
            onSelect: (img) => _openTemplate(ctx, img),
          ),
      ]),
    );
  }

  void _openTemplate(BuildContext ctx, AiImageModel template) {
    final texts = widget.templateTexts.copyWith(
      title: widget.templateTexts.title.isNotEmpty
          ? widget.templateTexts.title
          : (widget.eventTitle ?? ''),
    );
    Navigator.of(ctx).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: ctx.read<AiDesignCubit>(),
        child: TemplatePreviewPage(template: template, initialTexts: texts),
      ),
    ));
  }

  /// Tab 3 — upload your own image (a separate option from the AI designs).
  Widget _buildUploadTab(
      BuildContext ctx, AiDesignReady s, AppLocalizations? loc) {
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          loc?.translate('ai_tab_upload') ?? 'ارفع تصميمك',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          loc?.translate('ai_upload_desc') ??
              'عندك تصميم جاهز؟ ارفعه وسنستخدمه كما هو.',
          style: TextStyle(fontSize: 13, color: context.iconSecondary),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () => _pickAndUploadImage(ctx),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 20),
            decoration: BoxDecoration(
              color: context.inputFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.primaryColor.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Column(children: [
              Icon(Icons.add_photo_alternate_outlined,
                  size: 48, color: AppColors.primaryColor),
              const SizedBox(height: 12),
              Text(
                loc?.translate('ai_upload_tap') ?? 'اضغط لاختيار صورة',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'JPG · PNG · WEBP',
                style: TextStyle(fontSize: 12, color: context.iconSecondary),
              ),
            ]),
          ),
        ),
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
      ]),
    );
  }

  /// Pick an image from the gallery and upload it as a custom (non-AI) design.
  Future<void> _pickAndUploadImage(BuildContext ctx) async {
    final loc = AppLocalizations.of(ctx);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
        maxWidth: 2200,
      );
      if (picked == null || !ctx.mounted) return;
      await ctx.read<AiDesignCubit>().uploadCustomImage(File(picked.path));
    } catch (_) {
      if (!ctx.mounted) return;
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
        content: Text(loc?.translate('ai_upload_failed') ?? 'فشل رفع الصورة'),
        backgroundColor: Colors.red,
      ));
    }
  }
}
