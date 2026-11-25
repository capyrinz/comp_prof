# Анализ и реализация конкурсного задания

Дата: 25-11-2026
Проект: `C:\prof2`
Источники: `04-Конкурсное-задание-5(1).docx`, `05-Критерии-оценки(1).xlsx`, `fig/s1.png`–`s8.png`.

## 1. Что было в проекте до изменений

- Приложение запускалось, но архитектура была «плоской»: `data/` и `domain/` содержали файлы напрямую, а экраны импортировали `data` напрямую.
- Splash каждый раз при неавторизованном состоянии показывал онбординг; признак прохождения онбординга не сохранялся.
- Последний экран сохранялся вручную только на экране статистики.
- Авторизация и регистрация были заглушками: запросов к сетевому клиенту не было.
- AppMetrica и локальные уведомления были закомментированы в `main.dart`.
- В `GameImageScreen` пазл создавал девять `Image.asset('assets/images/puzzle.jpg')` с `BoxFit.cover`: ассета не существует, картинка декодируется девять раз, что приводило к вылетам на телефоне.
- `PlayerInformationScreen` показывал `FileImage` полноразмерного фото без ограничения размера и без сохранения между перезапусками.
- `test/widget_test.dart` оставался шаблонным counter-тестом и падал.

## 2. Архитектура после изменений

Слои разделены по принципам SOLID/DI:

```mermaid
classDiagram
    class AppDependencies {
        +SessionRepository sessionRepository
        +AuthRepository authRepository
        +GameNotificationService notifications
        +AnalyticsService analytics
    }
    class SessionRepository {
        <<interface>>
        +isLoggedIn()
        +completeOnboarding()
        +saveLastScreen(name)
        +saveAvatarPath(path)
        +clearSession()
    }
    class AuthRepository {
        <<interface>>
        +login(email, password)
        +register(...)
        +getProfile()
        +logout()
    }
    class INetworkApi {
        <<interface>>
        +login(email, password)
        +register(...)
        +getUserProfile(userId)
        +createGame(...)
        +saveGameResult(...)
    }
    class AnalyticsService {
        <<interface>>
        +activate()
        +reportEvent(name, attrs)
    }
    class GameNotificationService {
        <<interface>>
        +initialize()
        +scheduleGameNotification(...)
    }
    class SharedPreferencesSessionRepository
    class ApiAuthRepository
    class NetworkApi
    class ApiClient
    class AppMetricaAnalyticsService
    class NoopAnalyticsService
    class LocalGameNotificationService
    class DependencyScope

    AppDependencies --> SessionRepository
    AppDependencies --> AuthRepository
    AppDependencies --> AnalyticsService
    AppDependencies --> GameNotificationService
    ApiAuthRepository --> INetworkApi
    NetworkApi --> IApiClient
    ApiClient ..|> IApiClient
    SessionRepository <|.. SharedPreferencesSessionRepository
    AuthRepository <|.. ApiAuthRepository
    AnalyticsService <|.. AppMetricaAnalyticsService
    AnalyticsService <|.. NoopAnalyticsService
    GameNotificationService <|.. LocalGameNotificationService
    DependencyScope --> AppDependencies
```

- `lib/domain/entities` — модель пользователя и детерминированный выбор картинки.
- `lib/domain/repositories` — контракты сессии и авторизации.
- `lib/domain/services` — контракты аналитики и уведомлений.
- `lib/domain/validators` — общий валидатор email.
- `lib/data/repositories` — реализации через `SharedPreferences` и `INetworkApi`.
- `lib/data/services` — AppMetrica, no-op аналитика и `flutter_local_notifications`.
- `lib/presentation/di` — `DependencyScope`.
- `lib/presentation/navigation` — имена маршрутов и `LastScreenObserver`.
- `lib/presentation/widgets` — изолированный таймер и `PuzzlePainter`.

Presentation-слой не импортирует `lib/data`: он зависит только от доменных абстракций и `ImageLimits`. Удалены устаревшие `lib/data/session_manager.dart`, `lib/data/auth_repository.dart`, `lib/data/notification_service.dart`; `UserModel` оставлен как чистая доменная модель без сетевых мапперов.

## 3. Выполнение критериев

### A. Архитектура

