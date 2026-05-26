import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class HomeFiltersState {
  final String query;
  final String selectedCategory;
  final int page;

  const HomeFiltersState({
    this.query = '',
    this.selectedCategory = 'All',
    this.page = 0,
  });

  HomeFiltersState copyWith({
    String? query,
    String? selectedCategory,
    int? page,
  }) {
    return HomeFiltersState(
      query: query ?? this.query,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      page: page ?? this.page,
    );
  }
}

class HomeFiltersController extends StateNotifier<HomeFiltersState> {
  HomeFiltersController() : super(const HomeFiltersState());

  void updateQuery(String value) {
    state = state.copyWith(query: value, page: 0);
  }

  void selectCategory(String category) {
    state = state.copyWith(selectedCategory: category, page: 0);
  }

  void nextPage() {
    state = state.copyWith(page: state.page + 1);
  }

  void reset() {
    state = const HomeFiltersState();
  }
}

final homeFiltersProvider =
    StateNotifierProvider<HomeFiltersController, HomeFiltersState>(
  (ref) => HomeFiltersController(),
);
