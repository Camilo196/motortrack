import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/mt_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ref.read(authServiceProvider).signIn(
            email: _email.text.trim(),
            password: _pass.text,
          );

      final hasSession = res.session != null || ref.read(supabaseProvider).auth.currentSession != null;
      if (mounted && hasSession) {
        context.go(AppRoutes.home);
      }
    } on AuthException catch (e) {
      debugPrint('Login AuthException: ${e.message} | status=${e.statusCode} | code=${e.code}');
      if (mounted) {
        setState(() => _error = _msg(e.message, code: e.code));
      }
    } catch (e) {
      debugPrint('Login error: $e');
      if (mounted) {
        setState(() => _error = _msg(e.toString()));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _msg(String error, {String? code}) {
    final normalized = error.toLowerCase();
    final normalizedCode = code?.toLowerCase();

    if (error.contains('Invalid login') || error.contains('Invalid login credentials')) {
      return 'Correo o contrasena incorrectos.';
    }
    if (error.contains('Email not confirmed') ||
        error.contains('email_not_confirmed') ||
        normalizedCode == 'email_not_confirmed') {
      return 'Confirma tu correo antes de iniciar sesion.';
    }
    if (normalized.contains('network') ||
        normalized.contains('socket') ||
        normalized.contains('failed host lookup')) {
      return 'No hay conexion con Supabase. Revisa internet y la URL del proyecto.';
    }
    if (normalized.contains('api key') || normalized.contains('apikey') || normalized.contains('invalid api key')) {
      return 'La clave de Supabase no es valida. Revisa SupabaseConfig.';
    }
    if (normalized.contains('user not found')) {
      return 'No existe una cuenta con ese correo.';
    }
    return error;
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    children: [
                      TextSpan(text: 'Motor'),
                      TextSpan(text: 'Track', style: TextStyle(color: AppColors.accent)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Controla cada peso de tu vehiculo.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                ),
                const SizedBox(height: 48),
                Text('Iniciar sesion', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Correo electronico',
                    prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMuted),
                  ),
                  validator: (value) => value == null || !value.contains('@') ? 'Correo invalido' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pass,
                  obscureText: _obscure,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Contrasena',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (value) => value == null || value.length < 6 ? 'Minimo 6 caracteres' : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                    ),
                    child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                  ),
                ],
                const SizedBox(height: 24),
                MtButton(label: 'ENTRAR', onPressed: _login, loading: _loading),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => context.go(AppRoutes.register),
                    child: RichText(
                      text: const TextSpan(
                        style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                        children: [
                          TextSpan(text: 'No tienes cuenta? '),
                          TextSpan(
                            text: 'Registrate',
                            style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () => context.push(AppRoutes.privacy),
                    child: const Text(
                      'Privacidad y soporte',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
