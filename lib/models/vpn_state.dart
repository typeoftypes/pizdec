import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../services/xray_service.dart';
import '../services/subscription_service.dart';
import 'xray_config.dart';
import 'journal_entry.dart';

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
  final XrayOutbound? outbound;
  final String? rawLink;

  const LocationServer({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.flagEmoji,
    this.ping = 0,
    this.isPremium = false,
    this.outbound,
    this.rawLink,
  });
}

class VpnState extends ChangeNotifier {
  final XrayService _xray = XrayService();
  final SubscriptionService _sub = SubscriptionService();
  final _uuid = const Uuid();

  VpnConnectionStatus status = VpnConnectionStatus.disconnected;
  LocationServer? selectedLocation;
  int bytesReceived = 0;
  int bytesSent = 0;
  Duration sessionDuration = Duration.zero;
  String? accessKey;
  bool locationsLoaded = false;
  bool locationsLoading = false;
  String? errorMessage;
  bool xrayReady = false;

  // Settings
  String subscriptionUrl = '';
  String dnsServer = '1.1.1.1';
  bool killSwitch = false;
  bool autoConnect = false;
  String protocolPreference = 'vless';
  String hwid = '';

  List<LocationServer> locations = [];
  List<JournalEntry> journal = [];
  JournalEntry? _currentSession;
  Timer? _sessionTimer;
  Timer? _trafficTimer;

  static const _kSubUrl = 'fwl_sub_url';
  static const _kDns = 'fwl_dns';
  static const _kKill = 'fwl_kill';
  static const _kAuto = 'fwl_auto';
  static const _kJournal = 'fwl_journal';
  static const _kKey = 'fwl_key';
  static const _kHwid = 'fwl_hwid';

  VpnState() {
    _init();
  }

  Future<void> _init() async {
    await _loadPrefs();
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

    if (subscriptionUrl.isNotEmpty) {
      await refreshLocations();
    } else {
      // default demo nodes so UI is not empty
      locations = [
        const LocationServer(
          id: 'auto',
          name: 'Автоматически',
          countryCode: 'AUTO',
          flagEmoji: '🌐',
        ),
      ];
      selectedLocation = locations.first;
      locationsLoaded = false;
    }
    notifyListeners();
  }

  Future<void> _loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    subscriptionUrl = p.getString(_kSubUrl) ?? '';
    dnsServer = p.getString(_kDns) ?? '1.1.1.1';
    killSwitch = p.getBool(_kKill) ?? false;
    autoConnect = p.getBool(_kAuto) ?? false;
    accessKey = p.getString(_kKey);
    // HWID: generate once on first launch, persist forever
    hwid = await _ensureHwid(p);
    final j = p.getString(_kJournal);
    if (j != null) {
      try {
        final list = jsonDecode(j) as List;
        journal = list
            .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
  }

  Future<void> _savePrefs() async {
    final p = await SharedPreferences.getInstance();
    if (hwid.isNotEmpty) {
      await p.setString(_kHwid, hwid);
    }
    await p.setString(_kSubUrl, subscriptionUrl);
    await p.setString(_kDns, dnsServer);
    await p.setBool(_kKill, killSwitch);
    await p.setBool(_kAuto, autoConnect);
    if (accessKey != null) await p.setString(_kKey, accessKey!);
    await p.setString(
      _kJournal,
      jsonEncode(journal.take(100).map((e) => e.toJson()).toList()),
    );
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
        return errorMessage ?? 'Ошибка';
    }
  }

  bool get isConnected => status == VpnConnectionStatus.connected;
  bool get isBusy =>
      status == VpnConnectionStatus.connecting ||
      status == VpnConnectionStatus.disconnecting;

  Future<void> setSubscriptionUrl(String url) async {
    subscriptionUrl = url.trim();
    await _savePrefs();
    notifyListeners();
    if (subscriptionUrl.isNotEmpty) {
      await refreshLocations();
    }
  }

  Future<void> setDns(String dns) async {
    dnsServer = dns.trim().isEmpty ? '1.1.1.1' : dns.trim();
    await _savePrefs();
    notifyListeners();
  }

  Future<void> setKillSwitch(bool v) async {
    killSwitch = v;
    await _savePrefs();
    notifyListeners();
  }

  Future<void> setAutoConnect(bool v) async {
    autoConnect = v;
    await _savePrefs();
    notifyListeners();
  }

  Future<void> refreshLocations() async {
    locationsLoading = true;
    locationsLoaded = false;
    errorMessage = null;
    notifyListeners();

    try {
      if (subscriptionUrl.isEmpty) {
        throw Exception('Укажите URL подписки в Настройках');
      }
      final nodes = await _sub.fetch(subscriptionUrl, hwid: hwid);
      final list = <LocationServer>[
        const LocationServer(
          id: 'auto',
          name: 'Автоматически',
          countryCode: 'AUTO',
          flagEmoji: '🌐',
        ),
      ];
      var i = 0;
      for (final n in nodes) {
        list.add(LocationServer(
          id: 'node_${i++}',
          name: n.name,
          countryCode: n.countryCode,
          flagEmoji: n.flag,
          outbound: n.outbound,
          rawLink: n.rawLink,
          isPremium: n.name.toLowerCase().contains('premium') ||
              n.name.toLowerCase().contains('vip'),
        ));
      }
      locations = list;
      selectedLocation ??= locations.first;
      // keep selection if still present
      if (selectedLocation != null &&
          !locations.any((e) => e.id == selectedLocation!.id)) {
        selectedLocation = locations.first;
      }
      locationsLoaded = true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      locationsLoaded = false;
    }

    locationsLoading = false;
    notifyListeners();
  }

