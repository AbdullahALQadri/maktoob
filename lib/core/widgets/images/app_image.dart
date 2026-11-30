import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../utils/app_colors.dart';
import '../../utils/responsive.dart';
import 'package:maktoob/core/widgets/loading/mk_spinner.dart';

part 'app_image_sources.dart';

part 'app_avatar.dart';

/// A unified image widget that handles various image sources.
///
/// This widget automatically detects the image type and renders accordingly.
/// Supports network images, assets, SVGs, and file images with consistent
/// loading states and error handling.
///
/// Example usage:
/// ```dart
/// // Network image
/// AppImage.network(
///   'https://example.com/image.jpg',
///   width: 200,
///   height: 200,
/// )
///
/// // Asset image
/// AppImage.asset(
///   'assets/images/logo.png',
///   width: 100,
/// )
///
/// // SVG asset
/// AppImage.svg(
///   'assets/images/logo.svg',
///   width: 24,
///   color: AppColors.primary,
/// )
///
/// // File image
/// AppImage.file(
///   File('/path/to/image.jpg'),
///   width: 150,
/// )
/// ```
class AppImage extends StatelessWidget {
  /// The image source (URL, asset path, or file).
  final dynamic source;

  /// Image width.
  final double? width;

  /// Image height.
  final double? height;

  /// How to fit the image.
  final BoxFit fit;

  /// Border radius.
  final double? borderRadius;

  /// Color to apply (for SVGs).
  final Color? color;

  /// Placeholder widget while loading.
  final Widget? placeholder;

  /// Error widget when image fails to load.
  final Widget? errorWidget;

  /// Image type.
  final ImageType type;

  /// Whether to show a shimmer loading effect.
  final bool showShimmer;

  /// Clip behavior.
  final Clip clipBehavior;

  /// Image alignment.
  final Alignment alignment;

  const AppImage({
    super.key,
    required this.source,
    required this.type,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.color,
    this.placeholder,
    this.errorWidget,
    this.showShimmer = true,
    this.clipBehavior = Clip.antiAlias,
    this.alignment = Alignment.center,
  });

  /// Creates a network image widget.
  factory AppImage.network(
    String url, {
    Key? key,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    double? borderRadius,
    Widget? placeholder,
    Widget? errorWidget,
    bool showShimmer = true,
    Clip clipBehavior = Clip.antiAlias,
    Alignment alignment = Alignment.center,
  }) {
    return AppImage(
      key: key,
      source: url,
      type: ImageType.network,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius,
      placeholder: placeholder,
      errorWidget: errorWidget,
      showShimmer: showShimmer,
      clipBehavior: clipBehavior,
      alignment: alignment,
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveBorderRadius = borderRadius ?? 0;

    Widget imageWidget;

    switch (type) {
      case ImageType.network:
        imageWidget = _buildNetworkImage(context);
        break;
      case ImageType.asset:
        imageWidget = _buildAssetImage();
        break;
      case ImageType.svg:
        imageWidget = _buildSvgImage();
        break;
      case ImageType.file:
        imageWidget = _buildFileImage();
        break;
      case ImageType.memory:
        imageWidget = _buildMemoryImage();
        break;
    }

    if (effectiveBorderRadius > 0) {
      imageWidget = ClipRRect(
        borderRadius: BorderRadius.circular(effectiveBorderRadius),
        clipBehavior: clipBehavior,
        child: imageWidget,
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: imageWidget,
    );
  }
}

/// Image type enum.
enum ImageType {
  network,
  asset,
  svg,
  file,
  memory,
}
