import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'event_models.dart';
import 'events_repository.dart';

const _defaultPageSize = 20;

class EventsPageState {
  const EventsPageState({
    this.items = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
    this.nextOffset,
  });

  final List<EventModel> items;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final Object? error;
  final int? nextOffset;

  EventsPageState copyWith({
    List<EventModel>? items,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    Object? error,
    int? nextOffset,
    bool clearError = false,
  }) {
    return EventsPageState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: clearError ? null : (error ?? this.error),
      nextOffset: nextOffset ?? this.nextOffset,
    );
  }
}

class EventsPageNotifier extends StateNotifier<EventsPageState> {
  EventsPageNotifier(this._repository)
    : super(const EventsPageState(isLoading: true)) {
    refresh();
  }

  final EventsRepository _repository;

  Future<void> refresh() async {
    state = const EventsPageState(isLoading: true);
    try {
      final page = await _repository.fetchPublishedEventsPage(
        limit: _defaultPageSize,
      );
      state = EventsPageState(
        items: page.items,
        hasMore: page.hasMore,
        nextOffset: page.nextOffset,
      );
    } catch (error) {
      state = EventsPageState(error: error);
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.nextOffset == null) {
      return;
    }

    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final page = await _repository.fetchPublishedEventsPage(
        limit: _defaultPageSize,
        startAfterOffset: state.nextOffset,
      );
      state = EventsPageState(
        items: [...state.items, ...page.items],
        hasMore: page.hasMore,
        nextOffset: page.nextOffset,
      );
    } catch (error) {
      state = state.copyWith(isLoadingMore: false, error: error);
    }
  }
}

final eventsPageProvider =
    StateNotifierProvider<EventsPageNotifier, EventsPageState>((ref) {
      return EventsPageNotifier(ref.watch(eventsRepoProvider));
    });
