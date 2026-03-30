import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase/supabase_bootstrap.dart';
import '../../../home/presentation/pages/home_page.dart';
import 'auth_page.dart';

class AuthGatePage extends StatelessWidget {
  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!SupabaseConfig.isConfigured || !SupabaseBootstrap.isInitialized) {
      return const HomePage();
    }

    final auth = Supabase.instance.client.auth;

    return StreamBuilder<Session?>(
      initialData: auth.currentSession,
      stream: auth.onAuthStateChange.map((state) => state.session),
      builder: (context, snapshot) {
        final session = snapshot.data;

        if (session == null) {
          return const AuthPage();
        }

        return const HomePage();
      },
    );
  }
}
