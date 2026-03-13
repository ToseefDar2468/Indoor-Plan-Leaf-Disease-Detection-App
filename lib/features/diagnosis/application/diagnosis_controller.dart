import 'package:flutter/foundation.dart';

import '../domain/models/diagnosis_result.dart';

class DiagnosisController extends ChangeNotifier {
  DiagnosisResult? currentResult;
  bool isLoading = false;

  void setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void setResult(DiagnosisResult? result) {
    currentResult = result;
    notifyListeners();
  }
}
