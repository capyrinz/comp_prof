# Презентация проекта GAMETIME

Текст слайдов для защиты. Названия слайдов повторяют формулировки критериев, чтобы эксперту не нужно было сопоставлять материал с таблицей. Дизайн-скрины лежат в `fig/s1.png`–`s8.png`, формат изображений — PNG.

## Слайд 1. Титул

**Заголовок:** GAMETIME — мобильное приложение для планирования и проведения игр

**Подзаголовок:** Онбординг → вход → главные карточки → каталог → игра → статистика

![дизайн титула](fig/s1.png)

**Речь:** «Проект реализует полный пользовательский путь: регистрацию, создание игры, участие в Image и Circle, сохранение результата и просмотр статистики. Интерфейс собран на отдельной библиотеке UIKit, сетевой слой вынесен в network_layer».

## Слайд 2. Спринт 1 — UIKit: цвета, типографика и компоненты

- Цвета (`AppColors`) и типографика (`AppTextStyles`) собраны в отдельной библиотеке `ui_kit`.
- Компоненты: Input, Select + BottomSheet, Button, Pagination, Card, Bottom Bar, Timer, Checkbox.
- StoryBook показывает все компоненты и их состояния, в том числе BottomSheet и нижнюю панель; нижняя панель имеет 5 равных вкладок, а арка зафиксирована над центральной вкладкой Schedule.

![дизайн входа](fig/s2.png)

## Слайд 3. Что реализовано

- Splash с фирменным блоком и `Graphics1.png`, три экрана онбординга с `onBoard1–3.png`, Login и Registration с `login.png`/`createAcc.png`, Landing с четырьмя карточками `card1–4.png`.
- Нижняя навигация: 5 равноправных вкладок (Statistics, Discover, Schedule, Chat, Profile) в `Row` по `screenWidth / 5`; арка и поднятый круг зафиксированы над центральной вкладкой Schedule и не перемещаются при переключении, подпись выбранного пункта становится жирнее, подписи остаются видимыми; `extendBody: true`, безопасный нижний отступ и запас контента под панель.
- Schedule Game, Discover Combats (демо-данные), Combat Information.
- Player Information, Statistics с тремя метриками: THIS WEEK EARNINGS / Played Games / Scheduled Games.
- Game Image с пронумерованными плитками, Game Circle; успешные состояния Published / Join / Winner и поражение — модальные оверлеи с `BackdropFilter` поверх текущего экрана, без отдельной карточки; политика и соглашение доступны в меню.
- Splash использует `assets/icons/gametimeSplash.png`; success-оверлеи — `assets/icons/SuccessIcon.png`.
- Локальные уведомления, сохранение сессии и последнего экрана после перезапуска.
- Иконки бокового меню и нижнего бара — PNG из Figma (`assets/icons/`), аватары — `avatarDefault.png`; розовая обводка только у Scott Brown.

![карта экранов](fig/s3.png)

## Слайд 4. Использованные архитектурные решения

- Архитектура: **Clean Architecture + DI**.
- **`DOMAIN`**: сущности, контракты репозиториев и сервисов, валидаторы; не зависит от других слоёв.
- **`DATA`**: реализации через `SharedPreferences`, `INetworkApi`, демо-репозиторий, локальные уведомления и no-op аналитику.
- **`PRESENTATION`**: экраны, виджеты, навигация и `DependencyScope`; зависит от абстракций `DOMAIN`.
- Интеграция: отдельные репозитории `ui_kit` и `network_layer` подключены как path-зависимости.

**Речь:** «Разделение на слои позволяет менять источник данных без переписывания экранов: в демо-режиме используется `DemoAuthRepository`, при наличии API — `ApiAuthRepository` поверх `INetworkApi`. Зависимости собираются в `DependencyScope` до запуска UI».

## Слайд 5. Схема классов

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
    }
    class AuthRepository {
        <<interface>>
        +login(email, password)
        +register(...)
        +getProfile()
        +logout()
    }
    class GameNotificationService {
        <<interface>>
        +initialize()
        +scheduleGameNotification(...)
    }
    class AnalyticsService {
        <<interface>>
        +activate()
        +reportEvent(name, attributes)
    }
    class INetworkApi {
        <<interface>>
        +login()
        +register()
        +createGame()
        +listGames()
        +saveGameResult()
    }
    SharedPreferencesSessionRepository ..|> SessionRepository
    DemoAuthRepository ..|> AuthRepository
    ApiAuthRepository ..|> AuthRepository
    LocalGameNotificationService ..|> GameNotificationService
    NoopAnalyticsService ..|> AnalyticsService
    ApiAuthRepository --> INetworkApi
    AppDependencies --> SessionRepository
    AppDependencies --> AuthRepository
    AppDependencies --> GameNotificationService
    AppDependencies --> AnalyticsService
    DependencyScope --> AppDependencies
