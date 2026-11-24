# План работ и канбан

Источники: `04-Конкурсное-задание-5(1).docx`, `05-Критерии-оценки(1).xlsx`, `fig/s1.png`–`s8.png`.

## Приоритет по баллам

| Модуль | Баллы | Что даёт максимум |
|---|---:|---|
| Б. Верстка | 34.36 | Figma-compliance, все состояния компонентов, StoryBook, адаптивность |
| В. Клиент-сервер | 24.14 | 11 запросов, DTO/модели, ошибки сети/сервера, абстракции |
| А. Архитектура | 17.70 | DOMAIN/DATA/PRESENTATION, DI, SOLID/DRY, комментарии и логирование |
| Ж. Подготовка продукта | 9.00 | презентация, метрика, APK, RuStore, скриншоты |
| Д. Аппаратные расширения | 5.00 | камера, галерея, локальные уведомления |
| Е. Тестирование | 4.95 | 11 тестов сетевого слоя по тест-кейсам |
| Г. Хранение информации | 4.85 | сессия, последний экран, медиа, PR/ветки |

Правило из критериев: если нет комментариев и логирования, балл за задачу делится пополам. Поэтому классы upper-level, публичные методы и нетривиальные блоки документируются, а сетевые/UI-события пишутся в логи с уровнями DEBUG/INFO/ERROR.

## Канбан

| Готово к разработке | В работе (макс. 2) | Готово к тестированию (указать commit) | Завершена (эксперты) |
|---|---|---|---|
| Спринт 6: презентация, RuStore, скриншоты | Спринт 6:presentation и метрика — commit: `по факту` | — | — |
| Спринт 5: Game Circle, авто-завершение, сохранение результата | — | Спринт 5: `lib/presentation/screens/game_circle_screen.dart`, `game_end_screen.dart` — commit: `по факту` | — |
| Спринт 4: Discover Combats, Combat Information, Player Information, Statistics, Game Image, уведомления | — | Спринт 4: экраны и `local_notification_service.dart` — commit: `по факту` | Спринт 4 после проверки экспертом |
| Спринт 3: Splash, онбординг, авторизация, Landing, Schedule Game, политика/соглашение, сессия, камера/галерея | — | Спринт 3: `main.dart`, DI, data/domain, экраны входа и создания игры — commit: `по факту` | Спринт 3 после проверки экспертом |
| Спринт 2: сетевая библиотека и 11 тестов | — | Спринт 2: `network_layer` — commit: `по факту` | Спринт 2 после проверки экспертом |
| Спринт 1: UIKit и StoryBook | — | Спринт 1: `ui_kit` + `example/` — commit: `по факту` | Спринт 1 после проверки экспертом |

Порядок перемещения карточки: `Готово к разработке` → `В работе` → `Готово к тестированию` с хешем коммита → `Завершена` только экспертом. Одновременно в `В работе` не более двух задач.

Ветки: `sprint-1` … `sprint-6`, после каждого спринта merge/PR в `main`. Коммиты и PR создаются только по явной команде пользователя.

## Порядок файлов по спринтам

### Спринт 1 — UIKit и StoryBook

1. `C:\ui_kit\pubspec.yaml` — версия `1.0.0`, описание, homepage, без `material_ui`.
2. `C:\ui_kit\lib\ui_kit.dart` — публичный API.
3. `C:\ui_kit\lib\src\theme\app_colors.dart` — цвета Figma.
4. `C:\ui_kit\lib\src\theme\app_text_styles.dart` — PublicSans и размеры.
5. `C:\ui_kit\lib\src\theme\app_theme.dart` — `ThemeData`.
6. `C:\ui_kit\lib\src\widgets\app_button.dart` — enabled/disabled/loading.
7. `C:\ui_kit\lib\src\widgets\app_input.dart` — default/focus/error/disabled.
8. `C:\ui_kit\lib\src\widgets\app_select.dart` — bottom sheet.
9. `C:\ui_kit\lib\src\widgets\app_checkbox.dart`, `app_pagination.dart`, `app_card.dart`, `app_bottom_bar.dart`, `app_timer.dart`.
10. `C:\ui_kit\test\ui_kit_test.dart` — состояния компонентов.
11. `C:\ui_kit\example\pubspec.yaml`, `C:\ui_kit\example\lib\main.dart`, `C:\ui_kit\example\test\widget_test.dart` — StoryBook.
12. `C:\ui_kit\README.md`, `C:\ui_kit\CHANGELOG.md`, `C:\ui_kit\analysis_options.yaml`.

### Спринт 2 — Network Layer

