import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../cubit/ai_design_cubit.dart';
import '../cubit/ai_design_state.dart';
import '../widgets/ai_error_message.dart';

part 'image_card.dart';

/// Page 3 — Display the generated image and let user use it or regenerate.
class ImageResultPage extends StatelessWidget {
  final int imageId;
  final String imageUrl;
  final String? provider;
  final String? model;
  final int? generationTimeMs;
  final String? styleTitle;

  const ImageResultPage({
    super.key,
    required this.imageId,
    required this.imageUrl,
    this.provider,
    this.model,
    this.generationTimeMs,
    this.styleTitle,
  });

  static bool _isSaving(AiDesignState state) => state is AiImageSaved;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocConsumer<AiDesignCubit, AiDesignState>(
      listener: (ctx, state) {
        if (state is AiDesignError) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
                content: Text(localizeAiDesignError(state.message, loc)),
                backgroundColor: Colors.red),
          );
        }
      },
      builder: (ctx, state) {
        return Scaffold(
          backgroundColor: context.scaffoldBg,
          appBar: MaktoobAppBar(
            title: loc?.translate('ai_final_result_title') ?? 'النتيجة النهائية',
            titleColor: Colors.black87,
            titleLeading: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  loc?.translate('app_name') ?? 'Maktoob',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            showCloseButton: false,
            onClose: () => Navigator.of(ctx).pop(),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _ImageCard(
                imageUrl: imageUrl,
                provider: provider,
                model: model,
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: _MetaCard(
                    icon: Icons.palette_outlined,
                    label: loc?.translate('ai_style_label') ?? 'النمط',
                    value: styleTitle ?? '—',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetaCard(
                    icon: Icons.speed_rounded,
                    label: loc?.translate('ai_generation_time_label') ??
                        'وقت التوليد',
                    value: _formatTime(loc),
                  ),
                ),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isSaving(state)
                      ? null
                      : () => ctx.read<AiDesignCubit>().saveImage(imageId, imageUrl),
                  icon: const Icon(Icons.check_circle_outline,
                      color: Colors.white),
                  label: Text(
                    loc?.translate('ai_use_image_btn') ?? 'استخدم هذه الصورة',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tertiaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Regeneration is handled via Hermes refinement (not a blunt
              // regenerate button), so on a successful image we only offer
              // share + copy alongside the primary "use this image" action.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _IconActionButton(
                    icon: Icons.share_outlined,
                    tooltip: loc?.translate('ai_share_image') ?? 'مشاركة',
                    onTap: () => _shareImage(context),
                  ),
                  const SizedBox(width: 12),
                  _IconActionButton(
                    icon: Icons.link_rounded,
                    tooltip: loc?.translate('ai_copy_image_link') ?? 'نسخ الرابط',
                    onTap: () => _copyImageLink(context, loc),
                  ),
                ],
              ),
            ]),
          ),
        );
      },
    );
  }

  String _formatTime(AppLocalizations? loc) {
    if (generationTimeMs == null) return '—';
    final seconds = generationTimeMs! / 1000;
    final unit = loc?.translate('ai_generation_time_unit') ?? 'ث';
    return '${seconds.toStringAsFixed(1)} $unit';
  }

  Future<void> _shareImage(BuildContext context) async {
    try {
      await SharePlus.instance.share(ShareParams(text: imageUrl));
    } catch (e) {
      debugPrint('Share failed: $e');
    }
  }

  /// Copies the Cloudinary URL to the clipboard and confirms via SnackBar.
  ///
  /// True "save to gallery" requires an extra plugin (image_gallery_saver
  /// or gal) that the project doesn't depend on. Surfacing a copyable URL
  /// lets the user paste it anywhere — Photos, Files, a browser — without
  /// adding a dependency or lying about what the button does.
  Future<void> _copyImageLink(
      BuildContext context, AppLocalizations? loc) async {
    await Clipboard.setData(ClipboardData(text: imageUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(loc?.translate('ai_image_link_copied') ?? 'تم نسخ الرابط'),
      duration: const Duration(seconds: 2),
    ));
  }
}
