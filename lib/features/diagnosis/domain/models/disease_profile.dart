class DiseaseProfile {
  const DiseaseProfile({
    required this.key,
    required this.description,
    required this.symptoms,
    required this.treatment,
    required this.nextSteps,
  });

  final String key;
  final String description;
  final String symptoms;
  final String treatment;
  final List<String> nextSteps;
}
