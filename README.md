# prof2

Конкурсное Flutter-приложение: онбординг, вход, каталог игр, профиль и два игровых сценария.

## Запуск

```bash
flutter pub get
```

Для запуска с API передать адрес напрямую:

```bash
flutter run --dart-define=API_BASE_URL=https://example.com/api
```

Без `API_BASE_URL` включается тестовый вход: `demo@gametime.app` / `123456`.

## Настройка окружения

Пошаговая инструкция для чистого компьютера: Flutter, Android Studio, эмулятор,
API и частые проблемы — в `spravki/environment.md`. Там же указано, куда
вставлять адрес API и как добавлять новые репозитории.

Яндекс Метрика не используется; события аналитики пишутся только в лог через
`NoopAnalyticsService` и не создают сетевых запросов.

## Ассеты и типографика

- Иллюстрации экранов лежат в `assets/images/` и подключаются через `AppImage`
  с ограничением `cacheWidth`.
- Аватары используют `assets/images/avatarDefault.png`; розовая обводка
  показывается только у Scott Brown.
- Текст приложения набран шрифтом Poppins из `assets/fonts/` и `../ui_kit` (веса 400–800).
- Иконки Figma лежат в `assets/icons/`: розовые для меню, белые для нижней панели.

## Проверки

```bash
dart format lib
flutter analyze
flutter test
flutter build apk --release
cd C:\network_layer && flutter test
cd C:\ui_kit && flutter test
```

APK: `build/app/outputs/flutter-apk/app-release.apk`.

## Документация

- `spravki/environment.md` — настройка Flutter/Android/эмулятора и подключение API.
- `spravki/PROJECT_ANALYSIS.md` — архитектура, критерии, команды, презентационные слайды.
- `spravki/schedule.md` — kanban, веса критериев и порядок файлов по спринтам.
- `spravki/presa.md` — текст слайдов, схема классов и производительность.
- `spravki/fig/s1.png` … `s8.png` — Figma-макеты спринтов.
