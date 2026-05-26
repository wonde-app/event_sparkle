enum AuthRole { user, organizer, admin }

extension AuthRoleX on AuthRole {
  String get value => name;

  String get label {
    switch (this) {
      case AuthRole.user:
        return 'User';
      case AuthRole.organizer:
        return 'Organizer';
      case AuthRole.admin:
        return 'Admin';
    }
  }

  String get description {
    switch (this) {
      case AuthRole.user:
        return 'Browse and buy tickets.';
      case AuthRole.organizer:
        return 'Manage events and attendees.';
      case AuthRole.admin:
        return 'Manage app and users.';
    }
  }
}

AuthRole authRoleFromString(String role) {
  return AuthRole.values.firstWhere(
    (value) => value.name == role,
    orElse: () => AuthRole.user,
  );
}

class AppUser {
  final String uid;
  final String fullName;
  final String email;
  final AuthRole role;
  final String? profileImage;
  final bool isVerified;
  final bool onboardingComplete;
  final DateTime createdAt;
  final DateTime updatedAt;

  AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isVerified,
    required this.createdAt,
    required this.updatedAt,
    this.profileImage,
    this.onboardingComplete = false,
  });

  factory AppUser.fromJson(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: authRoleFromString(data['role'] as String? ?? 'user'),
      profileImage: data['profileImage'] as String?,
      isVerified: data['isVerified'] as bool? ?? false,
      onboardingComplete: data['onboardingComplete'] as bool? ?? false,
      createdAt: _timestampToDateTime(data['createdAt']),
      updatedAt: _timestampToDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'role': role.value,
      'profileImage': profileImage,
      'isVerified': isVerified,
      'onboardingComplete': onboardingComplete,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static DateTime _timestampToDateTime(Object? value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
