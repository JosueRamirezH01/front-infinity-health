import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/user.dart';

part 'auth_provider.g.dart';

// ── SharedPreferences provider ──
@riverpod
Future<SharedPreferences> sharedPreferences(SharedPreferencesRef ref) =>
    SharedPreferences.getInstance();

// ── Auth State ──
@riverpod
class AuthState extends _$AuthState {
  static const _keyUserId = 'user_id';
  static const _keyUserEmail = 'user_email';
  static const _keyUserName = 'user_name';
  static const _keyHasMacroPlan = 'has_macro_plan';

  @override
  Future<User> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final userId = prefs.getString(_keyUserId);
    if (userId == null || userId.isEmpty) return User.empty;

    return User(
      id: userId,
      email: prefs.getString(_keyUserEmail) ?? '',
      name: prefs.getString(_keyUserName) ?? '',
      isAuthenticated: true,
      hasMacroPlan: prefs.getBool(_keyHasMacroPlan) ?? false,
    );
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    await Future.delayed(const Duration(milliseconds: 800)); // Simula API

    final user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: email.split('@').first,
      isAuthenticated: true,
      hasMacroPlan: false,
    );

    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(_keyUserId, user.id);
    await prefs.setString(_keyUserEmail, user.email);
    await prefs.setString(_keyUserName, user.name);
    await prefs.setBool(_keyHasMacroPlan, false);

    state = AsyncData(user);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    await Future.delayed(const Duration(milliseconds: 800));

    final user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: name,
      isAuthenticated: true,
      hasMacroPlan: false,
    );

    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(_keyUserId, user.id);
    await prefs.setString(_keyUserEmail, user.email);
    await prefs.setString(_keyUserName, user.name);
    await prefs.setBool(_keyHasMacroPlan, false);

    state = AsyncData(user);
  }

  Future<void> setMacroPlanSaved() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(_keyHasMacroPlan, true);
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(current.copyWith(hasMacroPlan: true));
    }
  }

  Future<void> logout() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.clear();
    state = const AsyncData(User.empty);
  }
}