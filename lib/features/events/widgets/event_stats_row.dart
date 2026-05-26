import 'package:flutter/material.dart';

import '../event_models.dart';

class EventStatsRow extends StatelessWidget {
  const EventStatsRow({
    super.key,
    required this.event,
    required this.availableSeats,
  });

  final EventModel event;
  final int availableSeats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 880;
        final stats = [
          _StatTile(
            icon: Icons.attach_money_rounded,
            title: 'Ticket price',
            value: '\$${event.price.toStringAsFixed(2)}',
          ),
          _StatTile(
            icon: Icons.event_seat_rounded,
            title: 'Available seats',
            value: '$availableSeats left',
          ),
          _StatTile(
            icon: Icons.people_alt_rounded,
            title: 'Attendee count',
            value: '${event.ticketsSold}',
          ),
        ];

        if (isWide) {
          return Row(
            children: stats.map((tile) => Expanded(child: tile)).toList(),
          );
        }

        return Column(
          children: stats
              .map(
                (tile) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: tile,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
