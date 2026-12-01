import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../config/locale/l10n_context.dart';
import '../../../../../core/core.dart';

/// The invitation's cover on the design step. With a design: the whole
/// invitation as guests will see it (portrait, not cropped, nothing written
/// over it; the buttons under it change or edit it). Without one: the card
/// that invites the host to pick a design.
class DesignCoverHero extends StatelessWidget {
  final String? imageUrl;
  final VoidCallback onTap;

  const DesignCoverHero({super.key, this.imageUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
          child: Text(
            context.tr('wizard_invitation_cover'),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.textPrimary),
          ),
        ),
        if (url != null && url.isNotEmpty) _Design(url: url, onTap: onTap) else _Pick(onTap: onTap),
      ],
    );
  }
}

class _Design extends StatelessWidget {
  const _Design({required this.url, required this.onTap});

  final String url;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        button: true,
        label: context.tr('ai_change_design'),
        child: GestureDetector(
          key: const Key('design_cover'),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: Container(
                decoration: BoxDecoration(
                  color: context.themeSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  placeholder: (_, _) => const SizedBox.shrink(),
                  errorWidget: (_, _, _) => Icon(Icons.image_not_supported_outlined, color: context.iconSecondary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('design_cover'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsetsDirectional.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [AppColors.primaryColor, AppColors.tertiaryColor],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withValues(alpha: 0.2),
                  border: Border.all(color: AppColors.white.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.auto_awesome, color: AppColors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('wizard_ai_cover_compact_title'),
                      style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('wizard_ai_cover_compact_subtitle'),
                      style: TextStyle(color: AppColors.white.withValues(alpha: 0.85), fontSize: 12.5, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
