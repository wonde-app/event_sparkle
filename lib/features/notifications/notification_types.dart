enum NotificationType {
  bookingConfirmation('booking_confirmation'),
  eventReminder('event_reminder'),
  eventUpdate('event_update'),
  organizerAnnouncement('organizer_announcement'),
  system('system');

  const NotificationType(this.value);

  final String value;

  static NotificationType fromString(String? raw) {
    return NotificationType.values.firstWhere(
      (type) => type.value == raw,
      orElse: () => NotificationType.system,
    );
  }
}
