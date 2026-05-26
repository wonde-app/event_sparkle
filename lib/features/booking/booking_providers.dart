import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_notifier.dart';
import '../notifications/notification_providers.dart';
import 'booking_model.dart';
import 'booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final notifications = ref.watch(notificationRepositoryProvider);
  return BookingRepository(notifications);
});

final userBookingsProvider = StreamProvider.family<List<BookingModel>, String>((
  ref,
  userId,
) {
  return ref.watch(bookingRepositoryProvider).watchBookingsByUser(userId);
});

final currentUserBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final user = ref.watch(authNotifierProvider).asData?.value;
  if (user == null) {
    return const Stream.empty();
  }
  return ref.watch(bookingRepositoryProvider).watchBookingsByUser(user.uid);
});

final bookingByIdProvider = FutureProvider.family<BookingModel?, String>((
  ref,
  bookingId,
) {
  return ref.watch(bookingRepositoryProvider).bookingById(bookingId);
});
