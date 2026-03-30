class SupabaseConfig {
  const SupabaseConfig._();

  static const _urlPlaceholder = 'https://mwwprzencmkcdkdsxusx.supabase.co';
  static const _anonKeyPlaceholder = 'sb_publishable_HN4Tax_Td3kEhjqmi7AKbA_vndRoJn7';

  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: _urlPlaceholder,
  );

  static const anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: _anonKeyPlaceholder,
  );

  static bool get isConfigured {
    final trimmedUrl = url.trim();
    final trimmedAnonKey = anonKey.trim();

    final hasPlaceholderValue = trimmedUrl.startsWith('YOUR_SUPABASE_') ||
        trimmedAnonKey.startsWith('YOUR_SUPABASE_');

    return trimmedUrl.isNotEmpty &&
        trimmedAnonKey.isNotEmpty &&
        !hasPlaceholderValue;
  }
}
