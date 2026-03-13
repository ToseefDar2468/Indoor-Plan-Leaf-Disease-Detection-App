import 'package:flutter/material.dart';

import '../../../../app/design_tokens.dart';
import '../../domain/models/diagnosis_result.dart';

class DiagnosisSeverityData {
  const DiagnosisSeverityData({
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

DiagnosisSeverityData deriveDiagnosisSeverity(DiagnosisResult result) {
  final normalizedStatus = result.healthStatus.toLowerCase();
  final normalizedLabel =
      '${result.displayName} ${result.rawLabel}'.toLowerCase();

  if (normalizedStatus.contains('healthy') ||
      normalizedLabel.contains('healthy')) {
    return const DiagnosisSeverityData(
      label: 'Low risk',
      icon: Icons.favorite_outline_rounded,
      foregroundColor: AppColors.success,
      backgroundColor: Color(0xFFE9F7EE),
    );
  }

  const highPriorityKeywords = <String>[
    'blight',
    'black rot',
    'mosaic',
    'virus',
    'greening',
  ];
  const moderateKeywords = <String>[
    'rust',
    'mildew',
    'spot',
    'mold',
    'scab',
    'septoria',
    'mites',
    'target',
    'rot',
  ];

  if (highPriorityKeywords.any(normalizedLabel.contains)) {
    return const DiagnosisSeverityData(
      label: 'High risk',
      icon: Icons.priority_high_rounded,
      foregroundColor: AppColors.error,
      backgroundColor: Color(0xFFFFECE9),
    );
  }

  if (moderateKeywords.any(normalizedLabel.contains)) {
    return const DiagnosisSeverityData(
      label: 'Attention',
      icon: Icons.warning_amber_rounded,
      foregroundColor: AppColors.warning,
      backgroundColor: AppColors.warningSoft,
    );
  }

  if (result.confidence < 0.65) {
    return const DiagnosisSeverityData(
      label: 'Review',
      icon: Icons.fact_check_outlined,
      foregroundColor: AppColors.info,
      backgroundColor: Color(0xFFEAF2FC),
    );
  }

  return const DiagnosisSeverityData(
    label: 'Monitor',
    icon: Icons.visibility_outlined,
    foregroundColor: AppColors.warning,
    backgroundColor: AppColors.warningSoft,
  );
}

class DiagnosisSeverityBadge extends StatelessWidget {
  const DiagnosisSeverityBadge({
    super.key,
    required this.data,
  });

  final DiagnosisSeverityData data;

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
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
