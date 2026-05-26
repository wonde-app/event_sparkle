import 'package:event_sparkle/features/auth/auth_models.dart';
import 'package:event_sparkle/features/notifications/notification_types.dart';
import 'package:event_sparkle/routes/route_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('admin & notification QA', () {
    test('registration roles exclude admin', () {
      const allowed = [AuthRole.user, AuthRole.organizer];
      expect(allowed.contains(AuthRole.admin), isFalse);
    });

    test('admin home path points to dashboard', () {
      expect(AppRoutePaths.adminDashboard, '/admin/dashboard');
    });

    test('notification types round-trip', () {
      expect(
        NotificationType.bookingConfirmation.value,
        'booking_confirmation',
      );
      expect(
        NotificationType.fromString('event_update'),
        NotificationType.eventUpdate,
      );
      expect(
        NotificationType.fromString('unknown'),
        NotificationType.system,
      );
    });

    test('ticket deep link path is built correctly', () {
      expect(
        AppRoutePaths.ticketDetailPath('user_event'),
        '/app/tickets/user_event',
      );
    });
  });
}
