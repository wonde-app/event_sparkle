import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/app_spacing.dart';
import '../../routes/route_constants.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../auth/auth_notifier.dart';
import '../events/events_repository.dart';
import 'booking_providers.dart';

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).asData?.value;
    if (user == null) {
      return const Center(child: Text('Sign in to see your tickets.'));
    }

    final bookingsAsync = ref.watch(userBookingsProvider(user.uid));

    return bookingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Failed to load tickets: $error')),
      data: (bookings) {
        if (bookings.isEmpty) {
          return const AppEmptyState(
            icon: Icons.confirmation_num_outlined,
            title: 'No tickets yet',
            subtitle: 'Book your first event to see tickets here.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            100,
          ),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index];
            final eventAsync = ref.watch(eventByIdProvider(booking.eventId));

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ListTile(
                onTap: () => context.push(
                  AppRoutePaths.ticketDetailPath(booking.bookingId),
                ),
                title: eventAsync.maybeWhen(
                  data: (event) => Text(event?.title ?? 'Event'),
                  orElse: () => const Text('Loading event...'),
                ),
                subtitle: Text(
                  '${booking.quantity} ticket(s) • ${booking.bookingStatus}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            );
          },
        );
      },
    );
  }
}
