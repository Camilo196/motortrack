import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/mt_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nombre = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscure = true;
  String? _error;
  String? _info;

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });

    try {
      final res = await ref.read(authServiceProvider).register(
            email: _email.text.trim(),
            password: _pass.text,
            nombre: _nombre.text.trim(),
          );

      final hasSession = res.session != null || ref.read(supabaseProvider).auth.currentSession != null;

      if (!mounted) return;

      if (hasSession) {
        context.go(AppRoutes.home);
        return;
      }

      setState(() {
        _info = 'Cuenta creada. Revisa tu correo y confirma la cuenta antes de iniciar sesion.';
      });
    } on AuthException catch (e) {
      debugPrint('Register AuthException: ${e.message} | status=${e.statusCode} | code=${e.code}');
      if (mounted) {
        setState(() => _error = _msg(e.message, code: e.code));
      }
    } catch (e) {
      debugPrint('Register error: $e');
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

    if (error.contains('already registered') || error.contains('User already registered')) {
      return 'Ya existe una cuenta con ese correo.';
    }
    if (normalizedCode == 'email_exists') {
      return 'Ya existe una cuenta con ese correo.';
    }
    if (error.contains('weak')) {
      return 'La contrasena es muy debil.';
    }
    if (normalized.contains('password should be at least')) {
      return 'La contrasena debe tener al menos 6 caracteres.';
    }
    if (normalized.contains('network') ||
        normalized.contains('socket') ||
        normalized.contains('failed host lookup')) {
      return 'No hay conexion con Supabase. Revisa internet y la URL del proyecto.';
    }
    if (normalized.contains('api key') || normalized.contains('apikey') || normalized.contains('invalid api key')) {
      return 'La clave de Supabase no es valida. Revisa SupabaseConfig.';
    }
    if (normalized.contains('signup is disabled')) {
      return 'El registro por correo esta desactivado en Supabase.';
    }
    if (normalized.contains('email address') && normalized.contains('invalid')) {
      return 'El correo no tiene un formato valido.';
    }
    return error;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.go(AppRoutes.login),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Text('Crea tu cuenta', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 8),
                const Text(
                  'Empieza a controlar tus gastos hoy.',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _nombre,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Tu nombre',
                    prefixIcon: Icon(Icons.person_outline, color: AppColors.textMuted),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Ingresa tu nombre' : null,
                ),
                const SizedBox(height: 12),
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
                if (_info != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      _info!,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                MtButton(label: 'CREAR CUENTA', onPressed: _register, loading: _loading),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => context.go(AppRoutes.login),
                    child: const Text(
                      'Ya tengo cuenta',
                      style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600),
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
