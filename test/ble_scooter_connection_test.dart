import 'dart:async';

import 'package:flutter_blue_plus_platform_interface/flutter_blue_plus_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ninebot_companion/connection/ble/ble_scooter_connection.dart';
import 'package:ninebot_companion/models/scooter_models.dart';

base class FakeFlutterBluePlusPlatform extends FlutterBluePlusPlatform {
  final scanResponses = StreamController<BmScanResponse>.broadcast();
  final connectionResponses =
      StreamController<BmConnectionStateResponse>.broadcast();
  int startScanCalls = 0;
  int stopScanCalls = 0;
  int connectCalls = 0;
  int disconnectCalls = 0;
  Object? connectError;
  bool emitDisconnectOnDisconnect = true;

  @override
  Stream<BmScanResponse> get onScanResponse => scanResponses.stream;

  @override
  Stream<BmConnectionStateResponse> get onConnectionStateChanged =>
      connectionResponses.stream;

  @override
  Future<bool> startScan(BmScanSettings request) async {
    startScanCalls++;
    return true;
  }

  @override
  Future<bool> stopScan(BmStopScanRequest request) async {
    stopScanCalls++;
    return true;
  }

  @override
  Future<bool> connect(BmConnectRequest request) async {
    connectCalls++;
    final error = connectError;
    if (error != null) {
      scheduleMicrotask(() {
        connectionResponses.add(BmConnectionStateResponse(
          remoteId: request.remoteId,
          connectionState: BmConnectionStateEnum.disconnected,
          disconnectReasonCode: null,
          disconnectReasonString: null,
        ));
      });
      throw error;
    }
    return true;
  }

  @override
  Future<bool> disconnect(BmDisconnectRequest request) async {
    disconnectCalls++;
    if (emitDisconnectOnDisconnect) {
      scheduleMicrotask(() {
        connectionResponses.add(BmConnectionStateResponse(
          remoteId: request.remoteId,
          connectionState: BmConnectionStateEnum.disconnected,
          disconnectReasonCode: null,
          disconnectReasonString: null,
        ));
      });
    }
    return true;
  }

  Future<void> close() async {
    await scanResponses.close();
    await connectionResponses.close();
  }
}

BmScanAdvertisement advertisement({
  required String id,
  String? platformName,
  int rssi = -50,
}) {
  return BmScanAdvertisement(
    remoteId: DeviceIdentifier(id),
    platformName: platformName,
    advName: null,
    connectable: true,
    txPowerLevel: null,
    appearance: null,
    manufacturerData: const {},
    serviceData: const {},
    serviceUuids: const [],
    rssi: rssi,
  );
}

BmScanResponse scanResponse(List<BmScanAdvertisement> advertisements) {
  return BmScanResponse(
    advertisements: advertisements,
    success: true,
    errorCode: 0,
    errorString: '',
  );
}

BmConnectionStateResponse connectionState(
  String id,
  BmConnectionStateEnum state,
) {
  return BmConnectionStateResponse(
    remoteId: DeviceIdentifier(id),
    connectionState: state,
    disconnectReasonCode: null,
    disconnectReasonString: null,
  );
}

