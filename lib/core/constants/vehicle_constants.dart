TipoVehiculo tipoVehiculoFromName(String? raw) {
  final normalized = raw?.trim();
  switch (normalized) {
    case 'taxi':
      return TipoVehiculo.taxi;
    case 'camioneta':
    case 'pickup':
      return TipoVehiculo.camionetaPickup;
    case 'camion':
      return TipoVehiculo.camionSencillo;
    case 'dobleTroque':
    case 'doble_troque':
      return TipoVehiculo.camionDobleTroque;
    case 'tractomula':
    case 'tractocamion':
      return TipoVehiculo.mula;
  }

  for (final tipo in TipoVehiculo.values) {
    if (tipo.name == normalized) return tipo;
  }
  return TipoVehiculo.carro;
}

CategoriaGasto categoriaGastoFromName(String? raw) {
  final normalized = raw?.trim();
  switch (normalized) {
    case 'diesel':
      return CategoriaGasto.acpm;
    case 'seguro':
      return CategoriaGasto.seguroTodoRiesgo;
  }

  for (final categoria in CategoriaGasto.values) {
    if (categoria.name == normalized) return categoria;
  }
  return CategoriaGasto.otro;
}

enum TipoVehiculo {
  moto,
  carro,
  taxi,
  camionetaPickup,
  camionSencillo,
  camionDobleTroque,
  mula,
}

extension TipoVehiculoExt on TipoVehiculo {
  String get label {
    switch (this) {
      case TipoVehiculo.moto:
        return 'Moto';
      case TipoVehiculo.carro:
        return 'Carro';
      case TipoVehiculo.taxi:
        return 'Taxi';
      case TipoVehiculo.camionetaPickup:
        return 'Camioneta / Pickup';
      case TipoVehiculo.camionSencillo:
        return 'Camion Sencillo';
      case TipoVehiculo.camionDobleTroque:
        return 'Doble Troque';
      case TipoVehiculo.mula:
        return 'Mula / Tractocamion';
    }
  }

  String get shortLabel {
    switch (this) {
      case TipoVehiculo.moto:
        return 'Moto';
      case TipoVehiculo.carro:
        return 'Carro';
      case TipoVehiculo.taxi:
        return 'Taxi';
      case TipoVehiculo.camionetaPickup:
        return 'Pickup';
      case TipoVehiculo.camionSencillo:
        return 'Camion';
      case TipoVehiculo.camionDobleTroque:
        return 'Troque';
      case TipoVehiculo.mula:
        return 'Mula';
    }
  }

  String get emoji {
    switch (this) {
      case TipoVehiculo.moto:
        return '\u{1F3CD}\u{FE0F}';
      case TipoVehiculo.carro:
        return '\u{1F697}';
      case TipoVehiculo.taxi:
        return '\u{1F695}';
      case TipoVehiculo.camionetaPickup:
        return '\u{1F6FB}';
      case TipoVehiculo.camionSencillo:
        return '\u{1F69B}';
      case TipoVehiculo.camionDobleTroque:
        return '\u{1F69A}';
      case TipoVehiculo.mula:
        return '\u{1F69C}';
    }
  }

  bool get esPesado =>
      this == TipoVehiculo.camionSencillo ||
      this == TipoVehiculo.camionDobleTroque ||
      this == TipoVehiculo.mula;

  double get consumoInicial {
    switch (this) {
      case TipoVehiculo.moto:
        return 0.04;
      case TipoVehiculo.carro:
        return 0.09;
      case TipoVehiculo.taxi:
        return 0.1;
      case TipoVehiculo.camionetaPickup:
        return 0.11;
      case TipoVehiculo.camionSencillo:
        return 0.20;
      case TipoVehiculo.camionDobleTroque:
        return 0.28;
      case TipoVehiculo.mula:
        return 0.33;
    }
  }

  String get nhtsaVehicleType {
    switch (this) {
      case TipoVehiculo.moto:
        return 'motorcycle';
      case TipoVehiculo.carro:
      case TipoVehiculo.taxi:
        return 'car';
      case TipoVehiculo.camionetaPickup:
      case TipoVehiculo.camionSencillo:
      case TipoVehiculo.camionDobleTroque:
      case TipoVehiculo.mula:
        return 'truck';
    }
  }

