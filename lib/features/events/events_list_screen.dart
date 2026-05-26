import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/app_spacing.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_state.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/event_card.dart';
import 'events_page_provider.dart';

class EventsListScreen extends ConsumerWidget {
  const EventsListScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageState = ref.watch(eventsPageProvider);

    Widget content;
    if (pageState.isLoading && pageState.items.isEmpty) {
      content = const AppLoading();
    } else if (pageState.error != null && pageState.items.isEmpty) {
      content = AppErrorState.fromError(
        pageState.error!,
        onRetry: () => ref.read(eventsPageProvider.notifier).refresh(),
      );
    } else if (pageState.items.isEmpty) {
      content = const AppEmptyState(
        icon: Icons.event_busy_rounded,
        title: 'No events available right now',
      );
    } else {
      content = ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: pageState.items.length,
        itemBuilder: (context, index) {
          final event = pageState.items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: EventCard(
              event: event,
              onBook: () => context.push('/booking', extra: event),
            ),
          );
        },
      );
    }

    if (!showAppBar) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: content,
    );
  }
}
