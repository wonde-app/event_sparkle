import '../booking/booking_model.dart';

class QrPayload {
  static const versionV1 = 'v1';
  static const legacyVersion = 'legacy';

  final String version;
  final String bookingId;
  final String token;

  const QrPayload({
    required this.bookingId,
    required this.token,
    this.version = versionV1,
  });

  factory QrPayload.fromBooking(BookingModel booking) {
    return QrPayload(
      bookingId: booking.bookingId,
      token: booking.qrToken,
    );
  }

  bool get isLegacy => version == legacyVersion;

  bool get isValid =>
      token.isNotEmpty && (isLegacy || bookingId.isNotEmpty);

  bool matches(BookingModel booking) {
    if (token != booking.qrToken) {
      return false;
    }
    if (isLegacy) {
      return true;
    }
    return bookingId == booking.bookingId;
  }
}
