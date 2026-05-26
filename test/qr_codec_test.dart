import 'package:event_sparkle/features/booking/booking_model.dart';
import 'package:event_sparkle/features/qr/qr_codec.dart';
import 'package:event_sparkle/features/qr/qr_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('encodes and decodes v1 payload', () {
    final booking = BookingModel(
      bookingId: 'user1_event1',
      eventId: 'event1',
      userId: 'user1',
      qrToken: 'token-abc',
      checkedIn: false,
      bookingStatus: 'confirmed',
      bookingDate: DateTime(2026, 5, 23),
      quantity: 2,
      totalPrice: 40,
    );

    final encoded = QrCodec.encode(QrPayload.fromBooking(booking));
    expect(encoded, 'v1|user1_event1|token-abc');

    final decoded = QrCodec.tryDecode(encoded);
    expect(decoded, isNotNull);
    expect(decoded!.bookingId, booking.bookingId);
    expect(decoded.token, booking.qrToken);
    expect(decoded.matches(booking), isTrue);
  });

  test('decodes legacy token-only payload', () {
    final decoded = QrCodec.tryDecode('legacy-token-xyz');
    expect(decoded, isNotNull);
    expect(decoded!.isLegacy, isTrue);
    expect(decoded.token, 'legacy-token-xyz');
  });
}
