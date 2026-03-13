import 'package:flutter/foundation.dart';

import '../domain/models/scan_history_item.dart';

class HistoryController extends ChangeNotifier {
  final List<ScanHistoryItem> items = <ScanHistoryItem>[];

  void setItems(List<ScanHistoryItem> nextItems) {
    items
      ..clear()
      ..addAll(nextItems);
    notifyListeners();
  }
}
