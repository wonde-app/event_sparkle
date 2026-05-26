class EventModel {
  final String eventId;
  final String title;
  final String description;
  final String category;
  final String organizerId;
  final String organizerName;
  final String? bannerUrl;
  final String location;
  final double latitude;
  final double longitude;
  final DateTime eventDate;
  final double ticketPrice;
  final int capacity;
  final int ticketsSold;
  final int checkedInCount;
  final String status;
  final DateTime createdAt;

  EventModel({
    required this.eventId,
    required this.title,
    required this.description,
    required this.category,
    required this.organizerId,
    required this.organizerName,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.eventDate,
    required this.ticketPrice,
    required this.capacity,
    required this.ticketsSold,
    required this.status,
    required this.createdAt,
    this.checkedInCount = 0,
    this.bannerUrl,
  });

  factory EventModel.fromJson(Map<String, dynamic> json, {String? eventId}) {
    return EventModel(
      eventId: eventId ?? json['eventId'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled event',
      description: json['description'] as String? ?? 'No description provided.',
      category: json['category'] as String? ?? 'general',
      organizerId: json['organizerId'] as String? ?? '',
      organizerName: json['organizerName'] as String? ?? 'Unknown organizer',
      bannerUrl: json['bannerUrl'] as String?,
      location: json['location'] as String? ?? 'TBD',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      eventDate: _timestampToDateTime(json['eventDate']),
      ticketPrice:
          (json['ticketPrice'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble() ??
          0,
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      ticketsSold: (json['ticketsSold'] as num?)?.toInt() ?? 0,
      checkedInCount: (json['checkedInCount'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'published',
      createdAt: _timestampToDateTime(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'title': title,
      'description': description,
      'category': category,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'bannerUrl': bannerUrl,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'eventDate': eventDate.toIso8601String(),
      'ticketPrice': ticketPrice,
      'capacity': capacity,
      'ticketsSold': ticketsSold,
      'checkedInCount': checkedInCount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  double get price => ticketPrice;
  String get imageUrl => bannerUrl ?? '';

  String get formattedRange {
    final start =
        '${eventDate.day}/${eventDate.month} ${eventDate.hour.toString().padLeft(2, '0')}:${eventDate.minute.toString().padLeft(2, '0')}';
    return start;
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
