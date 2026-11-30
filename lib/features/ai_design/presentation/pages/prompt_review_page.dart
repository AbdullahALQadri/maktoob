import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../../data/models/generation_status_model.dart';
import '../cubit/ai_design_cubit.dart';
import '../cubit/ai_design_state.dart';
import '../widgets/ai_error_message.dart';
import '../widgets/generation_overlay.dart';
import 'image_result_page.dart';

part 'prompt_review_body.dart';

part 'prompt_card.dart';

const int kMaxPromptChars = 500;

/// Page 2 — Review and edit the generated Arabic prompt, then trigger image generation.
class PromptReviewPage extends StatefulWidget {
  final int imageId;
  final String promptText;
  final String? promptVersion;
  final List<ImprovementSuggestion> improvementSuggestions;

  const PromptReviewPage({
    super.key,
    required this.imageId,
    required this.promptText,
    this.promptVersion,
    this.improvementSuggestions = const [],
  });

  @override
  State<PromptReviewPage> createState() => _PromptReviewPageState();
}

class _PromptReviewPageState extends State<PromptReviewPage> {
  late final TextEditingController _ctrl;
  int _charCount = 0;
  // Indexes of suggestions the user has already applied. Each chip can be
  // tapped at most once so the prompt doesn't accumulate duplicates.
  final Set<int> _appliedSuggestions = {};

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.promptText);
    _charCount = _ctrl.text.length;
    _ctrl.addListener(() {
      if (mounted) setState(() => _charCount = _ctrl.text.length);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _applySuggestion(int index, ImprovementSuggestion s) {
    if (_appliedSuggestions.contains(index)) return;
    final next = '${_ctrl.text.trim()} ${s.text}'.trim();
    _ctrl.text = next;
    _ctrl.selection = TextSelection.fromPosition(
      TextPosition(offset: _ctrl.text.length),
    );
    setState(() => _appliedSuggestions.add(index));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocConsumer<AiDesignCubit, AiDesignState>(
      listener: (ctx, state) {
        if (state is AiImageCompleted) {
          Navigator.of(ctx).pushReplacement(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: ctx.read<AiDesignCubit>(),
                child: ImageResultPage(
                  imageId: state.imageId,
                  imageUrl: state.imageUrl,
                  provider: state.provider,
                  model: state.model,
                  generationTimeMs: state.generationTimeMs,
                  styleTitle: state.styleTitle,
                ),
              ),
            ),
          );
        } else if (state is AiDesignError) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
                content: Text(localizeAiDesignError(state.message, loc)),
                backgroundColor: Colors.red),
          );
        }
      },
      builder: (ctx, state) {
        final isGenerating = state is AiImageGenerating;
        return PopScope(
          canPop: !isGenerating,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                content: Text(
                    loc?.translate('ai_generating_wait') ?? 'جاري التوليد...'),
              ));
            }
          },
          child: Scaffold(
            backgroundColor: context.scaffoldBg,
            appBar: MaktoobAppBar(
              title: loc?.translate('ai_review_description_title') ??
                  'مراجعة الوصف',
              onClose: () => Navigator.of(ctx).pop(),
              onForward: () => Navigator.of(ctx).pop(),
            ),
            body: Stack(
              children: [
                _buildBody(ctx, state, loc),
                if (isGenerating) const GenerationOverlay(isPromptPhase: false),
              ],
            ),
          ),
        );
      },
    );
  }
}
