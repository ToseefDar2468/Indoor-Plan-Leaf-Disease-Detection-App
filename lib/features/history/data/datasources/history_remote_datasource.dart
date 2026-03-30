import '../../domain/models/scan_history_item.dart';

class HistoryRemoteDataSource {
  const HistoryRemoteDataSource();

  Future<List<ScanHistoryItem>> loadHistoryForUser(String userId) async {
    if (userId.isEmpty) {
      return const <ScanHistoryItem>[];
    }

    // TODO: Wire this to Supabase scan_history table in the next step.
    return const <ScanHistoryItem>[];
  }

  Future<void> saveHistoryItem({
    required String userId,
    required ScanHistoryItem item,
  }) async {
    if (userId.isEmpty || item.id.isEmpty) {
      return;
    }

    // TODO: Wire this to Supabase scan_history table in the next step.
  }
}
