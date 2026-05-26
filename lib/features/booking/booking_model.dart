class BookingModel {
  final String bookingId;
  final String eventId;
  final String userId;
  final String qrToken;
  final bool checkedIn;
  final DateTime? checkedInAt;
  final String? checkedInBy;
  final String bookingStatus;
  final DateTime bookingDate;
  final int quantity;
  final double totalPrice;

  BookingModel({
    required this.bookingId,
    required this.eventId,
    required this.userId,
    required this.qrToken,
    required this.checkedIn,
    this.checkedInAt,
    this.checkedInBy,
    required this.bookingStatus,
    required this.bookingDate,
    required this.quantity,
    required this.totalPrice,
  });

  bool get isConfirmed => bookingStatus == 'confirmed';

  String get displayId =>
      bookingId.length > 8 ? bookingId.substring(0, 8) : bookingId;

  bool get canShowQr => isConfirmed && qrToken.isNotEmpty;

  factory BookingModel.fromJson(Map<String, dynamic> data) {
    return BookingModel(
      bookingId: data['bookingId'] as String? ?? '',
      eventId: data['eventId'] as String? ?? '',
      userId: data['userId'] as String? ?? '',
      qrToken: data['qrToken'] as String? ?? '',
      checkedIn: data['checkedIn'] as bool? ?? false,
      checkedInAt: _optionalTimestamp(data['checkedInAt']),
      checkedInBy: data['checkedInBy'] as String?,
      bookingStatus: data['bookingStatus'] as String? ?? 'confirmed',
      bookingDate: _timestampToDateTime(data['bookingDate']),
      quantity: (data['quantity'] as num?)?.toInt() ?? 1,
      totalPrice: (data['totalPrice'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'eventId': eventId,
      'userId': userId,
      'qrToken': qrToken,
      'checkedIn': checkedIn,
      if (checkedInAt != null) 'checkedInAt': checkedInAt!.toIso8601String(),
      if (checkedInBy != null) 'checkedInBy': checkedInBy,
      'bookingStatus': bookingStatus,
      'bookingDate': bookingDate.toIso8601String(),
      'quantity': quantity,
      'totalPrice': totalPrice,
    };
  }

  static DateTime? _optionalTimestamp(Object? value) {
    if (value == null) {
      return null;
    }
    return _timestampToDateTime(value);
  }

  static DateTime _timestampToDateTime(Object? value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
