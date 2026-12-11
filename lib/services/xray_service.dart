import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/xray_config.dart';

/// Platform channel interface for Xray-core
/// 
/// Android: expects a native module that embeds libxray / xray-core (Go mobile or JNI)
/// iOS: Network Extension + Packet Tunnel Provider that runs xray-core
/// 
/// Recommended native libraries:
/// - Android: https://github.com/2dust/AndroidLibXrayLite  or  v2rayNG core
/// - iOS: similar PacketTunnel with xray binary / framework
class XrayService {
  static const MethodChannel _channel = MethodChannel('com.fwl.vpn/xray');
  static const EventChannel _eventChannel = EventChannel('com.fwl.vpn/xray_events');

  StreamSubscription? _eventSub;
  final _statusController = StreamController<XrayStatus>.broadcast();

  Stream<XrayStatus> get statusStream => _statusController.stream;

  XrayStatus _currentStatus = XrayStatus.stopped;
  XrayStatus get currentStatus => _currentStatus;

  int _bytesReceived = 0;
  int _bytesSent = 0;
  int get bytesReceived => _bytesReceived;
  int get bytesSent => _bytesSent;

  Future<bool> initialize() async {
    try {
      final result = await _channel.invokeMethod<bool>('initialize');
      _listenEvents();
      return result ?? false;
    } on PlatformException catch (e) {
      print('Xray init error: ${e.message}');
      return false;
    } on MissingPluginException {
      // Running on pure Flutter without native side yet
      print('Xray native plugin not implemented — using mock mode');
      return true;
    }
  }

  Future<bool> start(XrayConfig config, {int socksPort = 10808}) async {
    try {
      final fullConfig = config.toFullConfig(socksPort: socksPort);
      final result = await _channel.invokeMethod<bool>('start', {
        'config': jsonEncode(fullConfig),
      });
      if (result == true) {
        _currentStatus = XrayStatus.running;
        _statusController.add(_currentStatus);
      }
      return result ?? false;
    } on MissingPluginException {
      // Mock success for UI development
      await Future.delayed(const Duration(milliseconds: 1200));
      _currentStatus = XrayStatus.running;
      _statusController.add(_currentStatus);
      return true;
    } on PlatformException catch (e) {
      print('Xray start error: ${e.message}');
      _currentStatus = XrayStatus.error;
      _statusController.add(_currentStatus);
      return false;
    }
  }

  Future<bool> stop() async {
    try {
      final result = await _channel.invokeMethod<bool>('stop');
      _currentStatus = XrayStatus.stopped;
      _bytesReceived = 0;
      _bytesSent = 0;
      _statusController.add(_currentStatus);
      return result ?? false;
    } on MissingPluginException {
      await Future.delayed(const Duration(milliseconds: 600));
      _currentStatus = XrayStatus.stopped;
      _bytesReceived = 0;
      _bytesSent = 0;
      _statusController.add(_currentStatus);
      return true;
    } on PlatformException catch (e) {
      print('Xray stop error: ${e.message}');
      return false;
    }
  }

  Future<String?> measureDelay(XrayOutbound outbound) async {
    try {
      return await _channel.invokeMethod<String>('measureDelay', {
        'outbound': jsonEncode(outbound.toJson()),
      });
    } on MissingPluginException {
      // Mock ping
      return '${30 + (outbound.address.hashCode % 80)}';
    } catch (_) {
      return null;
    }
  }

  void _listenEvents() {
    _eventSub?.cancel();
    try {
      _eventSub = _eventChannel.receiveBroadcastStream().listen((event) {
        if (event is Map) {
          final type = event['type'];
          if (type == 'status') {
            final s = event['status'] as String?;
            if (s == 'running') _currentStatus = XrayStatus.running;
            if (s == 'stopped') _currentStatus = XrayStatus.stopped;
            if (s == 'error') _currentStatus = XrayStatus.error;
            _statusController.add(_currentStatus);
          }
          if (type == 'stats') {
            _bytesReceived = event['downlink'] as int? ?? _bytesReceived;
            _bytesSent = event['uplink'] as int? ?? _bytesSent;
          }
        }
      });
    } catch (_) {
      // Event channel not available in mock
    }
  }

  void dispose() {
    _eventSub?.cancel();
    _statusController.close();
  }
}

enum XrayStatus {
  stopped,
  starting,
  running,
  stopping,
  error,
}
