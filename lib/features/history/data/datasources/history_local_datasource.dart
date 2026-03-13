import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/models/scan_history_item.dart';

class HistoryLocalDataSource {
  const HistoryLocalDataSource();

  static const _historyStorageKey = 'scan_history_items';

  Future<List<ScanHistoryItem>> loadHistory() async {
    final preferences = await SharedPreferences.getInstance();
    final rawJson = preferences.getString(_historyStorageKey);

    if (rawJson == null || rawJson.isEmpty) {
      return const <ScanHistoryItem>[];
    }

    final decoded = jsonDecode(rawJson);

    if (decoded is! List) {
      throw const FormatException('Stored history must be a JSON array.');
    }

    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid stored history item.');
      }

      return ScanHistoryItem.fromJson(item);
    }).toList(growable: false);
  }

  Future<void> saveHistory(List<ScanHistoryItem> items) async {
    final preferences = await SharedPreferences.getInstance();
    final trimmedItems = items.take(AppConstants.maxHistoryEntries).toList(
          growable: false,
        );

    await preferences.setString(
      _historyStorageKey,
      jsonEncode(trimmedItems.map((item) => item.toJson()).toList()),
    );
  }
}