- SOLID и DI: интерфейсы в domain, реализации в data, внедрение через `DependencyScope`.
- DRY: валидация email, имена маршрутов, загрузка картинки, таймер и endpoint-ы вынесены в отдельные классы.
- Демо-пользователь удалён. Без `API_BASE_URL` запросы не имитируются: сетевой слой возвращает ошибку, которую UI показывает пользователю.
- Тексты и числа на экранах каталога, статистики и профиля — визуальные заглушки Figma-макета, а не источник данных; после получения API их нужно связать с DTO.
- Настройки задаются через `--dart-define`:
  - `API_BASE_URL`;
  - `APPMETRICA_API_KEY`;
  - `NOTIFICATION_TIMEZONE` (по умолчанию `Europe/Moscow`).

### Б. Верстка и пользовательские сценарии

- Splash проверяет сессию: первый запуск → 3 экрана онбординга; повторный → регистрация/последний экран.
- Онбординг сохраняет признак завершения и освобождает `PageController`.
- Регистрация и логин используют общий `EmailValidator`, проверку пароля и вызов репозитория.
- Экран создания игры планирует уведомление через доменный сервис.
- Профиль поддерживает камеру и галерею с обработкой отказа в разрешении.
- UIKit имеет отдельный StoryBook с состояниями кнопок, полей, селекта, чекбокса, пагинации, карточки, нижней панели и таймера.

### В. Работа с сетью

- `ApiAuthRepository` вызывает `INetworkApi`, а не конкретный HTTP-клиент.
- `network_layer` содержит 11 прикладных запросов и `getUserProfile("123")`, модели `UserProfile`, `Game`, `PlayerStats`, `GameResult`.
- `ApiClient` логирует INFO/DEBUG/ERROR, имеет таймаут и классифицирует ошибки: `client`, `server`, `network`, `parsing`.
- `NetworkException` превращается в доменный `AuthFailure`; UI показывает `SnackBar` и не «виснет».
- Реальный API подключается через `--dart-define=API_BASE_URL=https://...`; если спецификация отличается, меняются только `api_endpoints.dart` и `models.dart` библиотеки.

### Г. Локальное хранение

- `SharedPreferencesSessionRepository` хранит: вход, онбординг, последний маршрут, путь аватара.
- `LastScreenObserver` записывает последний экран при `didPush`/`didPop`, исключая служебные экраны.
- `logout()` очищает сессию, но сохраняет признак онбординга.
- Аватар сохраняется в `<app>/avatars/avatar.jpg` и восстанавливается после рестарта.

### Д. Аппаратные разрешения

- Android: `CAMERA`, `READ_EXTERNAL_STORAGE`, `READ_MEDIA_IMAGES`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`. Точные будильники и вибрация не запрашиваются: уведомления планируются в режиме `inexactAllowWhileIdle`.
- iOS: добавлены `NSCameraUsageDescription` и `NSPhotoLibraryUsageDescription`.
- Отказ в доступе показывает понятное сообщение вместо падения.

### Е. Тесты

- `C:\prof2`: 10/10 тестов проходят.
- `C:\network_layer`: 15/15 тестов проходят, включая 11 запросов, `getUserProfile("123")` на локальном MockWebServer-аналоге и три сценария ошибок.
- `C:\ui_kit`: 10/10 тестов состояний компонентов.
- `C:\ui_kit\example`: 1/1 StoryBook smoke-тест.
- Три явные ошибки сетевого слоя проверяются через `MemoryLogSink`.

### Ж. Презентация и метрика

- По умолчанию используется `NoopAnalyticsService`; приложение не зависит от наличия ключа.
- Если передан `APPMETRICA_API_KEY`, включается `AppMetricaAnalyticsService`.
- События:
  - `onboarding_finish`;
  - `registration_success`;
  - `login_success`;
  - `logout`;
  - `game_published`;
  - `avatar_updated`;
  - `image_puzzle_move` — на каждое движение пазла;
  - `image_puzzle_submit` — на победу, сдачу и сворачивание;
  - `circle_puzzle_move`, `circle_puzzle_submit`.
- Для диаграммы активности: `Splash → Onboarding → Registration/Login → Landing → Discover Combats → Combat Information → Game Image → move/submit → Game End`.

## 4. Почему картинки больше не падают

1. В `pubspec.yaml` явно перечислены только используемые Figma-ассеты: `Avatar.png`, `Group 65.png`, `Group 66.png`, `Group 67.png`, `Image(2).png`, `Image(3).png`, `Image(4).png`.
2. `GameImageSelection.forGame(gameId)` выбирает один ассет из списка:
   - `Group 65.png`;
   - `Image(2).png`;
   - `Image(3).png`;
   - `Image(4).png`;
   - `Group 66.png`;
   - `Group 67.png`.
3. Один `ImageProvider` оборачивается в `ResizeImage` с лимитом 768 px.
4. Один `ImageStream` декодирует картинку; результат рисуется `PuzzlePainter.drawImageRect` для 9 тайлов.
5. Таймер использует `ValueNotifier`, поэтому `CustomPaint` не перестраивается каждую секунду.
6. Аватар профиля дополнительно пережимается пакетом `image` до 640 px и quality 85.

## 5. Команды запуска и проверки

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=<адрес> --dart-define=APPMETRICA_API_KEY=<ключ>
```

