import 'package:flutter_test/flutter_test.dart';
import 'package:network_layer/network_layer.dart';
import 'package:prof2/data/repositories/auth_repository_impl.dart';
import 'package:prof2/domain/repositories/auth_repository.dart';

class FakeApiClient implements IApiClient {
  FakeApiClient(this._response);

  final dynamic _response;
  final List<String> calls = <String>[];

  @override
  Future<dynamic> get(String endpoint) async {
    calls.add('GET $endpoint');
    return _response;
  }

  @override
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    calls.add('POST $endpoint');
    return _response;
  }
}

class ThrowingApiClient implements IApiClient {
  @override
  Future<dynamic> get(String endpoint) async {
    throw NetworkException('Ошибка сети');
  }

  @override
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    throw NetworkException('Ошибка сети. Проверьте интернет-соединение.');
  }
}

void main() {
  group('ApiAuthRepository', () {
    test(
      'GET профиля преобразует ответ в доменную модель и логирует вызов',
      () async {
        final FakeApiClient client = FakeApiClient(<String, dynamic>{
          'id': '42',
          'email': 'name@domenname.ru',
          'fullName': 'Stone Stellar',
        });
        final AuthRepository repository = ApiAuthRepository(client);

        final user = await repository.getProfile();

        expect(user.id, '42');
        expect(user.email, 'name@domenname.ru');
        expect(user.fullName, 'Stone Stellar');
        expect(client.calls, <String>['GET /auth/profile']);
      },
    );

    test('сетевая ошибка превращается в AuthFailure', () async {
      final AuthRepository repository = ApiAuthRepository(ThrowingApiClient());

      expect(
        () => repository.login(email: 'name@domenname.ru', password: 'secret'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });
}
