import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/responsive.dart';

part 'app_text_field_state.dart';

/// A reusable text field widget with consistent styling.
///
/// This widget provides a customizable text input field with support for
/// validation, icons, password visibility toggle, and various input types.
///
/// Example usage:
/// ```dart
/// AppTextField(
///   controller: emailController,
///   hintText: 'Enter your email',
///   prefixIcon: Icons.email_outlined,
///   keyboardType: TextInputType.emailAddress,
///   validator: (value) => value?.isEmpty ?? true ? 'Email is required' : null,
/// )
/// ```
class AppTextField extends StatefulWidget {
  /// The controller for the text field.
  final TextEditingController? controller;

  /// The hint text to display when the field is empty.
  final String? hintText;

  /// The label text to display above the field.
  final String? labelText;

  /// The keyboard type for the text field.
  final TextInputType? keyboardType;

  /// The text input action for the keyboard.
  final TextInputAction? textInputAction;

  /// Validator function for form validation.
  final String? Function(String?)? validator;

  /// Callback when the text changes.
  final ValueChanged<String>? onChanged;

  /// Callback when the field is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Callback when the field receives focus.
  final VoidCallback? onTap;

  /// Whether this is a password field.
  final bool isPassword;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Whether the field is enabled.
  final bool enabled;

  /// Whether to auto-focus this field.
  final bool autofocus;

  /// Maximum number of lines.
  final int maxLines;

  /// Minimum number of lines.
  final int? minLines;

  /// Maximum length of the text.
  final int? maxLength;

  /// Prefix icon to display.
  final IconData? prefixIcon;

  /// Custom prefix widget.
  final Widget? prefix;

  /// Suffix icon to display.
  final IconData? suffixIcon;

  /// Custom suffix widget.
  final Widget? suffix;

  /// Callback when suffix icon is tapped.
  final VoidCallback? onSuffixTap;

  /// Text alignment.
  final TextAlign textAlign;

  /// Input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Focus node for the field.
  final FocusNode? focusNode;

  /// Initial value if no controller is provided.
  final String? initialValue;

  /// Border radius for the field.
  final double borderRadius;

  /// Content padding.
  final EdgeInsetsGeometry? contentPadding;

  /// Fill color for the field.
  final Color? fillColor;

  /// Border color when not focused.
  final Color? borderColor;

  /// Border color when focused.
  final Color? focusedBorderColor;

  /// Whether to show character counter.
  final bool showCounter;

  /// Error text to display below the field.
  final String? errorText;

  /// Helper text to display below the field.
  final String? helperText;

  const AppTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.isPassword = false,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.suffix,
    this.onSuffixTap,
    this.textAlign = TextAlign.start,
    this.inputFormatters,
    this.focusNode,
    this.initialValue,
    this.borderRadius = 12,
    this.contentPadding,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.showCounter = false,
    this.errorText,
    this.helperText,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}
