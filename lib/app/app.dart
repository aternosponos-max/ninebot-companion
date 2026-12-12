import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';

class NinebotCompanionApp extends ConsumerWidget {
  const NinebotCompanionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preset = ref.watch(themePresetProvider);
    final theme = themeFor(preset);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ninebot Companion',
      theme: theme.data,
      home: const DashboardScreen(),
    );
  }
}

class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedTabProvider);
    final theme = themeFor(ref.watch(themePresetProvider));
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pages = <Widget>[
      child,
      const _SimplePage(
          icon: Icons.battery_charging_full,
          title: 'Battery',
          subtitle: 'Battery telemetry and cell balance'),
      const _SimplePage(
          icon: Icons.health_and_safety_outlined,
          title: 'Diagnostics',
          subtitle: 'No active errors reported in Demo Mode'),
      const _SettingsPage(),
    ];
    final body = IndexedStack(index: selected, children: pages);

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _Sidebar(theme: theme, selected: selected),
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: selected,
              onDestinationSelected: (value) =>
                  ref.read(selectedTabProvider.notifier).state = value,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.speed), label: 'Home'),
                NavigationDestination(
                    icon: Icon(Icons.battery_5_bar), label: 'Battery'),
                NavigationDestination(
                    icon: Icon(Icons.warning_amber), label: 'Errors'),
                NavigationDestination(
                    icon: Icon(Icons.tune), label: 'Settings'),
              ],
            ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.theme, required this.selected});
  final AppTheme theme;
  final int selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const entries = [
      (Icons.speed, 'Dashboard'),
      (Icons.battery_charging_full, 'Battery'),
      (Icons.health_and_safety_outlined, 'Diagnostics'),
      (Icons.tune, 'Settings'),
    ];
    return Container(
      width: 248,
      margin: const EdgeInsets.all(18),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      decoration: BoxDecoration(
          color: const Color(0xFF101017),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(.06))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 28),
            child: Row(children: [
              Icon(Icons.electric_scooter, color: theme.primary, size: 28),
              const SizedBox(width: 10),
              const Text('NINEBOT',
                  style:
                      TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2))
            ]),
          ),
          for (var i = 0; i < entries.length; i++)
            _NavItem(
                icon: entries[i].$1,
                label: entries[i].$2,
                active: selected == i,
                color: theme.primary,
                onTap: () => ref.read(selectedTabProvider.notifier).state = i),
          const Spacer(),
          Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: theme.primary.withOpacity(.10),
                  borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Icon(Icons.auto_awesome, color: theme.secondary, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                    child: Text('Demo Mode\nReady to ride',
                        style: TextStyle(fontSize: 12, height: 1.4)))
              ])),
          const SizedBox(height: 12),
          const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Text('v0.1.0 beta',
                  style: TextStyle(color: Colors.white38, fontSize: 11))),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.active,
      required this.color,
      required this.onTap});
  final IconData icon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: ListTile(
          onTap: onTap,
          dense: true,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          tileColor: active ? color.withOpacity(.16) : null,
          leading: Icon(icon, size: 20, color: active ? color : Colors.white54),
          title: Text(label,
              style: TextStyle(
                  color: active ? Colors.white : Colors.white60,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
        ),
      );
}

class _SimplePage extends ConsumerWidget {
  const _SimplePage(
      {required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = themeFor(ref.watch(themePresetProvider)).primary;
    return Center(
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 64, color: color),
                      const SizedBox(height: 20),
                      Text(title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(subtitle,
                          style: const TextStyle(color: Colors.white54)),
                      const SizedBox(height: 28),
                      const Text(
                          'This section is connected to the same ScooterConnection abstraction. Hardware-specific fields appear only when the protocol provides them.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white60, height: 1.5))
                    ]))));
  }
}

class _SettingsPage extends ConsumerWidget {
  const _SettingsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themePresetProvider);
    return ListView(padding: const EdgeInsets.all(32), children: [
      Text('Settings',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      const Text('Personalize the companion and choose the data source.',
          style: TextStyle(color: Colors.white54)),
      const SizedBox(height: 28),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Color theme',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final preset in ThemePreset.values)
                    ChoiceChip(
                      label: Text(themeFor(preset).name),
                      selected: current == preset,
                      onSelected: (_) => ref
                          .read(themePresetProvider.notifier)
                          .setTheme(preset),
                      selectedColor: themeFor(preset).primary.withOpacity(.35),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
          child: SwitchListTile(
              value: true,
              onChanged: null,
              title: const Text('Demo Mode'),
              subtitle: const Text(
                  'Use a realistic simulated scooter without BLE hardware'),
              secondary: Icon(Icons.science_outlined,
                  color: themeFor(current).primary))),
      const SizedBox(height: 16),
      Card(
          child: ListTile(
              leading:
                  Icon(Icons.info_outline, color: themeFor(current).secondary),
              title: const Text('Protocol coverage'),
              subtitle: const Text(
                  'Reads documented registers from ninebot.json. Unsupported fields stay unavailable on real hardware.'))),
    ]);
  }
}
