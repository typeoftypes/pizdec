# FWL VPN — Luxury Client

Премиальный VPN-клиент с ультра-роскошным золотым дизайном (львы, короны, Porsche, Mercedes, яхта, бриллианты).

**Платформы:** Android + iOS (Flutter)

## Скриншот дизайна

Дизайн полностью вдохновлён предоставленным макетом:
- Тёмный фон с золотыми орнаментами
- Логотип FWL с короной и львами
- Кнопка «Подключиться» в золотой рамке
- Блок локаций
- Статистика трафика
- Ключ доступа
- Нижняя навигация (Главная / Журнал / Настройки)

## Быстрый старт

### Требования
- Flutter 3.16+ (рекомендуется 3.24+)
- Android Studio / Xcode
- Для реальной VPN-функциональности: WireGuard или OpenVPN библиотеки

### Установка

```bash
git clone <этот-репозиторий>
cd fwl_vpn
flutter pub get
flutter run
```

### Сборка

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

## Структура проекта

```
lib/
├── main.dart
├── models/
│   └── vpn_state.dart          # Состояние VPN + mock-логика
├── screens/
│   └── home_screen.dart        # Главный экран
├── theme/
│   └── app_theme.dart          # Золотая тема + декорации
└── widgets/
    ├── gold_button.dart
    ├── luxury_header.dart
    ├── location_selector.dart
    ├── traffic_stats.dart
    └── bottom_nav.dart
```

## Что уже есть

- Полный UI в стиле скриншота
- Анимация кнопки подключения
- Выбор локаций (mock)
- Статистика трафика (mock)
- Состояние VPN (подключён / отключён / в процессе)
- Provider для управления состоянием
- Готовая тема с градиентами и свечением

## Что нужно добавить для продакшена

1. **Реальный VPN-движок**
   - WireGuard (рекомендуется): `wireguard_flutter` или platform channels
   - Или OpenVPN

2. **Серверная часть**
   - Генерация конфигураций
   - Список серверов с реальным пингом
   - Авторизация по ключу

3. **Платформенные разрешения**
   - Android: `BIND_VPN_SERVICE`, foreground service
   - iOS: Network Extension + entitlements

4. **Ассеты**
   - Заменить placeholder-иконки львов на кастомные PNG/SVG
   - Добавить изображения Porsche, Mercedes, яхты как декоративные элементы
   - Кастомный шрифт (если нужно)

5. **Дополнительные экраны**
   - Журнал подключений
   - Настройки (протокол, kill-switch, split-tunneling)
   - Экран ввода ключа доступа

## Важно

Это **UI + архитектурный каркас**.  
Реальная VPN-функциональность требует:

- Серверов
- Лицензий на SDK (если коммерческие)
- Прохождения модерации Google Play / App Store (VPN-приложения проходят дополнительную проверку)

## Лицензия

MIT (для кода UI).  
Дизайн и брендинг FWL — по вашему усмотрению.

---

Сделано с ❤️ в стиле luxury.
