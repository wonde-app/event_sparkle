import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_notifier.dart';
import '../booking/booking_providers.dart';
import 'event_models.dart';

class LocalEventDetailScreen extends ConsumerWidget {
  const LocalEventDetailScreen({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = event.eventDate.toLocal();
    final user = ref.watch(authNotifierProvider).asData?.value;
    final alreadyBooked = user == null
        ? false
        : ref.watch(userBookingsProvider(user.uid)).maybeWhen(
            data: (bookings) =>
                bookings.any((booking) => booking.eventId == event.eventId),
            orElse: () => false,
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Event details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(event.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
          ),
          const SizedBox(height: 8),
          Text('Location: ${event.location}'),
          const SizedBox(height: 8),
          Text('Category: ${event.category}'),
          const SizedBox(height: 8),
          Text('Ticket price: ${event.ticketPrice.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          Text('Available seats: ${event.capacity - event.ticketsSold}'),
          const SizedBox(height: 16),
          Text(event.description),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: user == null || alreadyBooked
                ? null
                : () => context.push('/booking', extra: event),
            icon: const Icon(Icons.confirmation_num_rounded),
            label: Text(alreadyBooked ? 'Already booked' : 'Book now'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/app/events/manage/${event.eventId}/edit'),
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Edit this event'),
          ),
        ],
      ),
    );
  }
}
