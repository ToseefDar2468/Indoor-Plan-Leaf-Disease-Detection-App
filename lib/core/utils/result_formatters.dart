String formatConfidencePercent(double confidence) {
  final percent = confidence * 100;
  return '${percent.toStringAsFixed(1)}%';
}
