import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/constants/supabase_config.dart';
import 'models/reminder_model.dart';
import 'models/vehicle_model.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/reminder_service.dart';
import 'services/vehicle_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_CO', null);
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  runApp(const ProviderScope(child: MotorTrackApp()));
}

class MotorTrackApp extends ConsumerStatefulWidget {
  const MotorTrackApp({super.key});

  @override
  ConsumerState<MotorTrackApp> createState() => _MotorTrackAppState();
}

class _MotorTrackAppState extends ConsumerState<MotorTrackApp> {
  ProviderSubscription<AsyncValue<AuthState>>? _authSub;
  ProviderSubscription<AsyncValue<List<Vehicle>>>? _vehiclesSub;
  ProviderSubscription<AsyncValue<List<Reminder>>>? _remindersSub;
  bool _syncingReminderDefaults = false;

  @override
  void initState() {
    super.initState();
    _setupNotificationSync();
  }

  void _setupNotificationSync() {
    _authSub = ref.listenManual<AsyncValue<AuthState>>(
      authStateProvider,
      (previous, next) {
        _handleAuthState(next);
      },
      fireImmediately: true,
    );
  }

  Future<void> _handleAuthState(AsyncValue<AuthState> next) async {
    final session =
        next.valueOrNull?.session ?? ref.read(supabaseProvider).auth.currentSession;

    if (session == null) {
      _vehiclesSub?.close();
      _remindersSub?.close();
      _vehiclesSub = null;
      _remindersSub = null;
      await ref.read(notificationServiceProvider).clearReminderAlerts();
      return;
    }

    _vehiclesSub ??= ref.listenManual<AsyncValue<List<Vehicle>>>(
      vehiclesProvider,
      (_, __) {
        _syncReminderDefaults();
        _syncReminderAlerts();
      },
    );
    _remindersSub ??= ref.listenManual<AsyncValue<List<Reminder>>>(
      remindersProvider,
      (_, __) {
        _syncReminderAlerts();
      },
    );

    await _syncReminderAlerts();
  }

  Future<void> _syncReminderDefaults() async {
    if (_syncingReminderDefaults) return;

    final vehicles = ref.read(vehiclesProvider).valueOrNull;
    if (vehicles == null || vehicles.isEmpty) return;

    _syncingReminderDefaults = true;
    try {
      await ref
          .read(reminderServiceProvider)
          .syncDefaultRemindersForVehicles(vehicles);
    } finally {
      _syncingReminderDefaults = false;
    }
  }

  Future<void> _syncReminderAlerts() async {
    final vehicles = ref.read(vehiclesProvider).valueOrNull;
    final reminders = ref.read(remindersProvider).valueOrNull;
    if (vehicles == null || reminders == null) return;

    await ref.read(notificationServiceProvider).syncReminderAlerts(
          reminders: reminders,
          vehicles: vehicles,
        );
  }

  @override
  void dispose() {
    _authSub?.close();
    _vehiclesSub?.close();
    _remindersSub?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'MotorTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
