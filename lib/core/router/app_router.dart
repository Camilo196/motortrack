import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/auth_service.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/account/account_screen.dart';
import '../../screens/account/privacy_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/vehicles/add_vehicle_screen.dart';
import '../../screens/vehicles/vehicle_detail_screen.dart';
import '../../screens/expenses/add_expense_screen.dart';
import '../../screens/stats/stats_screen.dart';
import '../../screens/reminders/reminders_screen.dart';

class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const home = '/';
  static const addVehicle = '/vehicles/add';
  static const vehicleDetail = '/vehicles/:id';
  static const addExpense = '/expenses/add';
  static const stats = '/stats';
  static const reminders = '/reminders';
  static const account = '/account';
  static const privacy = '/privacy';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final supabase = ref.watch(supabaseProvider);
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final session = authState.valueOrNull?.session ?? supabase.auth.currentSession;
      final isLoggedIn = session != null;
      final isAuth = [
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.privacy,
      ].contains(state.matchedLocation);
      if (!isLoggedIn && !isAuth) return AppRoutes.login;
      if (isLoggedIn && isAuth) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
      GoRoute(path: AppRoutes.addVehicle, builder: (_, __) => const AddVehicleScreen()),
      GoRoute(path: AppRoutes.vehicleDetail, builder: (ctx, state) => VehicleDetailScreen(vehicleId: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.addExpense, builder: (ctx, state) => AddExpenseScreen(vehicleId: state.uri.queryParameters['vehicleId'])),
      GoRoute(path: AppRoutes.stats, builder: (_, __) => const StatsScreen()),
      GoRoute(path: AppRoutes.reminders, builder: (_, __) => const RemindersScreen()),
      GoRoute(path: AppRoutes.account, builder: (_, __) => const AccountScreen()),
      GoRoute(path: AppRoutes.privacy, builder: (_, __) => const PrivacyScreen()),
    ],
  );
});
