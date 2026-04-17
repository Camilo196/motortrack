class SupabaseConfig {
  SupabaseConfig._();

  static const String _fallbackUrl = 'https://rbeagbpndcdosvumsytd.supabase.co';
  static const String _fallbackAnonKey =
      'sb_publishable_sNG3FddW5PDeM-AsrgXGpw_5nFNYNLQ';

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: _fallbackUrl,
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: _fallbackAnonKey,
  );
}
