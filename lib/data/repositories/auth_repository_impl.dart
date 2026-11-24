import 'package:network_layer/network_layer.dart';

import '../../domain/entities/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

/// Реализация авторизации через прикладную абстракцию сетевого слоя.
///
/// Назначение: вызывать именованные запросы [INetworkApi], преобразовать
/// профиль в доменную модель и унифицировать ошибки для UI.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(IApiClient client) : _api = NetworkApi(client);

  ApiAuthRepository.withApi(this._api);

  final INetworkApi _api;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    AppLogger.info('AuthRepository', 'Авторизация', 'Запрос входа: $email');
    return _run(() => _api.login(email, password), event: 'Авторизация');
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String userName,
    required String phone,
    required String email,
    required String password,
  }) async {
    AppLogger.info(
      'AuthRepository',
      'Регистрация',
      'Запрос регистрации: $email',
    );
    return _run(
      () => _api.register(
        fullName: fullName,
        userName: userName,
        phone: phone,
        email: email,
        password: password,
      ),
      event: 'Регистрация',
    );
  }

  @override
  Future<UserModel> getProfile() async {
    AppLogger.info('AuthRepository', 'Профиль', 'Запрос информации о профиле');
    return _run(_api.getCurrentUserProfile, event: 'Профиль');
  }

  @override
  Future<void> logout() async {
    AppLogger.info('AuthRepository', 'Выход', 'Запрос выхода из аккаунта');
    try {
      await _api.logout();
      AppLogger.debug('AuthRepository', 'Выход', 'Ответ получен');
    } on NetworkException catch (error, stackTrace) {
      AppLogger.error(
        'AuthRepository',
        'Выход',
        '${error.message} — $stackTrace',
      );
      throw AuthFailure(error.message);
    } catch (error, stackTrace) {
      AppLogger.error('AuthRepository', 'Выход', '$error — $stackTrace');
      throw const AuthFailure('Не удалось выполнить выход');
    }
  }

  /// Выполняет прикладной запрос и превращает сетевую ошибку в доменную.
  Future<UserModel> _run(
    Future<UserProfile> Function() request, {
    required String event,
  }) async {
    try {
      final UserProfile profile = await request();
      AppLogger.debug(
        'AuthRepository',
        event,
        'Ответ получен: ${profile.toJson()}',
      );
      return _toDomain(profile);
    } on NetworkException catch (error, stackTrace) {
      AppLogger.error(
        'AuthRepository',
        event,
        '${error.message} — $stackTrace',
      );
      throw AuthFailure(error.message);
    } on AuthFailure {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error('AuthRepository', event, '$error — $stackTrace');
      throw const AuthFailure('Не удалось выполнить запрос');
    }
  }

  UserModel _toDomain(UserProfile profile) => UserModel(
    id: profile.id,
    email: profile.email,
    fullName: profile.fullName,
    userName: profile.userName,
  );
}
