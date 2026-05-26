// Simplified no-op local notification service for minimal builds.
class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  Future<void> initialize() async => Future.value();

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    String? channelId,
  }) async => Future.value();

  Future<void> scheduleEventReminder({
    required int id,
    required String title,
    required String body,
    required DateTime eventDate,
  }) async => Future.value();

  Future<void> cancel(int id) async => Future.value();
}
