import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle_model.dart';
import 'app_refresh_service.dart';
import 'auth_service.dart';

final vehicleServiceProvider = Provider<VehicleService>((ref) {
  return VehicleService(ref.watch(supabaseProvider), ref.watch(currentUserIdProvider));
});

final vehiclesProvider = StreamProvider<List<Vehicle>>((ref) {
  ref.watch(appRefreshTickProvider);
  final svc = ref.watch(vehicleServiceProvider);
  return svc.watchVehicles();
});

class VehicleService {
  final SupabaseClient _client;
  final String _userId;
  VehicleService(this._client, this._userId);

  Future<void> _deleteVehicleChildren(String table, String vehicleId) async {
    try {
      await _client
          .from(table)
          .delete()
          .eq('user_id', _userId)
          .eq('vehicle_id', vehicleId);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST205' || e.message.contains('schema cache')) {
        return;
      }
      rethrow;
    }
  }

  Stream<List<Vehicle>> watchVehicles() {
    return _client
        .from('vehicles')
        .stream(primaryKey: ['id'])
        .eq('user_id', _userId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Vehicle.fromMap).toList());
  }

  Future<List<Vehicle>> getVehicles() async {
    final rows = await _client
        .from('vehicles')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);
    return rows.map(Vehicle.fromMap).toList();
  }

  Future<Vehicle> getVehicle(String id) async {
    final row = await _client.from('vehicles').select().eq('id', id).single();
    return Vehicle.fromMap(row);
  }

  Future<Vehicle> createVehicle(Vehicle v) async {
    final row = await _client.from('vehicles').insert(v.toMap()).select().single();
    return Vehicle.fromMap(row);
  }

  Future<Vehicle> updateVehicle(Vehicle v) async {
    final row = await _client.from('vehicles').update(v.toMap()).eq('id', v.id).select().single();
    return Vehicle.fromMap(row);
  }

  Future<void> deleteVehicle(String id) async {
    await _deleteVehicleChildren('expenses', id);
    await _deleteVehicleChildren('reminders', id);

    try {
      await _client
          .from('vehicles')
          .delete()
          .eq('user_id', _userId)
          .eq('id', id);
    } on PostgrestException catch (e) {
      if (e.code == '23503') {
        throw StateError(
          'No se pudo eliminar el vehiculo porque todavia tiene registros relacionados en la base de datos.',
        );
      }
      rethrow;
    }
  }
}
