import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/reminder_model.dart';
import '../models/vehicle_model.dart';
import '../core/constants/vehicle_constants.dart';
import 'app_refresh_service.dart';
import 'auth_service.dart';

final reminderServiceProvider = Provider<ReminderService>((ref) {
  return ReminderService(ref.watch(supabaseProvider), ref.watch(currentUserIdProvider));
});

final remindersProvider = StreamProvider<List<Reminder>>((ref) {
  ref.watch(appRefreshTickProvider);
  final service = ref.watch(reminderServiceProvider);
  return service.watchReminders();
});

class ReminderService {
  final SupabaseClient _client;
  final String _userId;
  ReminderService(this._client, this._userId);

  bool _sameKm(double? a, double? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    return (a - b).abs() < 0.5;
  }

  Future<void> _insertReminderBatch(List<Map<String, dynamic>> reminders) async {
    if (reminders.isEmpty) return;

    try {
      await _client.from('reminders').insert(reminders);
    } on PostgrestException {
      final fallback = reminders
          .map(
            (item) => Map<String, dynamic>.from(item)
              ..remove('updated_at')
              ..remove('dias_anticipacion'),
          )
          .toList();
      await _client.from('reminders').insert(fallback);
    }
  }

  List<Reminder> _mapRows(Iterable<dynamic> rows) {
    final reminders = <Reminder>[];

    for (final row in rows) {
      try {
        reminders.add(Reminder.fromMap(Map<String, dynamic>.from(row as Map)));
      } catch (_) {}
    }

    return reminders;
  }

  Stream<List<Reminder>> watchReminders({String? vehicleId}) {
    var query = _client.from('reminders').stream(primaryKey: ['id']).eq('user_id', _userId);
    return query.map((rows) {
      final list = _mapRows(rows);
      if (vehicleId != null) return list.where((r) => r.vehicleId == vehicleId).toList();
      return list;
    });
  }

  Future<List<Reminder>> getReminders({String? vehicleId}) async {
    var query = _client.from('reminders').select().eq('user_id', _userId);
    if (vehicleId != null) query = query.eq('vehicle_id', vehicleId);
    final rows = await query.order('created_at');
    return _mapRows(rows);
  }

  Future<Reminder> createReminder(Reminder r) async {
    final row = await _client.from('reminders').insert(r.toMap()).select().single();
    return Reminder.fromMap(row);
  }

  Future<Reminder> updateReminder(Reminder r) async {
    final row = await _client.from('reminders').update(r.toMap()).eq('id', r.id).select().single();
    return Reminder.fromMap(row);
  }

  Future<void> deleteReminder(String id) async {
    await _client.from('reminders').delete().eq('id', id);
  }

  Future<void> marcarHecho({
    required Reminder reminder,
    required double kmActuales,
    DateTime? fechaVencimiento,
    DateTime? fechaReferencia,
  }) async {
    final updated = reminder.marcarHecho(
      kmActuales: kmActuales,
      fechaVencimiento: fechaVencimiento,
      fechaReferencia: fechaReferencia,
    );
    await _client.from('reminders').update(updated.toMap()).eq('id', reminder.id);
  }

  Future<void> marcarCategoriaComoAtendida({
    required String vehicleId,
    required CategoriaGasto categoria,
    required double kmActuales,
    DateTime? fechaVencimiento,
    DateTime? fechaReferencia,
  }) async {
    try {
      final rows = await _client
          .from('reminders')
          .select()
          .eq('user_id', _userId)
          .eq('vehicle_id', vehicleId)
          .eq('categoria', categoria.name)
          .limit(1);

      final reminders = _mapRows(rows);
      if (reminders.isEmpty) return;

      await marcarHecho(
        reminder: reminders.first,
        kmActuales: kmActuales,
        fechaVencimiento: fechaVencimiento,
        fechaReferencia: fechaReferencia,
      );
    } catch (_) {}
  }