  String get marcasHint {
    switch (this) {
      case TipoVehiculo.moto:
        return 'Mostraremos marcas de motos';
      case TipoVehiculo.carro:
        return 'Mostraremos marcas de carros';
      case TipoVehiculo.taxi:
        return 'Mostraremos marcas comunes para taxi';
      case TipoVehiculo.camionetaPickup:
        return 'Mostraremos marcas de pickups y camionetas';
      case TipoVehiculo.camionSencillo:
      case TipoVehiculo.camionDobleTroque:
      case TipoVehiculo.mula:
        return 'Mostraremos marcas de camiones';
    }
  }
}

enum ExpenseCategoryGroup {
  combustible,
  mantenimiento,
  documentos,
  operacion,
}

extension ExpenseCategoryGroupExt on ExpenseCategoryGroup {
  String get label {
    switch (this) {
      case ExpenseCategoryGroup.combustible:
        return 'Combustible';
      case ExpenseCategoryGroup.mantenimiento:
        return 'Mantenimiento';
      case ExpenseCategoryGroup.documentos:
        return 'Documentos';
      case ExpenseCategoryGroup.operacion:
        return 'Operacion';
    }
  }

  String get subtitle {
    switch (this) {
      case ExpenseCategoryGroup.combustible:
        return 'Tanqueos y recargas para mantener el consumo al dia.';
      case ExpenseCategoryGroup.mantenimiento:
        return 'Taller, servicio y repuestos segun el tipo de vehiculo.';
      case ExpenseCategoryGroup.documentos:
        return 'Papeles y elementos con control de vencimiento.';
      case ExpenseCategoryGroup.operacion:
        return 'Costos del viaje y gastos cotidianos del vehiculo.';
    }
  }

  String get emoji {
    switch (this) {
      case ExpenseCategoryGroup.combustible:
        return '\u26FD';
      case ExpenseCategoryGroup.mantenimiento:
        return '\u2699\uFE0F';
      case ExpenseCategoryGroup.documentos:
        return '\u{1F4CB}';
      case ExpenseCategoryGroup.operacion:
        return '\u{1F4B8}';
    }
  }
}

enum CategoriaGasto {
  gasolina,
  acpm,
  aceite,
  filtroAire,
  filtroCombustible,
  filtroHabitaculo,
  frenos,
  llantas,
  bujias,
  bateria,
  correaDistribucion,
  suspension,
  alineacionBalanceo,
  diferencial,
  cajaVelocidades,
  frenosAire,
  quintaRueda,
  intercooler,
  soat,
  tecnomecanica,
  impuestoVehicular,
  seguroTodoRiesgo,
  tarjetaOperacion,
  seguroCarga,
  planillaMovilizacion,
  extintor,
  botiquin,
  kitCarretera,
  chalecoReflectivo,
  lavada,
  parqueadero,
  peaje,
  bascula,
  estadia,
  multa,
  otro,
}

extension CategoriaGastoExt on CategoriaGasto {
  String get label {
    const labels = {
      CategoriaGasto.gasolina: 'Gasolina',
      CategoriaGasto.acpm: 'ACPM / Diesel',
      CategoriaGasto.aceite: 'Aceite',
      CategoriaGasto.filtroAire: 'Filtro de Aire',
      CategoriaGasto.filtroCombustible: 'Filtro de Combustible',
      CategoriaGasto.filtroHabitaculo: 'Filtro de Habitaculo',
      CategoriaGasto.frenos: 'Frenos',
      CategoriaGasto.llantas: 'Llantas',
      CategoriaGasto.bujias: 'Bujias',
      CategoriaGasto.bateria: 'Bateria',
      CategoriaGasto.correaDistribucion: 'Correa de Distribucion',
      CategoriaGasto.suspension: 'Suspension',
      CategoriaGasto.alineacionBalanceo: 'Alineacion / Balanceo',
      CategoriaGasto.diferencial: 'Diferencial',
      CategoriaGasto.cajaVelocidades: 'Caja de Velocidades',
      CategoriaGasto.frenosAire: 'Frenos de Aire',
      CategoriaGasto.quintaRueda: 'Quinta Rueda',
      CategoriaGasto.intercooler: 'Intercooler',
      CategoriaGasto.soat: 'SOAT',
      CategoriaGasto.tecnomecanica: 'Tecnomecanica',
      CategoriaGasto.impuestoVehicular: 'Impuesto Vehicular',
      CategoriaGasto.seguroTodoRiesgo: 'Seguro Todo Riesgo',
      CategoriaGasto.tarjetaOperacion: 'Tarjeta de Operacion',
      CategoriaGasto.seguroCarga: 'Seguro de Carga',
      CategoriaGasto.planillaMovilizacion: 'Planilla de Movilizacion',
      CategoriaGasto.extintor: 'Extintor',
      CategoriaGasto.botiquin: 'Botiquin',
      CategoriaGasto.kitCarretera: 'Kit de Carretera',
      CategoriaGasto.chalecoReflectivo: 'Chaleco Reflectivo',
      CategoriaGasto.lavada: 'Lavada',
      CategoriaGasto.parqueadero: 'Parqueadero',
      CategoriaGasto.peaje: 'Peaje',
      CategoriaGasto.bascula: 'Bascula',
      CategoriaGasto.estadia: 'Estadia',
      CategoriaGasto.multa: 'Multa',
      CategoriaGasto.otro: 'Otro',
    };
    return labels[this] ?? name;
  }

