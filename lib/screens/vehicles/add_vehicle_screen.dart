import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/vehicle_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../models/vehicle_model.dart';
import '../../services/auth_service.dart';
import '../../services/app_refresh_service.dart';
import '../../services/nhtsa_service.dart';
import '../../services/reminder_service.dart';
import '../../services/vehicle_catalog_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/common/mt_widgets.dart';

class AddVehicleScreen extends ConsumerStatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  ConsumerState<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends ConsumerState<AddVehicleScreen> {
  final _placa = TextEditingController();
  final _km = TextEditingController();
  final _form = GlobalKey<FormState>();

  TipoVehiculo _tipo = TipoVehiculo.carro;
  String? _marca;
  String? _modelo;
  int? _anio;
  List<String> _marcas = [];
  List<String> _modelos = [];
  bool _loadingMarcas = false;
  bool _loadingModelos = false;
  bool _saving = false;
  int _makeRequestVersion = 0;
  int _modelRequestVersion = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadMarcas();
      }
    });
  }

  void _closeScreen() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.home);
  }

  void _selectTipo(TipoVehiculo tipo) {
    if (_tipo == tipo) return;
    setState(() {
      _tipo = tipo;
      _marca = null;
      _modelo = null;
      _marcas = [];
      _modelos = [];
      _loadingMarcas = false;
      _loadingModelos = false;
    });
    _makeRequestVersion++;
    _modelRequestVersion++;
    _loadMarcas();
  }

  Future<void> _loadMarcas() async {
    final requestVersion = ++_makeRequestVersion;
    final requestType = _tipo;
    setState(() => _loadingMarcas = true);
    try {
      final marcas = await ref.read(vehicleCatalogServiceProvider).getMarcas(requestType);
      if (!mounted) return;
      if (requestVersion != _makeRequestVersion || requestType != _tipo) return;
      setState(() => _marcas = marcas);
    } catch (_) {
      if (!mounted) return;
      if (requestVersion != _makeRequestVersion || requestType != _tipo) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudieron cargar las marcas. Intenta de nuevo.'),
        ),
      );
    } finally {
      if (mounted && requestVersion == _makeRequestVersion) {
        setState(() => _loadingMarcas = false);
      }
    }
  }

  Future<void> _loadModelos(String marca) async {
    final requestVersion = ++_modelRequestVersion;
    final requestType = _tipo;
    final requestMake = marca;
    setState(() {
      _loadingModelos = true;
      _modelos = [];
      _modelo = null;
    });

    try {
      final modelos = await ref.read(vehicleCatalogServiceProvider).getModelos(requestType, requestMake);
      if (!mounted) return;
      if (requestVersion != _modelRequestVersion ||
          requestType != _tipo ||
          requestMake != _marca) {
        return;
      }
      setState(() => _modelos = modelos);
    } catch (_) {
      if (!mounted) return;
      if (requestVersion != _modelRequestVersion ||
          requestType != _tipo ||
          requestMake != _marca) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudieron cargar los modelos. Intenta de nuevo.'),
        ),
      );
    } finally {
      if (mounted && requestVersion == _modelRequestVersion) {
        setState(() => _loadingModelos = false);
      }
    }
  }

  Future<void> _selectMarca() async {
    if (_marcas.isEmpty) {
      await _loadMarcas();
    }
    if (_loadingMarcas) return;

    final selected = await _showSearchSelector(
      title: 'Selecciona marca de ${_tipo.shortLabel.toLowerCase()}',
      items: _marcas,
      selected: _marca,
      emptyMessage: 'No encontramos marcas para este tipo de vehiculo',
      manualActionLabel: 'Escribir marca manualmente',
      manualFieldLabel: 'Escribe la marca',
      initialManualValue: _marca,
    );
    if (selected == null || selected == _marca) return;

    setState(() {
      _marca = selected;
      _modelo = null;
      _modelos = [];
    });
    final isKnownMake = _marcas.contains(selected);
    if (isKnownMake) {
      await _loadModelos(selected);
    }
  }

  Future<void> _selectModelo() async {
    if (_marca == null || _loadingModelos) return;

    final selected = await _showSearchSelector(
      title: 'Selecciona modelo de ${_tipo.shortLabel.toLowerCase()}',
      items: _modelos,
      selected: _modelo,
      emptyMessage: 'No encontramos modelos para esa marca',
      manualActionLabel: 'Escribir modelo manualmente',
      manualFieldLabel: 'Escribe el modelo',
      initialManualValue: _modelo,
    );
    if (selected == null) return;

    setState(() => _modelo = selected);
  }

  Future<String?> _showSearchSelector({
    required String title,
    required List<String> items,
    required String? selected,
    required String emptyMessage,
    String? manualActionLabel,
    String? manualFieldLabel,
    String? initialManualValue,
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _SearchSelectorSheet(
        title: title,
        items: items,
        selected: selected,
        emptyMessage: emptyMessage,
        manualActionLabel: manualActionLabel,
        manualFieldLabel: manualFieldLabel,
        initialManualValue: initialManualValue,
      ),
    );
  }

  String _normalizePlate(String value) {
    return value.trim().toUpperCase().replaceAll(' ', '').replaceAll('-', '');
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;

    if (_marca == null || _modelo == null || _anio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona marca, modelo y anio')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final userId = ref.read(currentUserIdProvider);
      final placa = _normalizePlate(_placa.text);
      final km = double.parse(_km.text.replaceAll(',', '.'));
      final currentVehicles = ref.read(vehiclesProvider).valueOrNull ?? const <Vehicle>[];
      final duplicatedPlate = currentVehicles.any(
        (item) => _normalizePlate(item.placa) == placa,
      );

      if (duplicatedPlate) {
        throw StateError('Ya existe un vehiculo registrado con la placa $placa');
      }

      final vehicle = Vehicle(
        id: const Uuid().v4(),
        userId: userId,
        marca: _marca!,
        modelo: _modelo!,
        anio: _anio!,
        placa: placa,
        tipo: _tipo,
        kmActuales: km,
        kmIniciales: km,
        consumoPromedio: _tipo.consumoInicial,
        recargasRegistradas: 0,
        calibrado: false,
        creadoEn: DateTime.now(),
        actualizadoEn: DateTime.now(),
      );

      final saved = await ref.read(vehicleServiceProvider).createVehicle(vehicle);
      final remindersCreated = await ref.read(reminderServiceProvider).crearRecordatoriosPorDefecto(
        vehicleId: saved.id,
        tipo: _tipo,
        kmActuales: km,
      );
      bumpAppRefresh(ref);

      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        _closeScreen();
        if (!remindersCreated) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Vehiculo guardado, pero las alertas automaticas no se pudieron crear en este proyecto.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      final message = e is PostgrestException &&
              (e.code == 'PGRST205' || e.message.contains('public.vehicles'))
          ? 'Falta crear las tablas en Supabase. Ejecuta supabase_schema.sql en el SQL Editor.'
          : e is PostgrestException && e.code == '23505'
              ? 'Ya existe un vehiculo con esa placa.'
              : e is StateError
                  ? e.message.toString()
                  : 'No se pudo guardar el vehiculo: $e';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  void dispose() {
    _placa.dispose();
    _km.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anios = ref.read(nhtsaServiceProvider).getAnios();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _closeScreen,
        ),
        title: const Text('Agregar Vehiculo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('TIPO DE VEHICULO', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = (constraints.maxWidth - 20) / 3;

                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: TipoVehiculo.values.map((tipo) {
                      final selected = tipo == _tipo;

                      return GestureDetector(
                        onTap: () => _selectTipo(tipo),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: itemWidth.clamp(96.0, 140.0),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.accent.withValues(alpha: 0.15)
                                : AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? AppColors.accent : AppColors.border,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(tipo.emoji, style: const TextStyle(fontSize: 22)),
                              const SizedBox(height: 4),
                              Text(
                                tipo.shortLabel,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: selected
                                      ? AppColors.accent
                                      : AppColors.textMuted,
                                  fontWeight:
                                      selected ? FontWeight.w700 : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text('DATOS DEL VEHICULO', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 10),
              Text(
                _tipo.marcasHint,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              FormField<String>(
                validator: (_) => _marca == null ? 'Selecciona una marca' : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MtCard(
                      onTap: _loadingMarcas ? null : _selectMarca,
                      child: Row(
                        children: [
                          Text(_tipo.emoji, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Marca',
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _loadingMarcas
                                      ? 'Cargando marcas...'
                                      : (_marca ?? 'Toca para buscar y seleccionar'),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _loadingMarcas
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.accent,
                                  ),
                                )
                              : const Icon(Icons.chevron_right, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                    if (field.hasError) ...[
                      const SizedBox(height: 6),
                      Text(
                        field.errorText!,
                        style: const TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FormField<String>(
                validator: (_) => _modelo == null ? 'Selecciona un modelo' : null,
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MtCard(
                      onTap: (_marca == null || _loadingModelos)
                          ? null
                          : _selectModelo,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.precision_manufacturing_outlined,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Modelo',
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _marca == null
                                      ? 'Selecciona una marca primero'
                                      : _loadingModelos
                                          ? 'Cargando modelos...'
                                          : (_modelo ?? 'Toca para buscar y seleccionar'),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _loadingModelos
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.accent,
                                  ),
                                )
                              : const Icon(Icons.chevron_right, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                    if (field.hasError) ...[
                      const SizedBox(height: 6),
                      Text(
                        field.errorText!,
                        style: const TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _anio,
                dropdownColor: AppColors.card,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(labelText: 'Anio'),
                items: anios
                    .map((anio) => DropdownMenuItem(value: anio, child: Text('$anio')))
                    .toList(),
                onChanged: (value) => setState(() => _anio = value),
                validator: (value) => value == null ? 'Selecciona el anio' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _placa,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Placa',
                  prefixIcon: Icon(Icons.pin_outlined, color: AppColors.textMuted),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Ingresa la placa' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _km,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Kilometraje actual',
                  prefixIcon: Icon(Icons.speed_outlined, color: AppColors.textMuted),
                  suffixText: 'km',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa el kilometraje';
                  }
                  if (double.tryParse(value.replaceAll(',', '.')) == null) {
                    return 'Numero invalido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              const Text(
                'Con este dato la app podra calcular mantenimientos y costos por kilometro.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
              const SizedBox(height: 24),
              MtButton(
                label: 'GUARDAR VEHICULO',
                onPressed: _save,
                loading: _saving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchSelectorSheet extends StatefulWidget {
  final String title;
  final List<String> items;
  final String? selected;
  final String emptyMessage;
  final String? manualActionLabel;
  final String? manualFieldLabel;
  final String? initialManualValue;

  const _SearchSelectorSheet({
    required this.title,
    required this.items,
    required this.selected,
    required this.emptyMessage,
    this.manualActionLabel,
    this.manualFieldLabel,
    this.initialManualValue,
  });

  @override
  State<_SearchSelectorSheet> createState() => _SearchSelectorSheetState();
}

class _SearchSelectorSheetState extends State<_SearchSelectorSheet> {
  late final TextEditingController _manualController;
  String _query = '';
  bool _manualMode = false;

  @override
  void initState() {
    super.initState();
    _manualController = TextEditingController(text: widget.initialManualValue ?? '');
  }

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  List<String> get _filtered {
    final normalizedQuery = _query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return widget.items.take(80).toList();
    }

    return widget.items
        .where((item) => item.toLowerCase().contains(normalizedQuery))
        .take(120)
        .toList();
  }

  void _openManualMode() {
    _manualController.text = (widget.selected ?? _query).trim();
    setState(() => _manualMode = true);
  }

  void _submitManual() {
    final value = _manualController.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final sheetHeight =
        (screenHeight - bottomInset - 40).clamp(320.0, screenHeight * 0.82).toDouble();

    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: bottomInset + 20,
        ),
        child: SizedBox(
          height: sheetHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 12),
              if (!_manualMode) ...[
                TextField(
                  autofocus: true,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Buscar',
                    prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _filtered.isEmpty && widget.manualActionLabel == null
                      ? Center(
                          child: Text(
                            widget.emptyMessage,
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _filtered.length + (widget.manualActionLabel != null ? 1 : 0),
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            if (widget.manualActionLabel != null && index == 0) {
                              return MtCard(
                                color: AppColors.card2,
                                onTap: _openManualMode,
                                child: Row(
                                  children: [
                                    const Icon(Icons.edit_outlined, color: AppColors.accent),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        widget.manualActionLabel!,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            if (_filtered.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  child: Text(
                                    widget.emptyMessage,
                                    style: const TextStyle(color: AppColors.textMuted),
                                  ),
                                ),
                              );
                            }

                            final itemIndex = widget.manualActionLabel != null ? index - 1 : index;
                            final item = _filtered[itemIndex];
                            final isSelected = item == widget.selected;

                            return MtCard(
                              color: isSelected
                                  ? AppColors.accent.withValues(alpha: 0.12)
                                  : AppColors.card,
                              onTap: () => Navigator.of(context).pop(item),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.accent
                                            : AppColors.textPrimary,
                                        fontWeight:
                                            isSelected ? FontWeight.w700 : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: AppColors.accent,
                                      size: 18,
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ] else ...[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _manualController,
                        autofocus: true,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: widget.manualFieldLabel ?? 'Escribe el valor',
                        ),
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _submitManual(),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Guarda un valor manual si no aparece en la lista.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _manualMode = false),
                              child: const Text('Volver'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _manualController.text.trim().isEmpty ? null : _submitManual,
                              child: const Text('Usar'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
