import 'package:flutter/foundation.dart';

import '../domain/models/selected_image.dart';

class ScanSessionController extends ChangeNotifier {
  SelectedImage? selectedImage;
  bool isAnalyzing = false;

  void setSelectedImage(SelectedImage image) {
    selectedImage = image;
    notifyListeners();
  }

  void clearSelection() {
    selectedImage = null;
    notifyListeners();
  }

  void setAnalyzing(bool value) {
    isAnalyzing = value;
    notifyListeners();
  }
}
