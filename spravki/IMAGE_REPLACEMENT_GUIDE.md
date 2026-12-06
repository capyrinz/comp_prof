# Гайд: иллюстрации, аватары и типографика

Актуально на 06-12-2026. Источник макетов — Figma из конкурсного задания,
эталоны — `fig/s1.png`–`s8.png`.

Системные иконки (`Icons.menu`, `Icons.arrow_back`, `Icons.visibility`,
`Icons.arrow_forward`, `Icons.camera_alt` и т.п.) не заменяются: по `assets/tz.md`
для UI-элементов используются стандартные иконки Material.

## 1. Текущее соответствие экранов и ассетов

| Экран / элемент | Ассет | Файл реализации |
|---|---|---|
| Splash, нижняя иллюстрация | `assets/images/Graphics1.png` | `lib/presentation/screens/splash_screen.dart` |
| Онбординг 1 | `assets/images/onBoard1.png` | `lib/presentation/screens/onboarding_screen.dart` |
| Онбординг 2 | `assets/images/onBoard2.png` | `lib/presentation/screens/onboarding_screen.dart` |
| Онбординг 3 | `assets/images/onBoard3.png` | `lib/presentation/screens/onboarding_screen.dart` |
| Registration | `assets/images/createAcc.png` | `lib/presentation/screens/registration_screen.dart` |
| Login | `assets/images/login.png` | `lib/presentation/screens/login_screen.dart` |
| Landing: Schedule | `assets/images/card1.png` | `lib/presentation/screens/landing_screen.dart` |
| Landing: Statistics | `assets/images/card2.png` | `lib/presentation/screens/landing_screen.dart` |
| Landing: Discover Combats | `assets/images/card3.png` | `lib/presentation/screens/landing_screen.dart` |
| Landing: Message Players | `assets/images/card4.png` | `lib/presentation/screens/landing_screen.dart` |
| Все аватары игроков | `assets/images/avatarDefault.png` | `lib/presentation/widgets/app_avatar.dart` |

Розовая обводка у аватара включается только для Scott Brown через
`AppAvatar(highlighted: true)`. Остальные аватары — без обводки.

## 2. Как устроена загрузка изображений

- `AppImage` (`lib/presentation/widgets/app_image.dart`) — единая точка
  отображения PNG: использует кэш Flutter, `cacheWidth` и `errorBuilder`,
  поэтому отсутствующий файл не роняет приложение.
- `AppAvatar` (`lib/presentation/widgets/app_avatar.dart`) — круглый аватар:
  показывает локальный файл пользователя, если он есть, иначе
  `avatarDefault.png`. Поддерживает розовую обводку.
- Все файлы из `assets/images/` зарегистрированы каталогом в `pubspec.yaml`.
- Шрифт Poppins (400–800) подключён в `C:\ui_kit\pubspec.yaml` и используется
  через `AppTextStyles.fontFamily`.

## 3. Как добавить новую иллюстрацию

1. Положите PNG в `C:\prof2\assets\images\` с именем без пробелов и скобок.
2. Убедитесь, что каталог `assets/images/` объявлен в `pubspec.yaml`
   (отдельные файлы перечислять не нужно).
3. Используйте `AppImage` и задайте `cacheWidth` под реальный размер на экране:

```dart
AppImage(
  'assets/images/new_image.png',
  height: 170,
  fit: BoxFit.contain,
  cacheWidth: 640,
),
```

4. Для новой карточки Landing передайте иллюстрацию в `AppCard`:

```dart
AppCard(
  title: 'Message Players',
  description: 'Find opponents and stay in touch with your team.',
  illustration: AppImage(
    'assets/images/card4.png',
    width: 90,
    height: 90,
    fit: BoxFit.contain,
    cacheWidth: 240,
  ),
  onTap: () {},
)
```

## 4. Пазл Image

Пазл намеренно собран из пронумерованных плиток 1–8 и пустой ячейки.
`GameImageSelection.forGame(gameId)` остаётся детерминированным источником
seed и ассета на случай возврата картинного пазла. Менять эту логику без
отдельной задачи по дизайну не нужно.

## 5. Проверка после изменений

```bash
cd C:\prof2
flutter pub get
dart format lib
flutter analyze
flutter test
flutter build apk --release
```

Установите APK и сравните экраны с `fig/s1.png`–`s8.png`. Если картинка не
появилась, проверьте имя файла, регистр букв и регистрацию каталога в YAML.

## 6. Что менять нельзя

- Системные иконки навигации, стрелок, глаза пароля, камеры и уведомлений.
- Тексты и логику онбординга, входа, сессии и демо-режима.
- Цвета UIKit и размеры/начертания типографики: они уже приведены к `tz.md`.
- `fig/s1.png`–`s8.png` — эталоны для сравнения, а не ассеты приложения.
