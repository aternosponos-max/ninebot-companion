import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../connection/demo/demo_connection.dart';
import '../connection/scooter_connection.dart';
import '../models/scooter_models.dart';
import '../theme/app_theme.dart';
import '../services/theme_preferences.dart';

final connectionProvider = Provider<ScooterConnection>((ref) {
  final connection = DemoScooterConnection();
  ref.onDispose(connection.dispose);
  return connection;
});
final demoBootstrapProvider = FutureProvider<void>((ref) async {
  final connection = ref.watch(connectionProvider);
  final devices = await connection.scan();
  if (devices.isNotEmpty) await connection.connect(devices.first);
});
final connectionStatusProvider = StreamProvider<ConnectionStatus>((ref) => ref.watch(connectionProvider).status);
final telemetryProvider = StreamProvider<Telemetry>((ref) => ref.watch(connectionProvider).telemetry);
final telemetryHistoryProvider = StreamProvider.autoDispose<List<Telemetry>>((ref) {
  final connection = ref.watch(connectionProvider);
  final history = <Telemetry>[];
  late final StreamController<List<Telemetry>> controller;
  controller = StreamController<List<Telemetry>>.broadcast(
    onListen: () {
      controller.add(List<Telemetry>.unmodifiable(history));
    },
  );
  final subscription = connection.telemetry.listen((sample) {
    history.add(sample);
    if (history.length > 60) history.removeAt(0);
    controller.add(List<Telemetry>.unmodifiable(history));
  });
  ref.onDispose(() async {
    await subscription.cancel();
    await controller.close();
  });
  return controller.stream;
});
final themePresetProvider = StateNotifierProvider<ThemeController, ThemePreset>((ref) => ThemeController());

class ThemeController extends StateNotifier<ThemePreset> {
  ThemeController({
    Future<ThemePreset?> Function()? load,
    Future<void> Function(ThemePreset)? save,
  })  : _loadPreference = load ?? ThemePreferences.load,
        _savePreference = save ?? ThemePreferences.save,
        super(ThemePreset.midnightViolet) {
    _load();
  }

  final Future<ThemePreset?> Function() _loadPreference;
  final Future<void> Function(ThemePreset) _savePreference;
  bool _userSelectedTheme = false;

  Future<void> _load() async {
    final saved = await _loadPreference();
    if (mounted && !_userSelectedTheme && saved != null) state = saved;
  }

  Future<void> setTheme(ThemePreset preset) async {
    _userSelectedTheme = true;
    state = preset;
    await _savePreference(preset);
  }
}
final selectedTabProvider = StateProvider<int>((ref) => 0);
final batteryProvider = FutureProvider<BatteryInfo>((ref) => ref.watch(connectionProvider).readBattery());
final settingsProvider = FutureProvider<ScooterSettings>((ref) => ref.watch(connectionProvider).readSettings());
final errorsProvider = FutureProvider<List<ScooterError>>((ref) => ref.watch(connectionProvider).readErrors());
final devicesProvider = FutureProvider<List<ScooterDevice>>((ref) => ref.watch(connectionProvider).scan());

String statusLabel(ConnectionStatus status) => switch (status) { ConnectionStatus.connected => 'Connected', ConnectionStatus.scanning => 'Scanning', ConnectionStatus.connecting => 'Connecting', ConnectionStatus.reconnecting => 'Reconnecting', ConnectionStatus.error => 'Connection error', ConnectionStatus.disconnected => 'Demo ready' };
