import 'package:prof2/domain/entities/user_model.dart';
import 'package:prof2/domain/repositories/auth_repository.dart';
import 'package:prof2/domain/repositories/session_repository.dart';
import 'package:prof2/domain/services/analytics_service.dart';
import 'package:prof2/domain/services/game_notification_service.dart';
import 'package:prof2/presentation/di/dependency_scope.dart';

/// Тестовые реализации доменных контрактов без плагинов и сети.
class FakeSessionRepository implements SessionRepository {
  bool loggedIn = false;
  bool onboardingCompleted = false;
  String lastScreen = 'landing';
  String? avatarPath;

  @override
  Future<bool> isLoggedIn() async => loggedIn;

  @override
  Future<void> saveLoginStatus(bool value) async => loggedIn = value;

  @override
  Future<bool> isOnboardingCompleted() async => onboardingCompleted;

  @override
  Future<void> completeOnboarding() async => onboardingCompleted = true;

  @override
  Future<String> getLastScreen() async => lastScreen;

  @override
  Future<void> saveLastScreen(String screenName) async =>
      lastScreen = screenName;

  @override
  Future<String?> getAvatarPath() async => avatarPath;

  @override
  Future<void> saveAvatarPath(String path) async => avatarPath = path;

  @override
  Future<void> clearSession() async {
    loggedIn = false;
    lastScreen = 'landing';
    avatarPath = null;
  }

  @override
  Future<void> clear() async {
    await clearSession();
    onboardingCompleted = false;
  }
}

class FakeAuthRepository implements AuthRepository {
  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    return UserModel(id: 'test', email: email);
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String userName,
    required String phone,
    required String email,
    required String password,
  }) async {
    return UserModel(id: 'test', email: email, fullName: fullName);
  }

  @override
  Future<UserModel> getProfile() async =>
      UserModel(id: 'test', email: 'test@ru');

  @override
  Future<void> logout() async {}
}

class FakeAnalyticsService implements AnalyticsService {
  final List<String> events = <String>[];

  @override
  Future<void> activate() async {}

  @override
  Future<void> reportEvent(
    String eventName, [
    Map<String, Object>? attributes,
  ]) async {
    events.add(eventName);
  }
}

class FakeGameNotificationService implements GameNotificationService {
  int scheduledCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleGameNotification({
    required int id,
    required String gameName,
    required DateTime gameDateTime,
  }) async {
    scheduledCount++;
  }
}

AppDependencies buildFakeDependencies({
  FakeSessionRepository? session,
  FakeAnalyticsService? analytics,
}) {
  return AppDependencies(
    sessionRepository: session ?? FakeSessionRepository(),
    authRepository: FakeAuthRepository(),
    notifications: FakeGameNotificationService(),
    analytics: analytics ?? FakeAnalyticsService(),
  );
}
