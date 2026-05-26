import 'dart:async';

import '../../core/local/local_store.dart';
import 'auth_models.dart';

class AuthRepository {
  static const String _sessionUserIdKey = 'currentUserId';

  final _authChangesController = StreamController<AppUser?>.broadcast();

  Stream<AppUser?> authStateChanges() => _authChangesController.stream;

  Future<AppUser?> restoreSession() async {
    final uid = LocalStore.sessionBox.get(_sessionUserIdKey) as String?;
    if (uid == null || uid.isEmpty) {
      return null;
    }
    return getUserById(uid);
  }

  Future<AppUser> signInWithEmail(String email, String password) async {
    final users = LocalStore.usersBox;
    final entry = users.values.cast<Map>().firstWhere(
      (raw) =>
          (raw['email'] as String?)?.toLowerCase() == email.toLowerCase() &&
          raw['password'] == password,
      orElse: () => <String, dynamic>{},
    );

    if (entry.isEmpty) {
      throw Exception('Invalid email or password.');
    }

    final user = AppUser.fromJson(Map<String, dynamic>.from(entry));
    await LocalStore.sessionBox.put(_sessionUserIdKey, user.uid);
    _authChangesController.add(user);
    return user;
  }

  Future<AppUser> registerWithEmail(
    String fullName,
    String email,
    String password,
    AuthRole role,
  ) async {
    final users = LocalStore.usersBox;
    final existing = users.values.cast<Map>().any(
      (raw) => (raw['email'] as String?)?.toLowerCase() == email.toLowerCase(),
    );
    if (existing) {
      throw Exception('An account with this email already exists.');
    }

    final now = DateTime.now();
    final uid = now.microsecondsSinceEpoch.toString();
    final user = AppUser(
      uid: uid,
      fullName: fullName,
      email: email,
      role: role,
      isVerified: true,
      onboardingComplete: false,
      createdAt: now,
      updatedAt: now,
    );

    final payload = user.toJson()..['password'] = password;
    await users.put(uid, payload);
    await LocalStore.sessionBox.put(_sessionUserIdKey, uid);
    _authChangesController.add(user);
    return user;
  }

  Future<AppUser?> getUserById(String uid) async {
    final raw = LocalStore.usersBox.get(uid);
    if (raw == null) {
      return null;
    }
    return AppUser.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<AppUser> fetchAppUser(String uid) async {
    final user = await getUserById(uid);
    if (user == null) {
      throw Exception('User profile not found.');
    }
    return user;
  }

  Future<void> updateOnboardingComplete(String uid) async {
    final raw = LocalStore.usersBox.get(uid);
    if (raw == null) {
      return;
    }
    final updated = Map<String, dynamic>.from(raw)
      ..['onboardingComplete'] = true
      ..['updatedAt'] = DateTime.now().toIso8601String();
    await LocalStore.usersBox.put(uid, updated);
    _authChangesController.add(AppUser.fromJson(updated));
  }

  Future<void> sendPasswordReset(String email) async {
    final hasAccount = LocalStore.usersBox.values.cast<Map>().any(
      (raw) => (raw['email'] as String?)?.toLowerCase() == email.toLowerCase(),
    );
    if (!hasAccount) {
      throw Exception('No account found for this email address.');
    }
  }

  Future<void> signOut() async {
    await LocalStore.sessionBox.delete(_sessionUserIdKey);
    _authChangesController.add(null);
  }

  Future<void> dispose() async {
    await _authChangesController.close();
  }
}
