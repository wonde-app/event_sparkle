import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_models.dart';
import '../auth/auth_notifier.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final role = authState.asData?.value?.role ?? AuthRole.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Welcome to Event Sparkle',
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text(
                  'Your account is ready. Complete onboarding to access your dashboard.',
                ),
                const SizedBox(height: 28),
                _buildFeatureCard(
                  title: 'Discover events',
                  description:
                      'Browse nearby and trending events with personalized suggestions.',
                ),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  title: 'Book tickets securely',
                  description:
                      'Reserve seats, manage booking history, and access your tickets anytime.',
                ),
                const SizedBox(height: 16),
                _buildFeatureCard(
                  title: role == AuthRole.organizer
                      ? 'Manage events'
                      : role == AuthRole.admin
                          ? 'Manage users'
                          : 'Enjoy the experience',
                  description: role == AuthRole.organizer
                      ? 'Create events, publish updates, and monitor attendees.'
                      : role == AuthRole.admin
                          ? 'Review organizers, monitor events, and manage app content.'
                          : 'Explore events and book tickets in your favorite categories.',
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: () async {
                    await ref
                        .read(authNotifierProvider.notifier)
                        .completeOnboarding();
                  },
                  child: const Text('Continue to app'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
      {required String title, required String description}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(description),
          ],
        ),
      ),
    );
  }
}
