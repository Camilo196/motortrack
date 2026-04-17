import '../core/constants/vehicle_constants.dart';

double? _reminderNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int? _reminderNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

DateTime? _reminderNullableDate(dynamic value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

DateTime _reminderDate(dynamic primary, [dynamic fallback]) {
  return _reminderNullableDate(primary) ??
      _reminderNullableDate(fallback) ??
      DateTime.now();
}

enum EstadoRecordatorio { urgente, proximo, alDia }

class Reminder {
  final String id;
  final String userId;
  final String vehicleId;
  final CategoriaGasto categoria;
  final String nombre;
  final double? intervaloKm;
  final double? ultimoKm;
  final int? intervaloDias;
  final DateTime? ultimaFecha;
  final DateTime? fechaVencimiento;
  final int diasAnticipacion;
  final DateTime creadoEn;
  final DateTime actualizadoEn;

  const Reminder({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.categoria,
    required this.nombre,
    this.intervaloKm,
    this.ultimoKm,
    this.intervaloDias,
    this.ultimaFecha,
    this.fechaVencimiento,
    this.diasAnticipacion = 30,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  factory Reminder.fromMap(Map<String, dynamic> m) => Reminder(
        id: m['id'],
        userId: m['user_id'],
        vehicleId: m['vehicle_id'],
        categoria: categoriaGastoFromName(m['categoria']?.toString()),
        nombre: (m['nombre']?.toString().trim().isNotEmpty ?? false)
            ? m['nombre'].toString()
            : categoriaGastoFromName(m['categoria']?.toString()).label,
        intervaloKm: _reminderNullableDouble(m['intervalo_km']),
        ultimoKm: _reminderNullableDouble(m['ultimo_km']),
        intervaloDias: _reminderNullableInt(m['intervalo_dias']),
        ultimaFecha: _reminderNullableDate(m['ultima_fecha']),
        fechaVencimiento: _reminderNullableDate(m['fecha_vencimiento']),
        diasAnticipacion: _reminderNullableInt(m['dias_anticipacion']) ?? 30,
        creadoEn: _reminderDate(m['created_at']),
        actualizadoEn: _reminderDate(m['updated_at'], m['created_at']),
      );

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'vehicle_id': vehicleId,
        'categoria': categoria.name,
        'nombre': nombre,
        'intervalo_km': intervaloKm,
        'ultimo_km': ultimoKm,
        'intervalo_dias': intervaloDias,
        'ultima_fecha': ultimaFecha?.toIso8601String(),
        'fecha_vencimiento': fechaVencimiento?.toIso8601String(),
        'dias_anticipacion': diasAnticipacion,
        'updated_at': DateTime.now().toIso8601String(),
      };

  EstadoRecordatorio calcularEstado(double kmActuales) {
    final ahora = DateTime.now();
    if (fechaVencimiento != null) {
      final dias = fechaVencimiento!.difference(ahora).inDays;
      if (dias <= 0) return EstadoRecordatorio.urgente;
      if (dias <= diasAnticipacion) return EstadoRecordatorio.proximo;
      return EstadoRecordatorio.alDia;
    }

    var urgente = false;
    var proximo = false;

    if (intervaloKm != null && ultimoKm != null) {
      final km = kmActuales - ultimoKm!;
      if (km >= intervaloKm!) {
        urgente = true;
      } else if (km >= intervaloKm! * 0.85) {
        proximo = true;
      }
    }

    if (intervaloDias != null && ultimaFecha != null) {
      final dias = ahora.difference(ultimaFecha!).inDays;
      if (dias >= intervaloDias!) {
        urgente = true;
      } else if (dias >= (intervaloDias! * 0.85).round()) {
        proximo = true;
      }
    }

    if (urgente) return EstadoRecordatorio.urgente;
    if (proximo) return EstadoRecordatorio.proximo;
    return EstadoRecordatorio.alDia;
  }

  String subtitulo(double kmActuales) {
    if (fechaVencimiento != null) {
      final dias = fechaVencimiento!.difference(DateTime.now()).inDays;
      if (dias <= 0) return 'Vencio hace ${dias.abs()} dias';
      return 'Vence en $dias dias';
    }

    final partes = <String>[];
    if (intervaloKm != null && ultimoKm != null) {
      final faltantes = (ultimoKm! + intervaloKm!) - kmActuales;
      partes.add(
        faltantes > 0
            ? 'Faltan ${faltantes.toStringAsFixed(0)} km'
            : 'Pasado por ${faltantes.abs().toStringAsFixed(0)} km',
      );
    }

    if (intervaloDias != null && ultimaFecha != null) {
      final dias = ultimaFecha!.add(Duration(days: intervaloDias!)).difference(DateTime.now()).inDays;
      partes.add(dias > 0 ? '$dias dias restantes' : 'Vencido hace ${dias.abs()} dias');
    }

    return partes.join(' - ');
  }

  Reminder marcarHecho({
    required double kmActuales,
    DateTime? fechaVencimiento,
    DateTime? fechaReferencia,
  }) =>
      Reminder(
        id: id,
        userId: userId,
        vehicleId: vehicleId,
        categoria: categoria,
        nombre: nombre,
        intervaloKm: intervaloKm,
        intervaloDias: intervaloDias,
        diasAnticipacion: diasAnticipacion,
        creadoEn: creadoEn,
        actualizadoEn: DateTime.now(),
        ultimoKm: intervaloKm != null ? kmActuales : null,
        ultimaFecha: intervaloDias != null ? (fechaReferencia ?? DateTime.now()) : null,
        fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      );
}
