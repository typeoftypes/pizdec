# FWL VPN — Luxury Client + Xray

Премиальный VPN-клиент с ультра-роскошным золотым дизайном.  
Встроенная поддержка **Xray-core** (VLESS / VMess / Trojan / Shadowsocks + Reality).
####
**Платформы:** Android + iOS (Flutter)

---

## Возможности

- Полный UI в стиле скриншота (золото, львы, короны, премиум-атмосфера)
- Xray конфигурации (JSON + share-ссылки `vless://`, `trojan://`…)
- Platform channels для нативного Xray
- VpnService (Android) + Network Extension entitlements (iOS)
- GitHub Actions: автоматическая сборка APK / AAB / IPA
- Provider state management
- Mock-режим (работает без нативной части — удобно для UI)

---

## Быстрый старт

```bash
git clone <repo>
cd fwl_vpn
flutter pub get
flutter run
```

---

## Сборка

### Локально

```bash
# Android APK
flutter build apk --release --split-per-abi

# Android App Bundle (для Play Store)
flutter build appbundle --release

# iOS (нужен Mac + Xcode)
flutter build ios --release
flutter build ipa --release   # после настройки signing
```

### GitHub Actions (готовые workflows)

| Workflow              | Что делает                          | Триггер                  |
|-----------------------|-------------------------------------|--------------------------|
| `android.yml`         | APK + AAB, артефакты, релиз по тегу | push / tag / manual      |
| `ios.yml`             | Unsigned IPA + заготовка под signing| push / tag / manual      |
| `ci.yml`              | analyze + test                      | push / PR                |

**Как пользоваться:**

1. Запушь репозиторий на GitHub
2. Actions → выбери workflow → Run workflow
3. Скачай артефакты (APK / AAB / IPA)

Для **подписанного iOS** добавь в Secrets:

- `IOS_P12_BASE64`
- `IOS_P12_PASSWORD`
- `APPSTORE_ISSUER_ID`
- `APPSTORE_KEY_ID`
- `APPSTORE_PRIVATE_KEY`

(закомментированные шаги в `ios.yml` уже готовы)

---

## Структура

```
lib/
├── main.dart
├── models/
│   ├── vpn_state.dart          # UI + Xray состояние
│   └── xray_config.dart        # VLESS/VMess/Trojan/SS + share-link parser
├── services/
│   └── xray_service.dart       # MethodChannel + EventChannel
├── screens/
│   └── home_screen.dart
├── theme/
│   └── app_theme.dart
└── widgets/
    ├── gold_button.dart
    ├── luxury_header.dart
    ├── location_selector.dart
    ├── traffic_stats.dart
    └── bottom_nav.dart

android/
└── app/src/main/
    ├── AndroidManifest.xml     # VPN permissions + service
    ├── kotlin/com/fwl/vpn/
    │   ├── MainActivity.kt     # channels
    │   └── vpn/FwlVpnService.kt
    └── res/xml/network_security_config.xml

ios/
└── Runner/
    ├── Info.plist
    └── Runner.entitlements     # packet-tunnel-provider

assets/configs/
└── sample_vless.json

.github/workflows/
├── android.yml
├── ios.yml
└── ci.yml
```

---

## Интеграция настоящего Xray

### Android
Рекомендуемые проекты:
- AndroidLibXrayLite (github.com/2dust/AndroidLibXrayLite)
- Ядро из v2rayNG / NekoBox

Нужно:
1. Подключить .aar / native lib
2. В FwlVpnService передать TUN fd в Xray
3. Protect sockets (VpnService.protect)

### iOS
1. Создать Network Extension target (Packet Tunnel Provider)
2. Вложить xray-core (или go-mobile framework)
3. Использовать App Group для обмена конфигом
4. В entitlements уже прописан packet-tunnel-provider

**Важно:** App Store очень строго относится к приложениям с Xray/V2Ray.  
Часто требуют, чтобы приложение было «utility» / корпоративным VPN, а не инструментом обхода.  
Модерация может отклонить.

---

## Share-ссылки

`XrayOutbound.fromShareLink(...)` поддерживает базовый парсинг:

- `vless://uuid@host:port?security=reality&...`
- `trojan://password@host:port?sni=...`

Можно расширить под base64 vmess и ss.

---

## Что осталось для продакшена

1. Реальное ядро Xray (нативные библиотеки)
2. Subscription / список серверов с бэкенда
3. Kill-switch, per-app proxy (Android), split tunneling
4. Иконки и изображения (львы, машины, яхта) — сейчас placeholders
5. Подпись iOS + provisioning profiles
6. Политика конфиденциальности + соответствие магазинам

---

## Лицензия

Код UI и каркаса — MIT.  
Xray-core — его собственная лицензия.  
Брендинг FWL — ваш.

---

Сделано в luxury-стиле. Готово к доработке и CI-сборкам.
