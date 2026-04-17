import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/vehicle_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../services/app_refresh_service.dart';
import '../../services/expense_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/common/mt_bottom_nav.dart';
import '../../widgets/common/mt_widgets.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  String? _selectedVehicleId;

  @override
  Widget build(BuildContext context) {
    ref.watch(appRefreshTickProvider);
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final vehicles = vehiclesAsync.valueOrNull ?? [];
    final vehiclesError = vehiclesAsync.hasError ? vehiclesAsync.asError!.error : null;

    if (vehicles.isEmpty) {
      _selectedVehicleId = null;
    } else if (_selectedVehicleId == null ||
        !vehicles.any((vehicle) => vehicle.id == _selectedVehicleId)) {
      _selectedVehicleId = vehicles.first.id;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Estadisticas')),
      body: SafeArea(
        child: vehiclesAsync.isLoading && vehicles.isEmpty
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : vehiclesError != null && mtIsSchemaMissingError(vehiclesError)
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: const [
                      MtSchemaMissingState(
                        title: 'No podemos cargar estadisticas todavia',
                        subtitle:
                            'La tabla vehicles no existe en este proyecto de Supabase. Ejecuta supabase_schema.sql en Supabase > SQL Editor y vuelve a abrir la app.',
                      ),
                    ],
                  )
                : vehiclesError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text('Error: $vehiclesError'),
                        ),
                      )
                    : vehicles.isEmpty
                        ? const MtEmptyState(
                            emoji: '\u{1F4CA}',
                            title: 'Sin datos',
                            subtitle: 'Agrega un vehiculo y registra gastos para ver estadisticas',
                          )
                        : ListView(
                            padding: const EdgeInsets.all(20),
                            children: [
                              if (vehicles.length > 1)
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedVehicleId,
                                  dropdownColor: AppColors.card,
                                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                                  decoration: const InputDecoration(labelText: 'Vehiculo'),
                                  items: vehicles
                                      .map(
                                        (v) => DropdownMenuItem(
                                          value: v.id,
                                          child: Text('${v.tipo.emoji}  ${v.displayName}'),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) => setState(() => _selectedVehicleId = v),
                                ),
                              if (vehicles.length > 1) const SizedBox(height: 20),
                              if (_selectedVehicleId != null) _StatsContent(vehicleId: _selectedVehicleId!),
                            ],
                          ),
      ),
      bottomNavigationBar: const MtBottomNav(currentIndex: 2),
    );
  }
}

class _StatsContent extends ConsumerWidget {
  final String vehicleId;

  const _StatsContent({required this.vehicleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appRefreshTickProvider);
    final expenseSvc = ref.watch(expenseServiceProvider);
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final currentVehicles = vehiclesAsync.valueOrNull ?? [];
    final matching = currentVehicles.where((item) => item.id == vehicleId);
    final vehicle = matching.isNotEmpty ? matching.first : null;

    return FutureBuilder(
      future: Future.wait([
        expenseSvc.totalPorCategoria(
          vehicleId: vehicleId,
          desde: DateTime(DateTime.now().year, DateTime.now().month, 1),
        ),
        expenseSvc.totalPorMes(vehicleId: vehicleId),
      ]),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator(color: AppColors.accent));
        }

        final porCategoria = snap.data![0];
        final porMes = snap.data![1];
        final totalMes = porCategoria.values.fold(0.0, (a, b) => a + b);

        final colors = [
          AppColors.accent,
          AppColors.accentOrange,
          AppColors.green,
          AppColors.purple,
          Colors.tealAccent,
          Colors.pinkAccent,
        ];
        final catEntries = porCategoria.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final mesEntries = (porMes.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
            .take(6)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total este mes', style: TextStyle(color: Colors.black54, fontSize: 12)),
                      Text(
                        CurrencyUtils.format(totalMes),
                        style: const TextStyle(
                          fontFamily: 'Syne',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  if (vehicle != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Costo/km', style: TextStyle(color: Colors.black45, fontSize: 11)),
                        Text(
                          vehicle.kmActuales > vehicle.kmIniciales
                              ? CurrencyUtils.formatCompact(totalMes / (vehicle.kmActuales - vehicle.kmIniciales))
                              : '-',
                          style: const TextStyle(
                            fontFamily: 'Syne',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (catEntries.isNotEmpty) ...[
              MtSection(
                title: 'Por categoria',
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 50,
                          sections: catEntries.asMap().entries.map((entry) {
                            final pct = totalMes == 0 ? 0.0 : (entry.value.value / totalMes * 100);
                            return PieChartSectionData(
                              value: entry.value.value,
                              color: colors[entry.key % colors.length],
                              radius: 60,
                              title: '${pct.toStringAsFixed(0)}%',
                              titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: catEntries.asMap().entries.take(6).map((entry) {
                        final cat = CategoriaGasto.values.byName(entry.value.key);
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: colors[entry.key % colors.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${cat.label} (${CurrencyUtils.formatCompact(entry.value.value)})',
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
            if (mesEntries.isNotEmpty)
              MtSection(
                title: 'Gasto mensual',
                child: SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: mesEntries.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.2,
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, _) {
                              final idx = val.toInt();
                              if (idx < 0 || idx >= mesEntries.length) {
                                return const SizedBox();
                              }
                              final parts = mesEntries[idx].key.split('-');
                              const meses = [
                                '',
                                'Ene',
                                'Feb',
                                'Mar',
                                'Abr',
                                'May',
                                'Jun',
                                'Jul',
                                'Ago',
                                'Sep',
                                'Oct',
                                'Nov',
                                'Dic',
                              ];
                              return Text(
                                meses[int.parse(parts[1])],
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
                              );
                            },
                          ),
                        ),
                      ),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barGroups: mesEntries.asMap().entries.map((entry) {
                        final isLast = entry.key == mesEntries.length - 1;
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.value,
                              gradient: isLast ? AppColors.accentGradient : null,
                              color: isLast ? null : AppColors.card2,
                              width: 22,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
