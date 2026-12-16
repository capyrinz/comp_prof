# Анализ и реализация конкурсного задания

Дата: 06-12-2026
Проект: `C:\prof2`
Источники: `04-Конкурсное-задание-5(1).docx`, `05-Критерии-оценки(1).xlsx`, `assets/tz.md`, `fig/s1.png`–`s8.png`.

## 1. База реализации

- Кодовая база: `HEAD` `06772a0` (Merge sprint-3-6 into main) с последующей интеграцией новых PNG-ассетов и шрифта Poppins.
- Визуальные описания экранов взяты из `assets/tz.md`; явные требования задания имеют приоритет над TZ (чат — только вкладка-заглушка, 5 вкладок, без Яндекс Метрики).
- Зависимости: `network_layer` и `ui_kit` подключены через `path`, `image_picker`, `path_provider`, `shared_preferences`, `flutter_local_notifications`, `timezone`, `image`.
- `ui_kit` использует шрифт Poppins (веса 400, 500, 600, 700, 800); размеры и начертания не менялись.
- Внешние репозитории: `ui_kit` — `https://github.com/capyrinz/ui_kit.git`, `network_layer` — `https://github.com/capyrinz/network_layer.git`; названия библиотечных репозиториев могут отличаться от названия основного проекта. В критериях требования к их именам нет.
- Иконки нижнего бара и бокового меню берутся из `assets/icons/` (PNG Figma), с fallback на Material icons через `AppIcon`/`errorBuilder`.

## 2. Архитектура

- `domain/` — контракты `SessionRepository`, `AuthRepository`, `AnalyticsService`, `GameNotificationService`, валидатор email, сущности и `ImageLimits`.
- `data/` — реализации на `SharedPreferences`, `INetworkApi`, тестовый `DemoAuthRepository`, no-op аналитика и локальные уведомления.
- `presentation/` — `DependencyScope`, имена маршрутов, `LastScreenObserver`, экраны и виджеты UIKit.
- Presentation зависит от доменных абстракций и использует `AppLogger` из `network_layer` только для логирования; сетевые вызовы и DTO остаются в `network_layer`. Это известный риск по критерию «слой PRESENTATION не содержит других слоёв».
- `AppMetrica` и `appmetrica_plugin` удалены; `NoopAnalyticsService` не делает сетевых событий.

## 3. Выполнение критериев

### А. Архитектура
- SOLID/DI: интерфейсы в domain, реализации в data, внедрение через `DependencyScope`.
- DRY: общий валидатор email, маршруты, таймер, константы изображений и endpoint-ы.
- Настройки через `--dart-define=API_BASE_URL=...` и `--dart-define=NOTIFICATION_TIMEZONE=...`.
- Публичные классы и события логируются уровнями DEBUG/INFO/ERROR.

### Б. Верстка и сценарии
- Экраны по `tz.md`: Splash, онбординг 1–3, Create Account/Login, Landing, Side Menu, Schedule Game, Discover Combats, Combat Information, Player Information, Statistics, Game Image, Game Circle. Успех/победа/поражение показаны модальным оверлеем поверх текущего экрана.
- Landing: 4 карточки (Schedule, Statistics, Discover Combats, Message Players) и 5 вкладок (Statistics, Discover, Schedule, Chat, Profile); центральная Schedule открывает Schedule Game.
- `MainShell` хранит Drawer и нижнюю панель: меню открывается поверх бара, контент вкладок имеет нижний отступ под панель и safe area. Арка и поднятый круг зафиксированы над Schedule и остаются там при выборе любой вкладки; выбранная подпись становится жирнее.
- Чат реализован только как вкладка-заглушка без переписки; карточка Message Players показывает уведомление о будущем функционале.
- Login/Registration: валидация, соц-иконки, `Forgot Password?`, ссылки на Privacy Policy и User Agreement. Без `API_BASE_URL` работает тестовый вход `demo@gametime.app` / `123456`.
- Registration после успеха ведёт в Login; Login сохраняет вход и последний экран.
- Иллюстрации подключены через `AppImage` (`Graphics1`, `onBoard1–3`, `createAcc`, `login`, `card1–4`), аватары — через `AppAvatar` с `avatarDefault.png`; розовая обводка только у Scott Brown.

### В. Сеть
- `ApiAuthRepository` работает через `INetworkApi`; `ApiClient` логирует и классифицирует ошибки.
- `network_layer` содержит 11 запросов, `getUserProfile("123")`, DTO и заменяемый `LogSink`.

### Г. Хранение
- `SharedPreferencesSessionRepository` хранит вход, онбординг, последний экран и путь аватара.
- `LastScreenObserver` сохраняет маршрут; logout чистит сессию, но не онбординг.
- Аватар пережимается до 640 px и quality 85, затем сохраняется в директорию документов через `path_provider`.

### Д. Разрешения
- Камера/галерея объявлены в Android/iOS конфигурации; отказ показывается сообщением.
- Для уведомлений на Android 13+ запрашивается `POST_NOTIFICATIONS`, отказ логируется и не блокирует приложение.
- В release-манифест добавлен `INTERNET` для сетевого слоя.

