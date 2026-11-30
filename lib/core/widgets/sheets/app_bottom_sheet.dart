import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/responsive.dart';

part 'sheet_header.dart';

/// A modern, customizable bottom sheet widget with consistent styling.
///
/// This widget provides a reusable bottom sheet design with support
/// for drag handle, title, icons, and various sheet types.
///
/// Example usage:
/// ```dart
/// AppBottomSheet.show(
///   context,
///   title: 'Select Option',
///   child: ListView(
///     children: options.map((o) => ListTile(title: Text(o))).toList(),
///   ),
/// );
/// ```
class AppBottomSheet extends StatelessWidget {
  /// The title of the bottom sheet.
  final String? title;

  /// Subtitle text below the title.
  final String? subtitle;

  /// The content of the bottom sheet.
  final Widget child;

  /// Whether to show the drag handle.
  final bool showDragHandle;

  /// Whether to show the close button.
  final bool showCloseButton;

  /// Whether the sheet is scrollable.
  final bool isScrollable;

  /// Minimum height of the sheet as fraction of screen height.
  final double? minHeight;

  /// Maximum height of the sheet as fraction of screen height.
  final double? maxHeight;

  /// Initial height of the sheet as fraction of screen height.
  final double? initialHeight;

  /// Padding for the content.
  final EdgeInsetsGeometry? padding;

  /// Background color.
  final Color? backgroundColor;

  /// Border radius for the sheet.
  final double borderRadius;

  /// Callback when close button is pressed.
  final VoidCallback? onClose;

  /// Action widget to display in the header.
  final Widget? action;

  /// Icon to display in the header.
  final IconData? icon;

  /// Icon color.
  final Color? iconColor;

  /// Icon background color.
  final Color? iconBackgroundColor;

  const AppBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.showDragHandle = true,
    this.showCloseButton = true,
    this.isScrollable = true,
    this.minHeight,
    this.maxHeight,
    this.initialHeight,
    this.padding,
    this.backgroundColor,
    this.borderRadius = 24,
    this.onClose,
    this.action,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
  });

  /// Shows a modal bottom sheet with modern animation.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    String? subtitle,
    bool showDragHandle = true,
    bool showCloseButton = true,
    bool isScrollable = true,
    bool isDismissible = true,
    bool enableDrag = true,
    double? minHeight,
    double? maxHeight,
    double? initialHeight,
    EdgeInsetsGeometry? padding,
    Color? backgroundColor,
    double borderRadius = 24,
    Widget? action,
    IconData? icon,
    Color? iconColor,
    Color? iconBackgroundColor,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: AppColors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 350),
      ),
      builder: (context) => AppBottomSheet(
        title: title,
        subtitle: subtitle,
        showDragHandle: showDragHandle,
        showCloseButton: showCloseButton,
        isScrollable: isScrollable,
        minHeight: minHeight,
        maxHeight: maxHeight,
        initialHeight: initialHeight,
        padding: padding,
        backgroundColor: backgroundColor,
        borderRadius: borderRadius,
        action: action,
        icon: icon,
        iconColor: iconColor,
        iconBackgroundColor: iconBackgroundColor,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final effectiveMaxHeight = maxHeight ?? 0.9;
    final effectiveMinHeight = minHeight ?? 0.1;
    final effectiveBorderRadius = borderRadius == 24
        ? context.dynamicWidth(0.061)
        : borderRadius;
    final defaultPadding = EdgeInsets.fromLTRB(
      context.dynamicWidth(0.061),
      0,
      context.dynamicWidth(0.061),
      context.dynamicHeight(0.03),
    );

    Widget content = Container(
      constraints: BoxConstraints(
        maxHeight: screenHeight * effectiveMaxHeight,
        minHeight: screenHeight * effectiveMinHeight,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? context.cardBg,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(effectiveBorderRadius),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          _SheetHeader(
            title: title,
            subtitle: subtitle,
            showDragHandle: showDragHandle,
            showCloseButton: showCloseButton,
            onClose: onClose,
            action: action,
            icon: icon,
            iconColor: iconColor,
            iconBackgroundColor: iconBackgroundColor,
          ),
          // Content
          if (isScrollable)
            Flexible(
              child: SingleChildScrollView(
                padding: padding ?? defaultPadding,
                child: child,
              ),
            )
          else
            Padding(
              padding: padding ?? defaultPadding,
              child: child,
            ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: content,
    );
  }
}
