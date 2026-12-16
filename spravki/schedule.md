# План работ и тайминг спринтов

Источники: `04-Конкурсное-задание-5(1).docx`, `05-Критерии-оценки(1).xlsx`, `assets/tz.md`, `fig/s1.png`–`s8.png`.

Если делать всё с нуля и засекать время, не добавляйте все зависимости в `pubspec.yaml` сразу. Зависимости добавляются по спринтам: сначала только то, что нужно текущему этапу.

## Приоритет по баллам

| Модуль | Баллы | Что даёт максимум |
|---|---:|---|
| Б. Верстка | 34.36 | Figma-compliance, состояния компонентов, StoryBook, адаптивность |
| В. Клиент-сервер | 24.14 | 11 запросов, DTO, ошибки сети/сервера, абстракции |
| А. Архитектура | 17.70 | DOMAIN/DATA/PRESENTATION, DI, SOLID/DRY, комментарии и логи |
| Ж. Подготовка продукта | 9.00 | презентация, APK, RuStore, скриншоты |
| Д. Аппаратные расширения | 5.00 | камера, галерея, локальные уведомления |
| Е. Тестирование | 4.95 | тесты сетевого слоя по тест-кейсам |
| Г. Хранение информации | 4.85 | сессия, последний экран, медиа, PR/ветки |

## Быстрый порядок зависимостей

| Спринт | Где что добавлять |
|---|---|
| 1 | `C:\ui_kit\pubspec.yaml`: только Flutter, Flutter лints и шрифты Poppins. В `example\pubspec.yaml`: Flutter + `ui_kit` через `path: ../`. |
| 2 | `C:\network_layer\pubspec.yaml`: Flutter, `http`, Flutter lints. Основное приложение пока не трогать. |
| 3 | `C:\prof2\pubspec.yaml`: Flutter, `ui_kit`, `network_layer`, `shared_preferences`, Flutter lints. |
| 4 | `C:\prof2\pubspec.yaml`: добавить `image_picker`, `path_provider`, `flutter_local_notifications`, `timezone`, `image`. |
| 5 | Новых зависимостей нет, только экраны/тесты/правки. |
| 6 | `C:\prof2\pubspec.yaml`: добавить `flutter_launcher_icons` и секцию иконки, если готова финальная иконка. |

## Канбан

| Готово к разработке | В работе (макс. 2) | Готово к тестированию | Завершена (эксперты) |
|---|---|---|---|
| Спринт 6: презентация, RuStore, скриншоты | — | — | после проверки экспертом |
| Спринт 5: Circle, авто-завершение, Success/Lose, final QA | — | `develop` | после проверки экспертом |
| Спринт 4: Discover, Combat Info, Player, Statistics, Image, уведомления | — | `06772a0` + правки в `develop` | после проверки экспертом |
| Спринт 3: Splash, онбординг, вход, Landing, Schedule, сессия | — | `06772a0` + правки в `develop` | после проверки экспертом |
| Спринт 2: сетевая библиотека и тесты | — | `C:\network_layer` — 16/16 | после проверки экспертом |
| Спринт 1: UIKit и StoryBook | — | `C:\ui_kit` — 12/12 | после проверки экспертом |

Порядок: `Готово к разработке` → `В работе` → `Готово к тестированию` с хешем → `Завершена` только экспертом. Одновременно в работе не более двух карточек.

## Что заполнять по спринтам

### Спринт 0 — каркас, не оценивается отдельно

Цель: подготовить три репозитория и ветки.

Файлы/действия:

- `C:\prof2` — основное приложение `GAMETIME`.
- `C:\ui_kit` — отдельный git-репозиторий `https://github.com/capyrinz/ui_kit.git`.
- `C:\network_layer` — отдельный git-репозиторий `https://github.com/capyrinz/network_layer.git`.
- В каждом репозитории: `README.md`, `CHANGELOG.md`, `analysis_options.yaml`, `.gitignore`.
- В `C:\prof2`: ветки `sprint-1` … `sprint-6`, `main`, `develop`.

