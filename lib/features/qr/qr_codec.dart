import 'qr_payload.dart';

class QrCodec {
  static const _separator = '|';

  static String encode(QrPayload payload) {
    return '${payload.version}$_separator${payload.bookingId}$_separator${payload.token}';
  }

  /// Decodes v1 payloads or treats the raw string as a legacy token-only QR.
  static QrPayload? tryDecode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final parts = trimmed.split(_separator);
    if (parts.length == 3 && parts[0] == QrPayload.versionV1) {
      final bookingId = parts[1];
      final token = parts[2];
      if (bookingId.isEmpty || token.isEmpty) {
        return null;
      }
      return QrPayload(
        version: QrPayload.versionV1,
        bookingId: bookingId,
        token: token,
      );
    }

    if (!trimmed.contains(_separator)) {
      return QrPayload(
        version: QrPayload.legacyVersion,
        bookingId: '',
        token: trimmed,
      );
    }

    return null;
  }
}
