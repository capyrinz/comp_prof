# prof2

Конкурсное Flutter-приложение: онбординг, вход, каталог игр, профиль и два игровых сценария.

## Запуск

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=<адрес> --dart-define=APPMETRICA_API_KEY=<ключ>
```

`APPMETRICA_API_KEY` необязателен: без него используется `NoopAnalyticsService`.

## Проверки

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

APK: `build/app/outputs/flutter-apk/app-release.apk`.

## Документация

- `PROJECT_ANALYSIS.md` — архитектура, критерии, команды, презентационные слайды.
- `schedule.md` — kanban, веса критериев и порядок файлов по спринтам.
- `fig/s1.png` … `fig/s8.png` — Figma-макеты спринтов.
