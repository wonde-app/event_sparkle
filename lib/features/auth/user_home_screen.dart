import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_notifier.dart';
import '../events/events_list_screen.dart';

class UserHomeScreen extends ConsumerWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final currentUser = authState.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentUser?.fullName.isNotEmpty == true
            ? 'Welcome, ${currentUser!.fullName}'
            : 'Welcome'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Discover your next event',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      const Text(
                        'Browse upcoming experiences, pick a ticket, and confirm your booking in minutes.',
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.push('/events'),
                        child: const Text('Browse events'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Upcoming events',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              SizedBox(
                height: 520,
                child: const EventsListScreen(showAppBar: false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
