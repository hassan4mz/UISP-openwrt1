import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/main.dart';
import '../lib/models.dart';
import '../lib/api.dart';
import '../lib/discovery.dart';
import '../lib/ui.dart';

class FakeOpenwrtApi implements OpenwrtApi {
  @override
  Future<DeviceInfo?> getInfo(Uri base) async => null;

  @override
  Future<SetupResult> configureWifi(Uri base, WifiConfig config) async {
    return const SetupResult(success: true, message: 'OK');
  }

  @override
  Future<SetupResult> configureAdmin(Uri base, AdminConfig config) async {
    return const SetupResult(success: true, message: 'OK');
  }

  @override
  Future<SetupResult> apply(Uri base) async {
    return const SetupResult(success: true, message: 'OK');
  }
}

class FakeDiscoveryServiceEmpty implements DiscoveryService {
  final OpenwrtApi _api = FakeOpenwrtApi();

  FakeDiscoveryServiceEmpty() : super(api: _api);

  @override
  Future<List<DeviceInfo>> discover() async => [];

  @override
  Future<DeviceInfo?> probeSingleIp(String ip) async => null;
}

void main() {
  testWidgets('app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenSetupApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Home screen shows AppBar title OpenSetup', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenSetupApp());
    expect(find.text('OpenSetup'), findsOneWidget);
  });

  testWidgets('empty state shows No devices found when fake discovery returns empty list',
      (WidgetTester tester) async {
    final fakeApi = FakeOpenwrtApi();
    final fakeDiscovery = FakeDiscoveryServiceEmpty();

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(api: fakeApi, discoveryService: fakeDiscovery),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No devices found'), findsOneWidget);
  });

  testWidgets('add device screen can be opened', (WidgetTester tester) async {
    final fakeApi = FakeOpenwrtApi();
    final fakeDiscovery = FakeDiscoveryServiceEmpty();

    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(api: fakeApi, discoveryService: fakeDiscovery),
      ),
    );

    await tester.pumpAndSettle();

    final addButton = find.byIcon(Icons.add);
    expect(addButton, findsOneWidget);

    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.text('Add Device'), findsOneWidget);
  });

  testWidgets('invalid IP shows validation message', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AddDeviceScreen(),
      ),
    );

    final ipField = find.byType(TextFormField).first;
    await tester.enterText(ipField, 'invalid-ip');
    await tester.pump();

    final saveButton = find.text('Save');
    await tester.tap(saveButton);
    await tester.pump();

    expect(find.text('Invalid IPv4 format'), findsOneWidget);
  });
}
