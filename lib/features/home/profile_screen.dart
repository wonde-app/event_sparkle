import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_models.dart';
import '../../features/auth/auth_notifier.dart';
import '../../routes/navigation_helpers.dart';
import 'widgets/section_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.asData?.value;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Profile',
            subtitle: 'Manage your account and preferences.',
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.fullName.isNotEmpty == true
                        ? user!.fullName
                        : 'Guest user',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(user?.email ?? 'Sign in to personalize your experience'),
                  const SizedBox(height: 8),
                  Text('Role: ${user?.role.label ?? 'Unknown'}'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => AppNavigation.goToTickets(context),
                        icon: const Icon(Icons.confirmation_num_rounded),
                        label: const Text('My tickets'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            AppNavigation.goToNotifications(context),
                        icon: const Icon(Icons.notifications_rounded),
                        label: const Text('Notifications'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.push('/app/events/manage'),
                        icon: const Icon(Icons.event_note_rounded),
                        label: const Text('Manage events'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: user == null
                        ? () => AppNavigation.goToLogin(context)
                        : () =>
                            ref.read(authNotifierProvider.notifier).signOut(),
                    icon: Icon(
                      user == null ? Icons.login_rounded : Icons.logout_rounded,
                    ),
                    label: Text(user == null ? 'Sign in' : 'Log out'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
