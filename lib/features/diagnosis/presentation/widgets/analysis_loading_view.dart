import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/design_tokens.dart';
import '../../../../shared/widgets/info_chip.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../../scan/domain/models/selected_image.dart';

class AnalysisLoadingView extends StatefulWidget {
  const AnalysisLoadingView({
    super.key,
    required this.selectedImage,
  });

  final SelectedImage? selectedImage;

  @override
  State<AnalysisLoadingView> createState() => _AnalysisLoadingViewState();
}

class _AnalysisLoadingViewState extends State<AnalysisLoadingView>
    with SingleTickerProviderStateMixin {
  static const _tips = <String>[
    'Checking texture patterns',
    'Reviewing color variation',
    'Comparing likely matches',
  ];

  static const _steps = <String>[
    'Preparing image',
    'Running model',
    'Building result',
  ];

  late final AnimationController _pulseController;
  Timer? _tipTimer;
  int _tipIndex = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _tipTimer = Timer.periodic(const Duration(milliseconds: 1800), (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _tipIndex = (_tipIndex + 1) % _tips.length;
      });
    });
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedImage = widget.selectedImage;

    return ListView(
      key: const ValueKey('analysis-loading'),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        SurfaceCard(
          padding: const EdgeInsets.all(18),
          borderRadius: AppRadii.cardLarge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LoadingHero(
                controller: _pulseController,
                selectedImage: selectedImage,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  InfoChip(
                    icon: Icons.auto_awesome_rounded,
                    label: 'AI scan in progress',
                  ),
                  InfoChip(
                    icon: Icons.timelapse_rounded,
                    label: 'Usually a few seconds',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Analyzing plant health',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'The model is reading visual patterns from your leaf photo and preparing the most likely diagnosis.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: Container(
                  key: ValueKey(_tips[_tipIndex]),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.psychology_alt_outlined,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _tips[_tipIndex],
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ..._steps.asMap().entries.map(
                    (entry) => Padding(
                      padding: EdgeInsets.only(
                        bottom: entry.key == _steps.length - 1 ? 0 : 12,
                      ),
                      child: _LoadingStep(
                        label: entry.value,
                        isActive: entry.key <= _tipIndex,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoadingHero extends StatelessWidget {
  const _LoadingHero({
    required this.controller,
    required this.selectedImage,
  });

  final AnimationController controller;
  final SelectedImage? selectedImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AspectRatio(
      aspectRatio: 1.04,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF7FBF7),
                    Color(0xFFE8F3EB),
                    Color(0xFFF8FBF8),
                  ],
                ),
              ),
            ),
          ),
          if (selectedImage != null)
            Hero(
              tag: 'selected-image-${selectedImage!.path}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.file(
                  File(selectedImage!.path),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            )
          else
            Icon(
              Icons.image_search_rounded,
              size: 54,
              color: theme.colorScheme.primary,
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.04),
                    Colors.black.withValues(alpha: 0.28),
                  ],
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final value = Curves.easeOut.transform(controller.value);
              return Stack(
                alignment: Alignment.center,
                children: [
                  _PulseRing(
                      scale: 1 + (value * 0.22),
                      opacity: 0.18 - (value * 0.14)),
                  _PulseRing(
                      scale: 1.12 + (value * 0.18),
                      opacity: 0.10 - (value * 0.08)),
                  child!,
                ],
              );
            },
            child: Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.26),
                ),
              ),
              child: Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.88),
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.soft,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      strokeWidth: 3.2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: const LinearProgressIndicator(minHeight: 10),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  const _PulseRing({
    required this.scale,
    required this.opacity,
  });

  final double scale;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 128,
        height: 128,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: opacity.clamp(0.0, 1.0)),
            width: 1.3,
          ),
        ),
      ),
    );
  }
}

class _LoadingStep extends StatelessWidget {
  const _LoadingStep({
    required this.label,
    required this.isActive,
  });

  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryWash : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? theme.colorScheme.primary.withValues(alpha: 0.18)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              isActive ? Icons.check_rounded : Icons.more_horiz_rounded,
              size: 16,
              color: isActive ? Colors.white : theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color:
                    isActive ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
