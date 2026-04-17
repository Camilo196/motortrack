import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

final accountSupportServiceProvider = Provider<AccountSupportService>((ref) {
  return AccountSupportService(
    ref.watch(supabaseProvider),
    ref.watch(currentUserIdProvider),
  );
});

class AccountSupportService {
  final SupabaseClient _client;
  final String _userId;

  AccountSupportService(this._client, this._userId);

  Future<Map<String, dynamic>?> getDeletionRequest() async {
    try {
      final rows = await _client
          .from('account_deletion_requests')
          .select()
          .eq('user_id', _userId)
          .order('created_at', ascending: false)
          .limit(1);

      if (rows.isNotEmpty) {
        return Map<String, dynamic>.from(rows.first as Map);
      }
      return null;
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST205' || e.message.contains('schema cache')) {
        throw StateError(
          'Falta actualizar Supabase. Ejecuta supabase_schema.sql para habilitar solicitudes de eliminacion.',
        );
      }
      rethrow;
    }
  }

  Future<void> requestAccountDeletion({String? reason}) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('No hay una sesion activa.');
    }

    final payload = {
      'user_id': _userId,
      'email': user.email,
      'reason': reason?.trim().isNotEmpty == true ? reason!.trim() : null,
      'status': 'requested',
      'updated_at': DateTime.now().toIso8601String(),
    };

    try {
      await _client.from('account_deletion_requests').upsert(
            payload,
            onConflict: 'user_id',
          );
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST205' || e.message.contains('schema cache')) {
        throw StateError(
          'Falta actualizar Supabase. Ejecuta supabase_schema.sql para habilitar solicitudes de eliminacion.',
        );
      }
      rethrow;
    }
  }
}
