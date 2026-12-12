enum ConnectionStatus { disconnected, scanning, connecting, connected, reconnecting, error }
enum RidingMode { eco, drive, sport }

class ScooterDevice {
  const ScooterDevice({required this.id, required this.name, required this.rssi, this.isDemo = false});
  final String id;
  final String name;
  final int rssi;
  final bool isDemo;
}

class Telemetry {
  const Telemetry({
    required this.speedKmh,
    required this.powerWatts,
    required this.tripKm,
    required this.totalKm,
    required this.batteryPercent,
    required this.voltage,
    required this.current,
    required this.temperature,
    required this.avgSpeedKmh,
    required this.maxSpeedKmh,
    required this.tripMinutes,
    required this.timestamp,
  });
  final double speedKmh;
  final double powerWatts;
  final double tripKm;
  final double totalKm;
  final int batteryPercent;
  final double voltage;
  final double current;
  final double temperature;
  final double avgSpeedKmh;
  final double maxSpeedKmh;
  final int tripMinutes;
  final DateTime timestamp;
}

class BatteryInfo {
  const BatteryInfo({required this.percent, required this.voltage, required this.temperature, required this.cycles, required this.health, required this.capacityWh, required this.cellVoltages});
  final int percent;
  final double voltage;
  final double temperature;
  final int cycles;
  final int health;
  final double capacityWh;
  final List<double> cellVoltages;
}

class ScooterSettings {
  const ScooterSettings({this.speedLimit = 25, this.mode = RidingMode.drive, this.kers = true, this.cruise = false, this.locked = false, this.lights = true, this.sounds = true});
  final double speedLimit;
  final RidingMode mode;
  final bool kers;
  final bool cruise;
  final bool locked;
  final bool lights;
  final bool sounds;
  ScooterSettings copyWith({double? speedLimit, RidingMode? mode, bool? kers, bool? cruise, bool? locked, bool? lights, bool? sounds}) => ScooterSettings(speedLimit: speedLimit ?? this.speedLimit, mode: mode ?? this.mode, kers: kers ?? this.kers, cruise: cruise ?? this.cruise, locked: locked ?? this.locked, lights: lights ?? this.lights, sounds: sounds ?? this.sounds);
}

class ScooterError {
  const ScooterError({required this.code, required this.title, required this.description, required this.time});
  final String code;
  final String title;
  final String description;
  final DateTime time;
}
