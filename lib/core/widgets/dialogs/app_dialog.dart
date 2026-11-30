import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/responsive.dart';
import '../buttons/primary_button.dart';
import '../buttons/secondary_button.dart';

part 'app_dialog_buttons.dart';
part 'app_dialog_view.dart';

/// A customizable modern dialog widget for confirmations and alerts.
///
/// This widget provides a consistent dialog design throughout the app
/// with support for various types (info, success, warning, error, confirmation).
/// Fully responsive and supports RTL languages.
///
/// Example usage:
/// ```dart
/// // Show confirmation dialog
/// final result = await AppDialog.showConfirmation(
///   context,
///   title: 'Delete Event',
///   message: 'Are you sure you want to delete this event?',
///   confirmText: 'Delete',
///   cancelText: 'Cancel',
/// );
///
/// // Show success dialog
/// await AppDialog.showSuccess(
///   context,
///   title: 'Success!',
///   message: 'Event created successfully.',
/// );
/// ```
class AppDialog extends StatelessWidget {
  /// The title of the dialog.
  final String? title;

  /// The message content of the dialog.
  final String? message;

  /// Custom content widget to display.
  final Widget? content;

  /// The type of dialog.
  final DialogType type;

  /// Primary action button text.
  final String? primaryButtonText;

  /// Secondary action button text.
  final String? secondaryButtonText;

  /// Callback for primary action.
  final VoidCallback? onPrimaryPressed;

  /// Callback for secondary action.
  final VoidCallback? onSecondaryPressed;

  /// Whether to show close button.
  final bool showCloseButton;

  /// Whether the dialog is dismissible by tapping outside.
  final bool isDismissible;

  /// Custom icon to display.
  final IconData? icon;

  /// Custom icon color.
  final Color? iconColor;

  /// Custom icon background color.
  final Color? iconBackgroundColor;

  /// Whether primary button is enabled.
  final bool isPrimaryEnabled;

  /// Whether primary button is loading.
  final bool isPrimaryLoading;

  const AppDialog({
    super.key,
    this.title,
    this.message,
    this.content,
    this.type = DialogType.info,
    this.primaryButtonText,
    this.secondaryButtonText,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.showCloseButton = false,
    this.isDismissible = true,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.isPrimaryEnabled = true,
    this.isPrimaryLoading = false,
  });

  /// Shows a confirmation dialog and returns true if confirmed.
  static Future<bool> showConfirmation(
    BuildContext context, {
    String? title,
    String? message,
    Widget? content,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    DialogType type = DialogType.warning,
    bool isDismissible = true,
    IconData? icon,
  }) async {
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: isDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => AppDialog(
        title: title,
        message: message,
        content: content,
        type: type,
        icon: icon,
        primaryButtonText: confirmText,
        secondaryButtonText: cancelText,
        isDismissible: isDismissible,
        onPrimaryPressed: () => Navigator.of(context).pop(true),
        onSecondaryPressed: () => Navigator.of(context).pop(false),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
    return result ?? false;
  }

  /// Shows a success dialog.
  static Future<void> showSuccess(
    BuildContext context, {
    String? title,
    String? message,
    String buttonText = 'OK',
    VoidCallback? onPressed,
  }) async {
    await _showAnimatedDialog(
      context: context,
      child: AppDialog(
        title: title ?? 'Success',
        message: message,
        type: DialogType.success,
        primaryButtonText: buttonText,
        onPrimaryPressed: () {
          Navigator.of(context).pop();
          onPressed?.call();
        },
      ),
    );
  }

  /// Shows an info dialog.
  static Future<void> showInfo(
    BuildContext context, {
    String? title,
    String? message,
    String buttonText = 'OK',
  }) async {
    await _showAnimatedDialog(
      context: context,
      child: AppDialog(
        title: title ?? 'Info',
        message: message,
        type: DialogType.info,
        primaryButtonText: buttonText,
        onPrimaryPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  /// Shows a custom dialog with full control.
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    bool isDismissible = true,
  }) async {
    return _showAnimatedDialog<T>(
      context: context,
      isDismissible: isDismissible,
      child: child,
    );
  }

  /// Internal method to show animated dialog.
  static Future<T?> _showAnimatedDialog<T>({
    required BuildContext context,
    required Widget child,
    bool isDismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: isDismissible,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => _buildView(context);
}

/// Type of dialog to display.
enum DialogType {
  info,
  success,
  warning,
  error,
  confirmation,
}
