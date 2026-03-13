import 'disease_profile.dart';
import 'prediction_item.dart';

class DiagnosisResult {
  const DiagnosisResult({
    required this.displayName,
    required this.rawLabel,
    required this.confidence,
    required this.healthStatus,
    required this.advice,
    required this.profile,
    required this.topPredictions,
    this.isError = false,
    this.message,
  });

  final String displayName;
  final String rawLabel;
  final double confidence;
  final String healthStatus;
  final String advice;
  final DiseaseProfile? profile;
  final List<PredictionItem> topPredictions;
  final bool isError;
  final String? message;
}
