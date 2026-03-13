import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/design_tokens.dart';
import '../../../../app/router.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/entrance_motion.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/info_chip.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/secondary_button.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../data/image_picker_service.dart';
import '../../domain/models/selected_image.dart';
import '../widgets/preview_header.dart';

class ImagePreviewPage extends StatelessWidget {
  const ImagePreviewPage({
    super.key,
    this.selectedImage,
  });

  static const _cameraErrorMessage = 'Could not open camera.';
  static const _galleryErrorMessage = 'Could not open gallery.';
  static final ImagePickerService _imagePickerService = ImagePickerService();

  final SelectedImage? selectedImage;

  @override
  Widget build(BuildContext context) {
    final image = selectedImage;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 390 ? 16.0 : 24.0;

    return AppShell(
      title: 'Preview',
      body: image == null
          ? const ErrorView(
              title: 'No image selected',
              message: 'Pick a leaf photo to continue with analysis.',
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(
                  horizontalPadding, 8, horizontalPadding, 32),
              children: [
                EntranceMotion(
                  child: PreviewHeader(
                    title: 'Review your image',
                    subtitle:
                        'Make sure the leaf is clear and the damaged area is visible before running analysis.',
                    trailing: InfoChip(
                      label: image.source == 'camera'
                          ? 'Camera capture'
                          : 'Gallery image',
                      icon: image.source == 'camera'
                          ? Icons.photo_camera_outlined
                          : Icons.photo_library_outlined,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                EntranceMotion(
                  delay: const Duration(milliseconds: 70),
                  child: SurfaceCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: AppRadii.cardLarge,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _PreviewImageFrame(image: image),
                        const SizedBox(height: 16),
                        Text(
                          image.name,
                          style: Theme.of(context).textTheme.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            InfoChip(
                              label: image.source == 'camera'
                                  ? 'Camera'
                                  : 'Gallery',
                              icon: image.source == 'camera'
                                  ? Icons.photo_camera_outlined
                                  : Icons.photo_library_outlined,
                            ),
                            const InfoChip(
                              label: 'Ready for AI scan',
                              icon: Icons.auto_awesome_rounded,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                EntranceMotion(
                  delay: const Duration(milliseconds: 130),
                  child: _PreviewQualityCard(),
                ),
                const SizedBox(height: 16),
                EntranceMotion(
                  delay: const Duration(milliseconds: 190),
                  child: SurfaceCard(
                    color: AppColors.surfaceMuted,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Analyze this image',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Run the diagnosis now or replace the photo first.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                        const SizedBox(height: 14),
                        PrimaryButton(
                          label: 'Run AI analysis',
                          icon: Icons.analytics_outlined,
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRouter.result,
                            arguments: image,
                          ),
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isCompact = constraints.maxWidth < 360;

                            if (isCompact) {
                              return Column(
                                children: [
                                  SecondaryButton(
                                    label: 'Retake with camera',
                                    icon: Icons.photo_camera_outlined,
                                    onPressed: () =>
                                        _replaceWithCameraImage(context),
                                  ),
                                  const SizedBox(height: 10),
                                  SecondaryButton(
                                    label: 'Choose another image',
                                    icon: Icons.photo_library_outlined,
                                    onPressed: () =>
                                        _replaceWithGalleryImage(context),
                                  ),
                                ],
                              );
                            }

                            return Row(
                              children: [
                                Expanded(
                                  child: SecondaryButton(
                                    label: 'Retake',
                                    icon: Icons.photo_camera_outlined,
                                    onPressed: () =>
                                        _replaceWithCameraImage(context),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: SecondaryButton(
                                    label: 'Replace image',
                                    icon: Icons.photo_library_outlined,
                                    onPressed: () =>
                                        _replaceWithGalleryImage(context),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _replaceWithCameraImage(BuildContext context) async {
    await _replaceWithPickedImage(
      context,
      pickImage: _imagePickerService.pickFromCamera,
      errorMessage: _cameraErrorMessage,
    );
  }

  Future<void> _replaceWithGalleryImage(BuildContext context) async {
    await _replaceWithPickedImage(
      context,
      pickImage: _imagePickerService.pickFromGallery,
      errorMessage: _galleryErrorMessage,
    );
  }

  Future<void> _replaceWithPickedImage(
    BuildContext context, {
    required Future<SelectedImage?> Function() pickImage,
    required String errorMessage,
  }) async {
    try {
      final image = await pickImage();

      if (!context.mounted || image == null) {
        return;
      }

      await Navigator.of(context).pushReplacementNamed(
        AppRouter.preview,
        arguments: image,
      );
    } catch (_) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
    }
  }
}

class _PreviewImageFrame extends StatelessWidget {
  const _PreviewImageFrame({
    required this.image,
  });

  final SelectedImage image;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: AppShadows.card,
      ),
      child: Hero(
        tag: 'selected-image-${image.path}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: AspectRatio(
            aspectRatio: 1.02,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(image.path),
                  fit: BoxFit.cover,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.02),
                        Colors.black.withValues(alpha: 0.28),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.center_focus_strong_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Clear leaf detail will improve confidence.',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.eco_outlined,
                          size: 16,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Leaf focus',
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewQualityCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      color: AppColors.surfaceMuted,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick quality check',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          const _QualityItem(
            icon: Icons.check_circle_outline_rounded,
            title: 'Keep one main leaf visible',
            subtitle: 'Avoid multiple leaves competing in the frame.',
          ),
          const SizedBox(height: 10),
          const _QualityItem(
            icon: Icons.check_circle_outline_rounded,
            title: 'Show the affected area clearly',
            subtitle: 'Blurry or distant shots reduce result quality.',
          ),
          const SizedBox(height: 10),
          const _QualityItem(
            icon: Icons.check_circle_outline_rounded,
            title: 'Use soft lighting',
            subtitle: 'Natural light usually gives the cleanest detail.',
          ),
        ],
      ),
    );
  }
}

class _QualityItem extends StatelessWidget {
  const _QualityItem({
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 18,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
        ),
      ],
    );
  }
}
