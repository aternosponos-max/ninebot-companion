import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ninebot_companion/providers/app_providers.dart';
import 'package:ninebot_companion/theme/app_theme.dart';

void main() {
  test('applies a saved theme when no user selection was made', () async {
    final controller = ThemeController(load: () async => ThemePreset.neonCyan, save: (_) async {});
    await Future<void>.delayed(Duration.zero);
    expect(controller.state, ThemePreset.neonCyan);
    controller.dispose();
  });

  test('keeps the user selection when loading finishes later', () async {
    final loaded = Completer<ThemePreset?>();
    final controller = ThemeController(load: () => loaded.future, save: (_) async {});
    await controller.setTheme(ThemePreset.matrixGreen);
    loaded.complete(ThemePreset.bloodRed);
    await loaded.future;
    await Future<void>.delayed(Duration.zero);
    expect(controller.state, ThemePreset.matrixGreen);
    controller.dispose();
  });
}
