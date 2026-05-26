import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routes/route_constants.dart';
import 'booking_model.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key, required this.booking});

  final BookingModel booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking confirmed')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.verified_rounded, color: Colors.green, size: 48),
            const SizedBox(height: 12),
            Text(
              'Your booking is confirmed',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text('Booking ID: ${booking.displayId}'),
            Text('Quantity: ${booking.quantity}'),
            Text('Total: ${booking.totalPrice.toStringAsFixed(2)}'),
            const Spacer(),
            FilledButton(
              onPressed: () => context.go(AppRoutePaths.ticketDetailPath(booking.bookingId)),
              child: const Text('View ticket'),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutePaths.tickets),
              child: const Text('Go to all tickets'),
            ),
          ],
        ),
      ),
    );
  }
}