1. `C:\network_layer\pubspec.yaml` — версия `1.0.0`, зависимости и homepage.
2. `C:\network_layer\lib\src\network_exceptions.dart` — `NetworkErrorKind`.
3. `C:\network_layer\lib\src\app_logger.dart` — DEBUG/INFO/ERROR и `LogSink`.
4. `C:\network_layer\lib\src\api_client.dart` — GET/POST, таймаут, единая обработка ошибок.
5. `C:\network_layer\lib\src\api_endpoints.dart` — все endpoint-ы.
6. `C:\network_layer\lib\src\models.dart` — `UserProfile`, `Game`, `PlayerStats`, `GameResult`.
7. `C:\network_layer\lib\src\network_api.dart` — 11 запросов и `getUserProfile`.
8. `C:\network_layer\lib\network_layer.dart` — экспорты.
9. `C:\network_layer\test\support\mock_web_server.dart` — локальный аналог MockWebServer.
10. `C:\network_layer\test\network_layer_test.dart` — 11 тестов + `getUserProfile("123")` + ошибки.
11. `C:\network_layer\README.md`, `C:\network_layer\CHANGELOG.md`.

### Спринт 3 — вход, онбординг, хранение и камера

1. `C:\prof2\lib\main.dart` — DI, `NoopAnalyticsService`, `AppTheme.light`.
2. `C:\prof2\lib\data\config\app_config.dart` — `API_BASE_URL`, `APPMETRICA_API_KEY`, timezone.
3. `C:\prof2\lib\domain\entities\user_model.dart`, `validators\email_validator.dart`.
4. `C:\prof2\lib\domain\repositories\session_repository.dart`, `auth_repository.dart`.
5. `C:\prof2\lib\domain\services\analytics_service.dart`, `game_notification_service.dart`.
6. `C:\prof2\lib\data\repositories\session_repository_impl.dart`, `auth_repository_impl.dart`.
7. `C:\prof2\lib\data\services\appmetrica_analytics_service.dart`, `noop_analytics_service.dart`, `local_notification_service.dart`.
8. `C:\prof2\lib\presentation\di\dependency_scope.dart`, `navigation\app_routes.dart`, `navigation\last_screen_observer.dart`.
9. Экраны: `splash_screen.dart`, `onboarding_screen.dart`, `login_screen.dart`, `registration_screen.dart`, `landing_screen.dart`, `side_menu.dart`, `schedule_game_screen.dart`, `success_screen.dart`.
10. `C:\prof2\android\app\src\main\AndroidManifest.xml`, `C:\prof2\ios\Runner\Info.plist`.
11. `C:\prof2\test\widget_test.dart`, `email_validator_test.dart`, `auth_repository_test.dart`, `support\fake_dependencies.dart`.

### Спринт 4 — каталог игр, статистика и Image

1. `C:\prof2\lib\domain\entities\game_image_selection.dart`, `image_limits.dart`.
2. `C:\prof2\lib\presentation\widgets\game_timer.dart`, `puzzle_painter.dart`.
3. `C:\prof2\lib\presentation\screens\discover_combats_screen.dart`.
4. `C:\prof2\lib\presentation\screens\combat_information_screen.dart`.
5. `C:\prof2\lib\presentation\screens\player_information_screen.dart`.
6. `C:\prof2\lib\presentation\screens\statistics_screen.dart`.
7. `C:\prof2\lib\presentation\screens\game_image_screen.dart`.
8. `C:\prof2\test\game_image_selection_test.dart`.

### Спринт 5 — Circle и завершение игры

1. `C:\prof2\lib\presentation\screens\game_circle_screen.dart`.
2. `C:\prof2\lib\presentation\screens\game_end_screen.dart`.
3. `C:\prof2\lib\presentation\screens\join_success_screen.dart`.
4. Проверка `onAppLifecycleStateChanged` и сохранение результата через серверный слой.

### Спринт 6 — подготовка продукта

1. `C:\prof2\PROJECT_ANALYSIS.md` — архитектура, производительность, библиотеки, Figma.
2. Презентация: описание реализации, class diagram, сценарий Image до/после, архитектура, библиотеки, диаграмма активности AppMetrica.
3. RuStore: название, иконка, APK, категория, описания, возраст, скриншоты.
4. Финальные проверки: `flutter analyze`, `flutter test`, `flutter build apk --release`.

## Figma-ассеты

В `C:\prof2\fig` лежат `s1.png`–`s8.png` как эталоны спринтов. В коде используются зарегистрированные в `pubspec.yaml` экспорты из `assets/images/`: `Group 65.png`, `Image(2).png`, `Image(3).png`, `Image(4).png`, `Group 66.png`, `Group 67.png`, `Avatar.png`. Для точного 1:1 сравнения нужен визуальный просмотр скринов и golden-тесты; в текущем окружении просмотр PNG недоступен.
