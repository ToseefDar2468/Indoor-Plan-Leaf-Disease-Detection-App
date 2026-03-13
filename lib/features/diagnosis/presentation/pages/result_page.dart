import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/design_tokens.dart';
import '../../../../app/router.dart';
import '../../../../core/utils/result_formatters.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/entrance_motion.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/info_chip.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../../history/data/repositories/history_repository.dart';
import '../../../scan/domain/models/selected_image.dart';
import '../../data/repositories/diagnosis_repository.dart';
import '../../domain/models/diagnosis_result.dart';
import '../widgets/analysis_loading_view.dart';
import '../widgets/fallback_card.dart';
import '../widgets/treatment_card.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({
    super.key,
    this.selectedImage,
    this.allowSave = true,
  });

  final SelectedImage? selectedImage;
  final bool allowSave;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final DiagnosisRepository _diagnosisRepository = DiagnosisRepository();
  final HistoryRepository _historyRepository = HistoryRepository();
  late Future<DiagnosisResult> _resultFuture;
  bool _isSaving = false;
  bool _hasSaved = false;

  @override
  void initState() {
    super.initState();
    _resultFuture = _loadDiagnosisResult();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Result',
      body: FutureBuilder<DiagnosisResult>(
        future: _resultFuture,
        builder: (context, snapshot) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _buildSnapshotBody(context, snapshot),
          );
        },
      ),
    );
  }

  Widget _buildSnapshotBody(
    BuildContext context,
    AsyncSnapshot<DiagnosisResult> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return AnalysisLoadingView(
        key: const ValueKey('loading'),
        selectedImage: widget.selectedImage,
      );
    }

    if (snapshot.hasError) {
      return _buildFailureState(
        context,
        'Analysis failed.',
      );
    }

    final result = snapshot.data;
    if (result == null) {
      return _buildFailureState(
        context,
        'No result available.',
      );
    }

    if (result.isError) {
      return _buildErrorResult(context, result);
    }

    return _buildSuccessResult(context, result);
  }

  Future<DiagnosisResult> _loadDiagnosisResult() async {
    final selectedImage = widget.selectedImage;

    if (selectedImage == null) {
      return DiagnosisResult(
        displayName: 'Analysis Unavailable',
        rawLabel: '',
        confidence: 0.0,
        healthStatus: 'Unavailable',
        advice: 'Select an image and try again.',
        profile: null,
        topPredictions: const [],
        isError: true,
        message: 'No image to analyze.',
      );
    }

    return _diagnosisRepository.runDiagnosis(selectedImage.path);
  }

  Widget _buildSuccessResult(BuildContext context, DiagnosisResult result) {
    final image = widget.selectedImage;
    final status = _derivePredictionStatus(result);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 390 ? 16.0 : 24.0;
    final shortSummary = _toShortText(_buildShortExplanation(result),
        maxSentences: 2, maxLength: 132);
    final careTips = _buildCareTips(result).take(3).toList(growable: false);

    return ListView(
      key: const ValueKey('success'),
      padding: EdgeInsets.fromLTRB(horizontalPadding, 8, horizontalPadding, 32),
      children: [
        EntranceMotion(
          child: _ResultSummaryCard(
            image: image,
            result: result,
            status: status,
            summary: shortSummary,
          ),
        ),
        const SizedBox(height: 16),
        EntranceMotion(
          delay: const Duration(milliseconds: 70),
          child: _CompactCareCard(
            tips: careTips,
          ),
        ),
        const SizedBox(height: 18),
        EntranceMotion(
          delay: const Duration(milliseconds: 120),
          child: SurfaceCard(
            color: AppColors.surfaceMuted,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Actions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.allowSave
                      ? 'Save this result or run a new scan.'
                      : 'Start another scan when you are ready.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 14),
                if (widget.allowSave) ...[
                  PrimaryButton(
                    label: _hasSaved ? 'Saved to history' : 'Save result',
                    icon: _hasSaved
                        ? Icons.check_circle_outline_rounded
                        : Icons.bookmark_add_outlined,
                    isLoading: _isSaving,
                    onPressed: (_isSaving || _hasSaved || image == null)
                        ? null
                        : () => _saveResult(context, image.path, result),
                  ),
                  const SizedBox(height: 12),
                ],
                SecondaryButton(
                  label: 'Scan another leaf',
                  icon: Icons.restart_alt_rounded,
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRouter.home,
                    (route) => false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorResult(BuildContext context, DiagnosisResult result) {
    final image = widget.selectedImage;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 390 ? 16.0 : 24.0;

    return ListView(
      key: const ValueKey('error-result'),
      padding: EdgeInsets.fromLTRB(horizontalPadding, 8, horizontalPadding, 32),
      children: [
        EntranceMotion(
          child: SurfaceCard(
            borderRadius: AppRadii.cardLarge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (image != null) ...[
                  Hero(
                    tag: 'selected-image-${image.path}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: 1.08,
                        child: Image.file(
                          File(image.path),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                const InfoChip(
                  label: 'Result unclear',
                  icon: Icons.search_off_rounded,
                  backgroundColor: AppColors.warningSoft,
                  foregroundColor: AppColors.warning,
                ),
                const SizedBox(height: 12),
                Text(
                  'The image did not produce a clear diagnosis.',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'Try a brighter, sharper photo focused on one affected leaf.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        EntranceMotion(
          delay: const Duration(milliseconds: 70),
          child: FallbackCard(
            message: result.message ?? 'This image could not be analyzed.',
          ),
        ),
        const SizedBox(height: 16),
        EntranceMotion(
          delay: const Duration(milliseconds: 120),
          child: TreatmentCard(
            title: 'What to do next',
            icon: Icons.spa_outlined,
            body: result.advice,
          ),
        ),
        const SizedBox(height: 20),
        EntranceMotion(
          delay: const Duration(milliseconds: 170),
          child: SecondaryButton(
            label: 'Scan again',
            icon: Icons.restart_alt_rounded,
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRouter.home,
              (route) => false,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFailureState(BuildContext context, String message) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 390 ? 16.0 : 24.0;

    return ListView(
      key: const ValueKey('failure'),
      padding: EdgeInsets.fromLTRB(horizontalPadding, 8, horizontalPadding, 32),
      children: [
        ErrorView(message: message),
        const SizedBox(height: 24),
        SecondaryButton(
          label: 'Scan again',
          icon: Icons.restart_alt_rounded,
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRouter.home,
            (route) => false,
          ),
        ),
      ],
    );
  }

  Future<void> _saveResult(
    BuildContext context,
    String imagePath,
    DiagnosisResult result,
  ) async {
    setState(() {
      _isSaving = true;
    });

    try {
      await _historyRepository.saveResult(
        imagePath: imagePath,
        result: result,
      );

      if (!context.mounted) {
        return;
      }

      setState(() {
        _isSaving = false;
        _hasSaved = true;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Saved to history.')),
        );
    } catch (_) {
      if (!context.mounted) {
        return;
      }

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not save result.')),
        );
    }
  }
}

class _ResultSummaryCard extends StatelessWidget {
  const _ResultSummaryCard({
    required this.image,
    required this.result,
    required this.status,
    required this.summary,
  });

  final SelectedImage? image;
  final DiagnosisResult result;
  final _PredictionStatusData status;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final normalizedHealthStatus = result.healthStatus.trim().toLowerCase();
    final normalizedStatusLabel = status.label.trim().toLowerCase();
    final showHealthChip = normalizedHealthStatus.isNotEmpty &&
        normalizedHealthStatus != normalizedStatusLabel;

    return SurfaceCard(
      borderRadius: AppRadii.cardLarge,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: AppShadows.card,
            ),
            child: Hero(
              tag: image != null
                  ? 'selected-image-${image!.path}'
                  : 'selected-image-missing',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1.04,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (image != null)
                        Image.file(
                          File(image!.path),
                          fit: BoxFit.cover,
                        )
                      else
                        DecoratedBox(
                          decoration: const BoxDecoration(
                            gradient: AppGradients.softHero,
                          ),
                          child: Icon(
                            Icons.image_search_rounded,
                            size: 42,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.06),
                              Colors.black.withValues(alpha: 0.48),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: _PredictionStatusBadge(data: status),
                      ),
                      Positioned(
                        right: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            formatConfidencePercent(result.confidence),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            result.displayName,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.textPrimary,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (showHealthChip)
                InfoChip(
                  label: result.healthStatus,
                  icon: Icons.favorite_outline_rounded,
                  backgroundColor: AppColors.surfaceTint,
                  foregroundColor: AppColors.textSecondary,
                ),
              InfoChip(
                label: status.label,
                icon: status.icon,
                backgroundColor: status.backgroundColor,
                foregroundColor: status.foregroundColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          _ConfidenceBand(confidence: result.confidence),
        ],
      ),
    );
  }
}

class _ConfidenceBand extends StatelessWidget {
  const _ConfidenceBand({
    required this.confidence,
  });

  final double confidence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: confidence.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Confidence',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatConfidencePercent(animatedValue),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: animatedValue,
                  minHeight: 8,
                  backgroundColor: AppColors.secondarySoft,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompactCareCard extends StatelessWidget {
  const _CompactCareCard({
    required this.tips,
  });

  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      color: AppColors.surfaceMuted,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Treatment & care',
                style: theme.textTheme.titleMedium,
              ),
              const Spacer(),
              const InfoChip(
                label: 'Quick steps',
                icon: Icons.spa_outlined,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tips.asMap().entries.map(
                (entry) => Padding(
                  padding: EdgeInsets.only(
                    bottom: entry.key == tips.length - 1 ? 0 : 10,
                  ),
                  child: _CareTipLine(
                    text: entry.value,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _CareTipLine extends StatelessWidget {
  const _CareTipLine({
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.check_rounded,
              size: 14,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PredictionStatusData {
  const _PredictionStatusData({
    required this.label,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final String label;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
}

class _PredictionStatusBadge extends StatelessWidget {
  const _PredictionStatusBadge({
    required this.data,
  });

  final _PredictionStatusData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: data.backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: data.foregroundColor.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            data.icon,
            size: 16,
            color: data.foregroundColor,
          ),
          const SizedBox(width: 6),
          Text(
            data.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: data.foregroundColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

_PredictionStatusData _derivePredictionStatus(DiagnosisResult result) {
  final normalizedStatus = result.healthStatus.toLowerCase();
  final normalizedLabel =
      '${result.displayName} ${result.rawLabel}'.toLowerCase();

  if (normalizedStatus.contains('healthy') ||
      normalizedLabel.contains('healthy')) {
    return const _PredictionStatusData(
      label: 'Healthy',
      icon: Icons.favorite_outline_rounded,
      foregroundColor: AppColors.success,
      backgroundColor: AppColors.successSoft,
    );
  }

  const severeKeywords = <String>[
    'blight',
    'black rot',
    'mosaic',
    'virus',
    'greening',
  ];

  if (severeKeywords.any(normalizedLabel.contains) &&
      result.confidence >= 0.70) {
    return const _PredictionStatusData(
      label: 'Severe infection',
      icon: Icons.priority_high_rounded,
      foregroundColor: AppColors.error,
      backgroundColor: AppColors.errorSoft,
    );
  }

  return const _PredictionStatusData(
    label: 'Needs attention',
    icon: Icons.healing_outlined,
    foregroundColor: AppColors.warning,
    backgroundColor: AppColors.warningSoft,
  );
}

String _buildShortExplanation(DiagnosisResult result) {
  final description = result.profile?.description;
  final source = (description != null && description.trim().isNotEmpty)
      ? description
      : result.advice;
  return _toShortText(source, maxSentences: 2, maxLength: 170);
}

List<String> _buildCareTips(DiagnosisResult result) {
  final tips = result.profile?.nextSteps
          .where((tip) => tip.trim().isNotEmpty)
          .map((tip) => _toShortText(tip, maxSentences: 1, maxLength: 88))
          .take(3)
          .toList(growable: false) ??
      const <String>[];

  if (tips.isNotEmpty) {
    return tips;
  }

  final fallbackTips =
      _extractBulletTips(result.profile?.treatment ?? result.advice);
  if (fallbackTips.isNotEmpty) {
    return fallbackTips;
  }

  return const [
    'Keep the affected leaf dry and well ventilated.',
    'Remove damaged leaves if symptoms spread.',
    'Scan again after a few days to compare changes.',
  ];
}

List<String> _extractBulletTips(String text) {
  final normalized = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (normalized.isEmpty) {
    return const [];
  }

  final sentences = normalized
      .split(RegExp(r'(?<=[.!?])\s+'))
      .map((sentence) => sentence.trim())
      .where((sentence) => sentence.isNotEmpty)
      .take(3)
      .map((sentence) => _toShortText(sentence, maxSentences: 1, maxLength: 88))
      .toList(growable: false);

  return sentences;
}

String _toShortText(
  String text, {
  required int maxSentences,
  required int maxLength,
  String? fallback,
}) {
  final normalized = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (normalized.isEmpty) {
    return fallback ?? '';
  }

  final sentenceMatches = RegExp(r'[^.!?]+[.!?]?')
      .allMatches(normalized)
      .map((match) => match.group(0)!.trim())
      .where((sentence) => sentence.isNotEmpty)
      .take(maxSentences)
      .toList(growable: false);

  final selected =
      sentenceMatches.isEmpty ? normalized : sentenceMatches.join(' ');

  if (selected.length <= maxLength) {
    return selected;
  }

  return '${selected.substring(0, maxLength - 1).trimRight()}...';
}

class ResultPageArgs {
  const ResultPageArgs({
    required this.selectedImage,
    this.allowSave = true,
  });

  final SelectedImage? selectedImage;
  final bool allowSave;
}
