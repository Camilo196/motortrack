import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/vehicle_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/reminder_model.dart';
import '../../models/vehicle_model.dart';
import '../../services/app_refresh_service.dart';
import '../../services/reminder_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/common/mt_bottom_nav.dart';
import '../../widgets/common/mt_widgets.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final vehicles = vehiclesAsync.valueOrNull ?? [];
    final vehiclesError = vehiclesAsync.hasError ? vehiclesAsync.asError!.error : null;
    final reminderSvc = ref.watch(reminderServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Recordatorios')),
      body: SafeArea(
        child: vehiclesAsync.isLoading && vehicles.isEmpty
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : vehiclesError != null && mtIsSchemaMissingError(vehiclesError)
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: const [
                      MtSchemaMissingState(
                        title: 'No podemos cargar recordatorios todavia',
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
                            emoji: '\u{1F514}',
                            title: 'Sin recordatorios',
                            subtitle: 'Agrega un vehiculo para ver recordatorios de mantenimiento',
                          )
                        : StreamBuilder<List<Reminder>>(
                            stream: reminderSvc.watchReminders(),
                            builder: (context, snap) {
                              if (snap.hasError) {
                                final error = snap.error!;
                                return ListView(
                                  padding: const EdgeInsets.all(20),
                                  children: [
                                    mtIsSchemaMissingError(error)
                                        ? const MtSchemaMissingState(
                                            title: 'No podemos cargar alertas todavia',
                                            subtitle:
                                                'La tabla reminders o su esquema no coincide con la app. Ejecuta supabase_schema.sql en Supabase > SQL Editor para actualizarla.',
                                          )
                                        : MtCard(
                                            color: AppColors.card2,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'No pudimos abrir las alertas',
                                                  style: TextStyle(
                                                    fontFamily: 'Syne',
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  '$error',
                                                  style: const TextStyle(
                                                    color: AppColors.textMuted,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ],
                                );
                              }

                              if (!snap.hasData) {
                                return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                              }

                              final allReminders = snap.data!;
                              if (allReminders.isEmpty) {
                                return const MtEmptyState(
                                  emoji: '\u2705',
                                  title: 'Todo al dia',
                                  subtitle: 'No tienes recordatorios pendientes',
                                );
                              }

                              final vehicleMap = {for (final v in vehicles) v.id: v};
                              final byEstado = <EstadoRecordatorio, List<Reminder>>{
                                EstadoRecordatorio.urgente: [],
                                EstadoRecordatorio.proximo: [],
                                EstadoRecordatorio.alDia: [],
                              };

                              for (final reminder in allReminders) {
                                final vehicle = vehicleMap[reminder.vehicleId];
                                final estado = reminder.calcularEstado(vehicle?.kmActuales ?? 0);
                                byEstado[estado]!.add(reminder);
                              }

                              return ListView(
                                padding: const EdgeInsets.all(20),
                                children: [
                                  if (byEstado[EstadoRecordatorio.urgente]!.isNotEmpty) ...[
                                    _ReminderGroup(
                                      title: 'Urgente',
                                      reminders: byEstado[EstadoRecordatorio.urgente]!,
                                      vehicles: vehicleMap,
                                      estado: EstadoRecordatorio.urgente,
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                  if (byEstado[EstadoRecordatorio.proximo]!.isNotEmpty) ...[
                                    _ReminderGroup(
                                      title: 'Proximamente',
                                      reminders: byEstado[EstadoRecordatorio.proximo]!,
                                      vehicles: vehicleMap,
                                      estado: EstadoRecordatorio.proximo,
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                  if (byEstado[EstadoRecordatorio.alDia]!.isNotEmpty)
                                    _ReminderGroup(
                                      title: 'Al dia',
                                      reminders: byEstado[EstadoRecordatorio.alDia]!,
                                      vehicles: vehicleMap,
                                      estado: EstadoRecordatorio.alDia,
                                    ),
                                ],
                              );
                            },
                          ),
      ),
      bottomNavigationBar: const MtBottomNav(currentIndex: 3),
    );
  }
}

class _ReminderGroup extends ConsumerWidget {
  final String title;
  final List<Reminder> reminders;
  final Map<String, Vehicle> vehicles;
  final EstadoRecordatorio estado;

  const _ReminderGroup({
    required this.title,
    required this.reminders,
    required this.vehicles,
    required this.estado,
  });

  Color get _color {
    switch (estado) {
      case EstadoRecordatorio.urgente:
        return AppColors.error;
      case EstadoRecordatorio.proximo:
        return AppColors.warning;
      case EstadoRecordatorio.alDia:
        return AppColors.green;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MtSection(
      title: title,
      child: Column(
        children: reminders.map((reminder) {
          final vehicle = vehicles[reminder.vehicleId];
          final km = vehicle?.kmActuales ?? 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: MtCard(
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(reminder.categoria.emoji, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.nombre,
                          style: const TextStyle(
                            fontFamily: 'Syne',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${vehicle?.tipo.emoji ?? ''} ${vehicle?.displayName ?? ''}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                        ),
                        const SizedBox(height: 2),
                        MtBadge(label: reminder.subtitulo(km), color: _color),
                      ],
                    ),
                  ),
                  if (estado == EstadoRecordatorio.urgente || estado == EstadoRecordatorio.proximo)
                    IconButton(
                      icon: const Icon(Icons.check_circle_outline, color: AppColors.green, size: 22),
                      tooltip: 'Marcar como hecho',
                      onPressed: () async {
                        await ref.read(reminderServiceProvider).marcarHecho(
                              reminder: reminder,
                              kmActuales: km,
                            );
                        bumpAppRefresh(ref);
                      },
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
