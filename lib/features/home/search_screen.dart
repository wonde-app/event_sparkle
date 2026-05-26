import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/app_spacing.dart';
import '../../routes/navigation_helpers.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../events/events_page_provider.dart';
import 'home_providers.dart';
import 'widgets/category_chip.dart';
import 'widgets/premium_event_card.dart';
import 'widgets/section_header.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      ref.read(eventsPageProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(homeFiltersProvider);
    final pageState = ref.watch(eventsPageProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(eventsPageProvider.notifier).refresh(),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              100,
            ),
            sliver: SliverToBoxAdapter(child: _buildBody(filters, pageState)),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(HomeFiltersState filters, EventsPageState pageState) {
    if (pageState.isLoading && pageState.items.isEmpty) {
      return const AppLoading();
    }

    if (pageState.error != null && pageState.items.isEmpty) {
      return AppErrorState.fromError(
        pageState.error!,
        onRetry: () => ref.read(eventsPageProvider.notifier).refresh(),
      );
    }

    final events = pageState.items;
    final categories = ['All', ...events.map((event) => event.category).toSet()]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final filtered = events.where((event) {
      final query = filters.query.toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.category.toLowerCase().contains(query);

      final matchesCategory =
          filters.selectedCategory == 'All' ||
          event.category == filters.selectedCategory;

      return matchesQuery && matchesCategory;
    }).toList()..sort((a, b) => a.eventDate.compareTo(b.eventDate));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Search events',
          subtitle: 'Refine your shortlist by keyword or category.',
        ),
        TextField(
          onChanged: (value) =>
              ref.read(homeFiltersProvider.notifier).updateQuery(value),
          decoration: const InputDecoration(
            hintText: 'Search by title, category, or area',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 54,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories
                .map(
                  (category) => CategoryChip(
                    label: category,
                    selected: filters.selectedCategory == category,
                    onTap: () => ref
                        .read(homeFiltersProvider.notifier)
                        .selectCategory(category),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (filtered.isEmpty)
          const AppEmptyState(
            icon: Icons.search_off_rounded,
            title: 'No events match your filters',
          )
        else ...[
          Text('Showing ${filtered.length} events'),
          const SizedBox(height: AppSpacing.md),
          ...filtered.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: RepaintBoundary(
                child: PremiumEventCard(
                  event: event,
                  onBook: () => AppNavigation.openBooking(context, event),
                  onTap: () => AppNavigation.openEventDetails(context, event),
                ),
              ),
            ),
          ),
          if (pageState.isLoadingMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ],
    );
  }
}