Для библиотек:

```bash
cd C:\network_layer && flutter test
cd C:\ui_kit && flutter test
cd C:\ui_kit\example && flutter test
```

## 6. Изменения в соседних репозиториях

- `C:\prof2`: удалены неиспользуемые `material_ui`, `cupertino_icons` и неиспользуемые runtime-ассеты; константы обработки изображений вынесены в `ImageLimits`; удалены точные будильники и вибрация как ненужные разрешения.
- `C:\network_layer`: добавлены `INetworkApi`/`NetworkApi`, DTO-модели, `ApiEndpoints`, `NetworkErrorKind`, заменяемый `LogSink`, 15 контрактных тестов, README/CHANGELOG и версия `1.0.0`.
- Тест-кейс из задания воспроизведён без внешнего OkHttp: `test/support/mock_web_server.dart` поднимает локальный `HttpServer`, проверяет `GET /users/123`, десериализацию `UserProfile` и логи DEBUG.
- `C:\ui_kit`: обновлены токены и тема, состояния компонентов, семантика, тесты, README/CHANGELOG и версия `1.0.0`.
- Добавлен отдельный проект `C:\ui_kit\example` (StoryBook) с витриной всех компонентов.
- Зависимость `material_ui` удалена: это отдельный fork Material, смешивание его типов с основным приложением рискованно. `package:flutter/material.dart` оставлен сознательно; `deprecated_member_use` подавлен в `analysis_options.yaml` трёх проектов и описан здесь как осознанное решение.
- `fig/s1.png`–`s8.png` используются как эталоны спринтов. В текущем окружении нет визуального просмотра PNG, поэтому точное 1:1 сравнение пикселей не заявлено; добавление новых Figma-экспортов требуется после ручной проверки скринов.
- Локальные ветки и коммиты созданы: `C:\ui_kit` — `sprint-1` (`e569089`), `C:\network_layer` — `sprint-2` (`4a7b7f4`), `C:\prof2` — `sprint-3-6` (`8e1e7fe`). Push, merge и PR пока не делались.

## 7. Что добавить в презентацию

1. **Слайд «Архитектура»**: class diagram из раздела 2 + схемы `DOMAIN → DATA → PRESENTATION`; акцент на `INetworkApi`, `IApiClient`, `DependencyScope`.
2. **Слайд «Игра Image до/после»**: 9 `Image.asset` с несуществующим `puzzle.jpg` → один `ResizeImage` + `ImageStream` + `CustomPainter`; лимит 768 px.
3. **Слайд «Сеть»**: 11 запросов, DTO-модели, категории ошибок, MockWebServer-тест `getUserProfile("123")`.
4. **Слайд «Метрика»**: таблица событий; отдельно `image_puzzle_move` и `image_puzzle_submit`.
5. **Слайд «Диаграмма активности»**: `Splash → Onboarding → Registration → Landing → Discover Combat → Combat Information → Game Image → submit → Game End`; приложить скрин диаграммы.
6. **Слайд «Хранение»**: сессия, last screen, онбординг, аватар, очистка при logout.
7. **Слайд «Тесты и качество»**: 10 + 15 + 10 + 1 зелёных тест, `flutter analyze` без ошибок, список покрытых сценариев.
8. **Слайд «UIKit и StoryBook»**: Figma-токены, все состояния компонентов, отдельная версия `1.0.0`.
9. **Слайд «Процесс»**: ветки, спринты, PR — заполнить фактическими ссылками после создания в Git.
10. **Слайд «RuStore»**: название, иконка, APK, категория, описания, возраст, скриншоты.

## 8. Итог

Статус проверок после обновления библиотек:

- `C:\prof2`: `flutter analyze` — no issues; `flutter test` — 10/10.
- `C:\network_layer`: `flutter analyze` — no issues; `flutter test` — 15/15.
- `C:\ui_kit`: `flutter analyze` — no issues; `flutter test` — 10/10.
- `C:\ui_kit\example`: `flutter analyze` — no issues; `flutter test` — 1/1.
- Финальная сборка после чистки: `flutter build apk --release` → `build\app\outputs\flutter-apk\app-release.apk` (56.6MB).
