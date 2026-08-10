import 'package:flutter_test/flutter_test.dart';

import '../lib/models.dart';
import '../lib/utils.dart';
import '../lib/api.dart';
import '../lib/discovery.dart';

class FakeOpenwrtApi implements OpenwrtApi {
  final DeviceInfo? _fakeInfo;
  final SetupResult _fakeWifiResult;
  final SetupResult _fakeAdminResult;
  final SetupResult _fakeApplyResult;

  FakeOpenwrtApi({
    DeviceInfo? fakeInfo,
    SetupResult? fakeWifiResult,
    SetupResult? fakeAdminResult,
    SetupResult? fakeApplyResult,
  })  : _fakeInfo = fakeInfo,
        _fakeWifiResult =
            fakeWifiResult ?? const SetupResult(success: true, message: 'OK'),
        _fakeAdminResult =
            fakeAdminResult ?? const SetupResult(success: true, message: 'OK'),
        _fakeApplyResult =
            fakeApplyResult ?? const SetupResult(success: true, message: 'OK');

  @override
  Future<DeviceInfo?> getInfo(Uri base) async => _fakeInfo;

  @override
  Future<SetupResult> configureWifi(Uri base, WifiConfig config) async =>
      _fakeWifiResult;

  @override
  Future<SetupResult> configureAdmin(Uri base, AdminConfig config) async =>
      _fakeAdminResult;

  @override
  Future<SetupResult> apply(Uri base) async => _fakeApplyResult;
}

void main() {
  group('DeviceInfo.fromJson', () {
    test('parses valid JSON', () {
      final json = {
        'hostname': 'openwrt',
        'mac': 'AABBCC112233',
        'model': 'OpenWrt Device',
        'openwrt_version': '23.05',
        'setup_mode': true,
      };

      final device = DeviceInfo.fromJson(json, 'http://192.168.1.1');

      expect(device.hostname, 'openwrt');
      expect(device.mac, 'AABBCC112233');
      expect(device.model, 'OpenWrt Device');
      expect(device.openwrtVersion, '23.05');
      expect(device.setupMode, true);
      expect(device.url, 'http://192.168.1.1');
    });

    test('handles missing fields safely', () {
      final json = <String, dynamic>{};

      final device = DeviceInfo.fromJson(json, 'http://192.168.1.1');

      expect(device.hostname, '');
      expect(device.mac, '');
      expect(device.model, '');
      expect(device.openwrtVersion, '');
      expect(device.setupMode, false);
    });
  });

  group('WifiConfig', () {
    test('validation rules', () {
      final validConfig = const WifiConfig(
        ssid: 'MyWiFi',
        password: 'password123',
        hidden: false,
        country: 'EG',
      );
      expect(validConfig.isValid, true);

      final invalidSsid = const WifiConfig(
        ssid: '',
        password: 'password123',
        hidden: false,
        country: 'EG',
      );
      expect(invalidSsid.isValid, false);

      final shortPassword = const WifiConfig(
        ssid: 'MyWiFi',
        password: 'short',
        hidden: false,
        country: 'EG',
      );
      expect(shortPassword.isValid, false);

      final emptyCountry = const WifiConfig(
        ssid: 'MyWiFi',
        password: 'password123',
        hidden: false,
        country: '',
      );
      expect(emptyCountry.isValid, false);
    });
  });

  group('isValidIpv4', () {
    test('accepts valid private IPs', () {
      expect(isValidIpv4('192.168.1.1'), true);
      expect(isValidIpv4('192.168.0.1'), true);
      expect(isValidIpv4('192.168.99.1'), true);
      expect(isValidIpv4('10.0.0.1'), true);
      expect(isValidIpv4('10.255.255.255'), true);
      expect(isValidIpv4('172.16.0.1'), true);
      expect(isValidIpv4('172.31.255.255'), true);
    });

    test('rejects invalid IPs', () {
      expect(isValidIpv4(''), false);
      expect(isValidIpv4('invalid'), false);
      expect(isValidIpv4('192.168.1'), false);
      expect(isValidIpv4('192.168.1.1.1'), false);
      expect(isValidIpv4('256.1.1.1'), false);
      expect(isValidIpv4('192.168.1.-1'), false);
      expect(isValidIpv4('192.168.1.01'), false);
      expect(isValidIpv4('abc.def.ghi.jkl'), false);
    });
  });

  group('isPrivateIpv4', () {
    test('rejects public IPs', () {
      expect(isPrivateIpv4('8.8.8.8'), false);
      expect(isPrivateIpv4('1.1.1.1'), false);
      expect(isPrivateIpv4('172.15.0.1'), false);
      expect(isPrivateIpv4('172.32.0.1'), false);
    });

    test('rejects special addresses', () {
      expect(isPrivateIpv4('0.0.0.0'), false);
      expect(isPrivateIpv4('255.255.255.255'), false);
    });

    test('accepts private ranges', () {
      expect(isPrivateIpv4('10.0.0.1'), true);
      expect(isPrivateIpv4('172.16.0.1'), true);
      expect(isPrivateIpv4('172.31.255.255'), true);
      expect(isPrivateIpv4('192.168.0.1'), true);
      expect(isPrivateIpv4('192.168.255.255'), true);
    });
  });

  group('DiscoveryService', () {
    test('returns fake devices from injected fake API', () async {
      final fakeDevice = DeviceInfo(
        hostname: 'test-device',
        mac: 'TESTMAC123',
        model: 'Test Model',
        openwrtVersion: '1.0',
        setupMode: true,
        url: 'http://192.168.1.1',
      );

      final fakeApi = FakeOpenwrtApi(fakeInfo: fakeDevice);
      final discovery = DiscoveryService(api: fakeApi, manualIps: ['192.168.1.1']);

      final devices = await discovery.discover();

      expect(devices.length, 1);
      expect(devices[0].hostname, 'test-device');
      expect(devices[0].mac, 'TESTMAC123');
    });

    test('removes duplicates', () async {
      final fakeDevice = DeviceInfo(
        hostname: 'test-device',
        mac: 'TESTMAC123',
        model: 'Test Model',
        openwrtVersion: '1.0',
        setupMode: true,
        url: 'http://192.168.1.1',
      );

      final fakeApi = FakeOpenwrtApi(fakeInfo: fakeDevice);
      final discovery = DiscoveryService(
        api: fakeApi,
        manualIps: ['192.168.1.1', '192.168.1.1'],
      );

      final devices = await discovery.discover();

      expect(devices.length, 1);
    });

    test('returns empty list when API returns null', () async {
      final fakeApi = FakeOpenwrtApi(fakeInfo: null);
      final discovery = DiscoveryService(api: fakeApi);

      final devices = await discovery.discover();

      expect(devices, isEmpty);
    });
  });
}
