import 'package:flutter_test/flutter_test.dart';
import 'package:prof2/domain/validators/email_validator.dart';

void main() {
  group('EmailValidator', () {
    test('принимает корректный адрес вида name@domenname.ru', () {
      expect(EmailValidator.validate('name@domenname.ru'), isNull);
    });

    test('отвергает пустой адрес', () {
      expect(EmailValidator.validate(''), 'Введите email');
      expect(EmailValidator.validate(null), 'Введите email');
    });

    test('отвергает адрес без доменной зоны', () {
      expect(
        EmailValidator.validate('name@domenname'),
        'Неверный формат (name@domenname.ru)',
      );
    });

    test('отвергает адрес с пробелом', () {
      expect(
        EmailValidator.validate('name user@domenname.ru'),
        'Неверный формат (name@domenname.ru)',
      );
    });
  });
}
