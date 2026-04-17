import '../core/constants/vehicle_constants.dart';

double _vehicleDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

int _vehicleInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

DateTime _vehicleDate(dynamic value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return DateTime.now();
  return DateTime.tryParse(raw) ?? DateTime.now();
}

class Vehicle {
  final String id;
  final String userId;
  final String marca;
  final String modelo;
  final int anio;
  final String placa;
  final TipoVehiculo tipo;
  final double kmActuales;
  final double kmIniciales;
  final double consumoPromedio;
  final int recargasRegistradas;
  final bool calibrado;
  final String? fotoUrl;
  final DateTime creadoEn;
  final DateTime actualizadoEn;

  const Vehicle({
    required this.id,
    required this.userId,
    required this.marca,
    required this.modelo,
    required this.anio,
    required this.placa,
    required this.tipo,
    required this.kmActuales,
    required this.kmIniciales,
    required this.consumoPromedio,
    required this.recargasRegistradas,
    required this.calibrado,
    this.fotoUrl,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  factory Vehicle.fromMap(Map<String, dynamic> m) => Vehicle(
        id: m['id'],
        userId: m['user_id'],
        marca: m['marca'],
        modelo: m['modelo'],
        anio: _vehicleInt(m['anio']),
        placa: m['placa'],
        tipo: tipoVehiculoFromName(m['tipo']?.toString()),
        kmActuales: _vehicleDouble(m['km_actuales']),
        kmIniciales: _vehicleDouble(m['km_iniciales']),
        consumoPromedio: _vehicleDouble(m['consumo_promedio'], fallback: 0.09),
        recargasRegistradas: _vehicleInt(m['recargas_registradas']),
        calibrado: m['calibrado'] ?? false,
        fotoUrl: m['foto_url'],
        creadoEn: _vehicleDate(m['created_at']),
        actualizadoEn: _vehicleDate(m['updated_at'] ?? m['created_at']),
      );

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'marca': marca,
        'modelo': modelo,
        'anio': anio,
        'placa': placa,
        'tipo': tipo.name,
        'km_actuales': kmActuales,
        'km_iniciales': kmIniciales,
        'consumo_promedio': consumoPromedio,
        'recargas_registradas': recargasRegistradas,
        'calibrado': calibrado,
        'foto_url': fotoUrl,
        'updated_at': DateTime.now().toIso8601String(),
      };

  Vehicle copyWith({
    double? kmActuales,
    double? consumoPromedio,
    int? recargasRegistradas,
    bool? calibrado,
    String? fotoUrl,
  }) =>
      Vehicle(
        id: id,
        userId: userId,
        marca: marca,
        modelo: modelo,
        anio: anio,
        placa: placa,
        tipo: tipo,
        kmIniciales: kmIniciales,
        creadoEn: creadoEn,
        actualizadoEn: DateTime.now(),
        kmActuales: kmActuales ?? this.kmActuales,
        consumoPromedio: consumoPromedio ?? this.consumoPromedio,
        recargasRegistradas: recargasRegistradas ?? this.recargasRegistradas,
        calibrado: calibrado ?? this.calibrado,
        fotoUrl: fotoUrl ?? this.fotoUrl,
      );

  Vehicle recalcularConsumo({
    required double litros,
    required double kmRecorridos,
    double? kmActualesFinales,
  }) {
    if (kmRecorridos <= 0 || litros <= 0) {
      if (kmActualesFinales != null && kmActualesFinales > kmActuales) {
        return copyWith(kmActuales: kmActualesFinales);
      }
      return this;
    }

    final nuevasRecargas = recargasRegistradas + 1;
    final nuevoConsumo = (consumoPromedio * 0.7) + ((litros / kmRecorridos) * 0.3);
    var nuevoKmActuales = kmActuales + kmRecorridos;

    if (kmActualesFinales != null && kmActualesFinales > nuevoKmActuales) {
      nuevoKmActuales = kmActualesFinales;
    }

    return copyWith(
      kmActuales: nuevoKmActuales,
      consumoPromedio: nuevoConsumo,
      recargasRegistradas: nuevasRecargas,
      calibrado: nuevasRecargas >= 3,
    );
  }

  String get displayName => '$marca $modelo $anio';
}
