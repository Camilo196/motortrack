import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/vehicle_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format_utils.dart';
import '../../models/vehicle_model.dart';
import '../../services/app_refresh_service.dart';
import '../../services/auth_service.dart';
import '../../services/expense_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/common/mt_bottom_nav.dart';
import '../../widgets/common/mt_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appRefreshTickProvider);
    final user = ref.watch(currentUserProvider);
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final nombre = user?.userMetadata?['nombre'] ?? 'amigo';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, $nombre \u{1F44B}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontFamily: 'Syne',
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                              children: [
                                TextSpan(text: 'Mis '),
                                TextSpan(
                                  text: 'Vehiculos',
                                  style: TextStyle(color: AppColors.accent),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      PopupMenuButton<String>(
                        color: AppColors.card,
                        icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
                        onSelected: (value) {
                          if (value == 'account') {
                            context.push(AppRoutes.account);
                            return;
                          }
                          if (value == 'logout') {
                            ref.read(authServiceProvider).signOut();
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem<String>(
                            value: 'account',
                            child: Text('Cuenta y privacidad'),
                          ),
                          PopupMenuItem<String>(
                            value: 'logout',
                            child: Text('Cerrar sesion'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _MesCard(),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('VEHICULOS', style: Theme.of(context).textTheme.headlineSmall),
                      TextButton.icon(
                        onPressed: () => context.push(AppRoutes.addVehicle),
                        icon: const Icon(Icons.add, size: 16, color: AppColors.accent),
                        label: const Text(
                          'Agregar',
                          style: TextStyle(color: AppColors.accent, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  vehiclesAsync.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    ),
                    error: (error, _) {
                      if (mtIsSchemaMissingError(error)) {
                        return const MtSchemaMissingState();
                      }
                      return Text(
                        'Error: $error',
                        style: const TextStyle(color: AppColors.error),
                      );
                    },
                    data: (vehicles) {
                      if (vehicles.isEmpty) {
                        return MtEmptyState(
                          emoji: '\u{1F697}',
                          title: 'Sin vehiculos',
                          subtitle:
                              'Agrega tu primer vehiculo para empezar a registrar gastos',
                          buttonLabel: 'AGREGAR VEHICULO',
                          onButton: () => context.push(AppRoutes.addVehicle),
                        );
                      }

                      return Column(
                        children: vehicles
                            .map(
                              (vehicle) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _VehicleCard(vehicle: vehicle),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MtBottomNav(currentIndex: 0),
    );
  }
}

class _VehicleCard extends ConsumerWidget {
  final Vehicle vehicle;

  const _VehicleCard({required this.vehicle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseSvc = ref.watch(expenseServiceProvider);
    final desde = DateTime(DateTime.now().year, DateTime.now().month, 1);

    return FutureBuilder<double>(
      future: expenseSvc.getExpenses(vehicleId: vehicle.id, desde: desde).then(
            (expenses) => expenses.fold<double>(0, (sum, item) => sum + item.valor),
          ),
      builder: (context, snapshot) {
        final totalMes = snapshot.data ?? 0;

        return MtCard(
          onTap: () => context.push('/vehicles/${vehicle.id}'),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.card2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    vehicle.tipo.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.displayName,
                      style: const TextStyle(
                        fontFamily: 'Syne',
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${vehicle.placa} - ${vehicle.kmActuales.toStringAsFixed(0)} km',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      snapshot.connectionState == ConnectionState.waiting
                          ? 'Calculando gasto del mes...'
                          : 'Este mes: ${CurrencyUtils.format(totalMes)}',
                      style: TextStyle(
                        color: snapshot.connectionState == ConnectionState.waiting
                            ? AppColors.textMuted
                            : AppColors.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textMuted,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MesCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appRefreshTickProvider);
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final expenseSvc = ref.watch(expenseServiceProvider);

    return FutureBuilder<double>(
      future: vehiclesAsync.whenData((vehicles) async {
        double total = 0;
        final desde = DateTime(DateTime.now().year, DateTime.now().month, 1);
        for (final vehicle in vehicles) {
          final expenses = await expenseSvc.getExpenses(
            vehicleId: vehicle.id,
            desde: desde,
          );
          total += expenses.fold(0, (sum, item) => sum + item.valor);
        }
        return total;
      }).valueOrNull,
      builder: (context, snapshot) {
        final total = snapshot.data ?? 0;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -15,
                top: -15,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total gastado este mes',
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyUtils.format(total),
                    style: const TextStyle(
                      fontFamily: 'Syne',
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateUtils2.formatMonth(DateTime.now()),
                    style: const TextStyle(color: Colors.black45, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
