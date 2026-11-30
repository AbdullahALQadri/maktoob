part of 'skeleton_widgets.dart';

class _TabBarSkeleton extends StatelessWidget {
  const _TabBarSkeleton();

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: context.borderColor.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: List.generate(
            3,
            (index) => Expanded(
              child: Container(
                height: 44,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: index == 0
                      ? context.borderColor
                      : AppColors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EventContentSkeleton extends StatelessWidget {
  const _EventContentSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Info card skeleton
          ShimmerLoading(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: context.borderColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkeletonBox(width: 40, height: 40, borderRadius: 12),
                      const SizedBox(width: 12),
                      SkeletonBox(width: 140, height: 20, borderRadius: 4),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildInfoRowSkeleton(),
                  const SizedBox(height: 16),
                  _buildInfoRowSkeleton(),
                  const SizedBox(height: 16),
                  _buildInfoRowSkeleton(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Analytics card skeleton
          ShimmerLoading(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: context.borderColor.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkeletonBox(width: 40, height: 40, borderRadius: 12),
                      const SizedBox(width: 12),
                      SkeletonBox(width: 150, height: 20, borderRadius: 4),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildProgressSkeleton(),
                  const SizedBox(height: 16),
                  _buildProgressSkeleton(),
                  const SizedBox(height: 16),
                  _buildProgressSkeleton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowSkeleton() {
    return Row(
      children: [
        SkeletonBox(width: 40, height: 40, borderRadius: 10),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 60, height: 12, borderRadius: 4),
              const SizedBox(height: 4),
              SkeletonBox(width: 150, height: 14, borderRadius: 4),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SkeletonBox(width: 80, height: 14, borderRadius: 4),
            SkeletonBox(width: 100, height: 12, borderRadius: 4),
          ],
        ),
        const SizedBox(height: 8),
        SkeletonBox(width: double.infinity, height: 10, borderRadius: 5),
      ],
    );
  }
}

/// Bank details card skeleton for PaymentUploadScreen.
class BankDetailsCardSkeleton extends StatelessWidget {
  const BankDetailsCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: context.borderColor.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonBox(width: 40, height: 40, borderRadius: 12),
                const SizedBox(width: 12),
                SkeletonBox(width: 120, height: 20, borderRadius: 4),
              ],
            ),
            const SizedBox(height: 20),
            _buildDetailRowSkeleton(),
            const SizedBox(height: 12),
            _buildDetailRowSkeleton(),
            const SizedBox(height: 12),
            _buildDetailRowSkeleton(),
            const SizedBox(height: 12),
            _buildDetailRowSkeleton(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRowSkeleton() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SkeletonBox(width: 80, height: 14, borderRadius: 4),
          SkeletonBox(width: 120, height: 14, borderRadius: 4),
        ],
      ),
    );
  }
}
