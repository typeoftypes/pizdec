import 'package:flutter/foundation.dart';

enum VpnConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

class LocationServer {
  final String id;
  final String name;
  final String countryCode;
  final String flagEmoji;
  final int ping;
  final bool isPremium;

  const LocationServer({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.flagEmoji,
    this.ping = 0,
    this.isPremium = false,
  });
}

class VpnState extends ChangeNotifier {
  VpnConnectionStatus status = VpnConnectionStatus.disconnected;
  LocationServer? selectedLocation;
  int bytesReceived = 0;
  int bytesSent = 0;
  Duration sessionDuration = Duration.zero;
  String? accessKey;
  bool locationsLoaded = false;
  String? errorMessage;

  final List<LocationServer> locations = [
    const LocationServer(
      id: 'auto',
      name: 'Автоматически',
      countryCode: 'AUTO',
      flagEmoji: '🌐',
      ping: 0,
    ),
    const LocationServer(
      id: 'nl',
      name: 'Нидерланды',
      countryCode: 'NL',
      flagEmoji: '🇳🇱',
      ping: 28,
    ),
    const LocationServer(
      id: 'de',
      name: 'Германия',
      countryCode: 'DE',
      flagEmoji: '🇩🇪',
      ping: 35,
    ),
    const LocationServer(
      id: 'us',
      name: 'США (Нью-Йорк)',
      countryCode: 'US',
      flagEmoji: '🇺🇸',
      ping: 92,
      isPremium: true,
    ),
    const LocationServer(
      id: 'sg',
      name: 'Сингапур',
      countryCode: 'SG',
      flagEmoji: '🇸🇬',
      ping: 145,
      isPremium: true,
    ),
    const LocationServer(
      id: 'jp',
      name: 'Япония',
      countryCode: 'JP',
      flagEmoji: '🇯🇵',
      ping: 168,
      isPremium: true,
    ),
    const LocationServer(
      id: 'fi',
      name: 'Финляндия',
      countryCode: 'FI',
      flagEmoji: '🇫🇮',
      ping: 42,
    ),
  ];

  VpnState() {
    selectedLocation = locations.first;
    // Simulate key already saved
    accessKey = 'FWL-XXXX-XXXX-XXXX';
  }

  String get statusText {
    switch (status) {
      case VpnConnectionStatus.disconnected:
        return 'VPN выключен';
      case VpnConnectionStatus.connecting:
        return 'Подключение...';
      case VpnConnectionStatus.connected:
        return 'VPN включён';
      case VpnConnectionStatus.disconnecting:
        return 'Отключение...';
      case VpnConnectionStatus.error:
        return 'Ошибка';
    }
  }

  bool get isConnected => status == VpnConnectionStatus.connected;
  bool get isBusy =>
      status == VpnConnectionStatus.connecting ||
      status == VpnConnectionStatus.disconnecting;

  Future<void> toggleConnection() async {
    if (isBusy) return;

    if (isConnected) {
      status = VpnConnectionStatus.disconnecting;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 900));
      status = VpnConnectionStatus.disconnected;
      bytesReceived = 0;
      bytesSent = 0;
      sessionDuration = Duration.zero;
    } else {
      status = VpnConnectionStatus.connecting;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 1800));
      status = VpnConnectionStatus.connected;
      // Simulate traffic growth
      _startTrafficSimulation();
    }
    notifyListeners();
  }

  void _startTrafficSimulation() {
    // Simple mock — in real app use platform channels / WireGuard
  }

  void selectLocation(LocationServer loc) {
    selectedLocation = loc;
    notifyListeners();
  }

  Future<void> refreshLocations() async {
    locationsLoaded = false;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 1200));
    locationsLoaded = true;
    notifyListeners();
  }

  String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes Б';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} КБ';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} МБ';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} ГБ';
  }
}
