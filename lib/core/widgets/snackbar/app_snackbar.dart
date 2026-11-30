import 'dart:ui';

import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/responsive.dart';

part 'glass_snack_bar_content.dart';

/// A modern, uniform SnackBar utility for the entire application.
///
/// Features a glassmorphism design with transparent/frosted glass effect.
/// Provides consistent styling with support for different types:
/// success, error, warning, info.
///
/// Example usage:
/// ```dart
/// AppSnackBar.showSuccess(
///   context,
///   message: 'Profile updated successfully',
/// );
///
/// AppSnackBar.showError(
///   context,
///   message: 'Failed to save changes',
/// );
/// ```
class AppSnackBar {
  AppSnackBar._();

  /// Shows a success snackbar with green styling
  static void showSuccess(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    _show(
      context,
      message: message,
      title: title,
      type: SnackBarType.success,
      duration: duration,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }

  /// Shows an error snackbar with red styling
  static void showError(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    _show(
      context,
      message: message,
      title: title,
      type: SnackBarType.error,
      duration: duration,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }

  /// Shows a warning snackbar with amber styling
  static void showWarning(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    _show(
      context,
      message: message,
      title: title,
      type: SnackBarType.warning,
      duration: duration,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }

  /// Shows an info snackbar with blue styling
  static void showInfo(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    _show(
      context,
      message: message,
      title: title,
      type: SnackBarType.info,
      duration: duration,
      onAction: onAction,
      actionLabel: actionLabel,
    );
  }

  /// Shows a custom snackbar with primary app color
  static void show(
    BuildContext context, {
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onAction,
    String? actionLabel,
    Color? backgroundColor,
    Color? iconColor,
    IconData? icon,
  }) {
    _show(
      context,
      message: message,
      title: title,
      type: SnackBarType.custom,
      duration: duration,
      onAction: onAction,
      actionLabel: actionLabel,
      customBackgroundColor: backgroundColor,
      customIconColor: iconColor,
      customIcon: icon,
    );
  }

  /// Hides the current snackbar
  static void hide(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  /// Internal method to show the snackbar
  static void _show(
    BuildContext context, {
    required String message,
    String? title,
    required SnackBarType type,
    required Duration duration,
    VoidCallback? onAction,
    String? actionLabel,
    Color? customBackgroundColor,
    Color? customIconColor,
    IconData? customIcon,
  }) {
    // Hide any existing snackbar first
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    final colors = _getColors(type, customBackgroundColor, customIconColor);
    final icon = customIcon ?? _getIcon(type);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: _GlassSnackBarContent(
          message: message,
          title: title,
          icon: icon,
          accentColor: colors.accentColor,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        margin: EdgeInsets.symmetric(
          horizontal: context.dynamicWidth(0.04),
          vertical: context.dynamicHeight(0.015),
        ),
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.dynamicWidth(0.045)),
        ),
        duration: duration,
        dismissDirection: DismissDirection.horizontal,
      ),
    );
  }

  static _SnackBarColors _getColors(
    SnackBarType type,
    Color? customBg,
    Color? customIcon,
  ) {
    switch (type) {
      case SnackBarType.success:
        return _SnackBarColors(
          accentColor: AppColors.green600,
        );
      case SnackBarType.error:
        return _SnackBarColors(
          accentColor: AppColors.red500,
        );
      case SnackBarType.warning:
        return _SnackBarColors(
          accentColor: AppColors.amber600,
        );
      case SnackBarType.info:
        return _SnackBarColors(
          accentColor: AppColors.blue600,
        );
      case SnackBarType.custom:
        return _SnackBarColors(
          accentColor: customBg ?? AppColors.primaryColor,
        );
    }
  }

  static IconData _getIcon(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return Icons.check_circle_rounded;
      case SnackBarType.error:
        return Icons.error_rounded;
      case SnackBarType.warning:
        return Icons.warning_rounded;
      case SnackBarType.info:
        return Icons.info_rounded;
      case SnackBarType.custom:
        return Icons.notifications_rounded;
    }
  }
}
