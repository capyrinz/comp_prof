import '../../domain/entities/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

/// Тестовая реализация авторизации без сервера.
///
/// Назначение: позволить проверить сценарии входа и регистрации в собранном
/// приложении, когда `API_BASE_URL` не передан.
///
/// Дата создания: 29-11-2026
/// Автор создания: 7
class DemoAuthRepository implements AuthRepository {
  static const String demoEmail = 'demo@gametime.app';
  static const String demoPassword = '123456';

  static const UserModel _user = UserModel(
    id: 'demo-1',
    email: demoEmail,
    fullName: 'Stone Stellar',
    userName: 'demo',
    phone: '+234 000 000 0000',
  );

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    if (email.trim() == demoEmail && password == demoPassword) {
      return _user;
    }
    throw const AuthFailure('Неверный email или пароль');
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String userName,
    required String phone,
    required String email,
    required String password,
  }) async {
    return UserModel(
      id: 'demo-1',
      email: email.trim(),
      fullName: fullName.trim(),
      userName: userName.trim(),
      phone: phone.trim(),
    );
  }

  @override
  Future<UserModel> getProfile() async => _user;

  @override
  Future<void> logout() async {}
}
