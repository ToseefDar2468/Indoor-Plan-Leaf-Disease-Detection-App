import '../../../diagnosis/domain/models/diagnosis_result.dart';
import '../../data/datasources/history_local_datasource.dart';
import '../../domain/models/scan_history_item.dart';

class HistoryRepository {
  HistoryRepository({
    HistoryLocalDataSource? localDataSource,
  }) : _localDataSource = localDataSource ?? const HistoryLocalDataSource();

  final HistoryLocalDataSource _localDataSource;

  Future<List<ScanHistoryItem>> getHistory() async {
    final items = await _localDataSource.loadHistory();
    final sortedItems = [...items]
      ..sort((left, right) => right.timestamp.compareTo(left.timestamp));
    return List<ScanHistoryItem>.unmodifiable(sortedItems);
  }

  Future<void> saveResult({
    required String imagePath,
    required DiagnosisResult result,
  }) async {
    final currentItems = await _localDataSource.loadHistory();
    final timestamp = DateTime.now();
    final newItem = ScanHistoryItem(
      id: timestamp.microsecondsSinceEpoch.toString(),
      imagePath: imagePath,
      predictedLabel: result.displayName,
      confidence: result.confidence,
      timestamp: timestamp,
    );

    final updatedItems = <ScanHistoryItem>[
      newItem,
      ...currentItems,
    ];

    await _localDataSource.saveHistory(updatedItems);
  }
}
