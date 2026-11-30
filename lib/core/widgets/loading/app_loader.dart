import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import 'package:maktoob/core/widgets/loading/mk_spinner.dart';

part 'app_loader_state.dart';
part 'dots_loader_state.dart';

/// A loading indicator widget with gradient styling.
///
/// This widget provides various loading indicator styles including
/// circular progress, linear progress, and pulsing animations.
///
/// Example usage:
/// ```dart
/// // Simple circular loader
/// AppLoader()
///
/// // Full screen loading overlay
/// AppLoader.fullScreen(message: 'Loading...')
///
/// // Linear progress indicator
/// AppLoader.linear(progress: 0.5)
/// ```
class AppLoader extends StatefulWidget {
  /// The size of the loader.
  final double size;

  /// The stroke width for circular loader.
  final double strokeWidth;

  /// Custom gradient colors.
  final List<Color>? gradientColors;

  /// Loading message to display.
  final String? message;

  /// Whether to show as full screen overlay.
  final bool fullScreen;

  /// Whether to use pulsing animation.
  final bool pulsing;

  /// The type of loader to display.
  final LoaderType type;

  /// Progress value for linear loader (0.0 to 1.0).
  final double? progress;

  /// Background color for full screen overlay.
  final Color? backgroundColor;

  const AppLoader({
    super.key,
    this.size = 40,
    this.strokeWidth = 3,
    this.gradientColors,
    this.message,
    this.fullScreen = false,
    this.pulsing = false,
    this.type = LoaderType.circular,
    this.progress,
    this.backgroundColor,
  });

  /// Creates a full screen loading overlay.
  const AppLoader.fullScreen({
    super.key,
    this.size = 48,
    this.strokeWidth = 3,
    this.gradientColors,
    this.message,
    this.pulsing = false,
    this.progress,
    this.backgroundColor,
  })  : fullScreen = true,
        type = LoaderType.circular;

  /// Creates a linear progress indicator.
  const AppLoader.linear({
    super.key,
    this.gradientColors,
    this.progress,
    this.message,
  })  : size = 40,
        strokeWidth = 4,
        fullScreen = false,
        pulsing = false,
        type = LoaderType.linear,
        backgroundColor = null;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}
