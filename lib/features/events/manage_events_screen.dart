import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'events_repository.dart';

class ManageEventsScreen extends ConsumerWidget {
  const ManageEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(allEventsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage events')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/app/events/manage/new'),
        icon: const Icon(Icons.add),
        label: const Text('New event'),
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Failed to load: $error')),
        data: (events) {
          if (events.isEmpty) {
            return const Center(child: Text('No events yet. Create one.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Card(
                child: ListTile(
                  title: Text(event.title),
                  subtitle: Text(
                    '${event.category} • ${event.location} • ${event.eventDate.day}/${event.eventDate.month}/${event.eventDate.year}',
                  ),
                  trailing: const Icon(Icons.edit_rounded),
                  onTap: () => context.push('/app/events/manage/${event.eventId}/edit'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
