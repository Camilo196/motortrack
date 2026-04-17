import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/vehicle_catalog_seed.dart';
import '../core/constants/vehicle_constants.dart';
import 'auth_service.dart';
import 'nhtsa_service.dart';

final vehicleCatalogServiceProvider = Provider<VehicleCatalogService>((ref) {
  return VehicleCatalogService(
    ref.watch(supabaseProvider),
    ref.watch(nhtsaServiceProvider),
  );
});

class VehicleCatalogService {
  final SupabaseClient _client;
  final NhtsaService _nhtsa;

  VehicleCatalogService(this._client, this._nhtsa);

  Future<List<String>> getMarcas(TipoVehiculo tipo) async {
    final local = VehicleCatalogSeed.makesForTipo(tipo);
    final cloud = await _getSupabaseMarcas(tipo);

    List<String> api = const [];
    try {
      api = await _nhtsa.getMarcas(tipo);
    } catch (_) {}

    return _merge(local, cloud, api);
  }

  Future<List<String>> getModelos(TipoVehiculo tipo, String marca) async {
    final local = VehicleCatalogSeed.modelsFor(tipo, marca);
    final cloud = await _getSupabaseModelos(tipo, marca);

    List<String> api = const [];
    try {
      api = await _nhtsa.getModelos(marca, tipo);
    } catch (_) {}

    return _merge(local, cloud, api);
  }

  Future<List<String>> _getSupabaseMarcas(TipoVehiculo tipo) async {
    try {
      final rows = List<Map<String, dynamic>>.from(await _client
          .from('vehicle_catalog')
          .select('marca')
          .eq('tipo', tipo.name)
          .eq('activo', true));

      return _extractDistinct(rows, 'marca');
    } on PostgrestException {
      return const [];
    } catch (_) {
      return const [];
    }
  }

  Future<List<String>> _getSupabaseModelos(TipoVehiculo tipo, String marca) async {
    try {
      final normalizedBrand = marca.trim();
      final rows = List<Map<String, dynamic>>.from(await _client
          .from('vehicle_catalog')
          .select('modelo')
          .eq('tipo', tipo.name)
          .eq('activo', true)
          .ilike('marca', normalizedBrand));

      return _extractDistinct(rows, 'modelo');
    } on PostgrestException {
      return const [];
    } catch (_) {
      return const [];
    }
  }

  List<String> _extractDistinct(List<Map<String, dynamic>> rows, String key) {
    final values = <String>{};

    for (final row in rows) {
      final raw = row[key];
      if (raw == null) continue;
      final value = raw.toString().trim();
      if (value.isNotEmpty) {
        values.add(value);
      }
    }

    final result = values.toList()..sort();
    return result;
  }

  List<String> _merge(
    List<String> first,
    List<String> second,
    List<String> third,
  ) {
    final merged = <String>{...first, ...second, ...third}.toList();
    merged.sort();
    return merged;
  }
}
