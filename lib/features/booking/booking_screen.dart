import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../routes/route_constants.dart';
import '../auth/auth_notifier.dart';
import '../events/event_models.dart';
import 'booking_providers.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.event});

  final EventModel event;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  int _quantity = 1;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).asData?.value;
    final available = widget.event.capacity - widget.event.ticketsSold;

    return Scaffold(
      appBar: AppBar(title: const Text('Book tickets')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.event.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Available seats: $available'),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Quantity'),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_quantity'),
                IconButton(
                  onPressed: _quantity < available
                      ? () => setState(() => _quantity++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Total: ${(widget.event.ticketPrice * _quantity).toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            FilledButton(
              onPressed: _submitting || user == null || available <= 0
                  ? null
                  : () async {
                      final router = GoRouter.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      setState(() => _submitting = true);
                      try {
                        final booking = await ref
                            .read(bookingRepositoryProvider)
                            .createBooking(
                              event: widget.event,
                              user: user,
                              quantity: _quantity,
                            );
                        if (!mounted) return;
                        router.go(
                          AppRoutePaths.bookingConfirmation,
                          extra: booking,
                        );
                      } catch (error) {
                        if (!mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              error.toString().replaceFirst('Exception: ', ''),
                            ),
                          ),
                        );
                      } finally {
                        if (mounted) {
                          setState(() => _submitting = false);
                        }
                      }
                    },
              child: Text(_submitting ? 'Processing...' : 'Confirm booking'),
            ),
          ],
        ),
      ),
    );
  }
}
