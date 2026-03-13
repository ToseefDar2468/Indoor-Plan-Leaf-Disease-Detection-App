import '../../domain/models/diagnosis_result.dart';
import '../services/diagnosis_mapper.dart';
import '../services/tflite_inference_service.dart';

class DiagnosisRepository {
  DiagnosisRepository({
    TfliteInferenceService? inferenceService,
    DiagnosisMapper? diagnosisMapper,
  })  : _inferenceService = inferenceService ?? TfliteInferenceService(),
        _diagnosisMapper = diagnosisMapper ?? DiagnosisMapper();

  final TfliteInferenceService _inferenceService;
  final DiagnosisMapper _diagnosisMapper;

  Future<DiagnosisResult> runDiagnosis(String imagePath) async {
    try {
      final inferenceResult = await _inferenceService.runInference(imagePath);
      return _diagnosisMapper.mapInferenceResult(inferenceResult);
    } catch (error) {
      return _diagnosisMapper.mapUnexpectedFailure(
        message: 'Diagnosis failed: $error',
      );
    }
  }
}
