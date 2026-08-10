import 'dart:convert';

class DeviceInfo {
  final String hostname;
  final String mac;
  final String model;
  final String openwrtVersion;
  final bool setupMode;
  final String url;

  const DeviceInfo({
    required this.hostname,
    required this.mac,
    required this.model,
    required this.openwrtVersion,
    required this.setupMode,
    required this.url,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json, String baseUrl) {
    return DeviceInfo(
      hostname: json['hostname'] as String? ?? '',
      mac: json['mac'] as String? ?? '',
      model: json['model'] as String? ?? '',
      openwrtVersion: json['openwrt_version'] as String? ?? '',
      setupMode: json['setup_mode'] as bool? ?? false,
      url: baseUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hostname': hostname,
      'mac': mac,
      'model': model,
      'openwrt_version': openwrtVersion,
      'setup_mode': setupMode,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeviceInfo &&
        other.mac == mac &&
        other.url == url;
  }

  @override
  int get hashCode => Object.hash(mac, url);
}

class WifiConfig {
  final String ssid;
  final String password;
  final bool hidden;
  final String country;

  const WifiConfig({
    required this.ssid,
    required this.password,
    required this.hidden,
    required this.country,
  });

  factory WifiConfig.fromJson(Map<String, dynamic> json) {
    return WifiConfig(
      ssid: json['ssid'] as String? ?? '',
      password: json['password'] as String? ?? '',
      hidden: json['hidden'] as bool? ?? false,
      country: json['country'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ssid': ssid,
      'password': password,
      'hidden': hidden,
      'country': country,
    };
  }

  bool get isValid => ssid.isNotEmpty && password.length >= 8 && country.isNotEmpty;
}

class AdminConfig {
  final String hostname;
  final String adminPassword;

  const AdminConfig({
    required this.hostname,
    required this.adminPassword,
  });

  factory AdminConfig.fromJson(Map<String, dynamic> json) {
    return AdminConfig(
      hostname: json['hostname'] as String? ?? '',
      adminPassword: json['admin_password'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hostname': hostname,
      'admin_password': adminPassword,
    };
  }

  bool get isValid => hostname.isNotEmpty && adminPassword.length >= 8;
}

class SetupResult {
  final bool success;
  final String message;

  const SetupResult({
    required this.success,
    required this.message,
  });

  factory SetupResult.fromJson(Map<String, dynamic> json) {
    return SetupResult(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
    };
  }
}
