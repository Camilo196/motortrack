import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/vehicle_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../services/app_refresh_service.dart';
import '../../services/expense_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/common/mt_widgets.dart';

class VehicleDetailScreen extends ConsumerWidget {
  final String vehicleId;

  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);

    return vehiclesAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      ),
      error: (error, _) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: mtIsSchemaMissingError(error)
                ? const MtSchemaMissingState(
                    title: 'No pudimos abrir el vehiculo',
                    subtitle:
                        'La tabla vehicles no existe en este proyecto de Supabase. Ejecuta supabase_schema.sql en Supabase > SQL Editor y vuelve a abrir la app.',
                  )
                : Center(child: Text('Error: $error')),
          ),
        ),
      ),
      data: (vehicles) {
        if (vehicles.isEmpty) {
          return const Scaffold(
            body: Center(
              child: Text(
                'No hay vehiculos disponibles',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          );
        }

        final matches = vehicles.where((item) => item.id == vehicleId);
        if (matches.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Vehiculo no encontrado')),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const MtEmptyState(
                    emoji: '\u{1F50D}',
                    title: 'Vehiculo no encontrado',
                    subtitle: 'Puede que haya sido eliminado o que el enlace ya no sea valido.',
                  ),
                  const SizedBox(height: 16),
                  MtButton(
                    label: 'VOLVER AL INICIO',
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ],
              ),
            ),
          );
        }

        final vehicle = matches.first;

        return Scaffold(
          appBar: AppBar(
            title: Text(vehicle.displayName),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: AppColors.card,
                      title: const Text(
                        'Eliminar vehiculo?',
                        style: TextStyle(fontFamily: 'Syne', fontWeight: FontWeight.w700),
                      ),
                      content: const Text(
                        'Se eliminaran todos los gastos y recordatorios asociados.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Eliminar',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    try {
                      await ref.read(vehicleServiceProvider).deleteVehicle(vehicle.id);
                      bumpAppRefresh(ref);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Vehiculo eliminado correctamente')),
                        );
                        context.go(AppRoutes.home);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        final message = e is StateError
                            ? e.message.toString()
                            : 'No se pudo eliminar el vehiculo: $e';
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(message)),
                        );
                      }
                    }
                  }
                },
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                MtCard(
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.card2,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(vehicle.tipo.emoji, style: const TextStyle(fontSize: 30)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.displayName,
                              style: const TextStyle(
                                fontFamily: 'Syne',
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              vehicle.placa,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${vehicle.kmActuales.toStringAsFixed(0)} km',
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontFamily: 'Syne',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                MtCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Stat(
                        label: 'Consumo',
                        value: '${(1 / vehicle.consumoPromedio).toStringAsFixed(1)} km/L',
                      ),
                      _Divider(),
                      _Stat(
                        label: 'Estado',
                        value: vehicle.calibrado ? 'Calibrado' : 'Calibrando...',
                        valueColor: vehicle.calibrado ? AppColors.green : AppColors.warning,
                      ),
                      _Divider(),
                      _Stat(
                        label: 'Recargas',
                        value: '${vehicle.recargasRegistradas}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                MtButton(
                  label: 'REGISTRAR GASTO',
                  onPressed: () => context.push('${AppRoutes.addExpense}?vehicleId=${vehicle.id}'),
                ),
                const SizedBox(height: 24),
                MtSection(
                  title: 'Ultimos gastos',
                  child: Consumer(
                    builder: (context, ref, _) {
                      final expensesAsync = ref.watch(expensesProvider(vehicle.id));

                      return expensesAsync.when(
                        loading: () => const Center(
                          child: CircularProgressIndicator(color: AppColors.accent),
                        ),
                        error: (error, _) => Text(
                          'Error cargando gastos: $error',
                          style: const TextStyle(color: AppColors.error),
                        ),
                        data: (expenses) {
                          final recentExpenses = expenses.take(10).toList();
                          if (recentExpenses.isEmpty) {
                            return const Text(
                              'Sin gastos registrados',
                              style: TextStyle(color: AppColors.textMuted),
                            );
                          }

                          return Column(
                            children: recentExpenses
                                .map(
                                  (expense) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: MtCard(
                                      child: Row(
                                        children: [
                                          Text(expense.categoria.emoji, style: const TextStyle(fontSize: 20)),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  expense.categoria.label,
                                                  style: const TextStyle(
                                                    fontFamily: 'Syne',
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                Text(
                                                  DateUtils2.formatDate(expense.fecha),
                                                  style: const TextStyle(
                                                    color: AppColors.textMuted,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            CurrencyUtils.format(expense.valor),
                                            style: const TextStyle(
                                              fontFamily: 'Syne',
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.accent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Stat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Syne',
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: AppColors.border);
  }
}