Критерии не требуют определённых названий репозиториев для библиотек. Важно, что это отдельные проекты и что приложение подключает их через `path`.

Стоп-проверка:

```bash
flutter doctor
flutter emulators
```

### Спринт 1 — UIKit и StoryBook

Репозиторий: `C:\ui_kit`.

Что заполнить:

- `pubspec.yaml`:
  - `name: ui_kit`;
  - Flutter SDK;
  - `flutter_lints`;
  - шрифты Poppins 400/500/600/700/800 в секции `flutter.fonts`.
- `lib/ui_kit.dart` — публичные экспорты всех токенов, темы и виджетов.
- `lib/src/theme/app_colors.dart` — цвета по макету: primary, accent, black, white, inputStroke, cardStroke, error, success и старые алиасы при необходимости.
- `lib/src/theme/app_text_styles.dart` — 16 стилей типографики Poppins.
- `lib/src/theme/app_theme.dart` — `AppTheme.light`.
- `lib/src/widgets/app_button.dart` — состояния enabled/disabled/loading.
- `lib/src/widgets/app_input.dart` — default/error/label/helper/disabled.
- `lib/src/widgets/app_select.dart` — тап вызывает BottomSheet.
- `lib/src/widgets/app_bottom_sheet.dart` — отдельный компонент BottomSheet с ручкой, заголовком, контентом.
- `lib/src/widgets/app_bottom_bar.dart` — 5 равных вкладок; арка и поднятый круг зафиксированы над Schedule; остальные вкладки выделяются жирной подписью; safe area.
- `lib/src/widgets/app_pagination.dart`, `app_card.dart`, `app_timer.dart`, `app_checkbox.dart`.
- `example/pubspec.yaml` — отдельное приложение `storybook`, зависимости Flutter + `ui_kit` через `path: ../`.
- `example/lib/main.dart` — StoryBook-страница с секциями: Colors, Typography, Buttons, Inputs, Select + BottomSheet, Checkbox, Pagination, Card, Timer, BottomBar.
- `test/ui_kit_test.dart` — проверки цветов/темы, всех ключевых компонентов и зафиксированной арки.
- `README.md`, `CHANGELOG.md` — описание библиотеки и запуск StoryBook.

StoryBook запускается отдельно:

```bash
cd C:\ui_kit\example
flutter pub get
flutter run
```

Критично по критериям: у компонентов есть проверка «половина балла, если нет в Storybook» и «половина оценки, если нет комментариев и логирования». Поэтому и компоненты, и состояния должны быть видны в `example/lib/main.dart`, а публичные классы — с документацией.

Стоп-проверка:

```bash
cd C:\ui_kit
flutter analyze
flutter test
```

Git:

```bash
git checkout -b sprint-1
# после готовности
git checkout main && git merge sprint-1
```

### Спринт 2 — network_layer

Репозиторий: `C:\network_layer`.

Что заполнить:

- `pubspec.yaml`: `name: network_layer`, Flutter, `http`, `flutter_lints`.
- `lib/network_layer.dart` — публичные экспорты.
- `lib/src/app_logger.dart` — логгер с уровнями DEBUG/INFO/ERROR и заменяемым sink.
- `lib/src/network_exceptions.dart` — типы ошибок сети/сервера и сообщения.
- `lib/src/api_endpoints.dart` — все 11 endpoint-ов.
- `lib/src/models.dart` — DTO: профиль, игра, статистика, результат и т.д.
- `lib/src/api_client.dart` — HTTP-клиент, таймауты, логирование, ошибки.
- `lib/src/network_api.dart` — интерфейс `INetworkApi` и реализация `NetworkApi` с 11 методами:
  login, register, update profile, get profile, logout, create game, list games, game info, join game, player statistics, save game result.
