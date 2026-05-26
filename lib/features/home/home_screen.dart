import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/app_spacing.dart';
import '../../features/events/event_models.dart';
import '../../features/events/events_page_provider.dart';
import '../../routes/navigation_helpers.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import 'home_providers.dart';
import 'widgets/category_chip.dart';
import 'widgets/premium_event_card.dart';
import 'widgets/section_header.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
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
            sliver: SliverToBoxAdapter(
              child: _buildContent(context, filters, pageState),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    HomeFiltersState filters,
    EventsPageState pageState,
  ) {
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
    if (events.isEmpty) {
      return const AppEmptyState(
        icon: Icons.event_busy_rounded,
        title: 'No events available',
        subtitle: 'Check back soon for new experiences.',
      );
    }

    final filtered = _applyFilters(events, filters);
    final categories = ['All', ...events.map((event) => event.category).toSet()]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHero(context),
        const SizedBox(height: AppSpacing.xl),
        _buildSearchBar(context, ref, filters),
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
        const SizedBox(height: AppSpacing.xxl),
        _buildStatsRow(context, events),
        const SizedBox(height: AppSpacing.xxl),
        const SectionHeader(
          title: 'Trending events',
          subtitle: 'Popular experiences that are getting booked fast.',
        ),
        SizedBox(
          height: 300,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _buildTrending(events).length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final event = _buildTrending(events)[index];
              return SizedBox(
                width: 320,
                child: RepaintBoundary(
                  child: PremiumEventCard(
                    event: event,
                    onBook: () => AppNavigation.openBooking(context, event),
                    onTap: () => AppNavigation.openEventDetails(context, event),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xxxl),
        const SectionHeader(
          title: 'All events',
          subtitle: 'Browse and book from the latest published events.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (filtered.isEmpty)
          const AppEmptyState(
            icon: Icons.filter_list_off_rounded,
            title: 'No matches',
            subtitle: 'Try another category or search term.',
          )
        else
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
          )
        else if (!pageState.hasMore && filtered.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text(
              'All loaded (${filtered.length} shown)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _buildHero(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Discover your next unforgettable night',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Explore premium experiences, save your favorites, and secure your spot in seconds.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimary.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton.primary(
            label: 'Explore events',
            icon: Icons.explore_rounded,
            onPressed: () => AppNavigation.goToSearch(context),
            expand: false,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    WidgetRef ref,
    HomeFiltersState filters,
  ) {
    return TextField(
      onChanged: (value) =>
          ref.read(homeFiltersProvider.notifier).updateQuery(value),
      decoration: InputDecoration(
        hintText: 'Search by event, category, or location',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: filters.query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: () =>
                    ref.read(homeFiltersProvider.notifier).updateQuery(''),
              ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, List<EventModel> events) {
    final upcomingCount = events
        .where((event) => event.eventDate.isAfter(DateTime.now()))
        .length;
    final venueCount = events
        .where((event) => event.location.isNotEmpty)
        .length;

    return Row(
      children: [
        _statCard(context, '$upcomingCount', 'Upcoming'),
        const SizedBox(width: AppSpacing.md),
        _statCard(context, '$venueCount', 'Live venues'),
        const SizedBox(width: AppSpacing.md),
        _statCard(context, '${events.length}', 'Loaded'),
      ],
    );
  }

  Widget _statCard(BuildContext context, String value, String label) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  List<EventModel> _applyFilters(
    List<EventModel> events,
    HomeFiltersState filters,
  ) {
    final query = filters.query.toLowerCase();
    final category = filters.selectedCategory;

    return events.where((event) {
      final matchesQuery =
          query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.category.toLowerCase().contains(query);

      final matchesCategory = category == 'All' || event.category == category;

      return matchesQuery && matchesCategory;
    }).toList()..sort((a, b) => a.eventDate.compareTo(b.eventDate));
  }

  List<EventModel> _buildTrending(List<EventModel> events) {
    final list = [...events]
      ..sort((a, b) => b.ticketsSold.compareTo(a.ticketsSold));
    return list.take(5).toList();
  }
}
