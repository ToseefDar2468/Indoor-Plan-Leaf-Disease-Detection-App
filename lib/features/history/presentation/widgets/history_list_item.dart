import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/design_tokens.dart';
import '../../../../shared/widgets/info_chip.dart';
import '../../../../shared/widgets/pressable_scale.dart';

class HistoryListItem extends StatelessWidget {
  const HistoryListItem({
    super.key,
    required this.title,
    required this.confidenceText,
    required this.timestampText,
    this.imagePath,
    this.onTap,
  });

  final String title;
  final String confidenceText;
  final String timestampText;
  final String? imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasLocalImage = _hasLocalImage(imagePath);
    final hasNetworkImage = !hasLocalImage && _hasNetworkImage(imagePath);

    return PressableScale(
      enabled: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF8FBF7),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.colorScheme.outlineVariant),
              boxShadow: AppShadows.card,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 360;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: SizedBox(
                          width: isCompact ? 80 : 92,
                          height: isCompact ? 96 : 108,
                          child: hasLocalImage
                              ? Image.file(
                                  File(imagePath!),
                                  fit: BoxFit.cover,
                                )
                              : hasNetworkImage
                                  ? Image.network(
                                      imagePath!,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return _buildFallbackThumbnail(theme);
                                      },
                                    )
                                  : _buildFallbackThumbnail(theme),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                if (onTap != null) ...[
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryWash,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                InfoChip(
                                  icon: Icons.query_stats_rounded,
                                  label: confidenceText,
                                ),
                                InfoChip(
                                  icon: Icons.schedule_rounded,
                                  label: timestampText,
                                  backgroundColor: AppColors.surfaceTint,
                                  foregroundColor: AppColors.textSecondary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Saved AI diagnosis',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _hasLocalImage(String? value) {
    if (value == null || value.isEmpty) {
      return false;
    }

    return File(value).existsSync();
  }

  bool _hasNetworkImage(String? value) {
    if (value == null || value.isEmpty) {
      return false;
    }

    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme) {
      return false;
    }

    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  Widget _buildFallbackThumbnail(ThemeData theme) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppGradients.softHero,
      ),
      child: Icon(
        Icons.local_florist_rounded,
        color: theme.colorScheme.primary,
        size: 34,
      ),
    );
  }
}
