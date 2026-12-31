import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/screens/collection_detail_screen.dart';
import 'package:shots_studio/services/analytics/analytics_service.dart';
import 'package:shots_studio/services/snackbar_service.dart';
import 'package:shots_studio/ui/components/modern_card_shell.dart';
import 'package:shots_studio/ui/components/tonal_badge.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

class AllCollectionsScreen extends StatefulWidget {
  final List<Collection> collections;
  final List<Screenshot> allScreenshots;
  final Function(Collection) onUpdateCollection;
  final Function(List<Collection>) onUpdateCollections;
  final Function(String) onDeleteCollection;
  final Function(String) onDeleteScreenshot;

  const AllCollectionsScreen({
    super.key,
    required this.collections,
    required this.allScreenshots,
    required this.onUpdateCollection,
    required this.onUpdateCollections,
    required this.onDeleteCollection,
    required this.onDeleteScreenshot,
  });

  @override
  State<AllCollectionsScreen> createState() => _AllCollectionsScreenState();
}

class _AllCollectionsScreenState extends State<AllCollectionsScreen> {
  bool _isReorderMode = false;
  late List<Collection> _sortedCollections;

  @override
  void initState() {
    super.initState();
    _sortedCollections = List.from(widget.collections);
    _sortedCollections.sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }

