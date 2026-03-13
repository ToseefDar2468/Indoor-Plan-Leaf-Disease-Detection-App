class ScanHistoryItem {
  const ScanHistoryItem({
    required this.id,
    required this.imagePath,
    required this.predictedLabel,
    required this.confidence,
    required this.timestamp,
  });

  final String id;
  final String? imagePath;
  final String predictedLabel;
  final double confidence;
  final DateTime timestamp;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'imagePath': imagePath,
      'predictedLabel': predictedLabel,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ScanHistoryItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final imagePath = json['imagePath'];
    final predictedLabel = json['predictedLabel'] ?? json['predictedClass'];
    final confidence = json['confidence'];
    final confidenceText = json['confidenceText'];
    final timestamp = json['timestamp'];

    if (id is! String || predictedLabel is! String || timestamp is! String) {
      throw const FormatException('Invalid scan history entry format.');
    }

    return ScanHistoryItem(
      id: id,
      imagePath: imagePath is String && imagePath.isNotEmpty ? imagePath : null,
      predictedLabel: predictedLabel,
      confidence: _parseConfidence(confidence, confidenceText),
      timestamp: DateTime.parse(timestamp),
    );
  }

  static double _parseConfidence(Object? confidence, Object? confidenceText) {
    if (confidence is num) {
      return confidence.toDouble();
    }

    if (confidenceText is String) {
      final normalizedText = confidenceText.replaceAll('%', '').trim();
      final numericPart = normalizedText.split(' ').first;
      final parsedValue = double.tryParse(numericPart);
      if (parsedValue != null) {
        return parsedValue / 100.0;
      }
    }

    return 0.0;
  }
}
