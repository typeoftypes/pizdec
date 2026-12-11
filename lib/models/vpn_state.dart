import 'package:flutter/foundation.dart';
import '../services/xray_service.dart';
import 'xray_config.dart';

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
  final XrayOutbound? outbound; // real Xray outbound if available

  const LocationServer({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.flagEmoji,
    this.ping = 0,
    this.isPremium = false,
    this.outbound,
  });
}

class VpnState extends ChangeNotifier {
  final XrayService _xray = XrayService();

  VpnConnectionStatus status = VpnConnectionStatus.disconnected;
  LocationServer? selectedLocation;
  int bytesReceived = 0;
  int bytesSent = 0;
  Duration sessionDuration = Duration.zero;
  String? accessKey;
  bool locationsLoaded = false;
  String? errorMessage;
  bool xrayReady = false;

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
    accessKey = 'FWL-XXXX-XXXX-XXXX';
    _initXray();
  }

  Future<void> _initXray() async {
    xrayReady = await _xray.initialize();
    _xray.statusStream.listen((s) {
      switch (s) {
        case XrayStatus.running:
          status = VpnConnectionStatus.connected;
          break;
        case XrayStatus.stopped:
          status = VpnConnectionStatus.disconnected;
          break;
        case XrayStatus.error:
          status = VpnConnectionStatus.error;
          break;
        default:
          break;
      }
      notifyListeners();
    });
    notifyListeners();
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
      await _xray.stop();
      status = VpnConnectionStatus.disconnected;
      bytesReceived = 0;
      bytesSent = 0;
      sessionDuration = Duration.zero;
    } else {
      status = VpnConnectionStatus.connecting;
      notifyListeners();

      // Build config — in real app take from selectedLocation.outbound
      // or parse access key / subscription
      final outbound = selectedLocation?.outbound ??
          const XrayOutbound(
            protocol: 'vless',
            address: 'example.com',
            port: 443,
            uuid: '00000000-0000-0000-0000-000000000000',
            security: 'reality',
            network: 'tcp',
            sni: 'example.com',
            fingerprint: 'chrome',
          );

      final config = XrayConfig(outbounds: [outbound]);
      final ok = await _xray.start(config);

      if (ok) {
        status = VpnConnectionStatus.connected;
        _simulateTraffic();
      } else {
        status = VpnConnectionStatus.error;
        errorMessage = 'Не удалось запустить Xray';
      }
    }
    notifyListeners();
  }

  void _simulateTraffic() {
    // Mock traffic counters while "connected"
    Future.doWhile(() async {
      if (status != VpnConnectionStatus.connected) return false;
      await Future.delayed(const Duration(seconds: 2));
      if (status != VpnConnectionStatus.connected) return false;
      bytesReceived += 50 * 1024 + (DateTime.now().millisecond % 40) * 1024;
      bytesSent += 12 * 1024 + (DateTime.now().millisecond % 10) * 1024;
      notifyListeners();
      return true;
    });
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

  /// Import share link (vless://, trojan:// ...)
  Future<bool> importShareLink(String link) async {
    final outbound = XrayOutbound.fromShareLink(link);
    if (outbound == null) return false;

    // In production: save to secure storage and add to locations
    accessKey = link.length > 40 ? '${link.substring(0, 37)}...' : link;
    notifyListeners();
    return true;
  }

  String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes Б';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} КБ';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} МБ';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} ГБ';
  }

  @override
  void dispose() {
    _xray.dispose();
    super.dispose();
  }
}
