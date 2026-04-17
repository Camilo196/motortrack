import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/vehicle_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/format_utils.dart';
import '../../models/expense_model.dart';
import '../../models/vehicle_model.dart';
import '../../services/app_refresh_service.dart';
import '../../services/auth_service.dart';
import '../../services/vehicle_service.dart';
import '../../services/expense_service.dart';
import '../../services/reminder_service.dart';
import '../../widgets/common/mt_widgets.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final String? vehicleId;
  const AddExpenseScreen({super.key, this.vehicleId});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _valor = TextEditingController();
  final _litros = TextEditingController();
  final _kmActual = TextEditingController();
  final _kmRecorr = TextEditingController();
  final _nota = TextEditingController();
  final _form = GlobalKey<FormState>();

  CategoriaGasto _categoria = CategoriaGasto.gasolina;
  String? _vehicleId;
  String? _vehicleDefaultsAppliedFor;
  DateTime _fecha = DateTime.now();
  DateTime? _fechaVencimiento;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _vehicleId = widget.vehicleId;
  }

  void _closeScreen() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.home);
  }

  String _normalizeNumber(String value) {
    var normalized = value.trim().replaceAll(' ', '');
    if (normalized.contains(',') && normalized.contains('.')) {
      normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
    } else {
      normalized = normalized.replaceAll(',', '.');
    }
    return normalized;
  }

  double? _parseText(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return double.tryParse(_normalizeNumber(value));
  }

  double? _parseController(TextEditingController controller) {
    return _parseText(controller.text);
  }

  Vehicle? _resolveVehicle(List<Vehicle> vehicles, String? vehicleId) {
    for (final vehicle in vehicles) {
      if (vehicle.id == vehicleId) return vehicle;
    }
    if (vehicles.isEmpty) return null;
    return vehicles.first;
  }

  void _applyVehicleDefaults(Vehicle? vehicle) {
    if (vehicle == null) return;

    final allowedCategories = VehicleCategories.forTipo(vehicle.tipo);
    final nextCategory = allowedCategories.contains(_categoria) ? _categoria : allowedCategories.first;
    final shouldResetKm = _vehicleDefaultsAppliedFor != vehicle.id || _kmActual.text.trim().isEmpty;
    final shouldSync = _vehicleId != vehicle.id || nextCategory != _categoria || shouldResetKm;

    if (!shouldSync) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _vehicleId = vehicle.id;
        _categoria = nextCategory;
        if (shouldResetKm) {
          _kmActual.text = vehicle.kmActuales.toStringAsFixed(0);
        }
        _vehicleDefaultsAppliedFor = vehicle.id;
      });
    });
  }

  Future<void> _pickExpenseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime.now().subtract(const Duration(days: 3650)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _fecha = picked);
    }
  }

  Future<void> _pickExpirationDate() async {
    final initial = _fechaVencimiento ?? DateTime.now().add(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _fechaVencimiento = picked);
    }
  }

  void _selectVehicle(String? vehicleId, List<Vehicle> vehicles) {
    final vehicle = _resolveVehicle(vehicles, vehicleId);
    if (vehicle == null) return;

    final allowedCategories = VehicleCategories.forTipo(vehicle.tipo);
    setState(() {
      _vehicleId = vehicle.id;
      _categoria = allowedCategories.contains(_categoria) ? _categoria : allowedCategories.first;
      _kmActual.text = vehicle.kmActuales.toStringAsFixed(0);
      _vehicleDefaultsAppliedFor = vehicle.id;
    });
  }

  void _selectGroup(
    ExpenseCategoryGroup group,
    Map<ExpenseCategoryGroup, List<CategoriaGasto>> groupedCategories,
    Vehicle? selectedVehicle,
  ) {
    final categories = groupedCategories[group];
    if (categories == null || categories.isEmpty) return;

    final nextCategory = categories.contains(_categoria) ? _categoria : categories.first;
    _setCategoria(nextCategory.grupo == group ? nextCategory : categories.first, vehicle: selectedVehicle);
  }

  void _setCategoria(CategoriaGasto categoria, {Vehicle? vehicle}) {
    setState(() {
      _categoria = categoria;

      if (!categoria.esCombustible) {
        _litros.clear();
        _kmRecorr.clear();
      }

      if (!categoria.tieneVencimiento) {
        _fechaVencimiento = null;
      }

      if (!categoria.requiereKilometraje && vehicle != null) {
        _kmActual.text = vehicle.kmActuales.toStringAsFixed(0);
      }
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;

    final vehicles = ref.read(vehiclesProvider).valueOrNull ?? [];
    final vehicle = _resolveVehicle(vehicles, _vehicleId);
    if (vehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona un vehiculo')));
      return;
    }

    final valor = _parseController(_valor);
    final requiereKilometraje = _categoria.requiereKilometraje;
    final kmIngresado = _parseController(_kmActual);
    final litros = _parseController(_litros);
    final kmRecorridosIngresados = _parseController(_kmRecorr);

    if (valor == null || valor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa un valor valido')));
      return;
    }
    if (requiereKilometraje && (kmIngresado == null || kmIngresado < vehicle.kmActuales)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('El kilometraje no puede ser menor a ${vehicle.kmActuales.toStringAsFixed(0)} km')),
      );
      return;
    }
    if (_categoria.esCombustible && (litros == null || litros <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingresa los litros cargados')));
      return;
    }
    if (_categoria.tieneVencimiento && _fechaVencimiento == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona la fecha de vencimiento')));
      return;
    }

    setState(() => _saving = true);
    try {
      final userId = ref.read(currentUserIdProvider);
      final kmActual = requiereKilometraje ? kmIngresado! : vehicle.kmActuales;
      final kmRecorridos = kmRecorridosIngresados ??
          (_categoria.esCombustible && kmActual > vehicle.kmActuales ? kmActual - vehicle.kmActuales : null);

      final expense = Expense(
        id: const Uuid().v4(),
        userId: userId,
        vehicleId: vehicle.id,
        categoria: _categoria,
        valor: valor,
        fecha: _fecha,
        kmAlMomento: kmActual,
        litrosCargados: litros,
        precioLitro: litros != null && litros > 0 ? valor / litros : null,
        kmRecorridos: kmRecorridos,
        fechaVencimiento: _fechaVencimiento,
        nota: _nota.text.trim().isNotEmpty ? _nota.text.trim() : null,
        creadoEn: DateTime.now(),
      );

      await ref.read(expenseServiceProvider).createExpense(expense, vehicle: vehicle);
      try {
        await ref.read(reminderServiceProvider).marcarCategoriaComoAtendida(
          vehicleId: vehicle.id,
          categoria: _categoria,
          kmActuales: kmActual,
          fechaVencimiento: _fechaVencimiento,
          fechaReferencia: _fecha,
        );
      } catch (_) {}

      bumpAppRefresh(ref);
      if (mounted) _closeScreen();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _valor.dispose();
    _litros.dispose();
    _kmActual.dispose();
    _kmRecorr.dispose();
    _nota.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final vehicles = vehiclesAsync.valueOrNull ?? [];
    final vehiclesError = vehiclesAsync.hasError ? vehiclesAsync.asError!.error : null;
    final isVehiclesLoading = vehiclesAsync is AsyncLoading;
    final selectedVehicle = _resolveVehicle(vehicles, _vehicleId);
    _applyVehicleDefaults(selectedVehicle);

    final groupedCategories = selectedVehicle != null
        ? VehicleCategories.groupedForTipo(selectedVehicle.tipo)
        : <ExpenseCategoryGroup, List<CategoriaGasto>>{};
    final activeGroup = _categoria.grupo;
    final activeCategories = groupedCategories[activeGroup] ??
        (groupedCategories.isNotEmpty ? groupedCategories.values.first : const <CategoriaGasto>[]);

    final valorActual = _parseController(_valor);
    final litrosActual = _parseController(_litros);
    final kmActualDigitado = _parseController(_kmActual);
    final precioPorLitro = valorActual != null && litrosActual != null && litrosActual > 0
        ? valorActual / litrosActual
        : null;
    final kmSugeridos = selectedVehicle != null &&
            kmActualDigitado != null &&
            kmActualDigitado > selectedVehicle.kmActuales
        ? kmActualDigitado - selectedVehicle.kmActuales
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _closeScreen,
        ),
        title: const Text('Registrar Gasto'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
      body: SafeArea(
        child: isVehiclesLoading && vehicles.isEmpty
            ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
            : vehiclesError != null && mtIsSchemaMissingError(vehiclesError)
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: const [
                      MtSchemaMissingState(
                        title: 'No podemos registrar gastos todavia',
                        subtitle:
                            'La tabla vehicles no existe en este proyecto de Supabase. Ejecuta supabase_schema.sql en Supabase > SQL Editor y vuelve a abrir la app.',
                      ),
                    ],
                  )
                : vehiclesError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text('Error: $vehiclesError'),
                        ),
                      )
            : vehicles.isEmpty
                ? MtEmptyState(
                    emoji: '\u{1F698}',
                    title: 'Primero agrega un vehiculo',
                    subtitle: 'Necesitamos asociar el gasto a un vehiculo para mantener el historial ordenado.',
                    buttonLabel: 'AGREGAR VEHICULO',
                    onButton: () => context.push(AppRoutes.addVehicle),
                  )
                : Form(
                    key: _form,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        _buildHeroCard(selectedVehicle, activeGroup),
                        const SizedBox(height: 24),
                        _buildVehicleSection(vehicles, selectedVehicle),
                        const SizedBox(height: 24),
                        _buildCategorySection(
                          groupedCategories,
                          activeGroup,
                          activeCategories,
                          selectedVehicle,
                        ),
                        const SizedBox(height: 24),
                        _buildDetailSection(selectedVehicle),
                        if (_categoria.esCombustible) ...[
                          const SizedBox(height: 24),
                          _buildFuelSection(selectedVehicle, precioPorLitro, kmSugeridos),
                        ],
                        if (_categoria.tieneVencimiento) ...[
                          const SizedBox(height: 24),
                          _buildExpirationSection(),
                        ],
                        const SizedBox(height: 24),
                        _buildNoteSection(),
                        const SizedBox(height: 24),
                        _buildSummarySection(selectedVehicle, valorActual),
                        const SizedBox(height: 18),
                        MtButton(
                          label: 'GUARDAR ${_categoria.label.toUpperCase()}',
                          onPressed: _save,
                          loading: _saving,
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeroCard(Vehicle? selectedVehicle, ExpenseCategoryGroup activeGroup) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [
            _groupColor(activeGroup).withValues(alpha: 0.22),
            AppColors.card,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Registrar ${_categoria.label.toLowerCase()}',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Organizamos los gastos por frentes para que sea mas rapido encontrar la categoria correcta y mantener tus recordatorios al dia.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoPill(
                icon: selectedVehicle?.tipo.emoji ?? '\u{1F697}',
                label: selectedVehicle?.displayName ?? 'Sin vehiculo',
              ),
              _InfoPill(
                icon: '\u{1F4C5}',
                label: DateUtils2.formatDate(_fecha),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSection(List<Vehicle> vehicles, Vehicle? selectedVehicle) {
    return MtSection(
      title: 'VEHICULO',
      child: DropdownButtonFormField<String>(
        initialValue: selectedVehicle?.id,
        dropdownColor: AppColors.card,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        decoration: const InputDecoration(labelText: 'Selecciona vehiculo'),
        items: vehicles
            .map(
              (vehicle) => DropdownMenuItem(
                value: vehicle.id,
                child: Text('${vehicle.tipo.emoji}  ${vehicle.displayName}'),
              ),
            )
            .toList(),
        onChanged: (vehicleId) => _selectVehicle(vehicleId, vehicles),
        validator: (value) => value == null ? 'Selecciona un vehiculo' : null,
      ),
    );
  }

  Widget _buildCategorySection(
    Map<ExpenseCategoryGroup, List<CategoriaGasto>> groupedCategories,
    ExpenseCategoryGroup activeGroup,
    List<CategoriaGasto> activeCategories,
    Vehicle? selectedVehicle,
  ) {
    return MtSection(
      title: 'TIPO DE GASTO',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: groupedCategories.keys
                .map(
                  (group) => _ExpenseGroupChip(
                    group: group,
                    selected: group == activeGroup,
                    onTap: () => _selectGroup(group, groupedCategories, selectedVehicle),
                  ),
                )
                .toList(),
          ),
          if (groupedCategories.isNotEmpty) ...[
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: MtCard(
                key: ValueKey(activeGroup.name),
                color: _groupColor(activeGroup).withValues(alpha: 0.08),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${activeGroup.emoji} ${activeGroup.label}',
                      style: const TextStyle(
                        fontFamily: 'Syne',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activeGroup.subtitle,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeCategories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 430 ? 3 : 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.34,
              ),
              itemBuilder: (context, index) {
                final category = activeCategories[index];
                return _ExpenseCategoryTile(
                  category: category,
                  selected: category == _categoria,
                  highlight: _groupColor(activeGroup),
                  onTap: () => _setCategoria(category, vehicle: selectedVehicle),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailSection(Vehicle? selectedVehicle) {
    final requiereKilometraje = _categoria.requiereKilometraje;

    return MtSection(
      title: 'DETALLE',
      child: Column(
        children: [
          TextFormField(
            controller: _valor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              fontFamily: 'Syne',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.accent,
            ),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              labelText: 'Valor en pesos',
              prefixText: '\$ ',
            ),
            validator: (value) {
              final parsed = _parseText(value);
              if (parsed == null || parsed <= 0) return 'Ingresa un valor valido';
              return null;
            },
          ),
          const SizedBox(height: 12),
          MtCard(
            onTap: _pickExpenseDate,
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.card2,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.calendar_today_outlined, color: AppColors.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fecha del gasto',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateUtils2.formatDate(_fecha),
                        style: const TextStyle(
                          fontFamily: 'Syne',
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (requiereKilometraje)
            TextFormField(
              controller: _kmActual,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Kilometraje al momento del gasto',
                suffixText: 'km',
                helperText: selectedVehicle == null
                    ? null
                    : 'Ultimo kilometraje guardado: ${selectedVehicle.kmActuales.toStringAsFixed(0)} km',
              ),
              validator: (value) {
                final parsed = _parseText(value);
                if (parsed == null || parsed < 0) return 'Ingresa un kilometraje valido';
                if (selectedVehicle != null && parsed < selectedVehicle.kmActuales) {
                  return 'No puede ser menor a ${selectedVehicle.kmActuales.toStringAsFixed(0)} km';
                }
                return null;
              },
            )
          else
            MtCard(
              color: AppColors.card2,
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.route_outlined, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kilometraje no requerido',
                          style: TextStyle(
                            fontFamily: 'Syne',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selectedVehicle == null
                              ? 'Usaremos el kilometraje actual del vehiculo.'
                              : 'Usaremos ${selectedVehicle.kmActuales.toStringAsFixed(0)} km para este registro.',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFuelSection(Vehicle? selectedVehicle, double? precioPorLitro, double? kmSugeridos) {
    return MtSection(
      title: 'DATOS DE RECARGA',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _litros,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Litros cargados',
                    suffixText: 'L',
                  ),
                  validator: (value) {
                    final parsed = _parseText(value);
                    if (_categoria.esCombustible && (parsed == null || parsed <= 0)) {
                      return 'Requerido';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _kmRecorr,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Km recorridos',
                    suffixText: 'km',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final parsed = _parseText(value);
                    if (parsed == null || parsed <= 0) return 'Numero invalido';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MtCard(
            color: AppColors.card2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resumen de combustible',
                  style: TextStyle(
                    fontFamily: 'Syne',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                if (precioPorLitro != null)
                  Text(
                    'Precio estimado por litro: ${CurrencyUtils.format(precioPorLitro)}',
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
                  ),
                if (kmSugeridos != null && _kmRecorr.text.trim().isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Si dejas vacio los km recorridos, usaremos ${kmSugeridos.toStringAsFixed(0)} km segun el odometro.',
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    selectedVehicle?.calibrado == true
                        ? 'Tu vehiculo ya esta calibrado. Si no recuerdas la distancia, la app puede estimarla.'
                        : 'Con tres recargas bien registradas la app deja calibrado el consumo automaticamente.',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpirationSection() {
    return MtSection(
      title: 'VENCIMIENTO',
      child: MtCard(
        onTap: _pickExpirationDate,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.card2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.calendar_today_outlined, color: AppColors.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fecha de vencimiento',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _fechaVencimiento != null
                        ? DateUtils2.formatDate(_fechaVencimiento!)
                        : 'Selecciona una fecha',
                    style: const TextStyle(
                      fontFamily: 'Syne',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteSection() {
    return MtSection(
      title: 'NOTA',
      child: TextFormField(
        controller: _nota,
        decoration: const InputDecoration(
          labelText: 'Observacion opcional',
          prefixIcon: Icon(Icons.notes_outlined, color: AppColors.textMuted),
        ),
        maxLines: 3,
      ),
    );
  }

  Widget _buildSummarySection(Vehicle? selectedVehicle, double? valorActual) {
    return MtCard(
      color: AppColors.card2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Asi quedara el registro',
            style: TextStyle(
              fontFamily: 'Syne',
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_categoria.emoji} ${_categoria.label}',
            style: const TextStyle(
              fontFamily: 'Syne',
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            selectedVehicle == null
                ? 'Sin vehiculo seleccionado'
                : '${selectedVehicle.tipo.label} - ${selectedVehicle.displayName}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          if (valorActual != null) ...[
            const SizedBox(height: 8),
            Text(
              CurrencyUtils.format(valorActual),
              style: const TextStyle(
                fontFamily: 'Syne',
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: AppColors.accent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Color _groupColor(ExpenseCategoryGroup group) {
  switch (group) {
    case ExpenseCategoryGroup.combustible:
      return AppColors.accent;
    case ExpenseCategoryGroup.mantenimiento:
      return AppColors.green;
    case ExpenseCategoryGroup.documentos:
      return AppColors.purple;
    case ExpenseCategoryGroup.operacion:
      return AppColors.accentOrange;
  }
}

class _InfoPill extends StatelessWidget {
  final String icon;
  final String label;

  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseGroupChip extends StatelessWidget {
  final ExpenseCategoryGroup group;
  final bool selected;
  final VoidCallback onTap;

  const _ExpenseGroupChip({
    required this.group,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _groupColor(group);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.18) : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(group.emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(
              group.label,
              style: TextStyle(
                color: selected ? accent : AppColors.textMuted,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseCategoryTile extends StatelessWidget {
  final CategoriaGasto category;
  final bool selected;
  final Color highlight;
  final VoidCallback onTap;

  const _ExpenseCategoryTile({
    required this.category,
    required this.selected,
    required this.highlight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? highlight.withValues(alpha: 0.16) : AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? highlight : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 20)),
              const Spacer(),
              Text(
                category.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Syne',
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                category.helperText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? highlight : AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
