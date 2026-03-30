import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase/supabase_client_provider.dart';
import '../../../../core/services/supabase/supabase_bootstrap.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource();

  SupabaseClient? get _client {
    if (!SupabaseConfig.isConfigured || !SupabaseBootstrap.isInitialized) {
      return null;
    }

    try {
      return SupabaseClientProvider.client;
    } catch (_) {
      return null;
    }
  }

  SupabaseClient get _requiredClient {
    final client = _client;
    if (client == null) {
      throw StateError(
        'Supabase is not initialized. Configure SUPABASE_URL and SUPABASE_ANON_KEY first.',
      );
    }

    return client;
  }

  User? get currentUser => _client?.auth.currentUser;
  Session? get currentSession => _client?.auth.currentSession;

  Stream<AuthState> get authStateChanges => _requiredClient.auth.onAuthStateChange;

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) {
    return _requiredClient.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _requiredClient.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() {
    return _requiredClient.auth.signOut();
  }
}
