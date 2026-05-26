import '../../core/local/local_store.dart';
import 'notification_model.dart';
import 'notification_types.dart';

class NotificationRepository {
  List<NotificationModel> _forUser(String userId) {
    final items =
        LocalStore.notificationsBox.values
            .map((raw) => NotificationModel.fromJson(Map<String, dynamic>.from(raw)))
            .where((item) => item.userId == userId)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Stream<List<NotificationModel>> watchNotifications(String userId) async* {
    yield _forUser(userId);
    await for (final _ in LocalStore.notificationsBox.watch()) {
      yield _forUser(userId);
    }
  }

  Stream<int> unreadCountStream(String userId) {
    return watchNotifications(userId).map(
      (items) => items.where((item) => !item.read).length,
    );
  }

  Future<void> addNotification({
    required String userId,
    required NotificationType type,
    required String title,
    required String message,
    String? deepLink,
    Map<String, dynamic>? metadata,
  }) async {
    final now = DateTime.now();
    final id = 'ntf_${now.microsecondsSinceEpoch}';
    final item = NotificationModel(
      notificationId: id,
      userId: userId,
      type: type.value,
      title: title,
      message: message,
      read: false,
      createdAt: now,
      deepLink: deepLink,
      metadata: metadata,
    );
    await LocalStore.notificationsBox.put(id, item.toJson());
  }

  Future<void> markAsRead(String notificationId) async {
    final raw = LocalStore.notificationsBox.get(notificationId);
    if (raw == null) {
      return;
    }
    final updated = Map<String, dynamic>.from(raw)..['read'] = true;
    await LocalStore.notificationsBox.put(notificationId, updated);
  }

  Future<void> markAllAsRead(String userId) async {
    for (final key in LocalStore.notificationsBox.keys) {
      final raw = LocalStore.notificationsBox.get(key);
      if (raw == null) {
        continue;
      }
      final asMap = Map<String, dynamic>.from(raw);
      if (asMap['userId'] == userId && asMap['read'] != true) {
        asMap['read'] = true;
        await LocalStore.notificationsBox.put(key, asMap);
      }
    }
  }
}
