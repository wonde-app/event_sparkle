import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_models.dart';
import '../features/auth/auth_notifier.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/booking/booking_confirmation_screen.dart';
import '../features/booking/booking_model.dart';
import '../features/booking/booking_screen.dart';
import '../features/booking/ticket_detail_screen.dart';
import '../features/booking/tickets_screen.dart';
import '../features/events/event_form_screen.dart';
import '../features/events/event_models.dart';
import '../features/events/local_event_detail_screen.dart';
import '../features/events/manage_events_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/navigation_shell.dart';
import '../features/home/profile_screen.dart';
import '../features/home/search_screen.dart';
import '../features/notifications/notifications_screen.dart';
import 'route_constants.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutePaths.splash,
    refreshListenable: GoRouterRefreshStream(
      ref.read(authRepositoryProvider).authStateChanges(),
    ),
    routes: [
      GoRoute(
        path: AppRoutePaths.splash,
        name: AppRouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.login,
        name: AppRouteNames.login,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.register,
        name: AppRouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.forgotPassword,
        name: AppRouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.onboarding,
        name: AppRouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutePaths.eventDetails,
        name: AppRouteNames.eventDetails,
        builder: (context, state) {
          final event = state.extra;
          if (event is! EventModel) {
            return const Scaffold(
              body: Center(child: Text('Event details are missing.')),
            );
          }
          return LocalEventDetailScreen(event: event);
        },
      ),
      GoRoute(
        path: AppRoutePaths.booking,
        name: AppRouteNames.booking,
        builder: (context, state) {
          final event = state.extra;
          if (event is! EventModel) {
            return const Scaffold(
              body: Center(child: Text('Event details are missing.')),
            );
          }
          return BookingScreen(event: event);
        },
      ),
      GoRoute(
        path: AppRoutePaths.bookingConfirmation,
        name: AppRouteNames.bookingConfirmation,
        builder: (context, state) {
          final booking = state.extra;
          if (booking is! BookingModel) {
            return const Scaffold(
              body: Center(child: Text('Booking details are missing.')),
            );
          }
          return BookingConfirmationScreen(booking: booking);
        },
      ),
      GoRoute(
        path: AppRoutePaths.ticketDetail,
        name: AppRouteNames.ticketDetail,
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId'];
          if (bookingId == null || bookingId.isEmpty) {
            return const Scaffold(
              body: Center(child: Text('Ticket details are missing.')),
            );
          }
          return TicketDetailScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: '/app/events/manage',
        builder: (context, state) => const ManageEventsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const EventFormScreen(),
          ),
          GoRoute(
            path: ':eventId/edit',
            builder: (context, state) {
              final eventId = state.pathParameters['eventId'];
              return EventFormScreen(eventId: eventId);
            },
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.home,
                name: AppRouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.search,
                name: AppRouteNames.search,
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.tickets,
                name: AppRouteNames.tickets,
                builder: (context, state) => const TicketsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.notifications,
                name: AppRouteNames.notifications,
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutePaths.profile,
                name: AppRouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutePaths.user,
        redirect: (_, __) => AppRoutePaths.home,
      ),
      GoRoute(
        path: AppRoutePaths.events,
        redirect: (_, __) => AppRoutePaths.search,
      ),
      GoRoute(
        path: AppRoutePaths.organizer,
        redirect: (_, __) => AppRoutePaths.home,
      ),
      GoRoute(
        path: AppRoutePaths.admin,
        redirect: (_, __) => AppRoutePaths.home,
      ),
    ],
    redirect: (context, state) => _redirectForAuth(authState, state),
  );
});

String? _redirectForAuth(AsyncValue<AppUser?> authState, GoRouterState state) {
  final currentUser = authState.asData?.value;
  final isLoading = authState.isLoading;
  final location = state.location;

  const publicRoutes = {
    AppRoutePaths.login,
    AppRoutePaths.register,
    AppRoutePaths.forgotPassword,
  };

  if (isLoading) {
    return location == AppRoutePaths.splash ? null : AppRoutePaths.splash;
  }

  if (currentUser == null) {
    if (location == AppRoutePaths.splash) {
      return AppRoutePaths.login;
    }
    if (publicRoutes.contains(location)) {
      return null;
    }
    return AppRoutePaths.login;
  }

  if (!currentUser.onboardingComplete) {
    if (location == AppRoutePaths.onboarding) {
      return null;
    }
    return AppRoutePaths.onboarding;
  }

  if (location == AppRoutePaths.login ||
      location == AppRoutePaths.register ||
      location == AppRoutePaths.forgotPassword ||
      location == AppRoutePaths.splash ||
      location == AppRoutePaths.onboarding) {
    return _homePathForRole(currentUser.role);
  }

  return null;
}

String _homePathForRole(AuthRole role) {
  switch (role) {
    case AuthRole.admin:
      return AppRoutePaths.home;
    case AuthRole.organizer:
      return AppRoutePaths.home;
    case AuthRole.user:
      return AppRoutePaths.home;
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
