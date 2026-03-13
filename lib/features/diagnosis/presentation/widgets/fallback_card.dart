import 'package:flutter/material.dart';

import '../../../../app/design_tokens.dart';
import '../../../../shared/widgets/surface_card.dart';

class FallbackCard extends StatelessWidget {
  const FallbackCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      color: const Color(0xFFFFFBF4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE8C7),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Low confidence result',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF6E4C12),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF6E4C12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
