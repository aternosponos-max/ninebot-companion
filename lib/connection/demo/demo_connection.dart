import 'dart:async';
import 'dart:math';

import '../../models/scooter_models.dart';
import '../scooter_connection.dart';

class DemoScooterConnection implements ScooterConnection {
  final _telemetryController = StreamController<Telemetry>.broadcast();
  final _statusController = StreamController<ConnectionStatus>.broadcast();
  final _random = Random(7);
  Timer? _timer;
  ScooterDevice? _device;
  ScooterSettings _settings = const ScooterSettings();
  int _connectionGeneration = 0;
  int _scanGeneration = 0;
  bool _disposed = false;
  DateTime? _lastTickAt;
  double _trip = 4.82;
  double _total = 1284.6;
  int _battery = 78;
  double _batteryDrain = 0;
  double _speed = 0;
  double _max = 22.4;
  double _tripAtStart = 4.82;
  DateTime _started = DateTime.now();

  @override Stream<Telemetry> get telemetry => _telemetryController.stream;
  @override Stream<ConnectionStatus> get status => _statusController.stream;
  @override ScooterDevice? get device => _device;

  @override Future<List<ScooterDevice>> scan() async {
    if (_disposed) return const [];
    final generation = ++_scanGeneration;
    _statusController.add(ConnectionStatus.scanning);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_disposed || generation != _scanGeneration) return const [];
    _statusController.add(_device == null ? ConnectionStatus.disconnected : ConnectionStatus.connected);
    return const [ScooterDevice(id: 'demo-ninebot', name: 'Ninebot Max G30 · Demo', rssi: -42, isDemo: true)];
  }

  @override Future<void> connect(ScooterDevice device) async {
    if (_disposed) return;
    final generation = ++_connectionGeneration;
    _timer?.cancel();
    _statusController.add(ConnectionStatus.connecting);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (_disposed || generation != _connectionGeneration) return;
    _device = device;
    _started = DateTime.now();
    _lastTickAt = _started;
    _tripAtStart = _trip;
    _statusController.add(ConnectionStatus.connected);
    _timer = Timer.periodic(const Duration(milliseconds: 900), (_) => _tick());
  }

  void _tick() {
    if (_disposed || _device == null) return;
    final now = DateTime.now();
    final previous = _lastTickAt ?? now;
    final elapsedSeconds = max(0.001, now.difference(previous).inMicroseconds / Duration.microsecondsPerSecond);
    _lastTickAt = now;
    final wave = sin(now.millisecondsSinceEpoch / 4200);
    _speed = max(0, min(_settings.speedLimit, 14 + wave * 5 + (_random.nextDouble() - .5) * 1.2));
    _max = max(_max, _speed);
    final distanceKm = _speed / 3600 * elapsedSeconds;
    _trip += distanceKm;
    _total += distanceKm;
    // Accumulate fractional drain so the displayed percentage changes at a
    // realistic pace instead of losing a percent on every telemetry tick.
    _batteryDrain += distanceKm * 4;
    final drainedPercent = _batteryDrain.floor();
    if (drainedPercent > 0) {
      _battery = max(1, _battery - drainedPercent);
      _batteryDrain -= drainedPercent;
    }
    final elapsed = now.difference(_started);
    final elapsedHours = elapsed.inMilliseconds / Duration.millisecondsPerHour;
    final distanceSinceStart = _trip - _tripAtStart;
    final double averageSpeed = elapsedHours <= 0 ? 0 : distanceSinceStart / elapsedHours;
    _telemetryController.add(Telemetry(speedKmh: _speed, powerWatts: _speed * 29 + 180 + wave * 70, tripKm: _trip, totalKm: _total, batteryPercent: _battery, voltage: _voltage, current: 2.8 + _speed * .24, temperature: 28.5 + _speed * .08, avgSpeedKmh: averageSpeed, maxSpeedKmh: _max, tripMinutes: elapsed.inMinutes, timestamp: now));
  }

  @override Future<void> disconnect() async {
    if (_disposed) return;
    ++_connectionGeneration;
    ++_scanGeneration;
    _timer?.cancel();
    _timer = null;
    _device = null;
    _lastTickAt = null;
    _statusController.add(ConnectionStatus.disconnected);
  }

  double get _voltage => 41.2 - (78 - _battery) * .035;

  @override Future<BatteryInfo> readBattery() async => BatteryInfo(percent: _battery, voltage: _voltage, temperature: 28.5, cycles: 143, health: 94, capacityWh: 551, cellVoltages: List<double>.generate(10, (i) => 4.12 + sin(i) * .012));
  @override Future<ScooterSettings> readSettings() async => _settings;
  @override Future<void> writeSettings(ScooterSettings settings) async { if (!_disposed) _settings = settings; }
  @override Future<List<ScooterError>> readErrors() async => [ScooterError(code: 'INFO', title: 'No active errors', description: 'The demo controller reports a healthy state.', time: DateTime.now())];
  @override Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    ++_connectionGeneration;
    ++_scanGeneration;
    _timer?.cancel();
    _timer = null;
    _device = null;
    _lastTickAt = null;
    _statusController.add(ConnectionStatus.disconnected);
    await _telemetryController.close();
    await _statusController.close();
  }
}
