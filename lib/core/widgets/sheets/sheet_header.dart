part of 'app_bottom_sheet.dart';

/// Header widget for the bottom sheet.
class _SheetHeader extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final bool showDragHandle;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final Widget? action;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  const _SheetHeader({
    this.title,
    this.subtitle,
    this.showDragHandle = true,
    this.showCloseButton = true,
    this.onClose,
    this.action,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Drag handle
        if (showDragHandle)
          Container(
            margin: EdgeInsets.only(top: context.dynamicHeight(0.015)),
            width: context.dynamicWidth(0.101),
            height: context.dynamicHeight(0.005),
            decoration: BoxDecoration(
              color: context.borderColor,
              borderRadius: BorderRadius.circular(context.dynamicWidth(0.011)),
            ),
          ),

        // Icon (if provided)
        if (icon != null) ...[
          SizedBox(height: context.dynamicHeight(0.025)),
          Container(
            width: context.dynamicWidth(0.16),
            height: context.dynamicWidth(0.16),
            decoration: BoxDecoration(
              color: iconBackgroundColor ?? AppColors.purple50,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (iconColor ?? AppColors.primaryColor).withValues(alpha: 0.2),
                  blurRadius: context.dynamicWidth(0.04),
                  offset: Offset(0, context.dynamicHeight(0.007)),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: context.dynamicWidth(0.08),
              color: iconColor ?? AppColors.primaryColor,
            ),
          ),
        ],

        // Title and close button
        if (title != null || showCloseButton)
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.dynamicWidth(0.061),
              icon != null ? context.dynamicHeight(0.02) : context.dynamicHeight(0.02),
              context.dynamicWidth(0.061),
              context.dynamicHeight(0.01),
            ),
            child: Row(
              children: [
                // Title and subtitle
                if (title != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: icon != null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                      children: [
                        Text(
                          title!,
                          textAlign: icon != null ? TextAlign.center : TextAlign.start,
                          style: TextStyle(
                            fontFamily: AppStrings.fontFamily,
                            fontSize: context.dynamicWidth(0.051),
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                        if (subtitle != null) ...[
                          SizedBox(height: context.dynamicHeight(0.005)),
                          Text(
                            subtitle!,
                            textAlign: icon != null ? TextAlign.center : TextAlign.start,
                            style: TextStyle(
                              fontFamily: AppStrings.fontFamily,
                              fontSize: context.dynamicWidth(0.035),
                              color: context.iconSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                // Spacer if no title
                if (title == null) const Spacer(),

                // Action
                if (action != null) ...[
                  action!,
                  SizedBox(width: context.dynamicWidth(0.029)),
                ],

                // Close button
                if (showCloseButton && icon == null)
                  GestureDetector(
                    onTap: onClose ?? () => Navigator.of(context).pop(),
                    child: Container(
                      width: context.dynamicWidth(0.091),
                      height: context.dynamicWidth(0.091),
                      decoration: BoxDecoration(
                        color: context.overlayBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: context.dynamicWidth(0.051),
                        color: context.iconSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),

        // Divider for sheets without icon
        if (title != null && icon == null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.dynamicWidth(0.061)),
            child: Divider(
              color: context.overlayBg,
              height: context.dynamicHeight(0.02),
            ),
          ),
      ],
    );
  }
}
