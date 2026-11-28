/// Konfigurasi lingkungan aplikasi yang dibaca saat compile/run melalui `--dart-define`.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static void validate() {
    if (!isConfigured) {
      throw StateError(
        'SUPABASE_URL dan SUPABASE_ANON_KEY harus disetel melalui --dart-define.',
      );
    }
  }
}

