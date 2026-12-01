import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../../../core/widgets/loading/mk_spinner.dart';
import '../cubit/ai_design_cubit.dart';
import '../cubit/ai_design_state.dart';
import '../widgets/ai_error_message.dart';

/// The finished design: shown whole (an invitation is 9:16, nothing is
/// cropped), "Use this design", then share or copy its link. It never names
/// how it was made (PRODUCT.md).
class ImageResultPage extends StatelessWidget {
  const ImageResultPage({super.key, required this.imageId, required this.imageUrl});

  final int imageId;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocConsumer<AiDesignCubit, AiDesignState>(
      listener: (ctx, state) {
        if (state is AiDesignError) AppSnackBar.showError(ctx, message: localizeAiDesignError(state.message, loc));
      },
      builder: (ctx, state) => Scaffold(
        backgroundColor: context.scaffoldBg,
        appBar: MaktoobAppBar(
          title: context.tr('ai_final_result_title'),
          showCloseButton: false,
          onClose: () => Navigator.of(ctx).pop(),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Design(url: imageUrl),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    key: const Key('ai_use_design'),
                    text: context.tr('ai_use_image_btn'),
                    icon: Icons.check_circle_outline,
                    isLoading: state is AiImageSaved,
                    onPressed: state is AiImageSaved ? null : () => ctx.read<AiDesignCubit>().saveImage(imageId, imageUrl),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _share(),
                          icon: const Icon(Icons.share_outlined, size: 18),
                          label: Text(context.tr('ai_share_image')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _copyLink(context),
                          icon: const Icon(Icons.link_rounded, size: 18),
                          label: Text(context.tr('ai_copy_image_link')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _share() async {
    try {
      await SharePlus.instance.share(ShareParams(text: imageUrl));
    } catch (_) {}
  }

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: imageUrl));
    if (context.mounted) AppSnackBar.showSuccess(context, message: context.tr('ai_image_link_copied'));
  }
}

/// The invitation at 9:16, at most 520 tall, on a flat outlined card.
class _Design extends StatelessWidget {
  const _Design({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 520),
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.themeSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.borderColor),
            ),
            child: url.isEmpty
                ? Icon(Icons.image_outlined, size: 48, color: context.iconDefault)
                : CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.contain,
                    placeholder: (_, _) => const Center(child: MkSpinner()),
                    errorWidget: (_, _, _) => Icon(Icons.broken_image_outlined, size: 48, color: context.iconDefault),
                  ),
          ),
        ),
      ),
    );
  }
}
