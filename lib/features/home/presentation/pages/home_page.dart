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
import '../../../scan/presentation/widgets/image_source_sheet.dart';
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
                        onScanPressed: () => _startScanFlow(context),
                      ),
                    ),
                    const SizedBox(height: 14),
                    EntranceMotion(
                      delay: const Duration(milliseconds: 80),
                      child: const _ScanTipsCard(),
                    ),
                    const SizedBox(height: 18),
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
                                  onPressed: () => _startScanFlow(context),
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

  Future<void> _startScanFlow(BuildContext context) async {
    final selectedSource = await showModalBottomSheet<ImageSourceChoice>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => const ImageSourceSheet(),
    );

    if (!context.mounted || selectedSource == null) {
      return;
    }

    switch (selectedSource) {
      case ImageSourceChoice.camera:
        await _handleCameraCapture(context);
      case ImageSourceChoice.gallery:
        await _handleGallerySelection(context);
    }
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
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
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
              width: 128,
              height: 128,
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
              width: 148,
              height: 148,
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
                const SizedBox(height: 22),
                _HeroScanCta(onPressed: onScanPressed),
                const SizedBox(height: 12),
                Text(
                  'One clear image is enough for a fast result.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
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
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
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

class _HeroScanCta extends StatelessWidget {
  const _HeroScanCta({
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: PrimaryButton(
          label: 'Scan Plant',
          icon: Icons.document_scanner_outlined,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _ScanTipsCard extends StatelessWidget {
  const _ScanTipsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const tipItems = <_TipTileData>[
      _TipTileData(
        icon: Icons.center_focus_strong_rounded,
        title: 'Single leaf',
        subtitle: 'Avoid cluttered backgrounds.',
      ),
      _TipTileData(
        icon: Icons.wb_sunny_outlined,
        title: 'Soft light',
        subtitle: 'Natural light improves detail.',
      ),
      _TipTileData(
        icon: Icons.flip_to_front_rounded,
        title: 'Fill frame',
        subtitle: 'Keep the symptom visible.',
      ),
    ];

    return SurfaceCard(
      color: AppColors.surfaceMuted,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.tips_and_updates_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Better scans, better results',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 3),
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
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final useRow = constraints.maxWidth >= 380;

              if (!useRow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: tipItems
                      .map(
                        (item) => Padding(
                          padding: EdgeInsets.only(
                            bottom: item == tipItems.last ? 0 : 8,
                          ),
                          child: _TipTile(
                            icon: item.icon,
                            title: item.title,
                            subtitle: item.subtitle,
                          ),
                        ),
                      )
                      .toList(growable: false),
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _TipTile(
                      icon: tipItems[0].icon,
                      title: tipItems[0].title,
                      subtitle: tipItems[0].subtitle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TipTile(
                      icon: tipItems[1].icon,
                      title: tipItems[1].title,
                      subtitle: tipItems[1].subtitle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TipTile(
                      icon: tipItems[2].icon,
                      title: tipItems[2].title,
                      subtitle: tipItems[2].subtitle,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TipTileData {
  const _TipTileData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06142018),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 16,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.3,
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
