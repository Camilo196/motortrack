import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense_model.dart';
import '../models/vehicle_model.dart';
import 'app_refresh_service.dart';
import 'auth_service.dart';

final expenseServiceProvider = Provider<ExpenseService>((ref) {
  return ExpenseService(ref.watch(supabaseProvider), ref.watch(currentUserIdProvider));
});

final expensesProvider = StreamProvider.family<List<Expense>, String>((ref, vehicleId) {
  ref.watch(appRefreshTickProvider);
  final service = ref.watch(expenseServiceProvider);
  return service.watchExpenses(vehicleId: vehicleId);
});

class ExpenseService {
  final SupabaseClient _client;
  final String _userId;
  ExpenseService(this._client, this._userId);

  bool _vehicleNeedsSync(Vehicle previous, Vehicle updated) {
    return previous.kmActuales != updated.kmActuales ||
        previous.consumoPromedio != updated.consumoPromedio ||
        previous.recargasRegistradas != updated.recargasRegistradas ||
        previous.calibrado != updated.calibrado;
  }

  Stream<List<Expense>> watchExpenses({String? vehicleId}) {
    var query = _client.from('expenses').stream(primaryKey: ['id']).eq('user_id', _userId);
    return query.order('fecha', ascending: false).map((rows) {
      final list = rows.map(Expense.fromMap).toList();
      if (vehicleId != null) return list.where((e) => e.vehicleId == vehicleId).toList();
      return list;
    });
  }

  Future<List<Expense>> getExpenses({String? vehicleId, DateTime? desde, DateTime? hasta}) async {
    var query = _client.from('expenses').select().eq('user_id', _userId);
    if (vehicleId != null) query = query.eq('vehicle_id', vehicleId);
    if (desde != null) query = query.gte('fecha', desde.toIso8601String());
    if (hasta != null) query = query.lte('fecha', hasta.toIso8601String());
    final rows = await query.order('fecha', ascending: false);
    return rows.map(Expense.fromMap).toList();
  }

  Future<Expense> createExpense(Expense expense, {Vehicle? vehicle}) async {
    final row = await _client.from('expenses').insert(expense.toMap()).select().single();
    final saved = Expense.fromMap(row);

    if (vehicle != null) {
      Vehicle? updatedVehicle;

      if (expense.esCombustible && expense.litrosCargados != null && expense.litrosCargados! > 0) {
        double kmRecorridos = expense.kmRecorridos ?? 0;
        final kmPorOdometro = expense.kmAlMomento - vehicle.kmActuales;

        if (kmRecorridos <= 0 && kmPorOdometro > 0) {
          kmRecorridos = kmPorOdometro;
        }

        if (kmRecorridos <= 0 && vehicle.calibrado) {
          kmRecorridos = expense.litrosCargados! / vehicle.consumoPromedio;
        }

        updatedVehicle = vehicle.recalcularConsumo(
          litros: expense.litrosCargados!,
          kmRecorridos: kmRecorridos,
          kmActualesFinales: expense.kmAlMomento > vehicle.kmActuales ? expense.kmAlMomento : null,
        );
      } else if (expense.kmAlMomento > vehicle.kmActuales) {
        updatedVehicle = vehicle.copyWith(kmActuales: expense.kmAlMomento);
      }

      if (updatedVehicle != null && _vehicleNeedsSync(vehicle, updatedVehicle)) {
        try {
          await _client
              .from('vehicles')
              .update(updatedVehicle.toMap())
              .eq('id', vehicle.id);
        } catch (_) {
          // El gasto ya quedo guardado; no bloqueamos al usuario por un fallo
          // posterior al sincronizar el odometro o el consumo del vehiculo.
        }
      }
    }

    return saved;
  }

  Future<void> deleteExpense(String id) async {
    await _client.from('expenses').delete().eq('id', id);
  }

  Future<Map<String, double>> totalPorMes({required String vehicleId, int meses = 6}) async {
    final desde = DateTime.now().subtract(Duration(days: 30 * meses));
    final expenses = await getExpenses(vehicleId: vehicleId, desde: desde);
    final Map<String, double> result = {};
    for (final e in expenses) {
      final key = '${e.fecha.year}-${e.fecha.month.toString().padLeft(2, '0')}';
      result[key] = (result[key] ?? 0) + e.valor;
    }
    return result;
  }

  Future<Map<String, double>> totalPorCategoria({required String vehicleId, DateTime? desde}) async {
    final expenses = await getExpenses(vehicleId: vehicleId, desde: desde);
    final Map<String, double> result = {};
    for (final e in expenses) {
      final key = e.categoria.name;
      result[key] = (result[key] ?? 0) + e.valor;
    }
    return result;
  }
}
