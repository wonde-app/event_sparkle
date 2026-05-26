import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/app_spacing.dart';
import '../../shared/widgets/app_empty_state.dart';
import 'notification_model.dart';
import 'notification_providers.dart';
import 'notification_types.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    switch (NotificationType.fromString(type)) {
      case NotificationType.bookingConfirmation:
        return Icons.confirmation_num_rounded;
      case NotificationType.eventReminder:
        return Icons.alarm_rounded;
      case NotificationType.eventUpdate:
        return Icons.event_rounded;
      case NotificationType.organizerAnnouncement:
        return Icons.campaign_rounded;
      case NotificationType.system:
        return Icons.notifications_rounded;
    }
  }

  String _relativeTime(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  Future<void> _openNotification(
    BuildContext context,
    WidgetRef ref,
    NotificationModel notification,
  ) async {
    if (!notification.read) {
      await ref
          .read(notificationRepositoryProvider)
          .markAsRead(notification.notificationId);
    }
    final deepLink = notification.deepLink;
    if (deepLink != null && deepLink.isNotEmpty && context.mounted) {
      context.go(deepLink);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(userNotificationsProvider);

    return notificationsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Failed to load: $error')),
      data: (items) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(
                    'Notifications',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  if (items.any((item) => !item.read))
                    TextButton(
                      onPressed: () async {
                        final userId = items.first.userId;
                        await ref
                            .read(notificationRepositoryProvider)
                            .markAllAsRead(userId);
                      },
                      child: const Text('Mark all read'),
                    ),
                ],
              ),
            ),
            if (items.isEmpty)
              const Expanded(
                child: AppEmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'No notifications yet',
                  subtitle: 'Your updates and alerts will appear here.',
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    100,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      color: item.read
                          ? null
                          : Theme.of(context)
                                .colorScheme
                                .primaryContainer
                                .withValues(alpha: 0.35),
                      child: ListTile(
                        onTap: () => _openNotification(context, ref, item),
                        leading: CircleAvatar(
                          child: Icon(_iconForType(item.type)),
                        ),
                        title: Text(item.title),
                        subtitle: Text(
                          '${item.message}\n${_relativeTime(item.createdAt)}',
                        ),
                        isThreeLine: true,
                        trailing: item.read
                            ? null
                            : Icon(
                                Icons.circle,
                                size: 10,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
