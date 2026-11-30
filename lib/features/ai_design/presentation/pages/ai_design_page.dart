import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../config/locale/app_localizations.dart';
import '../../../../config/routes/app_routes.dart';
import '../../../../core/core.dart';
import '../cubit/ai_design_cubit.dart';
import '../cubit/ai_design_state.dart';
import '../widgets/ai_error_message.dart';
import '../widgets/ai_form_fields_widget.dart';
import '../widgets/ai_image_grid.dart';
import '../widgets/generation_overlay.dart';
import '../widgets/template_invitation_canvas.dart';
import '../../data/models/ai_image_model.dart';
import 'prompt_review_page.dart';
import 'template_preview_page.dart';

part 'ai_design_custom_tab.dart';
part 'ai_design_other_tabs.dart';

part 'mood_tags_row.dart';

/// The invitation cover step. Exactly three choices:
///  0. Ready template — pick a text-free background; the event's texts are
///     laid over it on-device (no generation at all).
///  1. Custom design — describe what you like (+ optional template as
///     inspiration) and we design it.
///  2. Upload yours — a finished image used as-is.
class AiDesignPage extends StatefulWidget {
  final int eventId;
  final int eventTypeId;

  /// Event title carried over from the previous wizard page (pre-fills the
  /// "event title" field instead of re-asking the user).
  final String? eventTitle;

  /// Texts laid over a ready template (names, date, venue from page 1).
  final InvitationTexts templateTexts;

  const AiDesignPage({
    super.key,
    required this.eventId,
    required this.eventTypeId,
    this.eventTitle,
    this.templateTexts = const InvitationTexts(),
  });

  @override
  State<AiDesignPage> createState() => _AiDesignPageState();
}

class _AiDesignPageState extends State<AiDesignPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _freeformCtrl = TextEditingController();

  static const _moodTagKeys = ['festive', 'formal', 'family'];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) {
        context.read<AiDesignCubit>().switchTab(_tabs.index);
      }
    });
    context.read<AiDesignCubit>().load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _freeformCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocConsumer<AiDesignCubit, AiDesignState>(
      listener: (ctx, state) {
        if (state is AiPromptReady) {
          Navigator.of(ctx).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: ctx.read<AiDesignCubit>(),
                child: PromptReviewPage(
                  imageId: state.imageId,
                  promptText: state.promptText,
                  promptVersion: state.promptVersion,
                  improvementSuggestions: state.improvementSuggestions,
                ),
              ),
            ),
          );
        } else if (state is AiImageSaved) {
          Navigator.of(ctx).popUntil(
            (route) => route.settings.name == Routes.aiDesign || route.isFirst,
          );
          Navigator.of(ctx).pop(state.imageUrl);
        }
      },
      builder: (ctx, state) {
        final isGenerating = state is AiDesignReady && state.isGenerating;
        final isUploading = state is AiDesignReady && state.isUploading;

        return PopScope(
          canPop: !isGenerating && !isUploading,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                content: Text(loc?.translate('ai_generating_wait') ??
                    'جاري التوليد...'),
              ));
            }
          },
          child: Scaffold(
            backgroundColor: context.scaffoldBg,
            appBar: MaktoobAppBar(
              title: loc?.translate('ai_studio_title') ?? 'استوديو التصميم',
              onClose: () => Navigator.of(ctx).pop(),
            ),
            body: Stack(
              children: [
                _buildBody(ctx, state, loc),
                if (isGenerating) const GenerationOverlay(isPromptPhase: true),
                // Saving an uploaded design: a plain loader, never the
                // "writing the description" overlay — nothing is generated.
                if (isUploading)
                  ColoredBox(
                    color: AppColors.black.withValues(alpha: 0.35),
                    child: const Center(child: AppLoader(pulsing: true)),
                  ),
              ],
            ),
            // The design bar belongs to "Custom design" only.
            bottomNavigationBar:
                (state is! AiDesignReady || state.activeTab != 1)
                    ? null
                    : _BottomGenerateBar(
                        state: state,
                        onGenerate: () =>
                            ctx.read<AiDesignCubit>().generatePrompt(),
                      ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext ctx, AiDesignState state, AppLocalizations? loc) {
    if (state is AiDesignLoading) {
      return const Center(child: AppLoader(pulsing: true));
    }
    if (state is! AiDesignReady) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(state is AiDesignError
              ? localizeAiDesignError(state.message, loc)
              : 'حدث خطأ'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ctx.read<AiDesignCubit>().load(),
            child: Text(loc?.translate('common_retry') ?? 'إعادة المحاولة'),
          ),
        ]),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
          child: PillTabs(
            controller: _tabs,
            tabs: [
              loc?.translate('ai_tab_template') ?? 'قالب جاهز',
              loc?.translate('ai_tab_custom') ?? 'تصميم خاص',
              loc?.translate('ai_tab_upload') ?? 'ارفع تصميمك',
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _buildTemplateTab(ctx, state, loc),
              _buildCustomTab(ctx, state, loc),
              _buildUploadTab(ctx, state, loc),
            ],
          ),
        ),
      ],
    );
  }

  String _localizeError(String error, AppLocalizations? loc) =>
      localizeAiDesignError(error, loc);
}
