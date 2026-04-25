import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/services/supabase/supabase_bootstrap.dart';
import '../../../../core/services/supabase/supabase_client_provider.dart';
import '../../domain/models/scan_history_item.dart';

class HistoryRemoteDataSource {
  const HistoryRemoteDataSource();

  static const _scanHistoryTable = 'scan_history';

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

  Future<List<ScanHistoryItem>> loadHistoryForUser(String userId) async {
    if (userId.isEmpty) {
      return const <ScanHistoryItem>[];
    }

    final response = await _requiredClient
        .from(_scanHistoryTable)
        .select('id, disease_name, confidence, created_at, image_url')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response
        .whereType<Map<String, dynamic>>()
        .map((row) => _mapRemoteRowToHistoryItem(row))
        .toList(growable: false);
  }

  Future<void> saveHistoryItem({
    required String userId,
    required ScanHistoryItem item,
    String? imageUrl,
  }) async {
    if (userId.isEmpty || item.id.isEmpty) {
      return;
    }

    final payload = <String, dynamic>{
      'user_id': userId,
      'disease_name': item.predictedLabel,
      'confidence': item.confidence,
      'created_at': item.timestamp.toUtc().toIso8601String(),
      'image_url': _normalizedImageUrl(imageUrl ?? item.imagePath),
    };

    await _requiredClient.from(_scanHistoryTable).insert(payload);
  }

  ScanHistoryItem _mapRemoteRowToHistoryItem(Map<String, dynamic> row) {
    final remoteId = row['id'];
    final diseaseName = row['disease_name'];
    final confidence = row['confidence'];
    final createdAt = row['created_at'];
    final imageUrl = row['image_url'];

    final parsedTimestamp = createdAt is String
        ? DateTime.tryParse(createdAt)
        : null;

    return ScanHistoryItem(
      id: remoteId?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
      imagePath: imageUrl is String && imageUrl.isNotEmpty ? imageUrl : null,
      predictedLabel: diseaseName is String && diseaseName.isNotEmpty
          ? diseaseName
          : 'Unknown',
      confidence: confidence is num ? confidence.toDouble() : 0.0,
      timestamp: (parsedTimestamp ?? DateTime.now()).toLocal(),
    );
  }

  String? _normalizedImageUrl(String? value) {
    if (value == null) {
      return null;
    }

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null) {
      return null;
    }

    if (uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return trimmed;
    }

    return null;
  }
}
