import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

import '../../../../app/design_tokens.dart';
import '../../../../app/router.dart';
import '../../../../shared/widgets/app_shell.dart';
import '../../../../shared/widgets/entrance_motion.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/info_chip.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../../diagnosis/presentation/pages/result_page.dart';
import '../../../scan/domain/models/selected_image.dart';
import '../../data/repositories/history_repository.dart';
import '../../domain/models/scan_history_item.dart';
import '../widgets/history_list_item.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final HistoryRepository _historyRepository = HistoryRepository();
  late Future<List<ScanHistoryItem>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = _historyRepository.getHistoryForCurrentUser();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 390 ? 16.0 : 24.0;

    return AppShell(
      title: 'History',
      body: FutureBuilder<List<ScanHistoryItem>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(
              message: 'Loading history',
              caption: 'Saved diagnosis results are being prepared.',
            );
          }

          if (snapshot.hasError) {
            return const ErrorView(
              title: 'History unavailable',
              message: 'Could not load your saved scans.',
            );
          }

          final items = snapshot.data ?? const <ScanHistoryItem>[];

          return ListView(
            padding: EdgeInsets.fromLTRB(
                horizontalPadding, 8, horizontalPadding, 32),
            children: [
              EntranceMotion(
                child: _HistorySummaryCard(
                  itemCount: items.length,
                  latestScan: items.isEmpty ? null : items.first.timestamp,
                ),
              ),
              const SizedBox(height: 18),
              if (items.isEmpty)
                EntranceMotion(
                  delay: const Duration(milliseconds: 90),
                  child: _EmptyHistoryState(
                    onStartScan: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRouter.home,
                      (route) => false,
                    ),
                  ),
                )
              else
                ...items.asMap().entries.map(
                      (entry) => EntranceMotion(
                        delay: Duration(milliseconds: 90 + (entry.key * 35)),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HistoryListItem(
                            title: itemTitle(entry.value),
                            imagePath: entry.value.imagePath,
                            confidenceText:
                                _formatConfidence(entry.value.confidence),
                            timestampText:
                                _formatTimestamp(entry.value.timestamp),
                            onTap: _canOpenHistoryItem(entry.value)
                                ? () => _openHistoryItem(context, entry.value)
                                : null,
                          ),
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }

  String itemTitle(ScanHistoryItem item) => item.predictedLabel;

  bool _canOpenHistoryItem(ScanHistoryItem item) {
    final imagePath = item.imagePath;
    if (imagePath == null || imagePath.isEmpty) {
      return false;
    }

    return File(imagePath).existsSync();
  }

  Future<void> _openHistoryItem(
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
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  String _formatTimestamp(DateTime timestamp) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[timestamp.month - 1];
    final day = timestamp.day.toString().padLeft(2, '0');
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$month $day - $hour:$minute';
  }

  String _formatConfidence(double confidence) {
    return '${(confidence * 100).toStringAsFixed(1)}%';
  }
}

class _HistorySummaryCard extends StatelessWidget {
  const _HistorySummaryCard({
    required this.itemCount,
    required this.latestScan,
  });

  final int itemCount;
  final DateTime? latestScan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF9FCF9),
            Color(0xFFEAF5ED),
            Color(0xFFF8FBF8),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const InfoChip(
                label: 'Saved results',
                icon: Icons.collections_bookmark_outlined,
              ),
              if (latestScan != null)
                InfoChip(
                  label: 'Latest ${_formatShort(latestScan!)}',
                  icon: Icons.schedule_rounded,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.textSecondary,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Your plant diagnosis timeline',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            itemCount == 0
                ? 'No saved scans yet. Once you save a result, it will appear here.'
                : '$itemCount saved scan${itemCount == 1 ? '' : 's'} ready to revisit.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatShort(DateTime timestamp) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[timestamp.month - 1];
    final day = timestamp.day.toString().padLeft(2, '0');
    return '$month $day';
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({
    required this.onStartScan,
  });

  final VoidCallback onStartScan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEAF5ED),
                  Color(0xFFF8FBF8),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.history_toggle_off_rounded,
              size: 38,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'No scan history yet',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Run a diagnosis and save the result to build a clean history of plant health checks.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Start a new scan',
            icon: Icons.add_a_photo_outlined,
            onPressed: onStartScan,
          ),
        ],
      ),
    );
  }
}
