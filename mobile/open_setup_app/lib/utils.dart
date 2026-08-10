bool isValidIpv4(String ip) {
  final parts = ip.split('.');
  if (parts.length != 4) return false;

  for (final part in parts) {
    if (part.isEmpty) return false;
    if (part.length > 1 && part.startsWith('0')) return false;
    final num = int.tryParse(part);
    if (num == null || num < 0 || num > 255) return false;
  }

  return true;
}

bool isPrivateIpv4(String ip) {
  if (!isValidIpv4(ip)) return false;

  final parts = ip.split('.').map((p) => int.parse(p)).toList();

  // Reject 0.0.0.0
  if (parts[0] == 0 && parts[1] == 0 && parts[2] == 0 && parts[3] == 0) {
    return false;
  }

  // Reject 255.255.255.255
  if (parts[0] == 255 && parts[1] == 255 && parts[2] == 255 && parts[3] == 255) {
    return false;
  }

  // 10.0.0.0/8
  if (parts[0] == 10) {
    return true;
  }

  // 172.16.0.0/12 (172.16.0.0 - 172.31.255.255)
  if (parts[0] == 172 && parts[1] >= 16 && parts[1] <= 31) {
    return true;
  }

  // 192.168.0.0/16
  if (parts[0] == 192 && parts[1] == 168) {
    return true;
  }

  return false;
}

String buildBaseUrl(String ip) {
  return 'http://$ip';
}
