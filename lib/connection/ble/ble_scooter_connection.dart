import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../models/scooter_models.dart';
import '../scooter_connection.dart';

/// BLE transport boundary. Protocol writes remain unavailable until the
/// service UUID, checksum and NinebotCrypto session are validated per model.
class BleScooterConnection implements ScooterConnection {
  final _telemetryController = StreamController<Telemetry>.broadcast();
  final _statusController = StreamController<ConnectionStatus>.broadcast();
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  BluetoothDevice? _bleDevice;
  ScooterDevice? _device;
  int _connectionGeneration = 0;
  int _scanGeneration = 0;
  bool _disposed = false;

  @override
  Stream<Telemetry> get telemetry => _telemetryController.stream;
  @override
  Stream<ConnectionStatus> get status => _statusController.stream;
  @override
  ScooterDevice? get device => _device;

  @override
  Future<List<ScooterDevice>> scan() async {
    if (_disposed) return const [];
    final generation = ++_scanGeneration;
    if (!_statusController.isClosed) {
      _statusController.add(ConnectionStatus.scanning);
    }
    final found = <String, ScooterDevice>{};
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {
      // A replacement scan can invalidate an already stopped scan.
    }
    await _scanSubscription?.cancel();
    if (_disposed || generation != _scanGeneration) return const [];
    Object? scanError;
    StackTrace? scanErrorStack;
    late final StreamSubscription<List<ScanResult>> subscription;
    subscription = FlutterBluePlus.onScanResults.listen(
      (results) {
        if (_disposed || generation != _scanGeneration) return;
        for (final result in results) {
          final name = result.device.platformName.isEmpty
              ? 'Unknown BLE device'
              : result.device.platformName;
          found[result.device.remoteId.str] = ScooterDevice(
              id: result.device.remoteId.str, name: name, rssi: result.rssi);
        }
      },
      onError: (Object error, StackTrace stack) {
        scanError = error;
        scanErrorStack = stack;
      },
    );
    _scanSubscription = subscription;
    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 6));
      await Future<void>.delayed(const Duration(seconds: 6));
      if (scanError != null) {
        Error.throwWithStackTrace(scanError!, scanErrorStack!);
      }
    } finally {
      if (generation == _scanGeneration) {
        try {
          await FlutterBluePlus.stopScan();
        } finally {
          await subscription.cancel();
          if (identical(_scanSubscription, subscription)) {
            _scanSubscription = null;
          }
        }
        if (!_disposed) {
          _statusController.add(_device == null
              ? ConnectionStatus.disconnected
              : ConnectionStatus.connected);
        }
      } else {
        await subscription.cancel();
        if (identical(_scanSubscription, subscription)) {
          _scanSubscription = null;
        }
      }
    }
    if (_disposed || generation != _scanGeneration) return const [];
    return found.values.toList(growable: false);
  }

  @override
  Future<void> connect(ScooterDevice device) async {
    if (_disposed) return;
    final generation = ++_connectionGeneration;
    final previousDevice = _bleDevice;
    _bleDevice = null;
    _device = null;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    if (previousDevice != null) {
      try {
        await previousDevice.disconnect(queue: false);
      } catch (_) {
        if (_disposed || generation != _connectionGeneration) return;
      }
    }
    if (_disposed || generation != _connectionGeneration) return;
    if (!_statusController.isClosed) {
      _statusController.add(ConnectionStatus.connecting);
    }
    final candidate = BluetoothDevice.fromId(device.id);
    _bleDevice = candidate;
    var connectionAttemptComplete = false;
    var firstState = true;
    late final StreamSubscription<BluetoothConnectionState> subscription;
    subscription = candidate.connectionState.listen((state) {
      if (_disposed || generation != _connectionGeneration) return;
      if (firstState) {
        firstState = false;
        if (state == BluetoothConnectionState.disconnected) return;
      }
      if (state == BluetoothConnectionState.disconnected &&
          connectionAttemptComplete) {
        _device = null;
        if (!_statusController.isClosed) {
          _statusController.add(ConnectionStatus.disconnected);
        }
      }
    });
    _connectionSubscription = subscription;
    try {
      await candidate.connect(timeout: const Duration(seconds: 10));
      connectionAttemptComplete = true;
      if (_disposed || generation != _connectionGeneration) {
        await subscription.cancel();
        if (identical(_connectionSubscription, subscription)) {
          _connectionSubscription = null;
        }
        try {
          await candidate.disconnect();
        } catch (_) {
          // The operation was superseded; state cleanup has already happened.
        }
        return;
      }
      _device = device;
      if (!_statusController.isClosed) {
        _statusController.add(ConnectionStatus.connected);
      }
    } catch (_) {
      connectionAttemptComplete = true;
      await subscription.cancel();
      if (identical(_connectionSubscription, subscription)) {
        _connectionSubscription = null;
      }
      if (_disposed || generation != _connectionGeneration) return;
      if (identical(_bleDevice, candidate)) {
        _bleDevice = null;
      }
      _device = null;
      if (!_statusController.isClosed) {
        _statusController.add(ConnectionStatus.error);
      }
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    if (_disposed) return;
    ++_connectionGeneration;
    ++_scanGeneration;
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {
      // The scan may already have completed or been stopped by the package.
    }
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    final device = _bleDevice;
    _bleDevice = null;
    _device = null;
    await device?.disconnect(queue: false);
    if (!_disposed && !_statusController.isClosed) {
      _statusController.add(ConnectionStatus.disconnected);
    }
  }

  @override
  Future<BatteryInfo> readBattery() => Future.error(UnsupportedError(
      'Ninebot register transport is not validated for this device'));

  @override
  Future<ScooterSettings> readSettings() => Future.error(
      UnsupportedError('Settings reads require a validated model profile'));

  @override
  Future<void> writeSettings(ScooterSettings settings) =>
      Future.error(UnsupportedError(
          'Writes are disabled until checksum, handshake and safe ranges are validated'));

  @override
  Future<List<ScooterError>> readErrors() => Future.error(
      UnsupportedError('Error registers are not documented in ninebot.json'));

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    ++_connectionGeneration;
    ++_scanGeneration;
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {
      // Cleanup continues so streams always close.
    }
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    final device = _bleDevice;
    _bleDevice = null;
    _device = null;
    try {
      await device?.disconnect(queue: false);
    } finally {
      if (!_statusController.isClosed) {
        _statusController.add(ConnectionStatus.disconnected);
      }
      await _telemetryController.close();
      await _statusController.close();
    }
  }
}