  @override
  void didUpdateWidget(AllCollectionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collections != widget.collections) {
      _sortedCollections = List.from(widget.collections);
      _sortedCollections.sort(
        (a, b) => a.displayOrder.compareTo(b.displayOrder),
      );
    }
  }

  void _toggleReorderMode() {
    setState(() {
      _isReorderMode = !_isReorderMode;
    });

    // Log analytics for reorder mode toggle
    AnalyticsService().logFeatureUsed(
      _isReorderMode
          ? 'collection_reorder_mode_enabled'
          : 'collection_reorder_mode_disabled',
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final Collection item = _sortedCollections.removeAt(oldIndex);
      _sortedCollections.insert(newIndex, item);
    });
  }

  void _saveOrder() {
    // Update display order for all collections
    final List<Collection> updatedCollections = [];
    for (int i = 0; i < _sortedCollections.length; i++) {
      updatedCollections.add(_sortedCollections[i].copyWith(displayOrder: i));
    }

    // Call the callback to update all collections
    widget.onUpdateCollections(updatedCollections);

    // Exit reorder mode
    setState(() {
      _isReorderMode = false;
    });

    // Log analytics for successful reordering
    AnalyticsService().logFeatureUsed('collections_reordered');

    // Show success message
    SnackbarService().showSuccess(context, 'Collection order saved!');
  }

  @override
  Widget build(BuildContext context) {
    // Track screen access
    AnalyticsService().logScreenView('all_collections_screen');
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = ModernThemeTokens.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'Collections',
                style: AppTextStyles.sectionTitle(colorScheme),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_sortedCollections.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.xs),
              TonalBadge(label: '${_sortedCollections.length}'),
            ],
          ],
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_isReorderMode) ...[
            IconButton(
              icon: const Icon(Icons.check_rounded),
              onPressed: _saveOrder,
              tooltip: 'Save Order',
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                setState(() {
                  _isReorderMode = false;
                  _sortedCollections = List.from(widget.collections);
                  _sortedCollections.sort(
                    (a, b) => a.displayOrder.compareTo(b.displayOrder),
                  );
                });
              },
              tooltip: 'Cancel',
            ),
          ] else if (_sortedCollections.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.swap_vert_rounded),
              onPressed: _toggleReorderMode,
              tooltip: 'Reorder Collections',
            ),
          ],
        ],
      ),
      body:
          _sortedCollections.isEmpty
              ? _buildEmptyState(context, colorScheme, tokens)
              : _isReorderMode
              ? ReorderableListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: _sortedCollections.length,
                onReorder: _onReorder,
                itemBuilder: (context, index) {
                  final collection = _sortedCollections[index];
                  return Padding(
                    key: ValueKey(collection.id),
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ModernCardShell(
                      color: tokens.cardSurface,
                      child: ListTile(
                        leading: Icon(
                          Icons.drag_handle_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        title: Text(
                          collection.name ?? 'Untitled Collection',
                          style: AppTextStyles.cardTitle(
                            colorScheme,
                          ).copyWith(fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle:
                            collection.description != null &&
                                    collection.description!.isNotEmpty
                                ? Text(
                                  collection.description!,
                                  style: AppTextStyles.body(
                                    colorScheme,
                                  ).copyWith(fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                )
                                : null,
                        trailing: TonalBadge(
                          label: '${collection.screenshotCount}',
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  );
                },
              )
              : LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
                  return GridView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: _sortedCollections.length,
                    itemBuilder: (context, index) {
                      final collection = _sortedCollections[index];
                      return _ModernCollectionGridCard(
                        collection: collection,
                        allScreenshots: widget.allScreenshots,
                        onTap: () => _openCollection(collection),
                      );
                    },
                  );
                },
              ),
    );
  }

  void _openCollection(Collection collection) {
    AnalyticsService().logFeatureUsed('collection_opened_from_all_collections');
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder:
                (context) => CollectionDetailScreen(
                  collection: collection,
                  allCollections: widget.collections,
                  allScreenshots: widget.allScreenshots,
                  onUpdateCollection: (updatedCollection) {
                    widget.onUpdateCollection(updatedCollection);
                    setState(() {});
                  },
                  onDeleteCollection: widget.onDeleteCollection,
                  onDeleteScreenshot: widget.onDeleteScreenshot,
                ),
          ),
        )
        .then((_) {
          if (mounted) {
            setState(() {});
          }
        });
  }

  Widget _buildEmptyState(
    BuildContext context,
    ColorScheme colorScheme,
    ModernThemeTokens tokens,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: tokens.subtleBadgeSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.collections_bookmark_outlined,
                size: 30,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No collections yet. Create one from the home screen!',
              style: AppTextStyles.body(colorScheme).copyWith(fontSize: 15),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModernCollectionGridCard extends StatelessWidget {
  final Collection collection;
  final List<Screenshot> allScreenshots;
  final VoidCallback onTap;

  const _ModernCollectionGridCard({
    required this.collection,
    required this.allScreenshots,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tokens = ModernThemeTokens.of(context);
    final previews =
        allScreenshots
            .where(
              (s) => !s.isDeleted && collection.screenshotIds.contains(s.id),
            )
            .take(3)
            .toList();

    return ModernCardShell(
      onTap: onTap,
      color: tokens.cardSurface,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: AppRadii.tileBorder,
              child: ColoredBox(
                color: colorScheme.surfaceContainerHigh,
                child:
                    previews.isEmpty
                        ? Center(
                          child: Icon(
                            Icons.collections_bookmark_outlined,
                            size: 28,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        )
                        : _buildPreviewCollage(context, previews),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  collection.name ?? 'Untitled Collection',
                  style: AppTextStyles.cardTitle(
                    colorScheme,
                  ).copyWith(fontSize: 15),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (collection.isAutoAddEnabled) ...[
                const SizedBox(width: AppSpacing.xxs),
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 15,
                  color: colorScheme.primary,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            children: [
              TonalBadge(label: '${collection.screenshotCount}'),
              if (collection.description != null &&
                  collection.description!.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    collection.description!,
                    style: AppTextStyles.badge(colorScheme),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCollage(BuildContext context, List<Screenshot> previews) {
    if (previews.length == 1) {
      return SizedBox.expand(child: _buildPreviewImage(context, previews[0]));
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _buildPreviewImage(context, previews[0])),
        const SizedBox(width: 2),
        Expanded(
          child:
              previews.length == 2
                  ? _buildPreviewImage(context, previews[1])
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildPreviewImage(context, previews[1])),
                      const SizedBox(height: 2),
                      Expanded(child: _buildPreviewImage(context, previews[2])),
                    ],
                  ),
        ),
      ],
    );
  }

  Widget _buildPreviewImage(BuildContext context, Screenshot screenshot) {
    final colorScheme = Theme.of(context).colorScheme;
    if (screenshot.path != null) {
      final file = File(screenshot.path!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          cacheWidth: 240,
          errorBuilder:
              (_, _, _) => Icon(
                Icons.broken_image_outlined,
                color: colorScheme.onSurfaceVariant,
              ),
        );
      }
    } else if (screenshot.bytes != null) {
      return Image.memory(
        screenshot.bytes!,
        fit: BoxFit.cover,
        cacheWidth: 240,
        errorBuilder:
            (_, _, _) => Icon(
              Icons.broken_image_outlined,
              color: colorScheme.onSurfaceVariant,
            ),
      );
    }
    return Center(
      child: Icon(
        Icons.image_outlined,
        size: 22,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
