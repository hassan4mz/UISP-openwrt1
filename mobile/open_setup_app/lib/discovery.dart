import 'dart:async';

import 'api.dart';
import 'models.dart';
import 'utils.dart';

class DiscoveryService {
  final OpenwrtApi _api;
  final List<String> _manualIps;

  static const List<String> _defaultProbeIps = [
    '192.168.99.1',
    '192.168.1.1',
    '192.168.0.1',
  ];

  DiscoveryService({
    required OpenwrtApi api,
    List<String>? manualIps,
  })  : _api = api,
        _manualIps = manualIps ?? [];

  Future<List<DeviceInfo>> discover() async {
    final ipsToProbe = {..._defaultProbeIps, ..._manualIps};
    final results = <DeviceInfo>[];
    final seenMacs = <String>{};
    final seenUrls = <String>{};

    for (final ip in ipsToProbe) {
      if (!isPrivateIpv4(ip)) continue;

      final baseUrl = buildBaseUrl(ip);
      final uri = Uri.parse(baseUrl);

      try {
        final info = await _api.getInfo(uri);
        if (info != null) {
          // Deduplicate by MAC
          if (seenMacs.contains(info.mac)) continue;
          seenMacs.add(info.mac);

          // Deduplicate by URL
          if (seenUrls.contains(info.url)) continue;
          seenUrls.add(info.url);

          results.add(info);
        }
      } catch (e) {
        // Ignore errors during discovery
      }
    }

    return results;
  }

  Future<DeviceInfo?> probeSingleIp(String ip) async {
    if (!isPrivateIpv4(ip)) return null;

    final baseUrl = buildBaseUrl(ip);
    final uri = Uri.parse(baseUrl);

    try {
      return await _api.getInfo(uri);
    } catch (e) {
      return null;
    }
  }
}
