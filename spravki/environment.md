# Настройка окружения и API

Инструкция для чистого компьютера на соревнованиях: Flutter, Android Studio,
эмулятор и подключение API через `--dart-define`.

## 1. Flutter и Android SDK

1. Установить Flutter SDK (stable) и добавить `flutter\bin` в `PATH`.
2. Установить Android Studio, Android SDK 34+, Platform-Tools и эмулятор.
3. Проверить окружение и принять лицензии:

```bash
flutter --version
flutter doctor -v
flutter doctor --android-licenses
```

На Windows должна быть включена виртуализация (BIOS/Hyper-V) для эмулятора.

## 2. Зависимости проекта

```bash
cd C:\prof2
flutter pub get
```

`ui_kit` и `network_layer` подключены как path-зависимости. При изменении их
`pubspec.yaml` выполнить `flutter pub get` также в этих каталогах.

## 3. Эмулятор Android

Создать AVD в Android Studio Device Manager (например, Pixel 7, API 34), затем:

```bash
flutter emulators
flutter emulators --launch <emulator_id>
flutter devices
flutter run -d <device_id>
```

Если эмулятор не виден, проверить `adb devices` из Android SDK
`platform-tools`; при зависании — `adb kill-server` и `adb start-server`,
затем Cold Boot AVD.

## 4. API и режимы запуска

Адрес API хранится в `lib/data/config/app_config.dart` и читается из
`API_BASE_URL`. Это compile-time константа (`String.fromEnvironment`), поэтому
её значение фиксируется при запуске или сборке.

### Демо-режим

Если `API_BASE_URL` не задан, `main.dart` создаёт `DemoAuthRepository`.
Демо-вход: `demo@gametime.app` / `123456`. Сборка без API не требует терминала:
обычный запуск из IDE или установленный APK работают в демо-режиме.

### Режим с реальным API

```bash
flutter run --dart-define=API_BASE_URL=https://example.com/api
flutter run -d <device_id> --dart-define=API_BASE_URL=https://example.com/api
flutter build apk --release --dart-define=API_BASE_URL=https://example.com/api
```

`device_id` берётся из `flutter devices`; для эмулятора это обычный способ проверить реальные данные.

`--dart-define` нужен только при запуске/сборке с реальным сервером. В
продакшн-процессе его задают один раз в конфигурации сборки/CI; пользователь
приложения ничего вводить не должен. Если сервер недоступен, `network_layer`
возвращает сетевую ошибку, `ApiAuthRepository` превращает её в `AuthFailure`,
а UI показывает сообщение.

При необходимости часовой пояс уведомлений задаётся так же:
`--dart-define=NOTIFICATION_TIMEZONE=Europe/Moscow`.
Дополнительные JSON-файлы не нужны.

### Что уже подключено к API

- Login и Registration используют `AuthRepository` → `INetworkApi`.
- `network_layer` содержит 11 методов: login, register, update profile,
  get profile, logout, create game, list games, game info, join game, player
  statistics, save game result.
- Остальные экраны сейчас используют демо-данные; после выдачи API их нужно
  перевести на соответствующие методы `network_layer`.

## 5. Куда вставлять API

- `lib/data/config/app_config.dart` — единственное место для адреса API и
  часового пояса уведомлений.
- `lib/main.dart` — выбор реализации: без URL создаётся `DemoAuthRepository`,
  с URL — `ApiAuthRepository(ApiClient(baseUrl: ...))`.
- `lib/data/repositories/auth_repository_impl.dart` — вызовы авторизации через
  `INetworkApi`.
- `network_layer` — уже содержит 11 методов: login, register, update profile,
  get profile, logout, create game, list games, game info, join game, player
  statistics, save game result.
- Для нового экрана: создать интерфейс в `domain/repositories`, реализацию в
  `data/repositories` поверх `INetworkApi`, добавить зависимость в
  `AppDependencies` (`presentation/di/dependency_scope.dart`) и получать её
  через `DependencyScope.of(context)`.
- В `ScheduleGame`, `Discover`, `Combat Information`, `Player Information`,
  `Statistics` и играх сейчас используются демо-данные; после выдачи API их
  нужно перевести на соответствующие методы `network_layer`.

## 6. Проверки и сборка

```bash
cd C:\prof2
dart format lib
flutter analyze
flutter test
flutter build apk --release

cd C:\ui_kit
flutter analyze
flutter test

cd C:\network_layer
flutter test
```

APK: `C:\prof2\build\app\outputs\flutter-apk\app-release.apk`.

## 7. Частые проблемы

- `flutter` не найден — проверить `PATH` и перезапустить терминал/IDE.
- Gradle не скачивает зависимости — проверить интернет и прокси, затем
  `flutter clean && flutter pub get`.
- Эмулятор не стартует — обновить Android Emulator/Hypervisor в SDK Manager.
- Приложение не видит API — проверить, что сборка/запуск выполнены с
  `--dart-define=API_BASE_URL=...`, перезапустить приложение (значения
  `String.fromEnvironment` компилируются при запуске); если define не задан,
  приложение корректно работает в демо-режиме.