  String get emoji {
    const emojis = {
      CategoriaGasto.gasolina: '\u26FD',
      CategoriaGasto.acpm: '\u{1F6E2}\uFE0F',
      CategoriaGasto.aceite: '\u{1F529}',
      CategoriaGasto.filtroAire: '\u{1F4A8}',
      CategoriaGasto.filtroCombustible: '\u{1F53D}',
      CategoriaGasto.filtroHabitaculo: '\u{1F32C}\uFE0F',
      CategoriaGasto.frenos: '\u{1F6D1}',
      CategoriaGasto.llantas: '\u{1F6DE}',
      CategoriaGasto.bujias: '\u26A1',
      CategoriaGasto.bateria: '\u{1F50B}',
      CategoriaGasto.correaDistribucion: '\u2699\uFE0F',
      CategoriaGasto.suspension: '\u{1F527}',
      CategoriaGasto.alineacionBalanceo: '\u2696\uFE0F',
      CategoriaGasto.diferencial: '\u{1F504}',
      CategoriaGasto.cajaVelocidades: '\u{1F39B}\uFE0F',
      CategoriaGasto.frenosAire: '\u{1F4A8}',
      CategoriaGasto.quintaRueda: '\u{1F517}',
      CategoriaGasto.intercooler: '\u2744\uFE0F',
      CategoriaGasto.soat: '\u{1F4CB}',
      CategoriaGasto.tecnomecanica: '\u{1F50D}',
      CategoriaGasto.impuestoVehicular: '\u{1F3DB}\uFE0F',
      CategoriaGasto.seguroTodoRiesgo: '\u{1F6E1}\uFE0F',
      CategoriaGasto.tarjetaOperacion: '\u{1F4C7}',
      CategoriaGasto.seguroCarga: '\u{1F4E6}',
      CategoriaGasto.planillaMovilizacion: '\u{1F4C4}',
      CategoriaGasto.extintor: '\u{1F9EF}',
      CategoriaGasto.botiquin: '\u{1FA79}',
      CategoriaGasto.kitCarretera: '\u{1F9F0}',
      CategoriaGasto.chalecoReflectivo: '\u{1F97D}',
      CategoriaGasto.lavada: '\u{1F6BF}',
      CategoriaGasto.parqueadero: '\u{1F17F}\uFE0F',
      CategoriaGasto.peaje: '\u{1F6E3}\uFE0F',
      CategoriaGasto.bascula: '\u2696\uFE0F',
      CategoriaGasto.estadia: '\u{1F3E8}',
      CategoriaGasto.multa: '\u{1F6A8}',
      CategoriaGasto.otro: '\u2795',
    };
    return emojis[this] ?? '?';
  }

  bool get esCombustible =>
      this == CategoriaGasto.gasolina || this == CategoriaGasto.acpm;

  bool get requiereKilometraje =>
      esCombustible || grupo == ExpenseCategoryGroup.mantenimiento;

