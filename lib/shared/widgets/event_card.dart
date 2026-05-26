import 'package:flutter/material.dart';
import '../../features/events/event_models.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onBook;

  const EventCard({super.key, required this.event, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(event.location),
            const SizedBox(height: 4),
            Text(event.formattedRange),
            const SizedBox(height: 8),
            Text(event.description),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('\$${event.price.toStringAsFixed(2)}'),
                FilledButton(onPressed: onBook, child: const Text('Book now')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
