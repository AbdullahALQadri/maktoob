part of 'explore_screen.dart';

class _Hero extends StatelessWidget {
  final AppLocalizations t;

  const _Hero({required this.t});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.translate('explore_brand'),
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          t.translate('explore_hero_title'),
          style: AppTextStyles.headlineMedium.copyWith(
            color: context.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          t.translate('explore_hero_subtitle'),
          style:
              AppTextStyles.bodyMedium.copyWith(color: context.textSecondary),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: AppTextStyles.titleSmall.copyWith(
          color: context.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  final ExploreLoaded state;
  final AppLocalizations t;
  final ValueChanged<TemplatePreviewEntity> onTemplateTap;

  const _Gallery({
    required this.state,
    required this.t,
    required this.onTemplateTap,
  });

  @override
  Widget build(BuildContext context) {
    if (state.templatesLoading) {
      return const Padding(
        padding: EdgeInsetsDirectional.all(AppSpacing.lg),
        child: Center(
          child: MkSpinner(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
          ),
        ),
      );
    }
    if (state.templates.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Text(
          t.translate('explore_no_designs'),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall.copyWith(color: context.textSecondary),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.templates.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (_, i) => TemplatePreviewTile(
        template: state.templates[i],
        onTap: () => onTemplateTap(state.templates[i]),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final AppLocalizations t;
  final VoidCallback onStartTap;
  final VoidCallback onLoginTap;

  const _BottomActions({
    required this.t,
    required this.onStartTap,
    required this.onLoginTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.smd,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.themeSurface,
        border: Border(top: BorderSide(color: context.borderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              text: t.translate('explore_start_free'),
              onPressed: onStartTap,
            ),
          ),
          TextButton(
            onPressed: onLoginTap,
            child: Text(
              t.translate('explore_have_account'),
              style: AppTextStyles.labelLarge
                  .copyWith(color: AppColors.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}
