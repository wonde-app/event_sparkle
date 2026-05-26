import '../../core/local/local_store.dart';
import '../../routes/route_constants.dart';
import '../auth/auth_models.dart';
import '../events/event_models.dart';
import '../notifications/notification_repository.dart';
import '../notifications/notification_types.dart';
import 'booking_model.dart';

class BookingRepository {
  BookingRepository(this._notifications);

  final NotificationRepository _notifications;

  List<BookingModel> _forUser(String userId) {
    final list =
        LocalStore.bookingsBox.values
            .map((raw) => BookingModel.fromJson(Map<String, dynamic>.from(raw)))
            .where((booking) => booking.userId == userId)
            .toList()
          ..sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
    return list;
  }

  Stream<List<BookingModel>> watchBookingsByUser(String userId) async* {
    yield _forUser(userId);
    await for (final _ in LocalStore.bookingsBox.watch()) {
      yield _forUser(userId);
    }
  }

  Future<BookingModel?> bookingById(String bookingId) async {
    final raw = LocalStore.bookingsBox.get(bookingId);
    if (raw == null) {
      return null;
    }
    return BookingModel.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<BookingModel> createBooking({
    required EventModel event,
    required AppUser user,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      throw Exception('Quantity must be at least 1.');
    }

    final available = event.capacity - event.ticketsSold;
    if (available < quantity) {
      throw Exception('Not enough available seats.');
    }

    final now = DateTime.now();
    final bookingId = 'bk_${user.uid}_${now.microsecondsSinceEpoch}';
    final booking = BookingModel(
      bookingId: bookingId,
      eventId: event.eventId,
      userId: user.uid,
      qrToken: 'qr_${bookingId.substring(3)}',
      checkedIn: false,
      bookingStatus: 'confirmed',
      bookingDate: now,
      quantity: quantity,
      totalPrice: quantity * event.ticketPrice,
    );

    await LocalStore.bookingsBox.put(booking.bookingId, booking.toJson());

    final rawEvent = LocalStore.eventsBox.get(event.eventId);
    if (rawEvent != null) {
      final updated = Map<String, dynamic>.from(rawEvent)
        ..['ticketsSold'] = event.ticketsSold + quantity;
      await LocalStore.eventsBox.put(event.eventId, updated);
    }

    await _notifications.addNotification(
      userId: user.uid,
      type: NotificationType.bookingConfirmation,
      title: 'Booking confirmed',
      message: 'Your ticket for ${event.title} is confirmed.',
      deepLink: AppRoutePaths.ticketDetailPath(booking.bookingId),
      metadata: {
        'bookingId': booking.bookingId,
        'eventId': event.eventId,
      },
    );

    return booking;
  }
}
