import 'package:flutter/material.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/services/analytics/analytics_service.dart';
import 'package:shots_studio/widgets/screenshots/screenshot_card.dart';
import 'package:shots_studio/ui/components/modern_card_shell.dart';
import 'package:shots_studio/ui/components/section_header.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';
import 'package:shots_studio/utils/responsive_utils.dart';

class EditCollectionScreen extends StatefulWidget {
  final Collection collection;
  final List<Screenshot> allScreenshots;
  final Function(Collection) onUpdateCollection;

  const EditCollectionScreen({
    super.key,
    required this.collection,
    required this.allScreenshots,
    required this.onUpdateCollection,
  });

  @override
  State<EditCollectionScreen> createState() => _EditCollectionScreenState();
}

class _EditCollectionScreenState extends State<EditCollectionScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late List<String> _currentScreenshotIds;
  late bool _isAutoAddEnabled;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.collection.name);
    _descriptionController = TextEditingController(
      text: widget.collection.description,
    );
    _currentScreenshotIds = List.from(widget.collection.screenshotIds);
    _isAutoAddEnabled = widget.collection.isAutoAddEnabled;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _removeScreenshot(String screenshotId) {
    setState(() {
      _currentScreenshotIds.remove(screenshotId);
    });
  }

  void _save() {
    final updatedCollection = widget.collection.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      screenshotIds: List<String>.from(_currentScreenshotIds),
      lastModified: DateTime.now(),
      screenshotCount: _currentScreenshotIds.length,
      isAutoAddEnabled: _isAutoAddEnabled,
    );
    widget.onUpdateCollection(updatedCollection);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tokens = ModernThemeTokens.of(context);
    final screenshotsInCollection =
        widget.allScreenshots
            .where((s) => _currentScreenshotIds.contains(s.id))
            .toList();
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Edit Collection',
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
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameController,
                    style: AppTextStyles.displayHeader(
                      colorScheme,
                    ).copyWith(fontSize: 22),
                    decoration: InputDecoration(
                      hintText: 'Enter collection title...',
                      hintStyle: AppTextStyles.displayHeader(
                        colorScheme,
                      ).copyWith(
                        fontSize: 22,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      prefixIcon: Icon(
                        Icons.edit_outlined,
                        color: colorScheme.primary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _descriptionController,
                    style: AppTextStyles.body(
                      colorScheme,
                    ).copyWith(color: colorScheme.onSurface),
                    decoration: const InputDecoration(
                      hintText: 'Add a description...',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ModernCardShell(
                    color: tokens.cardSurface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Tooltip(
                                message:
                                    'When enabled, AI will automatically add relevant screenshots to this collection',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.auto_awesome_outlined,
                                      size: 18,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    const Flexible(
                                      child: Text(
                                        'Smart Categorization',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Switch(
                              value: _isAutoAddEnabled,
                              onChanged: (bool value) {
                                setState(() {
                                  _isAutoAddEnabled = value;
                                });
                                if (value) {
                                  AnalyticsService().logFeatureUsed(
                                    'auto_add_enabled',
                                  );
                                } else {
                                  AnalyticsService().logFeatureUsed(
                                    'auto_add_disabled',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                        if (_isAutoAddEnabled)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: Text(
                              'Gemini AI will automatically categorize new screenshots into this collection based on content analysis.',
                              style: AppTextStyles.badge(colorScheme),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: 'Screenshots in Collection',
                    badgeText: '${screenshotsInCollection.length}',
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ),
          screenshotsInCollection.isEmpty
              ? SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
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
                          'No screenshots in this collection.',
                          style: AppTextStyles.body(colorScheme),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              )
              : SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                sliver: SliverGrid(
                  gridDelegate: ResponsiveUtils.getResponsiveGridDelegate(
                    context,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final screenshot = screenshotsInCollection[index];
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ScreenshotCard(
                          screenshot: screenshot,
                          onCorruptionDetected: () {
                            setState(() {});
                          },
                        ),
                        Positioned(
                          top: AppSpacing.xxs,
                          right: AppSpacing.xxs,
                          child: Material(
                            color: tokens.elevatedSurface.withValues(
                              alpha: 0.92,
                            ),
                            shape: CircleBorder(
                              side: BorderSide(
                                color: tokens.hairlineOutline,
                                width: tokens.hairlineWidth,
                              ),
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _removeScreenshot(screenshot.id),
                              child: Tooltip(
                                message: 'Remove from collection',
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: colorScheme.error,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }, childCount: screenshotsInCollection.length),
                ),
              ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        ],
      ),
    );
  }
}