- `test/support/mock_web_server.dart` — локальный mock-сервер.
- `test/network_layer_test.dart` — тесты на 11 запросов, сетевую ошибку, ошибку сервера и логирование.
- `README.md`, `CHANGELOG.md`.

Важно: тесты должны быть именно на библиотеку сетевого слоя. По критериям Е каждый запрос имеет отдельный балл 0.45.

Стоп-проверка:

```bash
cd C:\network_layer
flutter analyze
flutter test
```

Git:

```bash
git checkout -b sprint-2
# после готовности
git checkout main && git merge sprint-2
```

### Спринт 3 — основное приложение: вход, Landing, Schedule, сессия

Репозиторий: `C:\prof2`.

Что заполнить в `pubspec.yaml` на этом этапе:

- Flutter;
- `ui_kit` и `network_layer` через `path`;
- `shared_preferences`;
- `flutter_lints`.

Не добавляйте пока `image_picker`, `path_provider`, `flutter_local_notifications`, `timezone`, `image`, `flutter_launcher_icons`.

Что заполнить в коде:

- `lib/main.dart` — инициализация SharedPreferences, выбор `DemoAuthRepository` или `ApiAuthRepository`, сборка `AppDependencies`, `MaterialApp`, `LastScreenObserver`.
- `lib/data/config/app_config.dart` — `API_BASE_URL` и `NOTIFICATION_TIMEZONE`.
- `lib/domain/entities/user_model.dart` — доменная модель пользователя.
- `lib/domain/repositories/auth_repository.dart` — контракт входа/регистрации/профиля/выхода.
- `lib/domain/repositories/session_repository.dart` — контракт сессии, онбординга, последнего экрана и аватара.
- `lib/domain/services/analytics_service.dart` — контракт аналитики; в проекте используется no-op реализация.
- `lib/domain/services/game_notification_service.dart` — контракт уведомлений, реализация появится в спринте 4.
- `lib/domain/validators/email_validator.dart` — email по шаблону criterion `name@domenname.ru`.
- `lib/data/repositories/auth_repository_impl.dart` — вызовы `INetworkApi`, превращение `NetworkException` в `AuthFailure`.
- `lib/data/repositories/demo_auth_repository.dart` — демо-вход `demo@gametime.app` / `123456`.
- `lib/data/repositories/session_repository_impl.dart` — SharedPreferences: `is_logged_in`, `onboarding_completed`, `last_screen`, `avatar_path`.
- `lib/data/services/noop_analytics_service.dart` — логирование событий без сети.
- `lib/presentation/di/dependency_scope.dart` — передача зависимостей в UI.
- `lib/presentation/navigation/app_routes.dart` — имена маршрутов.
- `lib/presentation/navigation/last_screen_observer.dart` — сохранение последнего маршрута.
- `lib/presentation/widgets/app_icon.dart`, `app_image.dart` — PNG-ассеты с fallback.
- `lib/presentation/widgets/success_overlay.dart` — Published/Join/Winner/Lose через blur-оверлей.
- `lib/presentation/screens/splash_screen.dart` — splash 2 сек, выбор онбординга/регистрации/восстановление экрана.
- `lib/presentation/screens/onboarding_screen.dart` — 3 экрана, skip на регистрацию, сохранение онбординга через сессию.
- `lib/presentation/screens/registration_screen.dart` — Registration как на макете, scroll + fixed Create Account, валидация email, показываемый пароль, ссылки на документы.
- `lib/presentation/screens/login_screen.dart` — Login, валидация, соц-иконки, Forgot Password, документы, демо-вход.
- `lib/presentation/screens/landing_screen.dart` — 4 карточки и переходы.
- `lib/presentation/screens/side_menu.dart` — Drawer с анимацией, свайпом/крестиком, logout.
- `lib/presentation/screens/schedule_game_screen.dart` — Schedule Game, системные date/time picker, Publish → Success.
- `lib/presentation/screens/legal_document_screen.dart` — просмотр Privacy Policy и User Agreement.
- `test/email_validator_test.dart`, `test/auth_repository_test.dart`, `test/widget_test.dart`, `test/support/fake_dependencies.dart`.
- `spravki/environment.md` — API и демо-режим.

