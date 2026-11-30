part of 'app_snackbar.dart';

/// Glass morphism snackbar content widget
class _GlassSnackBarContent extends StatelessWidget {
  final String message;
  final String? title;
  final IconData icon;
  final Color accentColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _GlassSnackBarContent({
    required this.message,
    this.title,
    required this.icon,
    required this.accentColor,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.dynamicWidth(0.045)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            // Semi-transparent dark background for glass effect
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(context.dynamicWidth(0.045)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Container(
            // Inner dark overlay for better readability
            decoration: BoxDecoration(
              color: context.textPrimary.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(context.dynamicWidth(0.045)),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: context.dynamicWidth(0.04),
              vertical: context.dynamicHeight(0.018),
            ),
            child: Row(
              children: [
                // Accent colored icon container
                Container(
                  width: context.dynamicWidth(0.109),
                  height: context.dynamicWidth(0.109),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(context.dynamicWidth(0.029)),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: accentColor,
                    size: context.dynamicWidth(0.056),
                  ),
                ),
                SizedBox(width: context.dynamicWidth(0.035)),
                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null) ...[
                        Text(
                          title!,
                          style: TextStyle(
                            fontFamily: AppStrings.fontFamily,
                            fontSize: context.dynamicWidth(0.037),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: context.dynamicHeight(0.004)),
                      ],
                      Text(
                        message,
                        style: TextStyle(
                          fontFamily: AppStrings.fontFamily,
                          fontSize: context.dynamicWidth(0.035),
                          fontWeight: title != null ? FontWeight.w400 : FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.3,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Action button
                if (actionLabel != null && onAction != null) ...[
                  SizedBox(width: context.dynamicWidth(0.021)),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      onAction!();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.dynamicWidth(0.035),
                        vertical: context.dynamicHeight(0.01),
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(context.dynamicWidth(0.024)),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        actionLabel!,
                        style: TextStyle(
                          fontFamily: AppStrings.fontFamily,
                          fontSize: context.dynamicWidth(0.032),
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ),
                ],
                // Close/dismiss indicator
                if (actionLabel == null) ...[
                  SizedBox(width: context.dynamicWidth(0.021)),
                  Container(
                    width: context.dynamicWidth(0.08),
                    height: context.dynamicWidth(0.08),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white.withValues(alpha: 0.6),
                      size: context.dynamicWidth(0.04),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Internal class to hold snackbar colors
class _SnackBarColors {
  final Color accentColor;

  _SnackBarColors({
    required this.accentColor,
  });
}

/// Types of snackbar
enum SnackBarType {
  success,
  error,
  warning,
  info,
  custom,
}
