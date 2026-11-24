import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/session_repository.dart';

/// Реализация сессии на базе SharedPreferences.
///
/// Назначение: сохранять вход, признак первого запуска, последний экран
/// и путь локального аватара между перезапусками приложения.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class SharedPreferencesSessionRepository implements SessionRepository {
  const SharedPreferencesSessionRepository(this._prefs);

  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyOnboardingCompleted = 'onboarding_completed';
  static const String _keyLastScreen = 'last_screen';
  static const String _keyAvatarPath = 'avatar_path';

  final SharedPreferences _prefs;

  @override
  Future<bool> isLoggedIn() async => _prefs.getBool(_keyIsLoggedIn) ?? false;

  @override
  Future<void> saveLoginStatus(bool isLoggedIn) =>
      _prefs.setBool(_keyIsLoggedIn, isLoggedIn);

  @override
  Future<bool> isOnboardingCompleted() async =>
      _prefs.getBool(_keyOnboardingCompleted) ?? false;

  @override
  Future<void> completeOnboarding() =>
      _prefs.setBool(_keyOnboardingCompleted, true);

  @override
  Future<String> getLastScreen() async =>
      _prefs.getString(_keyLastScreen) ?? 'landing';

  @override
  Future<void> saveLastScreen(String screenName) =>
      _prefs.setString(_keyLastScreen, screenName);

  @override
  Future<String?> getAvatarPath() async => _prefs.getString(_keyAvatarPath);

  @override
  Future<void> saveAvatarPath(String path) =>
      _prefs.setString(_keyAvatarPath, path);

  @override
  Future<void> clearSession() async {
    await _prefs.remove(_keyIsLoggedIn);
    await _prefs.remove(_keyLastScreen);
    await _prefs.remove(_keyAvatarPath);
  }

  @override
  Future<void> clear() => _prefs.clear();
}
