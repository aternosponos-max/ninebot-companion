import '../models/scooter_models.dart';

abstract interface class ScooterConnection {
  Stream<Telemetry> get telemetry;
  Stream<ConnectionStatus> get status;
  ScooterDevice? get device;
  Future<List<ScooterDevice>> scan();
  Future<void> connect(ScooterDevice device);
  Future<void> disconnect();
  Future<BatteryInfo> readBattery();
  Future<ScooterSettings> readSettings();
  Future<void> writeSettings(ScooterSettings settings);
  Future<List<ScooterError>> readErrors();
  Future<void> dispose();
}