  ExpenseCategoryGroup get grupo {
    switch (this) {
      case CategoriaGasto.gasolina:
      case CategoriaGasto.acpm:
        return ExpenseCategoryGroup.combustible;
      case CategoriaGasto.aceite:
      case CategoriaGasto.filtroAire:
      case CategoriaGasto.filtroCombustible:
      case CategoriaGasto.filtroHabitaculo:
      case CategoriaGasto.frenos:
      case CategoriaGasto.llantas:
      case CategoriaGasto.bujias:
      case CategoriaGasto.bateria:
      case CategoriaGasto.correaDistribucion:
      case CategoriaGasto.suspension:
      case CategoriaGasto.alineacionBalanceo:
      case CategoriaGasto.diferencial:
      case CategoriaGasto.cajaVelocidades:
      case CategoriaGasto.frenosAire:
      case CategoriaGasto.quintaRueda:
      case CategoriaGasto.intercooler:
        return ExpenseCategoryGroup.mantenimiento;
      case CategoriaGasto.soat:
      case CategoriaGasto.tecnomecanica:
      case CategoriaGasto.impuestoVehicular:
      case CategoriaGasto.seguroTodoRiesgo:
      case CategoriaGasto.tarjetaOperacion:
      case CategoriaGasto.seguroCarga:
      case CategoriaGasto.planillaMovilizacion:
      case CategoriaGasto.extintor:
      case CategoriaGasto.botiquin:
      case CategoriaGasto.kitCarretera:
      case CategoriaGasto.chalecoReflectivo:
        return ExpenseCategoryGroup.documentos;
      case CategoriaGasto.lavada:
      case CategoriaGasto.parqueadero:
      case CategoriaGasto.peaje:
      case CategoriaGasto.bascula:
      case CategoriaGasto.estadia:
      case CategoriaGasto.multa:
      case CategoriaGasto.otro:
        return ExpenseCategoryGroup.operacion;
    }
  }

  String get helperText {
    switch (grupo) {
      case ExpenseCategoryGroup.combustible:
        return 'Tanqueos y recargas';
      case ExpenseCategoryGroup.mantenimiento:
        return 'Taller, servicio o repuesto';
      case ExpenseCategoryGroup.documentos:
        return tieneVencimiento
            ? 'Necesita fecha de vencimiento'
            : 'Control documental';
      case ExpenseCategoryGroup.operacion:
        return 'Costo operativo';
    }
  }

  bool get tieneVencimiento => [
        CategoriaGasto.soat,
        CategoriaGasto.tecnomecanica,
        CategoriaGasto.impuestoVehicular,
        CategoriaGasto.seguroTodoRiesgo,
        CategoriaGasto.tarjetaOperacion,
        CategoriaGasto.seguroCarga,
        CategoriaGasto.extintor,
        CategoriaGasto.botiquin,
      ].contains(this);
}

