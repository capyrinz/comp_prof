/// Абстракция сессии пользователя.
///
/// Назначение: описать контракт сохранения входа, признака первого запуска,
/// последнего экрана и пути аватара без привязки к SharedPreferences.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
abstract class SessionRepository {
  Future<bool> isLoggedIn();

  Future<void> saveLoginStatus(bool isLoggedIn);

  Future<bool> isOnboardingCompleted();

  Future<void> completeOnboarding();

  Future<String> getLastScreen();

  Future<void> saveLastScreen(String screenName);

  Future<String?> getAvatarPath();

  Future<void> saveAvatarPath(String path);

  /// Очищает данные авторизованной сессии, сохраняя признак онбординга.
  Future<void> clearSession();

  Future<void> clear();
}
