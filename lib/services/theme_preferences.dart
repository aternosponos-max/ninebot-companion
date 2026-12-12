import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class ThemePreferences {
  static const _key = 'theme_preset';

  static Future<ThemePreset?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final index = preferences.getInt(_key);
    if (index == null || index < 0 || index >= ThemePreset.values.length) return null;
    return ThemePreset.values[index];
  }

  static Future<void> save(ThemePreset preset) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_key, preset.index);
  }
}