class VehicleCategories {
  static List<CategoriaGasto> forTipo(TipoVehiculo tipo) {
    switch (tipo) {
      case TipoVehiculo.moto:
        return [
          CategoriaGasto.gasolina,
          CategoriaGasto.aceite,
          CategoriaGasto.filtroAire,
          CategoriaGasto.frenos,
          CategoriaGasto.llantas,
          CategoriaGasto.bujias,
          CategoriaGasto.bateria,
          CategoriaGasto.suspension,
          CategoriaGasto.soat,
          CategoriaGasto.tecnomecanica,
          CategoriaGasto.impuestoVehicular,
          CategoriaGasto.lavada,
          CategoriaGasto.parqueadero,
          CategoriaGasto.multa,
          CategoriaGasto.otro,
        ];
      case TipoVehiculo.carro:
        return [
          CategoriaGasto.gasolina,
          CategoriaGasto.aceite,
          CategoriaGasto.filtroAire,
          CategoriaGasto.filtroCombustible,
          CategoriaGasto.filtroHabitaculo,
          CategoriaGasto.frenos,
          CategoriaGasto.llantas,
          CategoriaGasto.bujias,
          CategoriaGasto.bateria,
          CategoriaGasto.correaDistribucion,
          CategoriaGasto.suspension,
          CategoriaGasto.alineacionBalanceo,
          CategoriaGasto.soat,
          CategoriaGasto.tecnomecanica,
          CategoriaGasto.impuestoVehicular,
          CategoriaGasto.seguroTodoRiesgo,
          CategoriaGasto.extintor,
          CategoriaGasto.botiquin,
          CategoriaGasto.kitCarretera,
          CategoriaGasto.chalecoReflectivo,
          CategoriaGasto.lavada,
          CategoriaGasto.parqueadero,
          CategoriaGasto.peaje,
          CategoriaGasto.multa,
          CategoriaGasto.otro,
        ];
      case TipoVehiculo.taxi:
        return [
          CategoriaGasto.gasolina,
          CategoriaGasto.aceite,
          CategoriaGasto.filtroAire,
          CategoriaGasto.filtroCombustible,
          CategoriaGasto.filtroHabitaculo,
          CategoriaGasto.frenos,
          CategoriaGasto.llantas,
          CategoriaGasto.bujias,
          CategoriaGasto.bateria,
          CategoriaGasto.correaDistribucion,
          CategoriaGasto.suspension,
          CategoriaGasto.alineacionBalanceo,
          CategoriaGasto.soat,
          CategoriaGasto.tecnomecanica,
          CategoriaGasto.impuestoVehicular,
          CategoriaGasto.seguroTodoRiesgo,
          CategoriaGasto.tarjetaOperacion,
          CategoriaGasto.extintor,
          CategoriaGasto.botiquin,
          CategoriaGasto.kitCarretera,
          CategoriaGasto.chalecoReflectivo,
          CategoriaGasto.lavada,
          CategoriaGasto.parqueadero,
          CategoriaGasto.peaje,
          CategoriaGasto.multa,
          CategoriaGasto.otro,
        ];
      case TipoVehiculo.camionetaPickup:
        return [
          CategoriaGasto.gasolina,
          CategoriaGasto.acpm,
          CategoriaGasto.aceite,
          CategoriaGasto.filtroAire,
          CategoriaGasto.filtroCombustible,
          CategoriaGasto.filtroHabitaculo,
          CategoriaGasto.frenos,
          CategoriaGasto.llantas,
          CategoriaGasto.bateria,
          CategoriaGasto.suspension,
          CategoriaGasto.alineacionBalanceo,
          CategoriaGasto.soat,
          CategoriaGasto.tecnomecanica,
          CategoriaGasto.impuestoVehicular,
          CategoriaGasto.seguroTodoRiesgo,
          CategoriaGasto.extintor,
          CategoriaGasto.botiquin,
          CategoriaGasto.kitCarretera,
          CategoriaGasto.chalecoReflectivo,
          CategoriaGasto.lavada,
          CategoriaGasto.parqueadero,
          CategoriaGasto.peaje,
          CategoriaGasto.multa,
          CategoriaGasto.otro,
        ];
      case TipoVehiculo.camionSencillo:
        return [
          CategoriaGasto.acpm,
          CategoriaGasto.aceite,
          CategoriaGasto.filtroAire,
          CategoriaGasto.filtroCombustible,
          CategoriaGasto.frenos,
          CategoriaGasto.frenosAire,
          CategoriaGasto.llantas,
          CategoriaGasto.bateria,
          CategoriaGasto.suspension,
          CategoriaGasto.alineacionBalanceo,
          CategoriaGasto.diferencial,
          CategoriaGasto.cajaVelocidades,
          CategoriaGasto.intercooler,
          CategoriaGasto.soat,
          CategoriaGasto.tecnomecanica,
          CategoriaGasto.impuestoVehicular,
          CategoriaGasto.seguroTodoRiesgo,
          CategoriaGasto.tarjetaOperacion,
          CategoriaGasto.planillaMovilizacion,
          CategoriaGasto.extintor,
          CategoriaGasto.botiquin,
          CategoriaGasto.chalecoReflectivo,
          CategoriaGasto.lavada,
          CategoriaGasto.peaje,
          CategoriaGasto.bascula,
          CategoriaGasto.estadia,
          CategoriaGasto.multa,
          CategoriaGasto.otro,
        ];
      case TipoVehiculo.camionDobleTroque:
        return [
          CategoriaGasto.acpm,
          CategoriaGasto.aceite,
          CategoriaGasto.filtroAire,
          CategoriaGasto.filtroCombustible,
          CategoriaGasto.frenos,
          CategoriaGasto.frenosAire,
          CategoriaGasto.llantas,
          CategoriaGasto.bateria,
          CategoriaGasto.suspension,
          CategoriaGasto.alineacionBalanceo,
          CategoriaGasto.diferencial,
          CategoriaGasto.cajaVelocidades,
          CategoriaGasto.intercooler,
          CategoriaGasto.soat,
          CategoriaGasto.tecnomecanica,
          CategoriaGasto.impuestoVehicular,
          CategoriaGasto.seguroTodoRiesgo,
          CategoriaGasto.tarjetaOperacion,
          CategoriaGasto.seguroCarga,
          CategoriaGasto.planillaMovilizacion,
          CategoriaGasto.extintor,
          CategoriaGasto.botiquin,
          CategoriaGasto.chalecoReflectivo,
          CategoriaGasto.lavada,
          CategoriaGasto.peaje,
          CategoriaGasto.bascula,
          CategoriaGasto.estadia,
          CategoriaGasto.multa,
          CategoriaGasto.otro,
        ];
      case TipoVehiculo.mula:
        return [
          CategoriaGasto.acpm,
          CategoriaGasto.aceite,
          CategoriaGasto.filtroAire,
          CategoriaGasto.filtroCombustible,
          CategoriaGasto.frenos,
          CategoriaGasto.frenosAire,
          CategoriaGasto.llantas,
          CategoriaGasto.bateria,
          CategoriaGasto.suspension,
          CategoriaGasto.diferencial,
          CategoriaGasto.cajaVelocidades,
          CategoriaGasto.quintaRueda,
          CategoriaGasto.intercooler,
          CategoriaGasto.soat,
          CategoriaGasto.tecnomecanica,
          CategoriaGasto.impuestoVehicular,
          CategoriaGasto.seguroTodoRiesgo,
          CategoriaGasto.tarjetaOperacion,
          CategoriaGasto.seguroCarga,
          CategoriaGasto.planillaMovilizacion,
          CategoriaGasto.extintor,
          CategoriaGasto.botiquin,
          CategoriaGasto.chalecoReflectivo,
          CategoriaGasto.lavada,
          CategoriaGasto.peaje,
          CategoriaGasto.bascula,
          CategoriaGasto.estadia,
          CategoriaGasto.multa,
          CategoriaGasto.otro,
        ];
    }
  }

