abstract final class SupabaseConfig {
  static const String publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const String url = String.fromEnvironment('SUPABASE_URL');
}
