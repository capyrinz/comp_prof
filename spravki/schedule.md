# План работ и канбан

Источники: `04-Конкурсное-задание-5(1).docx`, `05-Критерии-оценки(1).xlsx`, `assets/tz.md`, `fig/s1.png`–`s8.png`.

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

## Канбан

| Готово к разработке | В работе (макс. 2) | Готово к тестированию | Завершена (эксперты) |
|---|---|---|---|
| Спринт 6: презентация, RuStore, скриншоты | presentation — пользователь | — | — |
| Спринт 5: Game Circle, авто-завершение, Success Overlay | — | `06772a0`: `game_circle_screen.dart`, `success_overlay.dart` | после проверки экспертом |
| Спринт 4: Discover, Combat Information, Player, Statistics, Game Image, уведомления | — | `06772a0`: экраны и `local_notification_service.dart` | после проверки экспертом |
| Спринт 3: Splash, онбординг, вход, Landing, Schedule, сессия, камера/галерея | — | `06772a0`: `main.dart`, DI, data/domain, экраны входа | после проверки экспертом |
| Спринт 2: сетевая библиотека и тесты | — | `C:\network_layer` — 16/16 | после проверки экспертом |
| Спринт 1: UIKit и StoryBook | — | `C:\ui_kit` + `example/` | после проверки экспертом |

Порядок: `Готово к разработке` → `В работе` → `Готово к тестированию` с хешем → `Завершена` только экспертом. Одновременно в работе не более двух карточек.

## Файлы по спринтам

### Спринт 1 — UIKit
`C:\ui_kit\pubspec.yaml`, `lib\ui_kit.dart`, `src\theme`, `src\widgets`, `test\ui_kit_test.dart`, `example\`, `README.md`, `CHANGELOG.md`, `analysis_options.yaml`. Шрифт — Poppins (400–800). Нижняя панель: 5 пунктов (Statistics, Discover, Schedule, Chat, Profile), 5 равных вкладок, перетекающий купол и активный круг, extendBody/SafeArea.

### Спринт 2 — Network Layer
`C:\network_layer\pubspec.yaml`, `src\network_exceptions.dart`, `src\app_logger.dart`, `src\api_client.dart`, `src\api_endpoints.dart`, `src\models.dart`, `src\network_api.dart`, `test\network_layer_test.dart`, `test\support\mock_web_server.dart`, `README.md`, `CHANGELOG.md`.

### Спринт 3 — вход, хранение, камера
`lib\main.dart`, `data\config\app_config.dart`, `domain\entities`, `domain\repositories`, `domain\services`, `domain\validators`, `data\repositories`, `data\services\noop_analytics_service.dart`, `data\services\local_notification_service.dart`, `presentation\di`, `presentation\navigation`, экраны входа, `landing_screen.dart`, `side_menu.dart`, `schedule_game_screen.dart`, `success_overlay.dart`, `legal_document_screen.dart`.

`AppConfig`: только `API_BASE_URL` и `NOTIFICATION_TIMEZONE`; `APPMETRICA_API_KEY` удалён. Без `API_BASE_URL` используется `DemoAuthRepository` (`demo@gametime.app` / `123456`).

### Спринт 4 — каталог и Image
`lib\domain\entities\game_image_selection.dart`, `image_limits.dart`, `presentation\widgets\game_timer.dart`, экраны `discover_combats_screen.dart`, `combat_information_screen.dart`, `player_information_screen.dart`, `statistics_screen.dart`, `game_image_screen.dart`. Пазл — пронумерованные плитки, `puzzle_painter.dart` удалён.

### Спринт 5 — Circle и завершение
`presentation\screens\game_circle_screen.dart`, `presentation\widgets\success_overlay.dart`; сворачивание фиксируется как поражение.

### Спринт 6 — подготовка продукта
`PROJECT_ANALYSIS.md`, `schedule.md`, `IMAGE_REPLACEMENT_GUIDE.md`, презентация, APK, скриншоты `fig/s1.png`–`s8.png`, финальные `flutter analyze`, `flutter build apk --release`, `C:\network_layer\flutter test`, `C:\ui_kit\flutter test`.

## Ассеты

`fig/s1.png`–`s8.png` — эталоны. В `assets/images/` лежат рабочие PNG: `Graphics1.png`, `onBoard1–3.png`, `createAcc.png`, `login.png`, `card1–4.png`, `avatarDefault.png`. Каталоги `assets/images/` и `assets/docs/` зарегистрированы в `pubspec.yaml`. Типографика подключена из `ui_kit` (Poppins).

## Статус

- База кода: `HEAD` `06772a0`; интеграция ассетов, Poppins и правки логики не закоммичены.
- Проверки: `flutter analyze` — без замечаний; `C:\prof2` — 11/11; `C:\network_layer` — 16/16; `C:\ui_kit` — 11/11; APK собирается в `build\app\outputs\flutter-apk\app-release.apk`.
