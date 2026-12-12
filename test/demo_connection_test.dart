import 'package:flutter_test/flutter_test.dart';
import 'package:ninebot_companion/connection/demo/demo_connection.dart';
import 'package:ninebot_companion/models/scooter_models.dart';

void main() {
  test('scan emits a terminal disconnected status when not connected', () async {
    final connection = DemoScooterConnection();
    final statuses = <ConnectionStatus>[];
    final subscription = connection.status.listen(statuses.add);

    await connection.scan();
    await Future<void>.delayed(Duration.zero);

    expect(statuses, [ConnectionStatus.scanning, ConnectionStatus.disconnected]);
    await subscription.cancel();
    await connection.dispose();
  });

  test('a newer scan invalidates an older scan', () async {
    final connection = DemoScooterConnection();
    final statuses = <ConnectionStatus>[];
    final subscription = connection.status.listen(statuses.add);

    final first = connection.scan();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final second = connection.scan();
    expect(await first, isEmpty);
    expect((await second).single.isDemo, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(statuses, [ConnectionStatus.scanning, ConnectionStatus.scanning, ConnectionStatus.disconnected]);

    await subscription.cancel();
    await connection.dispose();
  });

  test('demo connection scans and connects without Bluetooth', () async {
    final connection = DemoScooterConnection();
    final devices = await connection.scan();
    expect(devices.single.isDemo, isTrue);
    await connection.connect(devices.single);
    expect(await connection.readBattery(), isA<BatteryInfo>());
    await connection.disconnect();
    await connection.dispose();
  });

  test('demo emits telemetry after connecting', () async {
    final connection = DemoScooterConnection();
    final devices = await connection.scan();
    await connection.connect(devices.single);
    final telemetry = connection.telemetry.first.timeout(const Duration(seconds: 2));
    expect((await telemetry).batteryPercent, greaterThan(0));
    await connection.dispose();
  });

  test('disconnect cancels a pending connection', () async {
    final connection = DemoScooterConnection();
    final device = (await connection.scan()).single;
    final pendingConnect = connection.connect(device);
    await connection.disconnect();
    await pendingConnect;
    expect(connection.device, isNull);
    await connection.dispose();
  });

  test('dispose during a pending connection is safe and idempotent', () async {
    final connection = DemoScooterConnection();
    final device = (await connection.scan()).single;
    final pendingConnect = connection.connect(device);
    await connection.dispose();
    await pendingConnect;
    await connection.dispose();
    expect(connection.device, isNull);
  });
}
