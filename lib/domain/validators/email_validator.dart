/// Валидатор email приложения.
///
/// Назначение: единая проверка адреса для экранов входа и регистрации,
/// например `name@domenname.ru`.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class EmailValidator {
  const EmailValidator._();

  static final RegExp _pattern = RegExp(r'^[a-z0-9]+@[a-z0-9]+\.[a-z]{2,}$');

  /// Возвращает null для корректного адреса, иначе текст ошибки.
  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите email';
    }
    if (!_pattern.hasMatch(value.trim())) {
      return 'Неверный формат (name@domenname.ru)';
    }
    return null;
  }
}