```

**Речь:** «На диаграмме показаны ключевые контракты и их реализации: `SessionRepository`, `AuthRepository`, `GameNotificationService`, `AnalyticsService` и `INetworkApi`. `ApiAuthRepository` использует сетевую библиотеку, `DemoAuthRepository` позволяет запускать приложение без сервера, а `DependencyScope` связывает зависимости с экранами».

## Слайд 6. Производительность (с диаграммой)

- PNG из `assets/images` и `assets/icons` объявлены каталогами; `AppImage`/`AppIcon` используют кэш Flutter и `errorBuilder`.
- Шрифт Poppins подключён (400–800) через UI Kit/приложение, дубли не создаются.
- Аватар ограничен 640 px и quality 85, сохраняется через `path_provider`; при повторном открытии восстанавливается из файла.
- Пазл Image: детерминированный seed (`GameImageSelection`), `GridView` с плитками.
- Таймер вынесен в `GameTimer` (`ValueNotifier`), `Timer` отменяется в `dispose`; сворачивание во время боя — поражение.
- Сборка release: `flutter build apk --release`, tree-shaking шрифтов, minSdk 34.

**Где взять диаграмму производительности:** выполнить `flutter run --profile` на эмуляторе/устройстве, открыть DevTools по ссылке из консоли, перейти в **Performance**, записать 10–15 секунд работы (переключение вкладок, открытие игры, скролл), сделать скриншот Frame Chart / Timeline и сохранить как `spravki/fig/performance.png`. Альтернативы: Android Studio Profiler (CPU/Memory) для Android и Xcode Instruments → Time Profiler для iOS — это ближайший аналог диаграммы из Xcode. На слайд вставить `![производительность](fig/performance.png)`.

```mermaid
flowchart LR
  UI[UI/виджеты] --> S[State + ValueNotifier]
  S --> D[Domain]
  D --> R[(SharedPreferences)]
  D --> N[(network_layer API)]
  S --> T[Timer/Animation]
  T -->|dispose/cancel| S
  UI --> C[Image.asset cacheWidth]
```

![дизайн игры](fig/s4.png)

## Слайд 7. Используемые библиотеки

| Библиотека | Назначение | Источник |
|---|---|---|
| `ui_kit` (`https://github.com/capyrinz/ui_kit.git`) | тема, Poppins, кнопки, поля, карточки, BottomSheet, StoryBook | отдельный репозиторий, ветка `develop` |
| `network_layer` (`https://github.com/capyrinz/network_layer.git`) | 11 запросов, DTO, логгер, обработка ошибок | отдельный репозиторий, ветка `develop` |
| `shared_preferences` | сессия, последний экран, онбординг, путь аватара | pub.dev |
| `path_provider` | постоянная директория для сохранённого аватара | pub.dev |
| `flutter_local_notifications` + `timezone` | напоминание о игре | pub.dev |
| `image_picker` + `image` | выбор и уменьшение аватара | pub.dev |

Аналитика не отправляет сетевые события: `NoopAnalyticsService` пишет только в лог.

## Слайд 8. Итоги и подготовка к RuStore

- Архитектура и SOLID/DI: интерфейсы в domain, реализации в data, комментарии и логирование ключевых сценариев.
- `network_layer`: 11 запросов и 16 тестов; `prof2`: 11/11; `ui_kit`: 12/12.
- Успешные сценарии: Published / Join / Winner и Lose — единый модальный оверлей с blur-фоном, кнопкой действия и закрытием.
- Демо-режим включается автоматически без API: `demo@gametime.app` / `123456`.
- Release-сборка: `flutter build apk --release`; `applicationId = ru.gametime.prof2`, Android 14+ (minSdk 34), iOS 18+, INTERNET и POST_NOTIFICATIONS, иконка GAMETIME.
- RuStore: тип «Игры», категория «Головоломки», приложение бесплатное; иконка прикладывается отдельным файлом `assets/images/onBoard3.png`.
- Внешние репозитории: `ui_kit` и `network_layer` — отдельные git-репозитории, подключённые в приложение через `path`; название библиотечного репозитория может отличаться от названия основного проекта.
- Скриншоты для RuStore снимаются обычным `flutter run`; дизайн-эталоны — `fig/s1.png`–`s8.png`.

![финальный экран](fig/s8.png)
