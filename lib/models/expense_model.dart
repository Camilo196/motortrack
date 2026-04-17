import '../core/constants/vehicle_constants.dart';

double _expenseDouble(dynamic value, {double fallback = 0}) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

double? _expenseNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

DateTime _expenseDate(dynamic value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return DateTime.now();
  return DateTime.tryParse(raw) ?? DateTime.now();
}

DateTime? _expenseNullableDate(dynamic value) {
  final raw = value?.toString();
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

class Expense {
  final String id;
  final String userId;
  final String vehicleId;
  final CategoriaGasto categoria;
  final double valor;
  final DateTime fecha;
  final double kmAlMomento;
  final double? litrosCargados;
  final double? precioLitro;
  final double? kmRecorridos;
  final DateTime? fechaVencimiento;
  final String? nota;
  final DateTime creadoEn;

  const Expense({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.categoria,
    required this.valor,
    required this.fecha,
    required this.kmAlMomento,
    this.litrosCargados,
    this.precioLitro,
    this.kmRecorridos,
    this.fechaVencimiento,
    this.nota,
    required this.creadoEn,
  });

  factory Expense.fromMap(Map<String, dynamic> m) => Expense(
    id: m['id'],
    userId: m['user_id'],
    vehicleId: m['vehicle_id'],
    categoria: categoriaGastoFromName(m['categoria']?.toString()),
    valor: _expenseDouble(m['valor']),
    fecha: _expenseDate(m['fecha']),
    kmAlMomento: _expenseDouble(m['km_al_momento']),
    litrosCargados: _expenseNullableDouble(m['litros_cargados']),
    precioLitro: _expenseNullableDouble(m['precio_litro']),
    kmRecorridos: _expenseNullableDouble(m['km_recorridos']),
    fechaVencimiento: _expenseNullableDate(m['fecha_vencimiento']),
    nota: m['nota'],
    creadoEn: _expenseDate(m['created_at']),
  );

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'vehicle_id': vehicleId,
    'categoria': categoria.name,
    'valor': valor,
    'fecha': fecha.toIso8601String(),
    'km_al_momento': kmAlMomento,
    'litros_cargados': litrosCargados,
    'precio_litro': precioLitro,
    'km_recorridos': kmRecorridos,
    'fecha_vencimiento': fechaVencimiento?.toIso8601String(),
    'nota': nota,
  };

  bool get esCombustible => categoria.esCombustible;
}
