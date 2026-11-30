part of 'app_image.dart';

/// Where the picture comes from, and what stands in while it loads or fails.
extension AppImageSources on AppImage {
  Widget _buildNetworkImage(BuildContext context) {
    return Image.network(
      source as String,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder ?? _buildLoadingPlaceholder(context);
      },
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ?? _buildErrorPlaceholder(context);
      },
    );
  }

  Widget _buildAssetImage() {
    return Image.asset(
      source as String,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      color: color,
    );
  }

  Widget _buildSvgImage() {
    return SvgPicture.asset(
      source as String,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      colorFilter: color != null ? ColorFilter.mode(color!, BlendMode.srcIn) : null,
    );
  }

  Widget _buildFileImage() {
    return Image.file(
      source as File,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
    );
  }

  Widget _buildMemoryImage() {
    return Image.memory(
      source is List<int> ? Uint8List.fromList(source as List<int>) : source,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
    );
  }

  Widget _buildLoadingPlaceholder(BuildContext context) {
    if (showShimmer) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.borderColor,
          borderRadius: BorderRadius.circular(borderRadius ?? 0),
        ),
        child: Center(
          child: SizedBox(
            width: context.dynamicWidth(0.06),
            height: context.dynamicWidth(0.06),
            child: MkSpinner(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(context.iconDefault),
            ),
          ),
        ),
      );
    }
    return Container(
      width: width,
      height: height,
      color: context.overlayBg,
    );
  }

  Widget _buildErrorPlaceholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.overlayBg,
        borderRadius: BorderRadius.circular(borderRadius ?? 0),
      ),
      child: Icon(
        Icons.image_not_supported_outlined,
        color: context.iconDefault,
        size: context.dynamicWidth(0.08),
      ),
    );
  }
}
