import 'package:flutter/foundation.dart';

import '../../../auth/data/repositories/auth_repository.dart';
import '../../../diagnosis/domain/models/diagnosis_result.dart';
import '../../data/datasources/history_local_datasource.dart';
import '../datasources/history_remote_datasource.dart';
import '../datasources/history_storage_datasource.dart';
import '../../domain/models/scan_history_item.dart';

class HistoryRepository {
  HistoryRepository({
    HistoryLocalDataSource? localDataSource,
    HistoryRemoteDataSource? remoteDataSource,
    HistoryStorageDataSource? storageDataSource,
    AuthRepository? authRepository,
  })  : _localDataSource = localDataSource ?? const HistoryLocalDataSource(),
        _remoteDataSource = remoteDataSource ?? const HistoryRemoteDataSource(),
        _storageDataSource =
            storageDataSource ?? const HistoryStorageDataSource(),
        _authRepository = authRepository ?? AuthRepository();

  final HistoryLocalDataSource _localDataSource;
  final HistoryRemoteDataSource _remoteDataSource;
  final HistoryStorageDataSource _storageDataSource;
  final AuthRepository _authRepository;

  Future<List<ScanHistoryItem>> getHistory() async {
    final items = await _localDataSource.loadHistory();
    final sortedItems = [...items]
      ..sort((left, right) => right.timestamp.compareTo(left.timestamp));
    return List<ScanHistoryItem>.unmodifiable(sortedItems);
  }

  Future<List<ScanHistoryItem>> getHistoryForCurrentUser() async {
    final user = _authRepository.currentUser;

    if (_authRepository.isAuthEnabled && user != null) {
      final items = await _remoteDataSource.loadHistoryForUser(user.id);
      final sortedItems = [...items]
        ..sort((left, right) => right.timestamp.compareTo(left.timestamp));
      return List<ScanHistoryItem>.unmodifiable(sortedItems);
    }

    return getHistory();
  }

  Future<void> saveResult({
    required String imagePath,
    required DiagnosisResult result,
    String? imageUrl,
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

    await _saveResultToRemoteIfAuthenticated(
      item: newItem,
      imageUrl: imageUrl,
    );
  }

  Future<void> _saveResultToRemoteIfAuthenticated({
    required ScanHistoryItem item,
    String? imageUrl,
  }) async {
    final user = _authRepository.currentUser;

    if (!_authRepository.isAuthEnabled || user == null) {
      return;
    }

    final resolvedImageUrl = await _resolveImageUrl(
      userId: user.id,
      item: item,
      preferredImageUrl: imageUrl,
    );

    try {
      await _remoteDataSource.saveHistoryItem(
        userId: user.id,
        item: item,
        imageUrl: resolvedImageUrl,
      );
    } catch (error) {
      debugPrint('Remote history save failed: $error');
    }
  }

  Future<String?> _resolveImageUrl({
    required String userId,
    required ScanHistoryItem item,
    String? preferredImageUrl,
  }) async {
    final trimmedPreferredImageUrl = preferredImageUrl?.trim();
    if (trimmedPreferredImageUrl != null && trimmedPreferredImageUrl.isNotEmpty) {
      return trimmedPreferredImageUrl;
    }

    final localImagePath = item.imagePath;
    if (localImagePath == null || localImagePath.trim().isEmpty) {
      return null;
    }

    try {
      return await _storageDataSource.uploadScanImage(
        userId: userId,
        localImagePath: localImagePath,
        timestamp: item.timestamp,
      );
    } catch (error) {
      debugPrint('Image upload failed: $error');
      return null;
    }
  }
}
