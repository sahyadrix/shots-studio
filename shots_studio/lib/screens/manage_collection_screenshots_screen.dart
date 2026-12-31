import 'package:flutter/material.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/widgets/screenshots/screenshot_card.dart';
import 'package:shots_studio/utils/responsive_utils.dart';
import 'package:shots_studio/services/analytics/analytics_service.dart';
import 'package:shots_studio/ui/components/section_header.dart';
import 'package:shots_studio/ui/components/tonal_badge.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

class ManageCollectionScreenshotsScreen extends StatefulWidget {
  final List<Screenshot> availableScreenshots;
  final Set<String> initialSelectedIds;

  const ManageCollectionScreenshotsScreen({
    super.key,
    required this.availableScreenshots,
    required this.initialSelectedIds,
  });

  @override
  State<ManageCollectionScreenshotsScreen> createState() =>
      _ManageCollectionScreenshotsScreenState();
}

class _ManageCollectionScreenshotsScreenState
    extends State<ManageCollectionScreenshotsScreen> {
  late Set<String> _selectedScreenshotIds;

  @override
  void initState() {
    super.initState();
    _selectedScreenshotIds = Set.from(widget.initialSelectedIds);

    // Track screen access
    AnalyticsService().logScreenView('manage_collection_screenshots_screen');
  }

  void _toggleScreenshotSelection(String screenshotId) {
    setState(() {
      if (_selectedScreenshotIds.contains(screenshotId)) {
        _selectedScreenshotIds.remove(screenshotId);
        // Track deselection
        AnalyticsService().logFeatureUsed(
          'screenshot_deselected_from_collection',
        );
      } else {
        _selectedScreenshotIds.add(screenshotId);
        // Track selection
        AnalyticsService().logFeatureUsed('screenshot_selected_for_collection');
      }
    });
  }

  void _save() {
    // Track save action
    AnalyticsService().logFeatureUsed('collection_screenshots_saved');
    AnalyticsService().logFeatureUsed(
      'collection_screenshots_count_${_selectedScreenshotIds.length}',
    );

    Navigator.of(context).pop(_selectedScreenshotIds.toList());
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = ModernThemeTokens.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Manage Screenshots',
          style: AppTextStyles.sectionTitle(colorScheme),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: IconButton.filledTonal(
              icon: const Icon(Icons.check_rounded),
              tooltip: 'Save',
              onPressed: _save,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Select screenshots',
              badgeText: '${_selectedScreenshotIds.length}',
              padding: EdgeInsets.zero,
              trailing: TonalBadge(
                icon: Icons.check_circle_outline_rounded,
                label: '${_selectedScreenshotIds.length} selected',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child:
                  widget.availableScreenshots.isEmpty
                      ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: tokens.subtleBadgeSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.photo_library_outlined,
                                size: 26,
                                color: colorScheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'No screenshots available',
                              style: AppTextStyles.body(colorScheme),
                            ),
                          ],
                        ),
                      )
                      : GridView.builder(
                        gridDelegate: ResponsiveUtils.getResponsiveGridDelegate(
                          context,
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisSpacing: AppSpacing.sm,
                        ),
                        itemCount: widget.availableScreenshots.length,
                        cacheExtent: 1200,
                        itemBuilder: (context, index) {
                          final screenshot = widget.availableScreenshots[index];
                          final isSelected = _selectedScreenshotIds.contains(
                            screenshot.id,
                          );

                          return ScreenshotCard(
                            screenshot: screenshot,
                            isSelectionMode: true,
                            isSelected: isSelected,
                            onCorruptionDetected: () {
                              setState(() {});
                            },
                            onSelectionToggle:
                                () => _toggleScreenshotSelection(screenshot.id),
                            onTap:
                                () => _toggleScreenshotSelection(screenshot.id),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
