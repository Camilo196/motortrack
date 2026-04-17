import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

bool mtIsSchemaMissingError(Object error) {
  final message = error.toString();
  return message.contains('PGRST205') ||
      message.contains('public.vehicles') ||
      message.contains('public.reminders') ||
      message.contains('public.expenses') ||
      message.contains('public.account_deletion_requests') ||
      message.contains('schema cache');
}

// ─── Botón primario con gradiente ───────────────────────────────
class MtButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool outlined;

  const MtButton({super.key, required this.label, this.onPressed, this.loading = false, this.outlined = false});

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: loading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFF0C040)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(label, style: const TextStyle(fontFamily: 'Syne', fontWeight: FontWeight.w700, color: Color(0xFFF0C040))),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed == null ? null : AppColors.accentGradient,
          color: onPressed == null ? AppColors.card2 : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: loading
              ? const SizedBox(height: 20, width: 20,
                  child: CircularProgressIndicator(color: Color(0xFF0D0F14), strokeWidth: 2))
              : Text(label, style: const TextStyle(
                  fontFamily: 'Syne', fontWeight: FontWeight.w800,
                  fontSize: 14, color: Color(0xFF0D0F14), letterSpacing: 0.5)),
        ),
      ),
    );
  }
}

// ─── Card base ─────────────────────────────────────────────────
class MtCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final Color? color;

  const MtCard({super.key, required this.child, this.padding, this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: padding ?? const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ─── Sección con título ────────────────────────────────────────
class MtSection extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? action;

  const MtSection({super.key, required this.title, required this.child, this.action});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title.toUpperCase(), style: Theme.of(context).textTheme.headlineSmall),
            if (action != null) action!,
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

// ─── Badge de estado ───────────────────────────────────────────
class MtBadge extends StatelessWidget {
  final String label;
  final Color color;

  const MtBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}

// ─── Empty state ───────────────────────────────────────────────
class MtEmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;

  const MtEmptyState({super.key, required this.emoji, required this.title, required this.subtitle, this.buttonLabel, this.onButton});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.displaySmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            if (buttonLabel != null) ...[
              const SizedBox(height: 24),
              MtButton(label: buttonLabel!, onPressed: onButton),
            ],
          ],
        ),
      ),
    );
  }
}

class MtSchemaMissingState extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;

  const MtSchemaMissingState({
    super.key,
    this.title = 'Falta configurar la base de datos',
    this.subtitle =
        'Tu proyecto de Supabase no tiene la tabla vehicles. Ejecuta supabase_schema.sql en Supabase > SQL Editor y vuelve a abrir la app.',
    this.buttonLabel,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return MtCard(
      color: AppColors.card2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Syne',
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          if (buttonLabel != null) ...[
            const SizedBox(height: 14),
            MtButton(
              label: buttonLabel!,
              onPressed: onButton,
              outlined: true,
            ),
          ],
        ],
      ),
    );
  }
}
