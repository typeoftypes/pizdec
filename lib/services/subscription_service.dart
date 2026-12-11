import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/xray_config.dart';

class ParsedNode {
  final String name;
  final String flag;
  final String countryCode;
  final XrayOutbound outbound;
  final String rawLink;

  ParsedNode({
    required this.name,
    required this.flag,
    required this.countryCode,
    required this.outbound,
    required this.rawLink,
  });
}

/// Fetches subscription URL (including short links like dripstore)
/// and parses vless / trojan / ss / vmess lines (plain or base64).
class SubscriptionService {
  static final _flagMap = <String, String>{
    'nl': '🇳🇱', 'netherlands': '🇳🇱', 'amsterdam': '🇳🇱',
    'de': '🇩🇪', 'germany': '🇩🇪', 'frankfurt': '🇩🇪', 'berlin': '🇩🇪',
    'us': '🇺🇸', 'usa': '🇺🇸', 'united states': '🇺🇸', 'new york': '🇺🇸', 'los angeles': '🇺🇸',
    'sg': '🇸🇬', 'singapore': '🇸🇬',
    'jp': '🇯🇵', 'japan': '🇯🇵', 'tokyo': '🇯🇵',
    'fi': '🇫🇮', 'finland': '🇫🇮', 'helsinki': '🇫🇮',
    'gb': '🇬🇧', 'uk': '🇬🇧', 'london': '🇬🇧', 'united kingdom': '🇬🇧',
    'fr': '🇫🇷', 'france': '🇫🇷', 'paris': '🇫🇷',
    'tr': '🇹🇷', 'turkey': '🇹🇷', 'istanbul': '🇹🇷',
    'ru': '🇷🇺', 'russia': '🇷🇺', 'moscow': '🇷🇺',
    'pl': '🇵🇱', 'poland': '🇵🇱', 'warsaw': '🇵🇱',
    'se': '🇸🇪', 'sweden': '🇸🇪', 'stockholm': '🇸🇪',
    'ch': '🇨🇭', 'switzerland': '🇨🇭', 'zurich': '🇨🇭',
    'hk': '🇭🇰', 'hong kong': '🇭🇰',
    'kr': '🇰🇷', 'korea': '🇰🇷', 'seoul': '🇰🇷',
    'ca': '🇨🇦', 'canada': '🇨🇦', 'toronto': '🇨🇦',
    'au': '🇦🇺', 'australia': '🇦🇺', 'sydney': '🇦🇺',
    'it': '🇮🇹', 'italy': '🇮🇹',
    'es': '🇪🇸', 'spain': '🇪🇸',
    'ua': '🇺🇦', 'ukraine': '🇺🇦',
    'kz': '🇰🇿', 'kazakhstan': '🇰🇿',
  };

  /// [hwid] — device id required by many panels (dripstore, etc.)
  Future<List<ParsedNode>> fetch(String url, {String? hwid}) async {
    final uri = Uri.parse(url.trim());
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw Exception('Нужна ссылка http/https');
    }

    final headers = <String, String>{
      'User-Agent': 'FWL-VPN/1.0 (v2rayNG compatible)',
      'Accept': '*/*',
    };
    if (hwid != null && hwid.isNotEmpty) {
      headers['x-hwid'] = hwid;
      headers['hwid'] = hwid;
      headers['X-HWID'] = hwid;
    }