Что проверить перед стопом:

- Первый запуск показывает onboarding, повторный — нет.
- Login сохраняет `is_logged_in` и после перезапуска возвращает в приложение.
- Hamburger Drawer закрывается свайпом/крестиком.
- Центральная вкладка открывает Schedule Game.
- Publish показывает Success overlay.
- `flutter analyze` и `flutter test` проходят.

API на эмуляторе с реальными данными:

```bash
flutter emulators --launch <emulator_id>
flutter devices
flutter run -d <device_id> --dart-define=API_BASE_URL=https://example.com/api
```

`--dart-define` нужен только при запуске/сборке с реальным API. Если его нет, приложение работает в демо-режиме.

Git:

```bash
git checkout -b sprint-3
# после готовности
git checkout main && git merge sprint-3
```

### Спринт 4 — каталог, профиль, Image, камера/галерея, уведомления

Репозиторий: `C:\prof2`.

Что добавить в `pubspec.yaml` на этом этапе:

- `image_picker`;
- `path_provider`;
- `shared_preferences` уже есть;
- `flutter_local_notifications`;
- `timezone`;
- `image`.

Что заполнить/обновить:

- `android/app/src/main/AndroidManifest.xml`:
  - `INTERNET`, `CAMERA`, `READ_EXTERNAL_STORAGE`, `READ_MEDIA_IMAGES`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`;
  - receiver для запланированных уведомлений и boot.
- `ios/Runner/Info.plist`: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`.
- `lib/domain/entities/game_image_selection.dart` — детерминированный выбор картинки для игры.
- `lib/domain/entities/image_limits.dart` — лимиты размера/качества аватара.
- `lib/data/services/local_notification_service.dart` — инициализация timezone/plugin, разрешение, планирование за 1 час.
- `lib/presentation/widgets/app_avatar.dart` — тап по аватару, выбор галереи/камеры, resize и сохранение.path
- `lib/presentation/widgets/game_timer.dart` — `ValueNotifier` таймер.
- `lib/presentation/screens/main_shell.dart` — 5 вкладок, Drawer, SafeArea, нижний отступ контента.
- `lib/presentation/screens/discover_combats_screen.dart` — список игр, карточки, переход в Combat Information.
- `lib/presentation/screens/combat_information_screen.dart` — информация об игре, вход без соперника.
- `lib/presentation/screens/player_information_screen.dart` — Most Popular Players, профиль, аватар.
- `lib/presentation/screens/statistics_screen.dart` — THIS WEEK EARNINGS, Played Games, Scheduled Games.
- `lib/presentation/screens/game_image_screen.dart` — Image puzzle, пронумерованные плитки, авто-завершение, Winner/Lose.
- `lib/presentation/screens/success_overlay.dart` — обновить состояния Published/Join/Winner/Lose.
- `assets/docs/privacy_policy.pdf|txt`, `assets/docs/user_agreement.pdf|txt` — документы для модерации и экран просмотра.
- `test/game_image_selection_test.dart`, `test/success_overlay_test.dart`.

Что проверить перед стопом:

- Галерея и камера меняют аватар и путь переживает перезапуск.
- При включённой галке уведомление планируется за 1 час до игры.
- Discover → Combat Information → Join/Lose/Winner работает.
- Image puzzle завершается автоматически.
- Success overlay не показывает жёлтое подчёркивание и возвращает действие.

Git:

```bash
git checkout -b sprint-4
# после готовности
git checkout main && git merge sprint-4
```

### Спринт 5 — Circle, поражение при закрытии игры, финальная логика

Репозиторий: `C:\prof2`.

Что заполнить/обновить:

