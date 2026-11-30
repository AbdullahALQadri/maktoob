import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import 'shimmer_loading.dart';

part 'event_details_skeleton.dart';
part 'tab_bar_skeleton.dart';

/// Base skeleton box widget for building custom skeleton layouts.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsets? margin;
  final Color? color;
  final bool isCircle;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 8,
    this.margin,
    this.color,
    this.isCircle = false,
  });

  /// Creates a circular skeleton.
  const SkeletonBox.circle({
    super.key,
    required double size,
    this.margin,
    this.color,
  }) : width = size,
       height = size,
       borderRadius = 0,
       isCircle = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? context.borderColor,
        borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      ),
    );
  }
}

/// Skeleton widget for recent event cards in HomeScreen.
class RecentEventCardSkeleton extends StatelessWidget {
  const RecentEventCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: context.borderColor.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Event icon skeleton
            SkeletonBox(width: 56, height: 56, borderRadius: 16),
            const SizedBox(width: 16),
            // Event details skeleton
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 150, height: 18, borderRadius: 4),
                  const SizedBox(height: 8),
                  SkeletonBox(width: 100, height: 14, borderRadius: 4),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      SkeletonBox(width: 60, height: 20, borderRadius: 10),
                      const SizedBox(width: 8),
                      SkeletonBox(width: 80, height: 14, borderRadius: 4),
                    ],
                  ),
                ],
              ),
            ),
            // Arrow skeleton
            SkeletonBox(width: 32, height: 32, borderRadius: 16),
          ],
        ),
      ),
    );
  }
}