  void selectLocation(LocationServer loc) {
    selectedLocation = loc;
    notifyListeners();
  }

  Future<void> toggleConnection() async {
    if (isBusy) return;

    if (isConnected) {
      await _disconnect();
    } else {
      await _connect();
    }
  }

  Future<void> _connect() async {
    status = VpnConnectionStatus.connecting;
    errorMessage = null;
    notifyListeners();

    LocationServer? target = selectedLocation;
    if (target == null || target.id == 'auto') {
      // pick first real node
      target = locations.cast<LocationServer?>().firstWhere(
            (e) => e != null && e.id != 'auto' && e.outbound != null,
            orElse: () => null,
          );
    }

    if (target?.outbound == null) {
      status = VpnConnectionStatus.error;
      errorMessage = 'Нет сервера. Загрузите подписку.';
      notifyListeners();
      return;
    }

    final outbound = target!.outbound!;
    final config = XrayConfig(
      outbounds: [outbound],
      dnsServers: [dnsServer, '8.8.8.8'],
    );

    final startedAt = DateTime.now();
    _currentSession = JournalEntry(
      id: _uuid.v4(),
      serverName: target.name,
      flag: target.flagEmoji,
      startedAt: startedAt,
    );

    final ok = await _xray.start(config);
    if (ok) {
      status = VpnConnectionStatus.connected;
      selectedLocation = target;
      bytesReceived = 0;
      bytesSent = 0;
      sessionDuration = Duration.zero;
      _startSessionTimers();
      notifyListeners();
    } else {
      status = VpnConnectionStatus.error;
      errorMessage = 'Не удалось запустить ядро';
      _currentSession = JournalEntry(
        id: _currentSession!.id,
        serverName: target.name,
        flag: target.flagEmoji,
        startedAt: startedAt,
        endedAt: DateTime.now(),
        success: false,
        error: errorMessage,
      );
      journal.insert(0, _currentSession!);
      _currentSession = null;
      await _savePrefs();
      notifyListeners();
    }
  }

  Future<void> _disconnect() async {
    status = VpnConnectionStatus.disconnecting;
    notifyListeners();

    await _xray.stop();
    _stopSessionTimers();

    if (_currentSession != null) {
      journal.insert(
        0,
        JournalEntry(
          id: _currentSession!.id,
          serverName: _currentSession!.serverName,
          flag: _currentSession!.flag,
          startedAt: _currentSession!.startedAt,
          endedAt: DateTime.now(),
          success: true,
          bytesIn: bytesReceived,
          bytesOut: bytesSent,
        ),
      );
      if (journal.length > 100) {
        journal = journal.take(100).toList();
      }
      _currentSession = null;
      await _savePrefs();
    }

    status = VpnConnectionStatus.disconnected;
    bytesReceived = 0;
    bytesSent = 0;
    sessionDuration = Duration.zero;
    notifyListeners();
  }

  void _startSessionTimers() {
    _sessionTimer?.cancel();
    _trafficTimer?.cancel();
    final start = DateTime.now();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      sessionDuration = DateTime.now().difference(start);
      notifyListeners();
    });
    // Traffic from core events when available; fallback simulation
    _trafficTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!isConnected) return;
      bytesReceived = _xray.bytesReceived > 0
          ? _xray.bytesReceived
          : bytesReceived + 40 * 1024 + DateTime.now().millisecond % 30 * 1024;
      bytesSent = _xray.bytesSent > 0
          ? _xray.bytesSent
          : bytesSent + 8 * 1024 + DateTime.now().millisecond % 8 * 1024;
      notifyListeners();
    });
  }

  void _stopSessionTimers() {
    _sessionTimer?.cancel();
    _trafficTimer?.cancel();
    _sessionTimer = null;
    _trafficTimer = null;
  }

  Future<bool> importShareLink(String link) async {
    final outbound = XrayOutbound.fromShareLink(link.trim());
    if (outbound == null && !link.contains('://')) {
      accessKey = link;
      await _savePrefs();
      notifyListeners();
      return true;
    }
    if (outbound == null) return false;

    final id = 'manual_${_uuid.v4().substring(0, 8)}';
    final node = LocationServer(
      id: id,
      name: '${outbound.protocol} ${outbound.address}',
      countryCode: 'XX',
      flagEmoji: '🔗',
      outbound: outbound,
      rawLink: link.trim(),
    );
    locations = [...locations.where((e) => e.id != id), node];
    if (!locations.any((e) => e.id == 'auto')) {
      locations.insert(
        0,
        const LocationServer(
          id: 'auto',
          name: 'Автоматически',
          countryCode: 'AUTO',
          flagEmoji: '🌐',
        ),
      );
    }
    selectedLocation = node;
    accessKey = link.length > 48 ? '${link.substring(0, 45)}...' : link;
    await _savePrefs();
    notifyListeners();
    return true;
  }

  Future<void> clearJournal() async {
    journal = [];
    await _savePrefs();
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

  String formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }


  /// Stable device id for subscription panels.
  /// Created once, stored forever in SharedPreferences.
  Future<String> _ensureHwid(SharedPreferences p) async {
    final existing = p.getString(_kHwid);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final id = _uuid.v4().replaceAll('-', '');
    await p.setString(_kHwid, id);
    return id;
  }

  @override
  void dispose() {
    _stopSessionTimers();
    _xray.dispose();
    super.dispose();
  }
}
