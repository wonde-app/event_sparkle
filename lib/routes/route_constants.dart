import 'package:flutter/material.dart';

class AppRoutePaths {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const onboarding = '/onboarding';
  static const home = '/app/home';
  static const search = '/app/search';
  static const tickets = '/app/tickets';
  static const notifications = '/app/notifications';
  static const profile = '/app/profile';
  static const booking = '/booking';
  static const bookingConfirmation = '/booking/confirmation';
  static const ticketDetail = '/app/tickets/:bookingId';
  static const eventDetails = '/app/events/:eventId';

  static String ticketDetailPath(String bookingId) =>
      '/app/tickets/$bookingId';
  static const user = '/user';
  static const events = '/events';
  static const organizer = '/organizer';
  static const organizerDashboard = '/organizer/dashboard';
  static const organizerEvents = '/organizer/events';
  static const organizerEventNew = '/organizer/events/new';
  static const organizerProfile = '/organizer/profile';
  static const organizerEventEditSegment = 'edit';
  static const organizerAttendeesSegment = 'attendees';
  static const organizerScanSegment = 'scan';

  static String organizerEventEdit(String eventId) =>
      '/organizer/events/$eventId/edit';

  static String organizerAttendees(String eventId) =>
      '/organizer/events/$eventId/attendees';

  static String organizerScan(String eventId) =>
      '/organizer/events/$eventId/scan';

  static const admin = '/admin';
  static const adminDashboard = '/admin/dashboard';
  static const adminUsers = '/admin/users';
  static const adminOrganizers = '/admin/organizers';
  static const adminEvents = '/admin/events';
  static const adminEventDetail = '/admin/events/:eventId';
  static const adminReports = '/admin/reports';
  static const adminProfile = '/admin/profile';

  static String adminEventDetailPath(String eventId) =>
      '/admin/events/$eventId';
}

class AppRouteNames {
  static const splash = 'splash';
  static const login = 'login';
  static const register = 'register';
  static const forgotPassword = 'forgot-password';
  static const onboarding = 'onboarding';
  static const home = 'home';
  static const search = 'search';
  static const tickets = 'tickets';
  static const notifications = 'notifications';
  static const profile = 'profile';
  static const booking = 'booking';
  static const bookingConfirmation = 'bookingConfirmation';
  static const ticketDetail = 'ticketDetail';
  static const eventDetails = 'eventDetails';
  static const organizerDashboard = 'organizerDashboard';
  static const organizerEvents = 'organizerEvents';
  static const organizerEventNew = 'organizerEventNew';
  static const organizerEventEdit = 'organizerEventEdit';
  static const organizerAttendees = 'organizerAttendees';
  static const organizerScan = 'organizerScan';
  static const organizerProfile = 'organizerProfile';
  static const adminDashboard = 'adminDashboard';
  static const adminUsers = 'adminUsers';
  static const adminOrganizers = 'adminOrganizers';
  static const adminEvents = 'adminEvents';
  static const adminEventDetail = 'adminEventDetail';
  static const adminReports = 'adminReports';
  static const adminProfile = 'adminProfile';
}

enum AppBottomTab {
  home,
  search,
  tickets,
  notifications,
  profile,
}

extension AppBottomTabX on AppBottomTab {
  String get label {
    switch (this) {
      case AppBottomTab.home:
        return 'Home';
      case AppBottomTab.search:
        return 'Search';
      case AppBottomTab.tickets:
        return 'Tickets';
      case AppBottomTab.notifications:
        return 'Notifications';
      case AppBottomTab.profile:
        return 'Profile';
    }
  }

  IconData get icon {
    switch (this) {
      case AppBottomTab.home:
        return Icons.home_outlined;
      case AppBottomTab.search:
        return Icons.search_outlined;
      case AppBottomTab.tickets:
        return Icons.confirmation_num_outlined;
      case AppBottomTab.notifications:
        return Icons.notifications_outlined;
      case AppBottomTab.profile:
        return Icons.person_outline;
    }
  }

  IconData get selectedIcon {
    switch (this) {
      case AppBottomTab.home:
        return Icons.home_rounded;
      case AppBottomTab.search:
        return Icons.search_rounded;
      case AppBottomTab.tickets:
        return Icons.confirmation_num_rounded;
      case AppBottomTab.notifications:
        return Icons.notifications_rounded;
      case AppBottomTab.profile:
        return Icons.person_rounded;
    }
  }

  String get path {
    switch (this) {
      case AppBottomTab.home:
        return AppRoutePaths.home;
      case AppBottomTab.search:
        return AppRoutePaths.search;
      case AppBottomTab.tickets:
        return AppRoutePaths.tickets;
      case AppBottomTab.notifications:
        return AppRoutePaths.notifications;
      case AppBottomTab.profile:
        return AppRoutePaths.profile;
    }
  }
}
