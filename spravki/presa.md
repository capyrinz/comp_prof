# Презентация проекта GAMETIME

Текст слайдов для защиты. Дизайн-скрины лежат в `fig/s1.png`–`s8.png`, формат изображений — PNG.

## Слайд 1. Титул

**Заголовок:** GAMETIME — мобильное приложение для планирования и проведения игр

**Подзаголовок:** Онбординг → вход → главные карточки → каталог → игра → статистика

![дизайн титула](fig/s1.png)

**Речь:** «Проект реализует полный пользовательский путь: регистрацию, создание игры, участие в Image и Circle, сохранение результата и просмотр статистики. Интерфейс собран на отдельной библиотеке UIKit, сетевой слой вынесен в network_layer».

## Слайд 2. Проблема и решение

- Проблема: игровые сценарии требуют быстрого входа, точного таймера и сохранения результата.
- Решение: единая архитектура DOMAIN / DATA / PRESENTATION + DI.
- Результат: 11 сетевых запросов, 2 игровых сценария, демо-режим без сервера.

![дизайн входа](fig/s2.png)

## Слайд 3. Что реализовано

- Splash с фирменным блоком и `Graphics1.png`, три экрана онбординга с `onBoard1–3.png`, Login и Registration с `login.png`/`createAcc.png`, Landing с четырьмя карточками `card1–4.png` и четырьмя вкладками.
- Schedule Game, Discover Combats (демо-данные), Combat Information.
- Player Information, Statistics с тремя метриками: THIS WEEK EARNINGS / Played Games / Scheduled Games.
- Game Image с пронумерованными плитками, Game Circle, Game End, Success; политика и соглашение доступны в меню.
- Локальные уведомления, сохранение сессии и последнего экрана после перезапуска.
- Все аватары используют `avatarDefault.png`; розовая обводка только у Scott Brown.

![карта экранов](fig/s3.png)

## Слайд 4. Архитектура и схема классов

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

**Речь:** «Presentation зависит только от интерфейсов domain. В демо-режиме без `API_BASE_URL` используется `DemoAuthRepository`, в прод-режиме — `ApiAuthRepository` поверх `INetworkApi`. `DependencyScope` собирает граф зависимостей до запуска UI, а `network_layer` покрывает 11 запросов и тестируется отдельно».

## Слайд 5. Производительность и кэширование

- Все PNG-иллюстрации лежат в `assets/images` и объявлены каталогом в `pubspec.yaml`.
- `AppImage` использует встроенный кэш Flutter и `cacheWidth`, поэтому большие PNG не декодируются в полном размере.
- Шрифт Poppins подключён в `ui_kit`; веса 400–800 совпадают с макетом, дубли шрифтов не создаются.
- Аватар ограничен 640 px и quality 85, сохраняется через `path_provider`; при повторном открытии восстанавливается из файла.
- Пазл Image собран из пронумерованных плиток; `GameImageSelection` детерминированно задаёт seed, чтобы стартовое положение было одинаковым у всех игроков.
- Таймер вынесен в `GameTimer` с `ValueNotifier`; сворачивание приложения во время боя фиксируется как поражение.

![дизайн игры](fig/s4.png)

## Слайд 6. Используемые библиотеки

| Библиотека | Назначение | Источник |
|---|---|---|
| `ui_kit` | тема, Poppins, кнопки, поля, карточки, StoryBook | git `sprint-1` |
| `network_layer` | 11 запросов, DTO, логгер, обработка ошибок | git `sprint-2` |
| `shared_preferences` | сессия, последний экран, онбординг, путь аватара | pub.dev |
| `path_provider` | постоянная директория для сохранённого аватара | pub.dev |
| `flutter_local_notifications` + `timezone` | напоминание о игре | pub.dev |
| `image_picker` + `image` | выбор и уменьшение аватара | pub.dev |

Аналитика не отправляет сетевые события: `NoopAnalyticsService` пишет только в лог.

## Слайд 7. Итоги и подготовка к RuStore

- Архитектура и SOLID/DI: интерфейсы в domain, реализации в data, комментарии и логирование ключевых сценариев.
- `network_layer`: 11 запросов и 16 тестов; `prof2`: 10 тестов; `ui_kit`: 10 тестов.
- Демо-режим включается автоматически без API: `demo@gametime.app` / `123456`.
- Release-сборка: `flutter build apk --release`; `applicationId = ru.gametime.prof2`, Android 14+ (minSdk 34), iOS 18+, INTERNET и POST_NOTIFICATIONS, иконка GAMETIME.
- Скриншоты для RuStore снимаются обычным `flutter run`; дизайн-эталоны — `fig/s1.png`–`s8.png`.

![финальный экран](fig/s8.png)
