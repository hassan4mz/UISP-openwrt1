import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'models.dart';
import 'utils.dart';

abstract class OpenwrtApi {
  Future<DeviceInfo?> getInfo(Uri base);
  Future<SetupResult> configureWifi(Uri base, WifiConfig config);
  Future<SetupResult> configureAdmin(Uri base, AdminConfig config);
  Future<SetupResult> apply(Uri base);
}

class HttpOpenwrtApi implements OpenwrtApi {
  static const Duration _timeout = Duration(seconds: 3);

  @override
  Future<DeviceInfo?> getInfo(Uri base) async {
    try {
      final client = HttpClient();
      final request =
          await client.getUrl(base.resolve('/api/v1/info')).timeout(_timeout);
      final response = await request.close().timeout(_timeout);

      if (response.statusCode != 200) {
        client.close();
        return null;
      }

      final body = await response.transform(utf8.decoder).join();
      client.close();

      final json = jsonDecode(body) as Map<String, dynamic>;
      return DeviceInfo.fromJson(json, base.toString());
    } catch (e) {
      return null;
    }
  }

  @override
  Future<SetupResult> configureWifi(Uri base, WifiConfig config) async {
    try {
      final client = HttpClient();
      final request =
          await client.postUrl(base.resolve('/api/v1/wifi')).timeout(_timeout);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.write(jsonEncode(config.toJson()));

      final response = await request.close().timeout(_timeout);
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode != 200) {
        return const SetupResult(success: false, message: 'Failed to configure WiFi');
      }

      final json = jsonDecode(body) as Map<String, dynamic>;
      return SetupResult.fromJson(json);
    } catch (e) {
      return const SetupResult(success: false, message: 'Network error');
    }
  }

  @override
  Future<SetupResult> configureAdmin(Uri base, AdminConfig config) async {
    try {
      final client = HttpClient();
      final request =
          await client.postUrl(base.resolve('/api/v1/admin')).timeout(_timeout);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.write(jsonEncode(config.toJson()));

      final response = await request.close().timeout(_timeout);
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode != 200) {
        return const SetupResult(success: false, message: 'Failed to configure admin');
      }

      final json = jsonDecode(body) as Map<String, dynamic>;
      return SetupResult.fromJson(json);
    } catch (e) {
      return const SetupResult(success: false, message: 'Network error');
    }
  }

  @override
  Future<SetupResult> apply(Uri base) async {
    try {
      final client = HttpClient();
      final request =
          await client.postUrl(base.resolve('/api/v1/apply')).timeout(_timeout);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.write('{}');

      final response = await request.close().timeout(_timeout);
      final body = await response.transform(utf8.decoder).join();
      client.close();

      if (response.statusCode != 200) {
        return const SetupResult(success: false, message: 'Failed to apply settings');
      }

      final json = jsonDecode(body) as Map<String, dynamic>;
      return SetupResult.fromJson(json);
    } catch (e) {
      return const SetupResult(success: false, message: 'Network error');
    }
  }
}
