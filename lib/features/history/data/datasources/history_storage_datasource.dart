import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase/supabase_bootstrap.dart';
import '../../../../core/services/supabase/supabase_client_provider.dart';

class HistoryStorageDataSource {
  const HistoryStorageDataSource({
    String bucketName = defaultBucketName,
  }) : _bucketName = bucketName;

  static const defaultBucketName = 'scan-images';

  final String _bucketName;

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

  Future<String?> uploadScanImage({
    required String userId,
    required String localImagePath,
    DateTime? timestamp,
  }) async {
    if (userId.isEmpty || localImagePath.isEmpty) {
      return null;
    }

    final file = File(localImagePath);
    if (!file.existsSync()) {
      return null;
    }

    final extension = _normalizedExtension(localImagePath);
    final fileName = '${timestamp?.microsecondsSinceEpoch ?? DateTime.now().microsecondsSinceEpoch}$extension';
    final objectPath = '$userId/$fileName';

    await _requiredClient.storage.from(_bucketName).upload(
          objectPath,
          file,
          fileOptions: FileOptions(
            upsert: false,
            contentType: _contentTypeForExtension(extension),
          ),
        );

    final publicUrl =
        _requiredClient.storage.from(_bucketName).getPublicUrl(objectPath);
    return publicUrl;
  }

  String _normalizedExtension(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    if (extension == '.jpg' ||
        extension == '.jpeg' ||
        extension == '.png' ||
        extension == '.webp') {
      return extension;
    }

    return '.jpg';
  }

  String _contentTypeForExtension(String extension) {
    switch (extension) {
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      case '.jpeg':
      case '.jpg':
      default:
        return 'image/jpeg';
    }
  }
}