### Е. Тесты
- `C:\network_layer`: 16/16 контрактных тестов.
- `C:\prof2`: 11/11 тестов (авторизация, валидатор email, выбор ассета, splash/онбординг, success-оверлей).

### Ж. Презентация
- APK, презентация и скриншоты из `fig/`; метрика не используется по требованию пользователя.
- Слайды презентации названы по формулировкам критериев; архитектура и схема классов вынесены на отдельные слайды.
- RuStore: тип «Игры», категория «Головоломки», приложение бесплатное; иконка прикладывается отдельным файлом `assets/images/onBoard3.png`.
- Диаграмма активности: `Splash → Onboarding → Registration → Login → Landing → Discover → Combat Information → Game Image → Success Overlay`.
- API: без `API_BASE_URL` включается демо-режим, при наличии адреса — `ApiAuthRepository` поверх `INetworkApi`; продакшн-сборка не требует ручного запуска через терминал, адрес зашивается на этапе сборки/CI. Подробнее: `spravki/environment.md`, раздел «API и режимы запуска».

## 4. Производительность

- `AppImage` использует встроенный кэш Flutter и `cacheWidth`, чтобы не декодировать PNG в полном размере.
- Пазл Image — 9 пронумерованных плиток 1–8 и пустая ячейка: нет повторного декодирования картинки и нет `PuzzlePainter`.
- Seed перемешивания детерминированный через `GameImageSelection.forGame(gameId)`.
- Таймер на `ValueNotifier`, поэтому пазл не перестраивается каждую секунду.
- Сворачивание приложения во время боя фиксируется как поражение.
- Аватар декодируется один раз при выборе, ограничен по размеру и восстанавливается из локального файла.

## 5. Проверки

```bash
flutter pub get
flutter analyze
flutter build apk --release
cd C:\network_layer && flutter test
```

- `flutter analyze` — `No issues found!`.
- `C:\network_layer`: `16/16`.
- `C:\prof2`: `flutter test` — 11/11.
- APK: `build\app\outputs\flutter-apk\app-release.apk`.

## 6. Соседние репозитории

- `C:\ui_kit`: шрифт Poppins, нижняя панель по умолчанию имеет 5 равных пунктов (Statistics, Discover, Schedule, Chat, Profile); купол и активный круг зафиксированы над центральной вкладкой Schedule и не перетекают за выбранной вкладкой, выбранная подпись становится жирнее, подписи видимы, учитывается safe area.
- `C:\network_layer`: контрактные тесты и сетевой слой без изменений по метрике.
- `fig/s1.png`–`s8.png` оставлены как эталоны; новые экспорты дизайна не добавлялись.

## 7. Ревью соответствия

Исправлено по результатам проверки трёх репозиториев:

- Регистрация больше не сохраняет вход до реального логина; `Create Account` на Login ведёт в Registration через `pushReplacement`.
- Email ограничен нижним регистром, цифрами и зоной `.ru/.app` и т.п. по критерию.
- Splash восстанавливает landing, statistics, discover, schedule и profile.
- E-mail и профиль не пишутся в логи/события.
- Успех/победа/поражение показываются через `SuccessOverlay` (`BackdropFilter` + blur): Published, Join, Winner, Lose; сдача в Image и Circle ведёт в Lose-оверлей.
- Токены UIKit приведены к Figma: primary `#FF3B64`, white `#F7F7F7`, black `#2D2C2C`, inputStroke `#E6E6E6`, cardStroke `#F2F2F2`, description `#8787A1`.
- `ApiClient` ограничивает по таймауту и отправку, и чтение тела ответа; документация сети исправлена.

Осталось до полного соответствия (требует отдельного объёма работ):

- Экраны Publish/Discover/Combat Information/Statistics/Profile используют визуальные данные; доменные репозитории игр/статистики и вызовы 11 сетевых запросов из UI ещё не подключены.
- При появлении реального API регистрация, вход и активная сессия потребуют серверной базы данных. Отдельная БД не входит в критерии клиентского приложения: клиент уже работает через абстракции `AuthRepository`/`INetworkApi`, а без `API_BASE_URL` включён демо-режим.
- `saveGameResult` не вызывается из игровых экранов: результат не попадает в статистику сервера.
- Privacy Policy/User Agreement доступны в `.txt` и `.pdf`; экран показывает текст, PDF лежит в `assets/docs/`.
- StoryBook в `C:\ui_kit\example` — одна страница-витрина, а не Widgetbook с отдельными story и controls; в витрине показаны все компоненты, состояния, Select/BottomSheet и BottomBar. По критериям отдельный Widgetbook не требуется, важны наличие в StoryBook и логирование/комментарии.
- Часть мелких элементов `tz.md` (TO-поле, многострочное описание, 4 аватара, вкладки Image/Clips) остаётся упрощённой.
- Ветки/PR, презентация и карточки RuStore создаются во внешних системах и в репозитории не хранятся.
- Интеграция PNG-иллюстраций и шрифта Poppins выполнена; гайд `IMAGE_REPLACEMENT_GUIDE.md` описывает текущее соответствие экранов и ассетов.
- Идентификаторы приложения: `applicationId = ru.gametime.prof2`, отображаемое имя `GAMETIME`, иконка берётся из `mipmap/launcher_icon`.
