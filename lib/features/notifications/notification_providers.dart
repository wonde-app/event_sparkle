import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_notifier.dart';
import 'notification_model.dart';
import 'notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

final userNotificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(authNotifierProvider).asData?.value;
  if (user == null) {
    return const Stream.empty();
  }
  return ref.watch(notificationRepositoryProvider).watchNotifications(user.uid);
});

final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(authNotifierProvider).asData?.value;
  if (user == null) {
    return Stream<int>.value(0);
  }
  return ref.watch(notificationRepositoryProvider).unreadCountStream(user.uid);
});
