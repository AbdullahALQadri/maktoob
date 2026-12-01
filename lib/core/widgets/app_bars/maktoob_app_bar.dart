import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

/// The flat bar of the wizard and the design studio: the page's own colour
/// (DESIGN.md: no seam between the bar and the page), a hairline under it.
///
///   [back or close]              [title]              [close]
///
/// - [onBack] puts a back arrow first (it points the reading way back in
///   Arabic and in English) and moves close to the end.
/// - Without [onBack], close comes first ([showCloseButton]).
/// - [titleLeading] replaces the first slot (the result page's wordmark).
class MaktoobAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  /// Null: the sky ink of the theme.
  final Color? titleColor;
  final double titleFontSize;
  final FontWeight titleFontWeight;
  final bool showCloseButton;
  final VoidCallback? onClose;

  /// Back one step (the wizard's previous step); null hides the arrow.
  final VoidCallback? onBack;
  final Widget? titleLeading;

  const MaktoobAppBar({
    super.key,
    required this.title,
    this.titleColor,
    this.titleFontSize = 18,
    this.titleFontWeight = FontWeight.w700,
    this.showCloseButton = true,
    this.onClose,
    this.onBack,
    this.titleLeading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final ink = context.primaryText;
    final close = IconButton(
      key: const Key('app_bar_close'),
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      icon: Icon(Icons.close_rounded, color: ink),
      onPressed: onClose ?? () => Navigator.of(context).pop(),
    );
    final Widget? leading = titleLeading ??
        (onBack != null
            ? IconButton(
                key: const Key('app_bar_back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: Icon(Icons.arrow_back_rounded, color: ink),
                onPressed: onBack,
              )
            : showCloseButton
                ? close
                : null);

    return AppBar(
      backgroundColor: context.scaffoldBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: leading,
      leadingWidth: titleLeading != null ? 110 : null,
      title: Text(
        title,
        style: TextStyle(color: titleColor ?? ink, fontSize: titleFontSize, fontWeight: titleFontWeight),
      ),
      actions: [if (onBack != null && showCloseButton) close],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: context.borderColor),
      ),
    );
  }
}
