import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

import '../../../../app/design_tokens.dart';
import '../../../../app/router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/entrance_motion.dart';
import '../../../../shared/widgets/info_chip.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/presentation/utils/auth_error_message.dart';
import '../../../diagnosis/presentation/pages/result_page.dart';
import '../../../history/data/repositories/history_repository.dart';
import '../../../history/domain/models/scan_history_item.dart';
import '../../../scan/data/image_picker_service.dart';
import '../../../scan/domain/models/selected_image.dart';
import '../widgets/home_quick_option_card.dart';
import '../widgets/recent_scan_preview_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _cameraErrorMessage = 'Could not open camera.';
  static const _galleryErrorMessage = 'Could not open gallery.';

  static final ImagePickerService _imagePickerService = ImagePickerService();

  final HistoryRepository _historyRepository = HistoryRepository();
  final AuthRepository _authRepository = AuthRepository();
  late Future<List<ScanHistoryItem>> _recentScansFuture;

  @override
  void initState() {
    super.initState();
    _recentScansFuture = _loadRecentScans();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 390 ? 16.0 : 24.0;

    return AppShell(
      title: AppConstants.appTitle,
      actions: [
        IconButton(
          tooltip: 'History',
          onPressed: () => _openHistory(context),
          icon: const Icon(Icons.history_rounded),
        ),
        if (_authRepository.isAuthEnabled)
          IconButton(
            tooltip: 'Logout',
            onPressed: () => _handleLogout(context),
            icon: const Icon(Icons.logout_rounded),
          ),
      ],
      body: SingleChildScrollView(
        padding:
            EdgeInsets.fromLTRB(horizontalPadding, 8, horizontalPadding, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 390;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EntranceMotion(
                      child: _HomeHeroCard(
                        isCompact: isCompact,
                        onScanPressed: () => _handleCameraCapture(context),
                      ),
                    ),
                    const SizedBox(height: 18),
                    EntranceMotion(
                      delay: const Duration(milliseconds: 70),
                      child: _SectionLabel(
                        title: 'Choose an input',
                        subtitle:
                            'Start a fresh capture or review a saved leaf photo.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    EntranceMotion(
                      delay: const Duration(milliseconds: 110),
                      child: isCompact
                          ? Column(
                              children: [
                                HomeQuickOptionCard(
                                  title: 'Use camera',
                                  subtitle: 'Best for a new clear scan',
                                  icon: Icons.photo_camera_outlined,
                                  onTap: () => _handleCameraCapture(context),
                                ),
                                const SizedBox(height: 12),
                                HomeQuickOptionCard(
                                  title: 'Pick from gallery',
                                  subtitle: 'Analyze an existing image',
                                  icon: Icons.photo_library_outlined,
                                  onTap: () => _handleGallerySelection(context),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: HomeQuickOptionCard(
                                    title: 'Use camera',
                                    subtitle: 'Best for a new clear scan',
                                    icon: Icons.photo_camera_outlined,
                                    onTap: () => _handleCameraCapture(context),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: HomeQuickOptionCard(
                                    title: 'Pick from gallery',
                                    subtitle: 'Analyze an existing image',
                                    icon: Icons.photo_library_outlined,
                                    onTap: () =>
                                        _handleGallerySelection(context),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 18),
                    EntranceMotion(
                      delay: const Duration(milliseconds: 150),
                      child: _ScanTipsCard(isCompact: isCompact),
                    ),
                    const SizedBox(height: 22),
                    FutureBuilder<List<ScanHistoryItem>>(
                      future: _recentScansFuture,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return EntranceMotion(
                            delay: const Duration(milliseconds: 190),
                            child: _RecentEmptyCard(
                              title: 'Recent scans unavailable',
                              message: 'History could not be loaded right now.',
                              actionLabel: 'Open history',
                              onPressed: () => _openHistory(context),
                            ),
                          );
                        }

                        if (!snapshot.hasData) {
                          return const EntranceMotion(
                            delay: Duration(milliseconds: 190),
                            child: _RecentEmptyCard(
                              title: 'Loading recent scans',
                              message:
                                  'Your latest saved diagnosis will appear here.',
                            ),
                          );
                        }

                        final items = snapshot.data!;
                        if (items.isEmpty) {
                          return EntranceMotion(
                            delay: const Duration(milliseconds: 190),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _RecentSectionHeader(
                                  onViewAll: () => _openHistory(context),
                                ),
                                const SizedBox(height: 12),
                                _RecentEmptyCard(
                                  title: 'No saved scans yet',
                                  message:
                                      'Results you save after diagnosis will show up here for quick access.',
                                  actionLabel: 'Start scanning',
                                  onPressed: () =>
                                      _handleCameraCapture(context),
                                ),
                              ],
                            ),
                          );
                        }

                        final item = items.first;
                        return EntranceMotion(
                          delay: const Duration(milliseconds: 190),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _RecentSectionHeader(
                                onViewAll: () => _openHistory(context),
                              ),
                              const SizedBox(height: 12),
                              RecentScanPreviewCard(
                                item: item,
                                onTap: () => _openRecentScan(context, item),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleGallerySelection(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final SelectedImage? image = await _imagePickerService.pickFromGallery();

      if (image == null) {
        return;
      }

      await navigator.pushNamed(
        AppRouter.preview,
        arguments: image,
      );

      if (!context.mounted) {
        return;
      }

      _refreshRecentScans();
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text(_galleryErrorMessage)),
        );
    }
  }

  Future<void> _handleCameraCapture(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final SelectedImage? image = await _imagePickerService.pickFromCamera();

      if (image == null) {
        return;
      }

      await navigator.pushNamed(
        AppRouter.preview,
        arguments: image,
      );

      if (!context.mounted) {
        return;
      }

      _refreshRecentScans();
    } catch (_) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text(_cameraErrorMessage)),
        );
    }
  }

  Future<List<ScanHistoryItem>> _loadRecentScans() async {
    final items = await _historyRepository.getHistory();
    return items.take(1).toList(growable: false);
  }

  void _refreshRecentScans() {
    setState(() {
      _recentScansFuture = _loadRecentScans();
    });
  }

  Future<void> _openHistory(BuildContext context) async {
    await Navigator.pushNamed(context, AppRouter.history);

    if (!context.mounted) {
      return;
    }

    _refreshRecentScans();
  }

  Future<void> _openRecentScan(
    BuildContext context,
    ScanHistoryItem item,
  ) async {
    final imagePath = item.imagePath;

    if (imagePath == null || imagePath.isEmpty) {
      _showMessage(context, 'Image path missing.');
      return;
    }

    if (!File(imagePath).existsSync()) {
      _showMessage(
        context,
        'Saved image not found.',
      );
      return;
    }

    final image = SelectedImage(
      path: imagePath,
      name: path.basename(imagePath),
      source: 'history',
    );

    await Navigator.pushNamed(
      context,
      AppRouter.result,
      arguments: ResultPageArgs(
        selectedImage: image,
        allowSave: false,
      ),
    );

    if (!context.mounted) {
      return;
    }

    _refreshRecentScans();
  }

  Future<void> _handleLogout(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      await _authRepository.signOut();

      if (!context.mounted) {
        return;
      }

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Logged out successfully.')),
        );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(getAuthErrorMessage(error))),
        );
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }
}

