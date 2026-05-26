import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/events/event_models.dart';
import 'route_constants.dart';

class AppNavigation {
  const AppNavigation._();

  static void goToHome(BuildContext context) {
    context.go(AppRoutePaths.home);
  }

  static void goToSearch(BuildContext context) {
    context.go(AppRoutePaths.search);
  }

  static void goToTickets(BuildContext context) {
    context.go(AppRoutePaths.tickets);
  }

  static void goToNotifications(BuildContext context) {
    context.go(AppRoutePaths.notifications);
  }

  static void goToProfile(BuildContext context) {
    context.go(AppRoutePaths.profile);
  }

  static void goToLogin(BuildContext context) {
    context.go(AppRoutePaths.login);
  }

  static void goToOnboarding(BuildContext context) {
    context.go(AppRoutePaths.onboarding);
  }

  static void openBooking(BuildContext context, EventModel event) {
    context.push(AppRoutePaths.booking, extra: event);
  }

  static void openEventDetails(BuildContext context, EventModel event) {
    context.push(
      AppRoutePaths.eventDetails.replaceFirst(':eventId', event.eventId),
      extra: event,
    );
  }
}
