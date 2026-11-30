import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../../../../injection_container.dart' as di;
import '../../../payment/presentation/screens/my_payments_screen.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';
import 'package:maktoob/core/widgets/loading/mk_spinner.dart';

part 'notification_tile.dart';

/// The host's notification inbox (payment confirmed/rejected, RSVPs,
/// design ready...). Tapping an entry marks it read and, when it belongs to
/// an event, opens that event via [onOpenEvent].
class NotificationsScreen extends StatelessWidget {
  final void Function(String eventId)? onOpenEvent;

  const NotificationsScreen({super.key, this.onOpenEvent});

  /// Pass [cubit] to share it with the caller (the bell's unread badge
  /// follows what is read here); otherwise the screen owns a fresh one.
  static Future<void> open(
    BuildContext context, {
    void Function(String eventId)? onOpenEvent,
    NotificationsCubit? cubit,
  }) {
    final screen = NotificationsScreen(onOpenEvent: onOpenEvent);
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => cubit != null
            ? BlocProvider.value(value: cubit..load(), child: screen)
            : BlocProvider(
                create: (_) => di.sl<NotificationsCubit>()..load(),
                child: screen,
              ),
      ),
    );
  }

  static IconData iconFor(String type) {
    if (type == 'event.activated') return Icons.celebration_outlined;
    if (type.startsWith('payment.approved')) return Icons.verified_outlined;
    if (type.startsWith('payment.')) return Icons.receipt_long_outlined;
    if (type.startsWith('guest.')) return Icons.how_to_reg_outlined;
    if (type.startsWith('image.') || type.startsWith('concepts.')) {
      return Icons.palette_outlined;
    }
    return Icons.notifications_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        title: Text(t.translate('notifications_title')),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) =>
                state is NotificationsLoaded && state.unreadCount > 0
                ? TextButton(
                    onPressed: () =>
                        context.read<NotificationsCubit>().markAllRead(),
                    child: Text(t.translate('notifications_mark_all_read')),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state is NotificationsError) {
            return _Message(
              icon: Icons.cloud_off_outlined,
              text: t.translate('notifications_error'),
              action: TextButton(
                onPressed: () => context.read<NotificationsCubit>().load(),
                child: Text(t.translate('common_retry')),
              ),
            );
          }
          if (state is! NotificationsLoaded) {
            return const Center(child: MkSpinner());
          }
          if (state.items.isEmpty) {
            return _Message(
              icon: Icons.notifications_none_outlined,
              text: t.translate('notifications_empty'),
            );
          }
          final showFooter =
              state.hasMore || state.isLoadingMore || state.loadMoreFailed;
          return RefreshIndicator(
            onRefresh: () => context.read<NotificationsCubit>().load(),
            child: NotificationListener<ScrollNotification>(
              // Load the next page when the end of the list comes near.
              onNotification: (n) {
                if (n.metrics.extentAfter < 300 &&
                    state.hasMore &&
                    !state.isLoadingMore &&
                    !state.loadMoreFailed) {
                  context.read<NotificationsCubit>().loadMore();
                }
                return false;
              },
              child: ListView.separated(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                itemCount: state.items.length + (showFooter ? 1 : 0),
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) => i == state.items.length
                    ? _LoadMoreFooter(
                        failed: state.loadMoreFailed,
                        onRetry: () =>
                            context.read<NotificationsCubit>().loadMore(),
                      )
                    : _NotificationTile(
                        n: state.items[i],
                        onTap: () {
                          final n = state.items[i];
                          context.read<NotificationsCubit>().markRead(n.id);
                          // A confirmed payment opens "My payments" (its receipt).
                          if (n.type == 'payment.received') {
                            Navigator.of(context).push(MyPaymentsScreen.route());
                            return;
                          }
                          final eventId = n.eventId;
                          if (eventId == null || onOpenEvent == null) return;
                          Navigator.of(context).pop();
                          onOpenEvent!(eventId);
                        },
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The end of the list while more pages exist: a spinner while the next
/// page loads, a retry when it failed.
class _LoadMoreFooter extends StatelessWidget {
  final bool failed;
  final VoidCallback onRetry;

  const _LoadMoreFooter({required this.failed, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: failed
            ? TextButton(onPressed: onRetry, child: Text(t.translate('common_retry')))
            : const SizedBox(width: 24, height: 24, child: MkSpinner(strokeWidth: 2)),
      ),
    );
  }
}
