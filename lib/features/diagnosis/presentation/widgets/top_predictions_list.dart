import 'package:flutter/material.dart';

import '../../../../app/design_tokens.dart';
import '../../../../core/utils/result_formatters.dart';
import '../../../../shared/widgets/info_chip.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../domain/models/prediction_item.dart';

class TopPredictionsList extends StatelessWidget {
  const TopPredictionsList({super.key, required this.items});

  final List<PredictionItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: theme.copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: Text(
            'Other likely matches',
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Text(
            'Useful when confidence is moderate.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          children: [
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'No alternative predictions available.',
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else
              ...items.asMap().entries.map(
                    (entry) => Padding(
                      padding: EdgeInsets.only(
                        top: entry.key == 0 ? 6 : 0,
                        bottom: entry.key == items.length - 1 ? 0 : 12,
                      ),
                      child: _PredictionRow(
                        rank: entry.key + 1,
                        item: entry.value,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _PredictionRow extends StatelessWidget {
  const _PredictionRow({
    required this.rank,
    required this.item,
  });

  final int rank;
  final PredictionItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InfoChip(
                label: '#$rank',
                icon: Icons.stacked_bar_chart_rounded,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatConfidencePercent(item.confidence),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: item.confidence.clamp(0.0, 1.0),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
