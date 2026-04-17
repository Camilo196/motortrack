import 'vehicle_constants.dart';

class VehicleCatalogSeed {
  static const Map<TipoVehiculo, Map<String, List<String>>> _catalog = {
    TipoVehiculo.moto: {
      'AKT': ['CR4 125', 'Dynamic Pro', 'NKD 125', 'TT 125', 'TT 150'],
      'Bajaj': ['Boxer CT 100', 'Boxer S', 'Discover 125 ST', 'Dominar 400', 'Pulsar NS 160', 'Pulsar NS 200'],
      'Hero': ['Eco Deluxe', 'Hunk 160R', 'Ignitor 125', 'Splendor', 'XPulse 200'],
      'Honda': ['CB 125F', 'CB 160F', 'CB 190R', 'Navi', 'PCX 160', 'XR 150L', 'XRE 190'],
      'Kawasaki': ['KLX 150', 'Ninja 300', 'Versys 300'],
      'KTM': ['200 Duke', '390 Duke', 'RC 200'],
      'Kymco': ['Agility Go', 'Agility RS', 'Like 125', 'Xtown 300'],
      'Royal Enfield': ['Classic 350', 'Himalayan', 'Meteor 350'],
      'Suzuki': ['Access 125', 'Gixxer 150', 'GN 125', 'V-Strom 250'],
      'TVS': ['Apache RTR 160', 'Apache RTR 200', 'Raider 125'],
      'Yamaha': ['FZ 2.0', 'FZ 25', 'MT-03', 'NMAX', 'XTZ 150', 'YBR 125Z'],
    },
    TipoVehiculo.carro: {
      'Chevrolet': ['Aveo', 'Corsa', 'Corsa Evolution', 'Cruze', 'Joy', 'Onix', 'Optra', 'Sail', 'Spark', 'Spark GT', 'Tracker'],
      'Citroen': ['C-Elysee', 'C3', 'C4 Cactus'],
      'Fiat': ['Argo', 'Cronos', 'Palio', 'Siena', 'Uno'],
      'Ford': ['EcoSport', 'Fiesta', 'Focus', 'Ka'],
      'Honda': ['City', 'Civic', 'CR-V', 'Fit'],
      'Hyundai': ['Accent', 'Elantra', 'Grand i10', 'i25', 'Tucson'],
      'Kia': ['Cerato', 'Picanto', 'Rio', 'Sportage'],
      'Mazda': ['Allegro', 'Mazda 2', 'Mazda 3', 'Mazda 6', 'CX-3', 'CX-5'],
      'Nissan': ['March', 'Sentra', 'Tiida', 'Versa', 'X-Trail'],
      'Peugeot': ['206', '207', '208', '301'],
      'Renault': ['Clio', 'Duster', 'Kwid', 'Logan', 'Megane', 'Sandero', 'Stepway', 'Twingo'],
      'Seat': ['Ibiza', 'Leon'],
      'Suzuki': ['Alto', 'Baleno', 'Swift', 'Vitara'],
      'Toyota': ['Corolla', 'Yaris'],
      'Volkswagen': ['Gol', 'Jetta', 'Polo', 'Virtus', 'Voyage'],
    },
    TipoVehiculo.taxi: {
      'Chevrolet': ['Aveo Family', 'Joy', 'Onix', 'Sail', 'Spark', 'Spark GT'],
      'Hyundai': ['Accent', 'Grand i10', 'i25'],
      'Kia': ['Cerato', 'Picanto', 'Rio'],
      'Mazda': ['Mazda 2'],
      'Nissan': ['March', 'Versa'],
      'Renault': ['Logan', 'Sandero', 'Stepway'],
      'Suzuki': ['Alto', 'Swift'],
      'Toyota': ['Corolla', 'Yaris'],
      'Volkswagen': ['Gol', 'Polo', 'Voyage'],
    },
    TipoVehiculo.camionetaPickup: {
      'Chevrolet': ['Colorado', 'D-Max', 'Luv D-Max'],
      'Foton': ['Tunland', 'Tunland G7'],
      'Ford': ['Maverick', 'Ranger'],
      'Isuzu': ['D-Max'],
      'JAC': ['T6', 'T8', 'T8 Pro'],
      'JMC': ['Vigus', 'Vigus Plus'],
      'Mazda': ['BT-50'],
      'Mitsubishi': ['L200', 'Montero Sport'],
      'Nissan': ['Frontier', 'Navara'],
      'Renault': ['Alaskan', 'Duster Oroch'],
      'Toyota': ['Fortuner', 'Hilux'],
      'Volkswagen': ['Amarok', 'Saveiro'],
    },
    TipoVehiculo.camionSencillo: {
      'Chevrolet': ['FRR', 'NHR', 'NKR', 'NLR', 'NPR', 'NQR'],
      'Foton': ['Aumark S', 'Bj', 'Ollin'],
      'Hino': ['300 Dutro', '500 Series'],
      'International': ['DuraStar', 'MV'],
      'Isuzu': ['FRR', 'NPR', 'NQR'],
      'JAC': ['1035', '1040', '1061'],
      'JMC': ['Carrying', 'Conquer'],
      'Mercedes-Benz': ['Accelo', 'Atego'],
    },
    TipoVehiculo.camionDobleTroque: {
      'Chevrolet': ['FTR', 'FVR'],
      'Foton': ['Auman', 'EST-A'],
      'Hino': ['500 FC', '500 GH'],
      'International': ['7600', 'WorkStar'],
      'JAC': ['Gallop', 'Power'],
      'Mercedes-Benz': ['Atego 1726', 'Atron'],
      'Scania': ['P310', 'P360'],
      'Volvo': ['VM 330', 'VMX'],
    },
    TipoVehiculo.mula: {
      'Freightliner': ['Cascadia', 'M2 106'],
      'International': ['LT', 'ProStar'],
      'Iveco': ['Hi-Way', 'Stralis'],
      'Kenworth': ['T680', 'T800', 'T880'],
      'Mack': ['Anthem', 'Granite'],
      'Mercedes-Benz': ['Actros'],
      'Scania': ['G410', 'R450', 'R500'],
      'Shacman': ['X3000'],
      'Sinotruk': ['Howo'],
      'Volvo': ['FH', 'FM'],
    },
  };

  static List<String> makesForTipo(TipoVehiculo tipo) {
    final source = _catalog[tipo] ?? (tipo == TipoVehiculo.taxi ? _catalog[TipoVehiculo.carro] : null);
    final makes = List<String>.from(source?.keys ?? const <String>[]);
    makes.sort();
    return makes;
  }

  static List<String> modelsFor(TipoVehiculo tipo, String marca) {
    final brands = _catalog[tipo] ??
        (tipo == TipoVehiculo.taxi ? _catalog[TipoVehiculo.carro] : null) ??
        const <String, List<String>>{};
    String? matchedBrand;
    for (final brand in brands.keys) {
      if (brand.toLowerCase() == marca.trim().toLowerCase()) {
        matchedBrand = brand;
        break;
      }
    }

    final models = List<String>.from(brands[matchedBrand] ?? const <String>[]);
    models.sort();
    return models;
  }
}
