import 'package:supabase_flutter/supabase_flutter.dart';

String getAuthErrorMessage(Object error) {
  if (error is AuthException) {
    final message = error.message.trim();

    if (message.isNotEmpty) {
      return message;
    }
  }

  if (error is StateError) {
    return error.message;
  }

  return 'Something went wrong. Please try again.';
}
