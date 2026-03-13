import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../domain/models/diagnosis_result.dart';
import '../../domain/models/disease_profile.dart';
import '../../domain/models/prediction_item.dart';
import 'tflite_inference_service.dart';

class DiagnosisMapper {
  DiagnosisMapper();

  static const _nonLeafLabel = 'non_leaf';
  static const _lowConfidenceMessage =
      'The uploaded image could not be analyzed confidently. '
      'Please use a clear image of a single plant leaf.';
  static const _nonLeafMessage =
      'The uploaded image does not appear to be a plant leaf. '
      'Please use a clear image of a single plant leaf.';
  static const _unexpectedErrorAdvice =
      'Retake the image and try again. If the issue continues, verify that the model assets are available.';

  Map<String, DiseaseProfile>? _diseaseProfilesByKey;

  Future<DiagnosisResult> mapInferenceResult(
    InferenceResultData inferenceResult,
  ) async {
    final topPredictions = inferenceResult.topResults
        .map(
          (item) => PredictionItem(
            rank: item.rank,
            displayName: item.label.displayName,
            confidence: item.confidence,
          ),
        )
        .toList(growable: false);

    if (inferenceResult.predictedLabel.rawLabel.toLowerCase() ==
        _nonLeafLabel) {
      return DiagnosisResult(
        displayName: 'Analysis Unavailable',
        rawLabel: inferenceResult.predictedLabel.rawLabel,
        confidence: inferenceResult.confidence,
        healthStatus: 'Unavailable',
        advice: _unexpectedErrorAdvice,
        profile: null,
        topPredictions: topPredictions,
        isError: true,
        message: _nonLeafMessage,
      );
    }

    if (inferenceResult.confidence < AppConstants.confidenceThreshold) {
      return DiagnosisResult(
        displayName: 'Analysis Unavailable',
        rawLabel: inferenceResult.predictedLabel.rawLabel,
        confidence: inferenceResult.confidence,
        healthStatus: 'Unavailable',
        advice: _unexpectedErrorAdvice,
        profile: null,
        topPredictions: topPredictions,
        isError: true,
        message: _lowConfidenceMessage,
      );
    }

    final diseaseProfilesByKey = await _loadDiseaseProfiles();
    final profile =
        diseaseProfilesByKey[inferenceResult.predictedLabel.diseaseKey] ??
            diseaseProfilesByKey['default_detected_class'];

    return DiagnosisResult(
      displayName: inferenceResult.predictedLabel.displayName,
      rawLabel: inferenceResult.predictedLabel.rawLabel,
      confidence: inferenceResult.confidence,
      healthStatus: inferenceResult.predictedLabel.isHealthy
          ? 'Healthy'
          : 'Needs Attention',
      advice: profile?.treatment ??
          'Monitor the plant and consider follow-up care if symptoms continue.',
      profile: profile,
      topPredictions: topPredictions,
    );
  }

  DiagnosisResult mapUnexpectedFailure({
    required String message,
  }) {
    return DiagnosisResult(
      displayName: 'Analysis Unavailable',
      rawLabel: '',
      confidence: 0.0,
      healthStatus: 'Unavailable',
      advice: _unexpectedErrorAdvice,
      profile: null,
      topPredictions: const [],
      isError: true,
      message: message,
    );
  }

  Future<Map<String, DiseaseProfile>> _loadDiseaseProfiles() async {
    final cachedProfiles = _diseaseProfilesByKey;

    if (cachedProfiles != null) {
      return cachedProfiles;
    }

    final decoded = jsonDecode(
      await rootBundle.loadString(AssetPaths.diseaseProfiles),
    );

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Disease profile asset must decode to a JSON object.',
      );
    }

    final profiles = decoded.map<String, DiseaseProfile>((key, value) {
      if (value is! Map<String, dynamic>) {
        throw FormatException('Disease profile "$key" must be a JSON object.');
      }

      final description = value['description'];
      final symptoms = value['symptoms'];
      final treatment = value['treatment'];
      final nextSteps = value['nextSteps'];

      if (description is! String ||
          symptoms is! String ||
          treatment is! String ||
          nextSteps is! List) {
        throw FormatException(
          'Disease profile "$key" must contain description, symptoms, treatment, and nextSteps.',
        );
      }

      return MapEntry(
        key,
        DiseaseProfile(
          key: key,
          description: description,
          symptoms: symptoms,
          treatment: treatment,
          nextSteps: nextSteps.map((step) => step.toString()).toList(
                growable: false,
              ),
        ),
      );
    });

    _diseaseProfilesByKey = Map.unmodifiable(profiles);
    return _diseaseProfilesByKey!;
  }
}
