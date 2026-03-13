class PredictionItem {
  const PredictionItem({
    required this.rank,
    required this.displayName,
    required this.confidence,
  });

  final int rank;
  final String displayName;
  final double confidence;
}
