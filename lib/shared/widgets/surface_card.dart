import 'package:flutter/material.dart';

import '../../app/design_tokens.dart';

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveRadius = borderRadius ?? AppRadii.card;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: color == null ? AppGradients.surface : null,
        color: color,
        borderRadius: effectiveRadius,
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.9),
        ),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: effectiveRadius,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
