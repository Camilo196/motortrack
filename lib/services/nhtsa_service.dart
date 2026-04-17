import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/vehicle_constants.dart';

final nhtsaServiceProvider = Provider<NhtsaService>((ref) => NhtsaService());

class NhtsaService {
  final _dio = Dio(
    BaseOptions(baseUrl: 'https://vpic.nhtsa.dot.gov/api/vehicles'),
  );

  static final Map<String, List<String>> _makesCache = {};
  static final Map<String, List<String>> _modelsCache = {};

  Future<List<String>> getMarcas(TipoVehiculo tipo) async {
    final key = tipo.nhtsaVehicleType;
    final cached = _makesCache[key];
    if (cached != null) return cached;

    final vehicleType = Uri.encodeComponent(tipo.nhtsaVehicleType);
    List<String> official = const [];
    try {
      official = _extractUniqueSorted(
        await _fetchResults('/GetMakesForVehicleType/$vehicleType?format=json'),
        'Make_Name',
      );
    } catch (_) {}
    final merged = {...official, ..._suggestedMakes(tipo)}.toList()..sort();
    _makesCache[key] = merged;
    return merged;
  }

  Future<List<String>> getModelos(String marca, TipoVehiculo tipo) async {
    final normalizedMake = marca.trim();
    final cacheKey = '${tipo.nhtsaVehicleType}::${normalizedMake.toUpperCase()}';
    final cached = _modelsCache[cacheKey];
    if (cached != null) return cached;

    final vehicleType = Uri.encodeComponent(tipo.nhtsaVehicleType);
    final encodedMake = Uri.encodeComponent(normalizedMake);

    List<String> typedModels = const [];
    try {
      final typedResults = await _fetchResults(
        '/GetModelsForMakeYear/make/$encodedMake/vehicletype/$vehicleType?format=json',
      );
      typedModels = _extractUniqueSorted(typedResults, 'Model_Name');
    } catch (_) {}
    _modelsCache[cacheKey] = typedModels;
    return typedModels;
  }

  List<int> getAnios() {
    final current = DateTime.now().year + 1;
    return List.generate(current - 1979, (i) => current - i);
  }

  Future<List<dynamic>> _fetchResults(String path) async {
    final response = await _dio.get(path);
    final results = response.data['Results'];
    if (results is List) return results;
    return const [];
  }

  List<String> _extractUniqueSorted(List<dynamic> rows, String field) {
    final values = <String>{};

    for (final row in rows) {
      if (row is! Map) continue;
      final raw = row[field];
      if (raw == null) continue;
      final value = raw.toString().trim();
      if (value.isNotEmpty) {
        values.add(value);
      }
    }

    final sorted = values.toList()..sort();
    return sorted;
  }

  List<String> _suggestedMakes(TipoVehiculo tipo) {
    switch (tipo) {
      case TipoVehiculo.moto:
        return const [
          'AKT',
          'Bajaj',
          'Benelli',
          'Ducati',
          'Hero',
          'Honda',
          'Kawasaki',
          'KTM',
          'Kymco',
          'Royal Enfield',
          'Suzuki',
          'TVS',
          'Victory',
          'Yamaha',
        ];
      case TipoVehiculo.carro:
      case TipoVehiculo.taxi:
        return const [
          'Audi',
          'BMW',
          'Chevrolet',
          'Citroen',
          'Fiat',
          'Ford',
          'Honda',
          'Hyundai',
          'Kia',
          'Mazda',
          'Mercedes-Benz',
          'Nissan',
          'Peugeot',
          'Renault',
          'Seat',
          'Skoda',
          'Suzuki',
          'Toyota',
          'Volkswagen',
        ];
      case TipoVehiculo.camionetaPickup:
        return const [
          'Chevrolet',
          'Ford',
          'Foton',
          'Honda',
          'Hyundai',
          'Isuzu',
          'JAC',
          'JMC',
          'Mazda',
          'Mitsubishi',
          'Nissan',
          'Toyota',
          'Volkswagen',
        ];
      case TipoVehiculo.camionSencillo:
      case TipoVehiculo.camionDobleTroque:
      case TipoVehiculo.mula:
        return const [
          'Chevrolet',
          'Ford',
          'Foton',
          'Freightliner',
          'Hino',
          'International',
          'Isuzu',
          'Iveco',
          'JAC',
          'JMC',
          'Kenworth',
          'Mack',
          'Mercedes-Benz',
          'Scania',
          'Shacman',
          'Sinotruk',
          'Volvo',
        ];
    }
  }
}