  Future<void> syncDefaultRemindersForVehicles(List<Vehicle> vehicles) async {
    if (vehicles.isEmpty) return;

    try {
      final rows = await _client
          .from('reminders')
          .select()
          .eq('user_id', _userId);
      final reminders = _mapRows(rows);
      final byVehicle = <String, Map<CategoriaGasto, Reminder>>{};
      final now = DateTime.now();
      final inserts = <Map<String, dynamic>>[];

      for (final reminder in reminders) {
        byVehicle.putIfAbsent(reminder.vehicleId, () => {})[reminder.categoria] =
            reminder;
      }

      for (final vehicle in vehicles) {
        final defaults = MaintenanceDefaults.forTipo(vehicle.tipo);
        final existing = byVehicle[vehicle.id] ?? const <CategoriaGasto, Reminder>{};

        for (final entry in defaults.entries) {
          final category = entry.key;
          final values = entry.value;
          final desiredKm = values['km']! > 0 ? values['km']!.toDouble() : null;
          final desiredDays = values['dias']! > 0 ? values['dias'] : null;
          final reminder = existing[category];

          if (reminder == null) {
            inserts.add({
              'user_id': _userId,
              'vehicle_id': vehicle.id,
              'categoria': category.name,
              'nombre': category.label,
              'intervalo_km': desiredKm,
              'ultimo_km': desiredKm != null ? vehicle.kmActuales : null,
              'intervalo_dias': desiredDays,
              'ultima_fecha': desiredDays != null ? now.toIso8601String() : null,
              'fecha_vencimiento': null,
              'dias_anticipacion': 30,
              'updated_at': now.toIso8601String(),
            });
            continue;
          }

          final update = <String, dynamic>{};

          if (!_sameKm(reminder.intervaloKm, desiredKm)) {
            update['intervalo_km'] = desiredKm;
          }
          if (reminder.intervaloDias != desiredDays) {
            update['intervalo_dias'] = desiredDays;
          }
          if (reminder.nombre != category.label) {
            update['nombre'] = category.label;
          }
          if (desiredKm != null && reminder.ultimoKm == null) {
            update['ultimo_km'] = vehicle.kmActuales;
          }
          if (desiredDays != null && reminder.ultimaFecha == null) {
            update['ultima_fecha'] = now.toIso8601String();
          }

          if (update.isEmpty) continue;

          try {
            await _client
                .from('reminders')
                .update({
                  ...update,
                  'updated_at': now.toIso8601String(),
                })
                .eq('id', reminder.id);
          } on PostgrestException {
            await _client.from('reminders').update(update).eq('id', reminder.id);
          }
        }
      }

      await _insertReminderBatch(inserts);
    } catch (_) {}
  }

  Future<bool> crearRecordatoriosPorDefecto({
    required String vehicleId,
    required TipoVehiculo tipo,
    required double kmActuales,
  }) async {
    final defaults = MaintenanceDefaults.forTipo(tipo);
    final reminders = defaults.entries.map((entry) {
      final cat = entry.key;
      final vals = entry.value;
      return {
        'user_id': _userId,
        'vehicle_id': vehicleId,
        'categoria': cat.name,
        'nombre': cat.label,
        'intervalo_km': vals['km']! > 0 ? vals['km']!.toDouble() : null,
        'ultimo_km': vals['km']! > 0 ? kmActuales : null,
        'intervalo_dias': vals['dias']! > 0 ? vals['dias'] : null,
        'ultima_fecha': vals['dias']! > 0 ? DateTime.now().toIso8601String() : null,
        'fecha_vencimiento': null,
        'dias_anticipacion': 30,
        'updated_at': DateTime.now().toIso8601String(),
      };
    }).toList();

    if (reminders.isEmpty) return true;

    try {
      await _insertReminderBatch(reminders);
      return true;
    } catch (_) {
      return false;
    }
  }
}
