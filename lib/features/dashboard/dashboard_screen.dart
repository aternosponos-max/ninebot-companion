import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/app.dart';
import '../../models/scooter_models.dart';
import 'telemetry_chart.dart';
import '../../providers/app_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(child: _DashboardContent());
  }
}

class _DashboardContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(demoBootstrapProvider);
    final telemetry = ref.watch(telemetryProvider).valueOrNull;
    final telemetryHistory = ref.watch(telemetryHistoryProvider).valueOrNull ?? const <Telemetry>[];
    final status = ref.watch(connectionStatusProvider).valueOrNull ??
        ConnectionStatus.disconnected;
    final accent = Theme.of(context).colorScheme.primary;
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return RefreshIndicator(
      onRefresh: () async => ref.refresh(batteryProvider.future),
      child: ListView(
        padding: EdgeInsets.fromLTRB(wide ? 42 : 20, 28, wide ? 42 : 20, 36),
        children: [
          _TopBar(status: status, accent: accent),
          const SizedBox(height: 28),
          _HeroCard(telemetry: telemetry, accent: accent),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: wide ? 4 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: wide ? 1.65 : 1.35,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _MetricCard(
                  icon: Icons.bolt,
                  label: 'Power',
                  value: telemetry == null
                      ? '--'
                      : '${telemetry.powerWatts.toStringAsFixed(0)} W',
                  accent: Colors.amber),
              _MetricCard(
                  icon: Icons.route,
                  label: 'Trip distance',
                  value: telemetry == null
                      ? '--'
                      : '${telemetry.tripKm.toStringAsFixed(2)} km',
                  accent: accent),
              _MetricCard(
                  icon: Icons.electric_bolt,
                  label: 'Voltage',
                  value: telemetry == null
                      ? '--'
                      : '${telemetry.voltage.toStringAsFixed(1)} V',
                  accent: Colors.cyan),
              _MetricCard(
                  icon: Icons.thermostat,
                  label: 'Temperature',
                  value: telemetry == null
                      ? '--'
                      : '${telemetry.temperature.toStringAsFixed(1)} °C',
                  accent: Colors.orange),
            ],
          ),
          const SizedBox(height: 16),
          _StatsCard(telemetry: telemetry, accent: accent),
          const SizedBox(height: 16),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Speed over time',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        TelemetryChart(accent: accent, history: telemetryHistory)
                      ]))),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.status, required this.accent});
  final ConnectionStatus status;
  final Color accent;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Good evening',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white54)),
          const SizedBox(height: 4),
          Text('Your ride, at a glance.',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800))
        ])),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
                color: accent.withOpacity(.12),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: accent.withOpacity(.3))),
            child: Row(children: [
              Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: accent.withOpacity(.8), blurRadius: 8)
                      ])),
              const SizedBox(width: 8),
              Text(statusLabel(status),
                  style: TextStyle(
                      color: accent, fontWeight: FontWeight.w700, fontSize: 12))
            ]))
      ]);
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.telemetry, required this.accent});
  final Telemetry? telemetry;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final speed = telemetry?.speedKmh ?? 0;
    final battery = telemetry?.batteryPercent ?? 78;
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [accent.withOpacity(.28), const Color(0xFF171522)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: accent.withOpacity(.25))),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('NINEBOT MAX G30',
              style: TextStyle(
                  letterSpacing: 1.5,
                  fontSize: 12,
                  color: Colors.white60,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(speed.toStringAsFixed(1),
                style: TextStyle(
                    fontSize: 64,
                    height: .95,
                    fontWeight: FontWeight.w900,
                    color: accent)),
            const Padding(
                padding: EdgeInsets.only(bottom: 9, left: 8),
                child: Text('km/h',
                    style: TextStyle(
                        color: Colors.white60, fontWeight: FontWeight.w600)))
          ]),
          const SizedBox(height: 12),
          Text('Mode  ·  Drive',
              style: TextStyle(color: Colors.white.withOpacity(.72))),
          const SizedBox(height: 20),
          ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                  value: battery / 100,
                  minHeight: 7,
                  backgroundColor: Colors.white12,
                  color: accent)),
          const SizedBox(height: 8),
          Text('$battery% battery',
              style: const TextStyle(color: Colors.white60, fontSize: 12))
        ])),
        if (MediaQuery.sizeOf(context).width >= 560)
          SizedBox(
              width: 150,
              height: 150,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(
                    value: battery / 100,
                    strokeWidth: 10,
                    backgroundColor: Colors.white10,
                    color: accent),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('$battery%',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800)),
                  const Text('battery',
                      style: TextStyle(color: Colors.white54, fontSize: 11))
                ])
              ]))
      ]),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.accent});
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: accent, size: 21),
                Text(label,
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800))
              ])));
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.telemetry, required this.accent});
  final Telemetry? telemetry;
  final Color accent;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ride overview',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Stat(
                      label: 'Average',
                      value:
                          '${telemetry?.avgSpeedKmh.toStringAsFixed(1) ?? '--'} km/h',
                      accent: accent),
                  _Stat(
                      label: 'Top speed',
                      value:
                          '${telemetry?.maxSpeedKmh.toStringAsFixed(1) ?? '--'} km/h',
                      accent: accent),
                  _Stat(
                      label: 'Total',
                      value:
                          '${telemetry?.totalKm.toStringAsFixed(1) ?? '--'} km',
                      accent: accent),
                  _Stat(
                      label: 'Ride time',
                      value: '${telemetry?.tripMinutes ?? 0} min',
                      accent: accent),
                ],
              ),
            ],
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.accent});
  final String label;
  final String value;
  final Color accent;
  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: TextStyle(color: accent, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11))
      ]);
}