void main() {
  late FakeFlutterBluePlusPlatform fake;

  setUp(() {
    fake = FakeFlutterBluePlusPlatform();
    FlutterBluePlusPlatform.instance = fake;
  });

  tearDown(() async {
    await fake.close();
  });

  test('scan maps current advertisements and stops the platform scan',
      () async {
    final connection = BleScooterConnection();
    final statuses = <ConnectionStatus>[];
    final statusSubscription = connection.status.listen(statuses.add);
    final scan = connection.scan();
    await Future<void>.delayed(Duration.zero);
    fake.scanResponses.add(scanResponse([
      advertisement(id: 'scan-a', platformName: 'Ninebot', rssi: -40),
      advertisement(id: 'scan-b', platformName: '', rssi: -60),
      advertisement(id: 'scan-a', platformName: 'Ninebot Updated', rssi: -35),
    ]));
    await Future<void>.delayed(const Duration(seconds: 6));
    final devices = await scan;

    expect(devices, hasLength(2));
    expect(devices.firstWhere((d) => d.id == 'scan-a').name, 'Ninebot Updated');
    expect(devices.firstWhere((d) => d.id == 'scan-a').rssi, -35);
    expect(
        devices.firstWhere((d) => d.id == 'scan-b').name, 'Unknown BLE device');
    expect(fake.startScanCalls, 1);
    expect(fake.stopScanCalls, greaterThanOrEqualTo(1));
    expect(
        statuses, [ConnectionStatus.scanning, ConnectionStatus.disconnected]);

    await statusSubscription.cancel();
    await connection.dispose();
  });

  test('connect waits for a connected response and ignores initial disconnect',
      () async {
    final connection = BleScooterConnection();
    const requested = ScooterDevice(
      id: 'connect-a',
      name: 'Ninebot',
      rssi: -45,
    );
    final statuses = <ConnectionStatus>[];
    final statusSubscription = connection.status.listen(statuses.add);
    final connecting = connection.connect(requested);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    fake.connectionResponses
        .add(connectionState(requested.id, BmConnectionStateEnum.connected));
    await connecting;
    await Future<void>.delayed(Duration.zero);

    expect(fake.connectCalls, 1);
    expect(connection.device, requested);
    expect(statuses, [ConnectionStatus.connecting, ConnectionStatus.connected]);

    await statusSubscription.cancel();
    await connection.dispose();
  });

  test('a disconnected connection response fails the attempt', () async {
    final connection = BleScooterConnection();
    const requested = ScooterDevice(
      id: 'connect-b',
      name: 'Ninebot',
      rssi: -45,
    );
    final statuses = <ConnectionStatus>[];
    final statusSubscription = connection.status.listen(statuses.add);
    final connecting = connection.connect(requested);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    fake.connectionResponses
        .add(connectionState(requested.id, BmConnectionStateEnum.disconnected));

    await expectLater(connecting, throwsA(isA<Exception>()));
    await Future<void>.delayed(Duration.zero);
    expect(connection.device, isNull);
    expect(statuses, [ConnectionStatus.connecting, ConnectionStatus.error]);

    await statusSubscription.cancel();
    await connection.dispose();
  });

  test('native connect failure cleans up and reports an error', () async {
    final connection = BleScooterConnection();
    const requested = ScooterDevice(
      id: 'connect-failure',
      name: 'Ninebot',
      rssi: -45,
    );
    final statuses = <ConnectionStatus>[];
    final statusSubscription = connection.status.listen(statuses.add);
    final failure = StateError('connect failed');
    fake.connectError = failure;

    await expectLater(connection.connect(requested), throwsA(same(failure)));
    await Future<void>.delayed(Duration.zero);
    expect(connection.device, isNull);
    expect(statuses, [ConnectionStatus.connecting, ConnectionStatus.error]);
    expect(fake.connectCalls, 1);

    await statusSubscription.cancel();
    await connection.dispose();
  });

  test('remote disconnect clears a connected device', () async {
    final connection = BleScooterConnection();
    const requested = ScooterDevice(
      id: 'connect-remote-disconnect',
      name: 'Ninebot',
      rssi: -45,
    );
    final statuses = <ConnectionStatus>[];
    final statusSubscription = connection.status.listen(statuses.add);
    final connecting = connection.connect(requested);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    fake.connectionResponses
        .add(connectionState(requested.id, BmConnectionStateEnum.connected));
    await connecting;
    fake.connectionResponses
        .add(connectionState(requested.id, BmConnectionStateEnum.disconnected));
    await Future<void>.delayed(Duration.zero);

    expect(connection.device, isNull);
    expect(statuses, [
      ConnectionStatus.connecting,
      ConnectionStatus.connected,
      ConnectionStatus.disconnected,
    ]);

    await statusSubscription.cancel();
    await connection.dispose();
  });

  test('disconnect invalidates a pending connection and dispose is idempotent',
      () async {
    final connection = BleScooterConnection();
    const requested = ScooterDevice(
      id: 'connect-c',
      name: 'Ninebot',
      rssi: -45,
    );
    final pending = connection.connect(requested);
    await Future<void>.delayed(Duration.zero);
    await connection.disconnect();
    await pending;
    expect(connection.device, isNull);
    expect(fake.disconnectCalls, greaterThanOrEqualTo(1));

    await connection.dispose();
    await connection.dispose();
    expect(await connection.scan(), isEmpty);
  });

  test('dispose stops an in-flight scan without a later stream write',
      () async {
    final connection = BleScooterConnection();
    final scan = connection.scan();
    await Future<void>.delayed(Duration.zero);
    await connection.dispose();
    expect(await scan, isEmpty);
    expect(fake.stopScanCalls, greaterThanOrEqualTo(1));
  });

  test('unsupported register operations remain disabled', () async {
    final connection = BleScooterConnection();
    expect(connection.readBattery(), throwsA(isA<UnsupportedError>()));
    expect(connection.readSettings(), throwsA(isA<UnsupportedError>()));
    expect(connection.writeSettings(const ScooterSettings()),
        throwsA(isA<UnsupportedError>()));
    expect(connection.readErrors(), throwsA(isA<UnsupportedError>()));
    await connection.dispose();
  });
}
