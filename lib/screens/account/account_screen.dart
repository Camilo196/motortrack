import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_release_config.dart';
import '../../core/theme/app_colors.dart';
import '../../services/account_support_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/common/mt_widgets.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _reason = TextEditingController();
  bool _submitting = false;
  late Future<Map<String, dynamic>?> _requestFuture;

  @override
  void initState() {
    super.initState();
    _requestFuture = _loadRequest();
  }

  Future<Map<String, dynamic>?> _loadRequest() {
    return ref.read(accountSupportServiceProvider).getDeletionRequest();
  }

  Future<void> _submitDeletionRequest() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Solicitar eliminacion de cuenta',
          style: TextStyle(fontFamily: 'Syne', fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Esto registrara tu solicitud para borrar la cuenta y sus datos asociados. Puedes seguir usando la app hasta que el proceso sea atendido.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Solicitar',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _submitting = true);
    try {
      await ref.read(accountSupportServiceProvider).requestAccountDeletion(
            reason: _reason.text,
          );
      if (!mounted) return;
      setState(() {
        _requestFuture = _loadRequest();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud registrada. Ya quedo visible para gestion administrativa.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Widget _buildReleaseValue({
    required String label,
    required String value,
    String? emptyText,
  }) {
    final hasValue = value.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasValue ? value : (emptyText ?? 'Pendiente de configurar'),
            style: TextStyle(
              fontSize: 13,
              color: hasValue ? AppColors.textPrimary : AppColors.warning,
              fontWeight: hasValue ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final email = user?.email ?? 'Sin correo';

    return Scaffold(
      appBar: AppBar(title: const Text('Cuenta y Privacidad')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            MtSection(
              title: 'Cuenta',
              child: MtCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildReleaseValue(label: 'Correo', value: email),
                    _buildReleaseValue(label: 'ID de usuario', value: user?.id ?? 'Sin sesion'),
                    const SizedBox(height: 8),
                    MtButton(
                      label: 'CERRAR SESION',
                      onPressed: () => ref.read(authServiceProvider).signOut(),
                      outlined: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            MtSection(
              title: 'Privacidad',
              child: MtCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'La app guarda correo, vehiculos, gastos y recordatorios asociados a tu cuenta en Supabase para poder sincronizar la informacion.',
                      style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 14),
                    _buildReleaseValue(
                      label: 'Correo de soporte',
                      value: AppReleaseConfig.supportEmail,
                      emptyText: 'Configura SUPPORT_EMAIL antes de publicar',
                    ),
                    _buildReleaseValue(
                      label: 'Politica de privacidad',
                      value: AppReleaseConfig.privacyPolicyUrl,
                      emptyText: 'Configura PRIVACY_POLICY_URL antes de publicar',
                    ),
                    _buildReleaseValue(
                      label: 'Pagina externa para eliminar cuenta',
                      value: AppReleaseConfig.accountDeletionUrl,
                      emptyText: 'Configura ACCOUNT_DELETION_URL si vas a usar una pagina externa',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            MtSection(
              title: 'Eliminacion',
              child: MtCard(
                child: FutureBuilder<Map<String, dynamic>?>(
                  future: _requestFuture,
                  builder: (context, snapshot) {
                    final request = snapshot.data;
                    final status = request?['status']?.toString();
                    final requestedAt = request?['updated_at']?.toString() ??
                        request?['created_at']?.toString();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Desde aqui el usuario ya puede iniciar la solicitud de eliminacion de cuenta, que es algo importante para publicar una app con registro en Play Store.',
                          style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                        ),
                        if (snapshot.hasError) ...[
                          const SizedBox(height: 12),
                          mtIsSchemaMissingError(snapshot.error!)
                              ? const MtSchemaMissingState(
                                  title: 'Falta habilitar soporte de cuenta',
                                  subtitle:
                                      'Ejecuta supabase_schema.sql para crear la tabla de solicitudes de eliminacion.',
                                )
                              : Text(
                                  '${snapshot.error}',
                                  style: const TextStyle(color: AppColors.warning, fontSize: 12),
                                ),
                        ],
                        if (request != null) ...[
                          const SizedBox(height: 14),
                          _buildReleaseValue(
                            label: 'Estado actual',
                            value: status ?? 'requested',
                          ),
                          _buildReleaseValue(
                            label: 'Ultima actualizacion',
                            value: requestedAt ?? 'Registrada',
                          ),
                        ] else ...[
                          const SizedBox(height: 14),
                          TextField(
                            controller: _reason,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Motivo opcional',
                              hintText: 'Ejemplo: ya no uso la app',
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        MtButton(
                          label: request == null
                              ? 'SOLICITAR ELIMINACION'
                              : 'ACTUALIZAR SOLICITUD',
                          onPressed: _submitDeletionRequest,
                          loading: _submitting,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
