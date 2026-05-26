import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_models.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repository = AuthRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AppUser?>>((ref) {
      final repo = ref.watch(authRepositoryProvider);
      return AuthNotifier(repo);
    });

class AuthNotifier extends StateNotifier<AsyncValue<AppUser?>> {
  final AuthRepository _repo;
  late final StreamSubscription<AppUser?> _authSubscription;

  AuthNotifier(this._repo) : super(const AsyncValue.loading()) {
    _initialize();
    _authSubscription = _repo.authStateChanges().listen((user) {
      state = AsyncValue.data(user);
    });
  }

  Future<void> _initialize() async {
    try {
      final user = await _repo.restoreSession();
      state = AsyncValue.data(user);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> register(
    String fullName,
    String email,
    String password,
    AuthRole role,
  ) async {
    state = const AsyncValue.loading();
    try {
      final appUser = await _repo.registerWithEmail(
        fullName,
        email,
        password,
        role,
      );
      state = AsyncValue.data(appUser);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repo.signInWithEmail(email, password);
      state = AsyncValue.data(user);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _repo.sendPasswordReset(email);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> completeOnboarding() async {
    final appUser = state.asData?.value;
    if (appUser == null) {
      throw Exception('No authenticated user found.');
    }
    state = const AsyncValue.loading();
    try {
      await _repo.updateOnboardingComplete(appUser.uid);
      final updatedUser = await _repo.fetchAppUser(appUser.uid);
      state = AsyncValue.data(updatedUser);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AsyncValue.data(null);
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
