import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local/local_store.dart';
import 'event_models.dart';

class EventsPageResult {
  const EventsPageResult({
    required this.items,
    required this.hasMore,
    this.nextOffset,
  });

  final List<EventModel> items;
  final bool hasMore;
  final int? nextOffset;
}

class EventsRepository {
  EventsRepository() {
    _seedIfEmpty();
  }

  Future<void> _seedIfEmpty() async {
    final box = LocalStore.eventsBox;
    if (box.isNotEmpty) {
      return;
    }

    final now = DateTime.now();
    final samples = [
      EventModel(
        eventId: 'ev_1',
        title: 'Sunset Beach Festival',
        description: 'Live DJ sets and food trucks by the coast.',
        category: 'Music',
        organizerId: 'org_local',
        organizerName: 'Spark Events',
        location: 'Brighton Beach',
        latitude: 50.8225,
        longitude: -0.1372,
        eventDate: now.add(const Duration(days: 5)),
        ticketPrice: 29.0,
        capacity: 400,
        ticketsSold: 132,
        status: 'published',
        createdAt: now,
      ),
      EventModel(
        eventId: 'ev_2',
        title: 'Flutter Builders Meetup',
        description: 'Community talks and networking for mobile developers.',
        category: 'Tech',
        organizerId: 'org_local',
        organizerName: 'Code Circle',
        location: 'Downtown Hub',
        latitude: 51.5072,
        longitude: -0.1276,
        eventDate: now.add(const Duration(days: 8)),
        ticketPrice: 15.0,
        capacity: 120,
        ticketsSold: 58,
        status: 'published',
        createdAt: now,
      ),
      EventModel(
        eventId: 'ev_3',
        title: 'Night Market Experience',
        description: 'Street food, local artists, and acoustic sessions.',
        category: 'Lifestyle',
        organizerId: 'org_local',
        organizerName: 'City Nights',
        location: 'Old Town Square',
        latitude: 40.7128,
        longitude: -74.006,
        eventDate: now.add(const Duration(days: 12)),
        ticketPrice: 12.5,
        capacity: 280,
        ticketsSold: 96,
        status: 'published',
        createdAt: now,
      ),
    ];

    for (final event in samples) {
      await box.put(event.eventId, event.toJson());
    }
  }

  List<EventModel> _allPublished() {
    final events =
        LocalStore.eventsBox.values
            .map((raw) => EventModel.fromJson(Map<String, dynamic>.from(raw)))
            .where((event) => event.status == 'published')
            .toList()
          ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    return events;
  }

  List<EventModel> _allEvents() {
    final events =
        LocalStore.eventsBox.values
            .map((raw) => EventModel.fromJson(Map<String, dynamic>.from(raw)))
            .toList()
          ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    return events;
  }

  Stream<List<EventModel>> eventsStream() async* {
    await _seedIfEmpty();
    yield _allPublished();
    await for (final _ in LocalStore.eventsBox.watch()) {
      yield _allPublished();
    }
  }

  Stream<List<EventModel>> allEventsStream() async* {
    await _seedIfEmpty();
    yield _allEvents();
    await for (final _ in LocalStore.eventsBox.watch()) {
      yield _allEvents();
    }
  }

  Future<EventsPageResult> fetchPublishedEventsPage({
    int limit = 20,
    int? startAfterOffset,
  }) async {
    await _seedIfEmpty();
    final all = _allPublished();
    final start = startAfterOffset ?? 0;
    final end = (start + limit).clamp(0, all.length);
    final slice = all.sublist(start, end);

    return EventsPageResult(
      items: slice,
      hasMore: end < all.length,
      nextOffset: end < all.length ? end : null,
    );
  }

  Future<EventModel?> eventById(String eventId) async {
    await _seedIfEmpty();
    final raw = LocalStore.eventsBox.get(eventId);
    if (raw == null) {
      return null;
    }
    return EventModel.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<EventModel> createEvent({
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime eventDate,
    required double ticketPrice,
    required int capacity,
  }) async {
    await _seedIfEmpty();
    final now = DateTime.now();
    final event = EventModel(
      eventId: 'ev_${now.microsecondsSinceEpoch}',
      title: title,
      description: description,
      category: category,
      organizerId: 'org_local',
      organizerName: 'Local Organizer',
      location: location,
      latitude: 0,
      longitude: 0,
      eventDate: eventDate,
      ticketPrice: ticketPrice,
      capacity: capacity,
      ticketsSold: 0,
      status: 'published',
      createdAt: now,
    );
    await LocalStore.eventsBox.put(event.eventId, event.toJson());
    return event;
  }

  Future<EventModel> updateEvent({
    required String eventId,
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime eventDate,
    required double ticketPrice,
    required int capacity,
  }) async {
    await _seedIfEmpty();
    final existing = await eventById(eventId);
    if (existing == null) {
      throw Exception('Event not found.');
    }

    final updated = EventModel(
      eventId: existing.eventId,
      title: title,
      description: description,
      category: category,
      organizerId: existing.organizerId,
      organizerName: existing.organizerName,
      bannerUrl: existing.bannerUrl,
      location: location,
      latitude: existing.latitude,
      longitude: existing.longitude,
      eventDate: eventDate,
      ticketPrice: ticketPrice,
      capacity: capacity,
      ticketsSold: existing.ticketsSold > capacity
          ? capacity
          : existing.ticketsSold,
      checkedInCount: existing.checkedInCount,
      status: existing.status,
      createdAt: existing.createdAt,
    );

    await LocalStore.eventsBox.put(updated.eventId, updated.toJson());
    return updated;
  }
}

final eventsRepoProvider = Provider((ref) => EventsRepository());

final eventsStreamProvider = StreamProvider<List<EventModel>>((ref) {
  final repo = ref.watch(eventsRepoProvider);
  return repo.eventsStream();
});

final allEventsStreamProvider = StreamProvider<List<EventModel>>((ref) {
  final repo = ref.watch(eventsRepoProvider);
  return repo.allEventsStream();
});

final eventByIdProvider = FutureProvider.family<EventModel?, String>((
  ref,
  eventId,
) {
  final repo = ref.watch(eventsRepoProvider);
  return repo.eventById(eventId);
});
