part of 'app_image.dart';

/// Circular avatar image widget.
class AppAvatar extends StatelessWidget {
  /// The image source.
  final String? imageUrl;

  /// Fallback initials when no image.
  final String? initials;

  /// Avatar size.
  final double size;

  /// Background color for initials.
  final Color? backgroundColor;

  /// Text color for initials.
  final Color? textColor;

  /// Border color.
  final Color? borderColor;

  /// Border width.
  final double borderWidth;

  /// Placeholder widget.
  final Widget? placeholder;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = 48,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.borderWidth = 0,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBackgroundColor = backgroundColor ?? AppColors.primaryColor.withValues(alpha: 0.1);
    final effectiveTextColor = textColor ?? AppColors.primaryColor;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: effectiveBackgroundColor,
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? AppColors.white,
                width: borderWidth,
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildInitials(effectiveTextColor),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return placeholder ?? _buildInitials(effectiveTextColor);
              },
            )
          : _buildInitials(effectiveTextColor),
    );
  }

  Widget _buildInitials(Color textColor) {
    if (initials == null || initials!.isEmpty) {
      return Icon(
        Icons.person_outline_rounded,
        size: size * 0.5,
        color: textColor,
      );
    }

    return Center(
      child: Text(
        initials!.length > 2 ? initials!.substring(0, 2).toUpperCase() : initials!.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
