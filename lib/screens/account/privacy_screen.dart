import 'package:flutter/material.dart';

import '../../core/constants/app_release_config.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/mt_widgets.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Widget _value(String label, String value, String emptyText) {
    final hasValue = value.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            hasValue ? value : emptyText,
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacidad')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const MtSection(
              title: 'Resumen',
              child: MtCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MotorTrack usa Supabase para autenticacion y para guardar vehiculos, gastos y recordatorios asociados a cada usuario. Esa informacion se usa unicamente para prestar la funcionalidad principal de la app.',
                      style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Si mas adelante agregas analitica, SDKs publicitarios o integraciones nuevas, esta informacion debe actualizarse tambien en la politica publicada y en Data safety de Play Console.',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            MtSection(
              title: 'Contacto',
              child: MtCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _value(
                      'Correo de soporte',
                      AppReleaseConfig.supportEmail,
                      'Configura SUPPORT_EMAIL antes de publicar',
                    ),
                    _value(
                      'Politica de privacidad',
                      AppReleaseConfig.privacyPolicyUrl,
                      'Configura PRIVACY_POLICY_URL antes de publicar',
                    ),
                    _value(
                      'Pagina externa de eliminacion',
                      AppReleaseConfig.accountDeletionUrl,
                      'Configura ACCOUNT_DELETION_URL si vas a usar pagina externa',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
