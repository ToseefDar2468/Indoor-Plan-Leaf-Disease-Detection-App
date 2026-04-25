import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase/supabase_bootstrap.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../domain/models/app_user.dart';

class AuthRepository {
  AuthRepository({
    AuthRemoteDataSource? remoteDataSource,
  }) : _remoteDataSource = remoteDataSource ?? const AuthRemoteDataSource();

  final AuthRemoteDataSource _remoteDataSource;

  bool get isAuthEnabled =>
      SupabaseConfig.isConfigured && SupabaseBootstrap.isInitialized;
  bool get isSignedIn => _remoteDataSource.currentUser != null;

  AppUser? get currentUser {
    final user = _remoteDataSource.currentUser;
    if (user == null) {
      return null;
    }

    return AppUser(
      id: user.id,
      email: user.email,
    );
  }

  Stream<AuthState> get authStateChanges => _remoteDataSource.authStateChanges;

  Future<SignUpResult> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _remoteDataSource.signUpWithEmail(
      email: email,
      password: password,
    );

    final needsEmailConfirmation =
        response.user != null && response.session == null;

    return SignUpResult(
      needsEmailConfirmation: needsEmailConfirmation,
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _remoteDataSource.signInWithEmail(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() {
    return _remoteDataSource.signOut();
  }
}

class SignUpResult {
  
  const SignUpResult({
    required this.needsEmailConfirmation,
  });

  final bool needsEmailConfirmation;
}
