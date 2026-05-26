import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../events/events_repository.dart';
import '../qr/qr_codec.dart';
import '../qr/qr_payload.dart';
import 'booking_providers.dart';

class TicketDetailScreen extends ConsumerWidget {
  const TicketDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingByIdProvider(bookingId));

    return bookingAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(body: Center(child: Text('Failed to load ticket: $error'))),
      data: (booking) {
        if (booking == null) {
          return const Scaffold(body: Center(child: Text('Ticket not found.')));
        }
        final eventAsync = ref.watch(eventByIdProvider(booking.eventId));
        return Scaffold(
          appBar: AppBar(title: const Text('Ticket details')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: QrImageView(
                    data: QrCodec.encode(QrPayload.fromBooking(booking)),
                    size: 200,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text('Booking ID: ${booking.displayId}'),
                Text('Status: ${booking.bookingStatus}'),
                Text('Quantity: ${booking.quantity}'),
                const SizedBox(height: 12),
                eventAsync.maybeWhen(
                  data: (event) => Text('Event: ${event?.title ?? 'Unknown event'}'),
                  orElse: () => const Text('Event: Loading...'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
