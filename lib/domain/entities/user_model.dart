/// Доменная модель пользователя приложения.
///
/// Назначение: хранит чистые данные профиля и не зависит от сетевых DTO,
/// слоёв презентации и хранения данных.
///
/// Дата создания: 24-11-2026
/// Автор создания: 7
class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    this.fullName = '',
    this.userName = '',
    this.phone = '',
    this.avatarPath,
  });

  final String id;
  final String email;
  final String fullName;
  final String userName;
  final String phone;
  final String? avatarPath;
}
