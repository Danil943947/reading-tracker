# Reading Tracker v1.0.0 — как открыть и проверить

Это **исходный проект**, подготовленный из нашего Week 2. Это ещё не подписанный APK и не опубликованный GitHub Release.

## Шаг 1. Открой проект

Распакуй ZIP. В VS Code выбери **File → Open Folder** и укажи `reading_tracker_v1.0.0` (папка, где лежит `pubspec.yaml`).

## Шаг 2. Запусти проверки

Открой Terminal в VS Code и по очереди выполни:

```bash
flutter doctor -v
flutter pub get
dart format lib test
flutter analyze
flutter test
bash tool/check_layers.sh
```

Если одна из команд выдала ошибку — пришли мне её **полный текст** или скриншот. Не публикуй релиз с красными тестами.

## Шаг 3. Запусти приложение без интернета

```bash
flutter run --dart-define-from-file=env/prod.json
```

Логин: `reader@example.com`; пароль: `password123`.

Проверь поиск, открытие книги, добавление в My Library, редактирование прогресса, удаление, статистику, смену темы, фото, перезапуск приложения.

## Шаг 4. Настоящие API

Для проверки Open Library + MockAPI читай `docs/mockapi_setup.md`. Создай файл `env/real.json` из `env/real.example.json`, вставь **свой настоящий HTTPS-адрес** MockAPI и запусти:

```bash
flutter run --dart-define-from-file=env/real.json
```

## Шаг 5. APK

Инструкция: `docs/release_steps_mac.md`. Настройка подписи не требует передавать кому-либо пароли и `.jks`.

Всю документацию для преподавателя оставляем на английском. Файлы `README.md`, `TEAM.md`, `PROPOSAL.md` и `CHANGELOG.md` входят в архив.