class _HomeHeroCard extends StatelessWidget {
  const _HomeHeroCard({
    required this.onScanPressed,
    required this.isCompact,
  });

  final VoidCallback onScanPressed;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          ...AppShadows.card,
          ...AppShadows.glow,
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -30,
            right: -26,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -54,
            left: -28,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isCompact ? 20 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InfoChip(
                  label: 'AI plant health',
                  icon: Icons.auto_awesome_rounded,
                  backgroundColor: Color(0x26FFFFFF),
                  foregroundColor: Colors.white,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Smart disease scans for indoor plants',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Capture one clear leaf photo and get a fast AI diagnosis with practical care guidance.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.84),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isCompact) ...[
                      const SizedBox(width: 12),
                      const _HeroLeafMark(),
                    ],
                  ],
                ),
                if (isCompact) ...[
                  const SizedBox(height: 14),
                  const _HeroLeafMark(compact: true),
                ],
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Start new scan',
                  icon: Icons.document_scanner_outlined,
                  onPressed: onScanPressed,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: const [
                    _HeroStatPill(
                      value: 'Fast',
                      label: 'Results',
                    ),
                    _HeroStatPill(
                      value: '1 photo',
                      label: 'Needed',
                    ),
                    _HeroStatPill(
                      value: 'Guided',
                      label: 'Care tips',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroLeafMark extends StatelessWidget {
  const _HeroLeafMark({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 58.0 : 74.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(compact ? 20 : 26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.spa_rounded,
        color: Colors.white,
        size: compact ? 28 : 34,
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  const _HeroStatPill({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ScanTipsCard extends StatelessWidget {
  const _ScanTipsCard({
    required this.isCompact,
  });

  final bool isCompact;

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
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.tips_and_updates_outlined,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Better scans, better results',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Keep the image clean and focused.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          isCompact
              ? Column(
                  children: const [
                    _TipTile(
                      icon: Icons.center_focus_strong_rounded,
                      title: 'Single leaf',
                      subtitle: 'Avoid cluttered backgrounds.',
                    ),
                    SizedBox(height: 10),
                    _TipTile(
                      icon: Icons.wb_sunny_outlined,
                      title: 'Soft light',
                      subtitle: 'Natural light improves detail.',
                    ),
                    SizedBox(height: 10),
                    _TipTile(
                      icon: Icons.flip_to_front_rounded,
                      title: 'Fill the frame',
                      subtitle: 'Keep the damaged area visible.',
                    ),
                  ],
                )
              : const Row(
                  children: [
                    Expanded(
                      child: _TipTile(
                        icon: Icons.center_focus_strong_rounded,
                        title: 'Single leaf',
                        subtitle: 'Avoid cluttered backgrounds.',
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _TipTile(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Soft light',
                        subtitle: 'Natural light improves detail.',
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _TipTile(
                        icon: Icons.flip_to_front_rounded,
                        title: 'Fill frame',
                        subtitle: 'Keep the symptom visible.',
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  const _TipTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentSectionHeader extends StatelessWidget {
  const _RecentSectionHeader({
    required this.onViewAll,
  });

  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent scan',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Reopen your latest saved diagnosis.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onViewAll,
          child: const Text('View history'),
        ),
      ],
    );
  }
}

class _RecentEmptyCard extends StatelessWidget {
  const _RecentEmptyCard({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onPressed,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      color: AppColors.surfaceMuted,
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.history_rounded,
              size: 22,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (actionLabel != null && onPressed != null) ...[
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: onPressed,
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
