/// Xray / V2Ray configuration models
/// Supports VLESS, VMess, Trojan, Shadowsocks common fields

class XrayOutbound {
  final String protocol; // vless, vmess, trojan, shadowsocks
  final String address;
  final int port;
  final String? uuid;
  final String? password;
  final String? method; // for ss
  final String? flow; // xtls-rprx-vision etc
  final String? network; // tcp, ws, grpc, h2
  final String? security; // none, tls, reality
  final String? sni;
  final String? fingerprint;
  final String? publicKey; // reality
  final String? shortId; // reality
  final String? path; // ws path
  final String? host;
  final bool? allowInsecure;

  const XrayOutbound({
    required this.protocol,
    required this.address,
    required this.port,
    this.uuid,
    this.password,
    this.method,
    this.flow,
    this.network = 'tcp',
    this.security = 'none',
    this.sni,
    this.fingerprint,
    this.publicKey,
    this.shortId,
    this.path,
    this.host,
    this.allowInsecure,
  });

  Map<String, dynamic> toJson() {
    return {
      'protocol': protocol,
      'settings': _buildSettings(),
      'streamSettings': _buildStreamSettings(),
      'tag': 'proxy',
    };
  }

  Map<String, dynamic> _buildSettings() {
    switch (protocol.toLowerCase()) {
      case 'vless':
        return {
          'vnext': [
            {
              'address': address,
              'port': port,
              'users': [
                {
                  'id': uuid,
                  'encryption': 'none',
                  if (flow != null) 'flow': flow,
                }
              ]
            }
          ]
        };
      case 'vmess':
        return {
          'vnext': [
            {
              'address': address,
              'port': port,
              'users': [
                {
                  'id': uuid,
                  'alterId': 0,
                  'security': 'auto',
                }
              ]
            }
          ]
        };
      case 'trojan':
        return {
          'servers': [
            {
              'address': address,
              'port': port,
              'password': password,
            }
          ]
        };
      case 'shadowsocks':
        return {
          'servers': [
            {
              'address': address,
              'port': port,
              'method': method ?? 'aes-256-gcm',
              'password': password,
            }
          ]
        };
      default:
        return {};
    }
  }

  Map<String, dynamic> _buildStreamSettings() {
    final stream = <String, dynamic>{
      'network': network ?? 'tcp',
      'security': security ?? 'none',
    };

    if (security == 'tls' || security == 'reality') {
      stream['tlsSettings'] = {
        if (sni != null) 'serverName': sni,
        if (fingerprint != null) 'fingerprint': fingerprint,
        if (allowInsecure != null) 'allowInsecure': allowInsecure,
      };
    }

    if (security == 'reality') {
      stream['realitySettings'] = {
        if (sni != null) 'serverName': sni,
        if (fingerprint != null) 'fingerprint': fingerprint,
        if (publicKey != null) 'publicKey': publicKey,
        if (shortId != null) 'shortId': shortId,
      };
      stream.remove('tlsSettings');
    }

    if (network == 'ws') {
      stream['wsSettings'] = {
        if (path != null) 'path': path,
        if (host != null) 'headers': {'Host': host},
      };
    }

    if (network == 'grpc') {
      stream['grpcSettings'] = {
        if (path != null) 'serviceName': path,
      };
    }

    return stream;
  }

  /// Parse common share links (vless://, vmess://, trojan://, ss://)
  static XrayOutbound? fromShareLink(String link) {
    try {
      final uri = Uri.parse(link.trim());
      final scheme = uri.scheme.toLowerCase();

      if (scheme == 'vless') {
        final uuid = uri.userInfo;
        final host = uri.host;
        final port = uri.port;
        final params = uri.queryParameters;
        return XrayOutbound(
          protocol: 'vless',
          address: host,
          port: port,
          uuid: uuid,
          flow: params['flow'],
          network: params['type'] ?? 'tcp',
          security: params['security'] ?? 'none',
          sni: params['sni'] ?? params['host'],
          fingerprint: params['fp'],
          publicKey: params['pbk'],
          shortId: params['sid'],
          path: params['path'],
          host: params['host'],
        );
      }

      if (scheme == 'trojan') {
        final password = uri.userInfo;
        final host = uri.host;
        final port = uri.port;
        final params = uri.queryParameters;
        return XrayOutbound(
          protocol: 'trojan',
          address: host,
          port: port,
          password: password,
          network: params['type'] ?? 'tcp',
          security: params['security'] ?? 'tls',
          sni: params['sni'],
          path: params['path'],
        );
      }
    } catch (_) {}
    return null;
  }
}

class XrayConfig {
  final List<XrayOutbound> outbounds;
  final bool enableDns;
  final List<String> dnsServers;
  final bool sniffing;

  const XrayConfig({
    required this.outbounds,
    this.enableDns = true,
    this.dnsServers = const ['1.1.1.1', '8.8.8.8'],
    this.sniffing = true,
  });

  Map<String, dynamic> toFullConfig({
    int socksPort = 10808,
    int httpPort = 10809,
  }) {
    return {
      'log': {'loglevel': 'warning'},
      'inbounds': [
        {
          'tag': 'socks',
          'port': socksPort,
          'listen': '127.0.0.1',
          'protocol': 'socks',
          'settings': {'udp': true},
          'sniffing': {
            'enabled': sniffing,
            'destOverride': ['http', 'tls', 'quic'],
          },
        },
        {
          'tag': 'http',
          'port': httpPort,
          'listen': '127.0.0.1',
          'protocol': 'http',
          'sniffing': {
            'enabled': sniffing,
            'destOverride': ['http', 'tls', 'quic'],
          },
        },
      ],
      'outbounds': [
        ...outbounds.map((o) => o.toJson()),
        {
          'protocol': 'freedom',
          'tag': 'direct',
        },
        {
          'protocol': 'blackhole',
          'tag': 'block',
        },
      ],
      'dns': {
        'servers': dnsServers,
      },
      'routing': {
        'domainStrategy': 'AsIs',
        'rules': [
          {
            'type': 'field',
            'outboundTag': 'direct',
            'ip': ['geoip:private'],
          },
        ],
      },
    };
  }
}
