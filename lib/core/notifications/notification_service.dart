// Simplified no-op NotificationService to avoid dependency on FCM and
// local notification plugins in a minimal build. Methods are safe to call
// from app code but perform no work.

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  /// No-op initialize for simplified builds.
  static Future<void> initialize() async {
    return;
  }

  /// No-op token save.
  Future<void> saveTokenForUser(String uid) async {
    return;
  }
}
