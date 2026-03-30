import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/supabase_config.dart';

class SupabaseBootstrap {
  const SupabaseBootstrap._();

  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  static Future<void> initialize() async {
    if (!SupabaseConfig.isConfigured) {
      debugPrint(
        'Supabase initialization skipped. Configure SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
      _isInitialized = false;
      return;
    }

    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
      _isInitialized = true;
    } catch (error) {
      _isInitialized = false;
      debugPrint('Supabase initialization failed: $error');
    }
  }
}