- `lib/presentation/screens/game_circle_screen.dart` — Circle puzzle от большего круга к меньшему, авто-завершение, Winner/Lose.
- `lib/presentation/navigation/app_routes.dart` — маршрут Circle.
- `lib/presentation/widgets/success_overlay.dart` — единый оверлей для всех игровых исходов.
- `lib/presentation/screens/game_image_screen.dart`, `game_circle_screen.dart` — обработка `AppLifecycleState.paused` как поражения.
- `C:\ui_kit\lib\src\widgets\app_bottom_bar.dart` — арка зафиксирована над Schedule при любом active tab.
- `C:\ui_kit\test\ui_kit_test.dart` — тест на фиксированную арку.
- `test/` — обновить тесты под финальные маршруты и оверлеи.
- `spravki/PROJECT_ANALYSIS.md` — список остаточных пробелов по критериям.

Что проверить перед стопом:

- Circle завершается автоматически.
- Обе игры показывают Winner/Lose.
- Сворачивание во время игры фиксирует поражение.
- Переключение вкладок не двигает арку с Schedule.

Git:

```bash
git checkout -b sprint-5
# после готовности
git checkout main && git merge sprint-5
```

### Спринт 6 — подготовка продукта и публикация

Что заполнить:

- `spravki/presa.md` — слайды по формулировкам критериев:
  - UIKit и StoryBook;
  - Splash/Onboarding/Login/Registration/Landing/Schedule;
  - Discover/Combat/Player/Statistics/Image/Circle;
  - архитектурные решения;
  - схема классов;
  - производительность;
  - используемые библиотеки;
  - итоги и RuStore.
- `spravki/fig/s1.png`–`s8.png` — дизайн-эталоны.
- `spravki/fig/performance.png` — скрин профиля производительности, если удалось снять.
- `spravki/RuStore.md`:
  - название: GAMETIME;
  - тип: Игры;
  - категория: Головоломки;
  - цена: бесплатно;
  - иконка отдельным файлом;
  - APK/AAB;
  - скриншоты с устройства/эмулятора;
  - возрастная категория;
  - краткое и полное описание;
  - публичная ссылка на политику конфиденциальности.
- `spravki/environment.md` — API и режимы запуска.
- `spravki/PROJECT_ANALYSIS.md` — ARCHITECTURE/DRY/SOLID, пробелы, API/БД.
- `README.md` — запуск, демо-вход, проверки.
- `pubspec.yaml` — `flutter_launcher_icons` и `flutter_launcher_icons.image_path`, если иконка финальная.
- `android/app/build.gradle.kts` — release signing внешним keystore; `android/key.properties` не коммитить.
- `build/app/outputs/flutter-apk/app-release.apk` — финальная сборка после всех правок.

Финальные команды:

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

Если нужен APK с реальным API:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://example.com/api
```

Если API нет, сборка остаётся демо-режимом и пользователь ничего не вводит.

Git перед сдачей:

```bash
git checkout main
git merge develop
```

Критично: текущие последние правки находятся в `develop`; в `main` их ещё нет.

## Ассеты

- `assets/images/`: `Graphics1.png`, `onBoard1–3.png`, `createAcc.png`, `login.png`, `card1–4.png`, `avatarDefault.png`.
- `assets/icons/`: PNG Figma для нижнего бара, меню, splash и success overlay.
- `assets/fonts/`: Poppins 400/500/600/700/800.
- `assets/docs/`: `privacy_policy.pdf|txt`, `user_agreement.pdf|txt`.
- `fig/s1.png`–`s8.png` — дизайн-эталоны, не заменяют реальные скриншоты для RuStore.

## Статус проверок

- Рабочая ветка: `develop`, `HEAD` `7752dad`.
- `flutter analyze` — без замечаний.
- `C:\prof2` — 11/11.
- `C:\ui_kit` — 12/12.
- `C:\network_layer` — 16/16.
- APK собирается в `build\app\outputs\flutter-apk\app-release.apk`, но после всех правок его нужно пересобрать.