  static Map<ExpenseCategoryGroup, List<CategoriaGasto>> groupedForTipo(
    TipoVehiculo tipo,
  ) {
    final categories = forTipo(tipo);
    final grouped = <ExpenseCategoryGroup, List<CategoriaGasto>>{};

    for (final group in ExpenseCategoryGroup.values) {
      final items =
          categories.where((category) => category.grupo == group).toList();
      if (items.isNotEmpty) {
        grouped[group] = items;
      }
    }

    return grouped;
  }
}

class MaintenanceDefaults {
  static Map<CategoriaGasto, Map<String, int>> forTipo(TipoVehiculo tipo) {
    final aceiteKm = switch (tipo) {
      TipoVehiculo.moto => 4000,
      TipoVehiculo.carro => 8000,
      TipoVehiculo.taxi => 6000,
      TipoVehiculo.camionetaPickup => 10000,
      TipoVehiculo.camionSencillo => 16000,
      TipoVehiculo.camionDobleTroque => 22000,
      TipoVehiculo.mula => 25000,
    };
    final aceiteDias = switch (tipo) {
      TipoVehiculo.moto => 180,
      TipoVehiculo.taxi => 180,
      TipoVehiculo.camionSencillo => 180,
      TipoVehiculo.camionDobleTroque => 180,
      TipoVehiculo.mula => 180,
      _ => 180,
    };
    final filtroAireKm = switch (tipo) {
      TipoVehiculo.moto => 8000,
      TipoVehiculo.taxi => 12000,
      TipoVehiculo.camionetaPickup => 18000,
      TipoVehiculo.camionSencillo => 20000,
      TipoVehiculo.camionDobleTroque => 25000,
      TipoVehiculo.mula => 30000,
      _ => 15000,
    };
    final frenosKm = switch (tipo) {
      TipoVehiculo.moto => 15000,
      TipoVehiculo.taxi => 25000,
      TipoVehiculo.camionetaPickup => 35000,
      TipoVehiculo.camionSencillo => 40000,
      TipoVehiculo.camionDobleTroque => 45000,
      TipoVehiculo.mula => 50000,
      _ => 30000,
    };
    final llantasKm = switch (tipo) {
      TipoVehiculo.moto => 18000,
      TipoVehiculo.taxi => 40000,
      TipoVehiculo.camionetaPickup => 50000,
      TipoVehiculo.camionSencillo => 60000,
      TipoVehiculo.camionDobleTroque => 70000,
      TipoVehiculo.mula => 80000,
      _ => 45000,
    };
    final suspensionKm = switch (tipo) {
      TipoVehiculo.moto => 20000,
      TipoVehiculo.taxi => 30000,
      TipoVehiculo.camionetaPickup => 45000,
      TipoVehiculo.camionSencillo => 50000,
      TipoVehiculo.camionDobleTroque => 60000,
      TipoVehiculo.mula => 70000,
      _ => 40000,
    };

    final defaults = <CategoriaGasto, Map<String, int>>{
      CategoriaGasto.aceite: {
        'km': aceiteKm,
        'dias': aceiteDias,
      },
      CategoriaGasto.filtroAire: {
        'km': filtroAireKm,
        'dias': 365,
      },
      CategoriaGasto.filtroCombustible: {
        'km': tipo.esPesado ? 30000 : (tipo == TipoVehiculo.taxi ? 25000 : 30000),
        'dias': 365,
      },
      CategoriaGasto.filtroHabitaculo: {
        'km': tipo == TipoVehiculo.taxi ? 12000 : (tipo == TipoVehiculo.camionetaPickup ? 18000 : 15000),
        'dias': 365,
      },
      CategoriaGasto.frenos: {
        'km': frenosKm,
        'dias': tipo == TipoVehiculo.moto ? 365 : 730,
      },
      CategoriaGasto.llantas: {
        'km': llantasKm,
        'dias': 1460,
      },
      CategoriaGasto.bujias: {
        'km': tipo == TipoVehiculo.taxi ? 25000 : (tipo == TipoVehiculo.moto ? 12000 : 30000),
        'dias': 730,
      },
      CategoriaGasto.bateria: {'km': 0, 'dias': 730},
      CategoriaGasto.correaDistribucion: {
        'km': tipo == TipoVehiculo.taxi ? 50000 : 60000,
        'dias': 1825,
      },
      CategoriaGasto.suspension: {
        'km': suspensionKm,
        'dias': 730,
      },
      CategoriaGasto.alineacionBalanceo: {
        'km': tipo == TipoVehiculo.taxi ? 8000 : (tipo.esPesado ? 15000 : 10000),
        'dias': 365,
      },
      CategoriaGasto.diferencial: {
        'km': tipo == TipoVehiculo.mula ? 60000 : 50000,
        'dias': 730,
      },
      CategoriaGasto.cajaVelocidades: {
        'km': tipo.esPesado ? 70000 : 60000,
        'dias': 730,
      },
      CategoriaGasto.frenosAire: {'km': 30000, 'dias': 365},
      CategoriaGasto.quintaRueda: {'km': 40000, 'dias': 365},
      CategoriaGasto.intercooler: {
        'km': tipo == TipoVehiculo.mula ? 70000 : 50000,
        'dias': 730,
      },
      CategoriaGasto.soat: {'km': 0, 'dias': 365},
      CategoriaGasto.tecnomecanica: {'km': 0, 'dias': 365},
      CategoriaGasto.impuestoVehicular: {'km': 0, 'dias': 365},
      CategoriaGasto.seguroTodoRiesgo: {'km': 0, 'dias': 365},
      CategoriaGasto.tarjetaOperacion: {'km': 0, 'dias': 365},
      CategoriaGasto.seguroCarga: {'km': 0, 'dias': 365},
      CategoriaGasto.extintor: {'km': 0, 'dias': 365},
      CategoriaGasto.botiquin: {'km': 0, 'dias': 365},
    };

    final available = VehicleCategories.forTipo(tipo).toSet();
    defaults.removeWhere((category, _) => !available.contains(category));
    return defaults;
  }
}
