import '../entities/user_model.dart';

/// Доменная ошибка авторизации/регистрации.
///
/// Назначение: отделить бизнес-ошибки приложения от ошибок конкретной
/// сетевой библиотеки, чтобы презентационный слой не зависел от неё.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Абстракция репозитория авторизации.
///
/// Назначение: описать сценарии входа, регистрации, получения профиля и выхода.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
abstract class AuthRepository {
  Future<UserModel> login({required String email, required String password});

  Future<UserModel> register({
    required String fullName,
    required String userName,
    required String phone,
    required String email,
    required String password,
  });

  Future<UserModel> getProfile();

  Future<void> logout();
}
