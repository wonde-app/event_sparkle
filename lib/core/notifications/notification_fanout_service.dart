// No-op fanout service for a minimal build.

class NotificationFanoutService {
  NotificationFanoutService();

  Future<void> fanOutToEventBookers({
    required String eventId,
    required String type,
    required String title,
    required String message,
    String? deepLink,
    Map<String, dynamic>? metadata,
  }) async {
    return;
  }

  Future<void> sendAnnouncement({
    required String eventId,
    required String title,
    required String message,
  }) async {
    return;
  }

  Future<void> notifyEventUpdate({
    required String eventId,
    required String title,
    required String message,
  }) async {
    return;
  }
}