    final resp = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 25));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('HTTP ${resp.statusCode}');
    }

    final body = resp.body.trim();
    if (body.isEmpty) {
      throw Exception('Пустой ответ подписки');
    }

    final text = _maybeDecodeBody(body);
    final lines = text
        .split(RegExp(r'[\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && !e.startsWith('#'))
        .toList();

    final nodes = <ParsedNode>[];
    for (final line in lines) {
      final node = _parseLine(line);
      if (node != null) nodes.add(node);
    }

    if (nodes.isEmpty) {
      // Helpful message for HWID-gated panels
      if (text.contains('HWID') || text.contains('hwid') || text.contains('0.0.0.0')) {
        throw Exception(
            'Подписка требует HWID. Он уже отправляется — проверьте панель или обновите ссылку.');
      }
      throw Exception('В подписке нет распознанных серверов');
    }
    return nodes;
  }

  /// Plain text with links OR base64 / base64url blob.
  String _maybeDecodeBody(String body) {
    final trimmed = body.trim();
    // Already looks like share links
    if (trimmed.contains('://') &&
        (trimmed.contains('vless://') ||
            trimmed.contains('trojan://') ||
            trimmed.contains('ss://') ||
            trimmed.contains('vmess://'))) {
      return trimmed;
    }

    // Try standard + url-safe base64
    for (final variant in [
      trimmed,
      trimmed.replaceAll('-', '+').replaceAll('_', '/'),
    ]) {
      final s = variant.replaceAll(RegExp(r'\s'), '');
      if (s.length < 8) continue;
      final pad = '=' * ((4 - s.length % 4) % 4);
      try {
        final dec = utf8.decode(base64.decode(s + pad), allowMalformed: true);
        if (dec.contains('://') || dec.contains('vmess')) {
          return dec;
        }
      } catch (_) {}
    }
    return trimmed;
  }

  ParsedNode? _parseLine(String line) {
    var link = line.trim();
    if (link.isEmpty) return null;

    String? remark;
    // vless/trojan/ss remark after #
    if (!link.startsWith('vmess://')) {
      final hashIdx = link.indexOf('#');
      if (hashIdx > 0) {
        remark = Uri.decodeComponent(link.substring(hashIdx + 1));
        link = link.substring(0, hashIdx);
      }
    }

    if (link.startsWith('vmess://')) {
      return _parseVmess(line);
    }

    final outbound = XrayOutbound.fromShareLink(link);
    if (outbound == null) return null;

    // Skip obvious placeholder / instruction nodes
    final addr = outbound.address;
    if (addr == '0.0.0.0' || addr == '127.0.0.1') {
      return null;
    }

    final name = (remark != null && remark.isNotEmpty)
        ? remark
        : '${outbound.protocol.toUpperCase()} ${outbound.address}:${outbound.port}';
    final meta = _guessCountry(name, outbound.address);
    return ParsedNode(
      name: name,
      flag: meta.$1,
      countryCode: meta.$2,
      outbound: outbound,
      rawLink: line,
    );
  }

  ParsedNode? _parseVmess(String line) {
    try {
      final b64 = line.substring('vmess://'.length);
      final s = b64.replaceAll('-', '+').replaceAll('_', '/');
      final pad = '=' * ((4 - s.length % 4) % 4);
      final jsonStr = utf8.decode(base64.decode(s + pad));
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      final address = map['add']?.toString() ?? '';
      if (address == '0.0.0.0' || address.isEmpty) return null;

      final outbound = XrayOutbound(
        protocol: 'vmess',
        address: address,
        port: int.tryParse(map['port']?.toString() ?? '') ?? 443,
        uuid: map['id']?.toString(),
        network: map['net']?.toString() ?? 'tcp',
        security: (map['tls']?.toString() == 'tls') ? 'tls' : 'none',
        sni: map['sni']?.toString() ?? map['host']?.toString(),
        path: map['path']?.toString(),
        host: map['host']?.toString(),
      );
      final name = map['ps']?.toString() ?? outbound.address;
      final meta = _guessCountry(name, outbound.address);
      return ParsedNode(
        name: name,
        flag: meta.$1,
        countryCode: meta.$2,
        outbound: outbound,
        rawLink: line,
      );
    } catch (_) {
      return null;
    }
  }

  (String, String) _guessCountry(String name, String host) {
    final lower = '${name.toLowerCase()} ${host.toLowerCase()}';
    for (final e in _flagMap.entries) {
      if (lower.contains(e.key)) {
        final code = e.key.length <= 2
            ? e.key.toUpperCase()
            : e.key.substring(0, 2).toUpperCase();
        return (e.value, code);
      }
    }
    return ('🌐', 'XX');
  }
}
