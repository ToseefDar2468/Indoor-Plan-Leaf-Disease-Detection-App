import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import 'image_preprocessor.dart';

class TfliteInferenceService {
  TfliteInferenceService({
    ImagePreprocessor? imagePreprocessor,
  }) : _imagePreprocessor = imagePreprocessor ?? const ImagePreprocessor();

  final ImagePreprocessor _imagePreprocessor;

  Interpreter? _interpreter;
  List<InferenceLabel>? _labels;
  int? _outputLabelCount;

  Future<void> loadModel() async {
    if (_interpreter != null) {
      return;
    }

    final interpreter = await Interpreter.fromAsset(AssetPaths.model);
    final inputTensor = interpreter.getInputTensor(0);
    final outputTensor = interpreter.getOutputTensor(0);
    final expectedInputShape = <int>[
      1,
      AppConstants.modelInputSize,
      AppConstants.modelInputSize,
      3,
    ];

    if (inputTensor.type != TensorType.float32) {
      interpreter.close();
      throw StateError(
        'Unexpected input tensor type: ${inputTensor.type}. Expected float32.',
      );
    }

    if (!listEquals(inputTensor.shape, expectedInputShape)) {
      interpreter.close();
      throw StateError(
        'Unexpected input tensor shape: ${inputTensor.shape}. '
        'Expected $expectedInputShape.',
      );
    }

    if (outputTensor.type != TensorType.float32) {
      interpreter.close();
      throw StateError(
        'Unexpected output tensor type: ${outputTensor.type}. Expected float32.',
      );
    }

    if (outputTensor.shape.length != 2 || outputTensor.shape.first != 1) {
      interpreter.close();
      throw StateError(
        'Unexpected output tensor shape: ${outputTensor.shape}. '
        'Expected [1, labelCount].',
      );
    }

    _outputLabelCount = outputTensor.shape.last;
    _interpreter = interpreter;
    _validateLoadedAssets();
  }

  Future<void> loadLabels() async {
    if (_labels != null) {
      return;
    }

    final decoded = jsonDecode(await rootBundle.loadString(AssetPaths.labels));

    if (decoded is! List) {
      throw const FormatException(
        'Label asset must decode to a JSON array of label definitions.',
      );
    }

    final labels = decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'Each label definition must be a JSON object.',
        );
      }

      return InferenceLabel.fromJson(item);
    }).toList(growable: false)
      ..sort((a, b) => a.index.compareTo(b.index));

    _validateLabelIndexes(labels);
    _labels = labels;
    _validateLoadedAssets();
  }

  Future<InferenceResultData> runInference(
    String imagePath, {
    int topResultCount = AppConstants.topPredictionCount,
  }) async {
    await loadModel();
    await loadLabels();

    final interpreter = _interpreter;
    final labels = _labels;

    if (interpreter == null || labels == null) {
      throw StateError('Inference service was not initialized correctly.');
    }

    _validateLoadedAssets();

    final inputTensor = await _imagePreprocessor.preprocessImage(
      imagePath: imagePath,
      inputSize: AppConstants.modelInputSize,
    );
    final outputTensor = List.generate(
      1,
      (_) => List<double>.filled(labels.length, 0.0, growable: false),
      growable: false,
    );

    interpreter.run(inputTensor, outputTensor);

    final probabilities = List<double>.unmodifiable(outputTensor.first);
    final rankedResults = _buildTopResults(
      probabilities: probabilities,
      labels: labels,
      topResultCount: topResultCount,
    );

    if (rankedResults.isEmpty) {
      throw StateError('Model inference returned no ranked predictions.');
    }

    final bestResult = rankedResults.first;

    return InferenceResultData(
      imagePath: imagePath,
      predictedIndex: bestResult.label.index,
      predictedLabel: bestResult.label,
      confidence: bestResult.confidence,
      topResults: rankedResults,
    );
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }

  List<InferencePrediction> _buildTopResults({
    required List<double> probabilities,
    required List<InferenceLabel> labels,
    required int topResultCount,
  }) {
    final rankedIndexes = List<int>.generate(
      probabilities.length,
      (index) => index,
      growable: false,
    )..sort(
        (left, right) => probabilities[right].compareTo(probabilities[left]),
      );

    final maxItems = topResultCount.clamp(1, labels.length);

    return List<InferencePrediction>.generate(
      maxItems,
      (listIndex) {
        final labelIndex = rankedIndexes[listIndex];
        return InferencePrediction(
          rank: listIndex + 1,
          label: labels[labelIndex],
          confidence: probabilities[labelIndex],
        );
      },
      growable: false,
    );
  }

  void _validateLoadedAssets() {
    final labels = _labels;
    final outputLabelCount = _outputLabelCount;

    if (labels == null || outputLabelCount == null) {
      return;
    }

    if (labels.length != outputLabelCount) {
      throw StateError(
        'Label count mismatch. labels.json contains ${labels.length} labels, '
        'but the model output expects $outputLabelCount.',
      );
    }
  }

  void _validateLabelIndexes(List<InferenceLabel> labels) {
    for (var index = 0; index < labels.length; index++) {
      if (labels[index].index != index) {
        throw FormatException(
          'labels.json contains a non-sequential label index at position $index: '
          '${labels[index].index}.',
        );
      }
    }
  }
}

class InferenceLabel {
  const InferenceLabel({
    required this.index,
    required this.rawLabel,
    required this.displayName,
    required this.isHealthy,
    required this.diseaseKey,
  });

  final int index;
  final String rawLabel;
  final String displayName;
  final bool isHealthy;
  final String diseaseKey;

  factory InferenceLabel.fromJson(Map<String, dynamic> json) {
    final index = json['index'];
    final rawLabel = json['rawLabel'];
    final displayName = json['displayName'];
    final isHealthy = json['isHealthy'];
    final diseaseKey = json['diseaseKey'];

    if (index is! int ||
        rawLabel is! String ||
        displayName is! String ||
        isHealthy is! bool ||
        diseaseKey is! String) {
      throw const FormatException(
        'Each label must contain index, rawLabel, displayName, isHealthy, and diseaseKey.',
      );
    }

    return InferenceLabel(
      index: index,
      rawLabel: rawLabel,
      displayName: displayName,
      isHealthy: isHealthy,
      diseaseKey: diseaseKey,
    );
  }
}

class InferencePrediction {
  const InferencePrediction({
    required this.rank,
    required this.label,
    required this.confidence,
  });

  final int rank;
  final InferenceLabel label;
  final double confidence;
}

class InferenceResultData {
  const InferenceResultData({
    required this.imagePath,
    required this.predictedIndex,
    required this.predictedLabel,
    required this.confidence,
    required this.topResults,
  });

  final String imagePath;
  final int predictedIndex;
  final InferenceLabel predictedLabel;
  final double confidence;
  final List<InferencePrediction> topResults;
}
