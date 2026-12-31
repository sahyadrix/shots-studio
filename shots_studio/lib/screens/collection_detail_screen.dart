import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/services/autoCategorization/ai_categorization_service.dart';
import 'package:shots_studio/services/analytics/analytics_service.dart';
import 'package:shots_studio/services/export_service.dart';
import 'package:shots_studio/services/hard_delete_service.dart';
import 'package:shots_studio/services/snackbar_service.dart';
import 'package:shots_studio/services/logger_service.dart';
import 'package:shots_studio/widgets/screenshots/screenshot_card.dart';
import 'package:shots_studio/widgets/screenshots/auto-scan_dialogue.dart';
import 'package:shots_studio/widgets/screenshots/export_dialog.dart';
import 'package:shots_studio/screens/manage_collection_screenshots_screen.dart';
import 'package:shots_studio/screens/screenshot_swipe_detail_screen.dart';
import 'package:shots_studio/screens/edit_collection_screen.dart';
import 'package:shots_studio/ui/components/floating_selection_bar.dart';
import 'package:shots_studio/ui/components/modern_card_shell.dart';
import 'package:shots_studio/ui/components/section_header.dart';
import 'package:shots_studio/ui/components/tonal_badge.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';
import 'package:shots_studio/utils/responsive_utils.dart';

class CollectionDetailScreen extends StatefulWidget {
  final Collection collection;
  final List<Collection> allCollections;
  final List<Screenshot> allScreenshots;
  final Function(Collection) onUpdateCollection;
  final Function(String) onDeleteCollection;
  final Function(String) onDeleteScreenshot;
  final VoidCallback? onScreenshotUpdated;

  const CollectionDetailScreen({
    super.key,
    required this.collection,
    required this.allCollections,
    required this.allScreenshots,
    required this.onUpdateCollection,
    required this.onDeleteCollection,
    required this.onDeleteScreenshot,
    this.onScreenshotUpdated,
  });

  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late List<String> _currentScreenshotIds;
  late bool _isAutoAddEnabled;

  // Auto-categorization state
  final AICategorizer _aiCategorizer = AICategorizer();

  // Selection mode state
  bool _isSelectionMode = false;
  final Set<String> _selectedScreenshotIds = <String>{};
  bool _hardDeleteEnabled = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.collection.name);
    _descriptionController = TextEditingController(
      text: widget.collection.description,
    );
    _currentScreenshotIds = List.from(widget.collection.screenshotIds);
    _isAutoAddEnabled = widget.collection.isAutoAddEnabled;
    _loadHardDeleteSetting();

    // Sync collection count with actual valid screenshots
    _syncCollectionCountIfNeeded();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _loadHardDeleteSetting() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _hardDeleteEnabled = prefs.getBool('hard_delete_enabled') ?? false;
      });
    }
  }

  /// Sync collection's screenshotIds with actual valid screenshots
  /// This removes any orphaned/deleted screenshot IDs and updates the count
  void _syncCollectionCountIfNeeded() {
    // Get the actual valid screenshot IDs (non-deleted screenshots that exist)
    final validScreenshotIds =
        widget.allScreenshots
            .where((s) => !s.isDeleted && _currentScreenshotIds.contains(s.id))
            .map((s) => s.id)
            .toList();

    // Check if there's a mismatch
    if (validScreenshotIds.length != _currentScreenshotIds.length ||
        validScreenshotIds.length != widget.collection.screenshotCount) {
      // Update local state with only valid IDs (no setState needed in initState)
      _currentScreenshotIds = validScreenshotIds;

      // Defer the parent update to after the build phase to avoid setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        // Update the collection with corrected count
        final updatedCollection = widget.collection.copyWith(
          screenshotIds: validScreenshotIds,
          screenshotCount: validScreenshotIds.length,
          lastModified: DateTime.now(),
        );
        widget.onUpdateCollection(updatedCollection);

        LoggerService.log(
          'CollectionDetailScreen: Synced collection count from ${widget.collection.screenshotCount} to ${validScreenshotIds.length}',
        );
      });
    }
  }

  Future<void> _saveChanges() async {
    // Load the most current collection data to preserve scannedSet
    final currentCollection = await _loadCurrentCollectionFromPrefs();

    final updatedCollection = currentCollection.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      screenshotIds: List<String>.from(
        _currentScreenshotIds,
      ), // Create new list
      lastModified: DateTime.now(),
      screenshotCount: _currentScreenshotIds.length,
      isAutoAddEnabled: _isAutoAddEnabled,
    );
    widget.onUpdateCollection(updatedCollection);
  }

  Future<void> _editCollection() async {
    await Navigator.of(context).push<Collection>(
      MaterialPageRoute(
        builder:
            (context) => EditCollectionScreen(
              collection: widget.collection.copyWith(
                name: _nameController.text.trim(),
                description: _descriptionController.text.trim(),
                screenshotIds: List<String>.from(_currentScreenshotIds),
                isAutoAddEnabled: _isAutoAddEnabled,
              ),
              allScreenshots: widget.allScreenshots,
              onUpdateCollection: (Collection updated) {
                setState(() {
                  _nameController.text = updated.name ?? '';
                  _descriptionController.text = updated.description ?? '';
                  _currentScreenshotIds = List.from(updated.screenshotIds);
                  _isAutoAddEnabled = updated.isAutoAddEnabled;
                });
                widget.onUpdateCollection(updated);
              },
            ),
      ),
    );
    // No need to do anything here, onUpdateCollection is called from EditCollectionScreen
  }

  Future<void> _confirmDelete() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: const Text('Delete Collection?'),
          content: const Text(
            'Are you sure you want to delete this collection?',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text(
                'Delete',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      widget.onDeleteCollection(widget.collection.id);
      Navigator.of(context).pop();
    }
  }

  Future<void> _addOrManageScreenshots() async {
    final Set<String> previousScreenshotIds = Set.from(_currentScreenshotIds);

    final List<String>? newScreenshotIdsList = await Navigator.of(
      context,
    ).push<List<String>>(
      MaterialPageRoute(
        builder:
            (context) => ManageCollectionScreenshotsScreen(
              availableScreenshots: widget.allScreenshots,
              initialSelectedIds: Set.from(_currentScreenshotIds),
            ),
      ),
    );

    if (newScreenshotIdsList != null) {
      final Set<String> newScreenshotIdsSet = Set.from(newScreenshotIdsList);

      // Update Screenshot models' collectionIds
      for (var screenshot in widget.allScreenshots) {
        final bool wasInCollection = previousScreenshotIds.contains(
          screenshot.id,
        );
        final bool isInCollection = newScreenshotIdsSet.contains(screenshot.id);

        if (isInCollection && !wasInCollection) {
          // Screenshot was added to this collection
          if (!screenshot.collectionIds.contains(widget.collection.id)) {
            screenshot.collectionIds.add(widget.collection.id);
          }
        } else if (!isInCollection && wasInCollection) {
          // Screenshot was removed from this collection
          screenshot.collectionIds.remove(widget.collection.id);
        }
      }

      setState(() {
        _currentScreenshotIds = newScreenshotIdsList;
      });
      await _saveChanges();
    }
  }

  Future<Collection> _loadCurrentCollectionFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? storedCollections = prefs.getString('collections');

    if (storedCollections != null && storedCollections.isNotEmpty) {
      final List<dynamic> decodedCollections = jsonDecode(storedCollections);
      final collections =
          decodedCollections
              .map((json) => Collection.fromJson(json as Map<String, dynamic>))
              .toList();

      // Find the current collection by ID
      final currentCollection = collections.firstWhere(
        (c) => c.id == widget.collection.id,
        orElse:
            () =>
                widget.collection, // Fallback to widget collection if not found
      );

      return currentCollection;
    }

    // If no stored data, return the original collection
    return widget.collection;
  }

  Future<void> _startScanning() async {
    // Load the most current collection data from SharedPreferences
    // to ensure we have the latest scannedSet
    Collection currentCollection = await _loadCurrentCollectionFromPrefs();

    // Log analytics for manual scanning trigger
    AnalyticsService().logFeatureUsed('scanning_manual_trigger');

    final result = await _aiCategorizer.startScanning(
      collection: currentCollection,
      allScreenshots: widget.allScreenshots,
      currentScreenshotIds: _currentScreenshotIds,
      context: context,
      onUpdateCollection: widget.onUpdateCollection,
      onScreenshotsAdded: (List<String> addedScreenshotIds) async {
        if (mounted) {
          setState(() {
            // Add matching screenshots from this batch immediately
            _currentScreenshotIds = [
              ..._currentScreenshotIds,
              ...addedScreenshotIds,
            ];
          });

          // Log analytics for screenshots added to this specific collection
          AnalyticsService().logScreenshotsInCollection(
            widget.collection.hashCode, // Use collection hashCode as ID
            _currentScreenshotIds.length,
          );

          await _saveChanges();
        }
      },
      onProgressUpdate: (int processed, int total) {
        if (mounted) {
          setState(() {
            // Progress is handled by the service
          });
        }
      },
      onCompleted: () {
        // Immediately update UI when categorization completes
        if (mounted) {
          setState(() {
            // Force UI refresh to hide progress indicator immediately
          });
        }
      },
    );

    // Final save after completion and force UI update
    if (mounted) {
      setState(() {
        // Force UI refresh to hide progress indicator
      });
      if (result.success) {
        await _saveChanges();
      }
    }
  }

  void _stopScanning() {
    AnalyticsService().logFeatureUsed('scanning_manual_stop');
    _aiCategorizer.stopScanning();
    if (mounted) {
      setState(() {
        // State will be updated through the service
      });
    }
  }

  void _enterSelectionMode(String screenshotId) {
    HapticFeedback.mediumImpact();

    setState(() {
      _isSelectionMode = true;
      _selectedScreenshotIds.add(screenshotId);
    });
    AnalyticsService().logFeatureUsed(
      'collection_screenshot_selection_mode_entered',
    );
  }

  void _exitSelectionMode() {
    // Provide light haptic feedback when exiting selection mode
    HapticFeedback.lightImpact();

    setState(() {
      _isSelectionMode = false;
      _selectedScreenshotIds.clear();
    });
    AnalyticsService().logFeatureUsed(
      'collection_screenshot_selection_mode_exited',
    );
  }

  void _toggleScreenshotSelection(String screenshotId) {
    HapticFeedback.lightImpact();

    setState(() {
      if (_selectedScreenshotIds.contains(screenshotId)) {
        _selectedScreenshotIds.remove(screenshotId);
        AnalyticsService().logFeatureUsed('collection_screenshot_deselected');

        // Exit selection mode if no screenshots are selected
        if (_selectedScreenshotIds.isEmpty) {
          _isSelectionMode = false;
          AnalyticsService().logFeatureUsed(
            'collection_screenshot_selection_mode_auto_exited',
          );
        }
      } else {
        _selectedScreenshotIds.add(screenshotId);
        AnalyticsService().logFeatureUsed('collection_screenshot_selected');
      }
    });
  }

  void _bulkDeleteSelected() async {
    if (_selectedScreenshotIds.isEmpty) return;

    // Build dialog content based on hard delete setting
    String dialogTitle =
        'Delete ${_selectedScreenshotIds.length} Screenshot${_selectedScreenshotIds.length > 1 ? 's' : ''}?';
    String dialogContent =
        'This action cannot be undone. Are you sure you want to delete the selected screenshot${_selectedScreenshotIds.length > 1 ? 's' : ''}?';

    if (_hardDeleteEnabled && HardDeleteService.isHardDeleteAvailable()) {
      dialogContent =
          'This will:\n'
          '1. Remove ${_selectedScreenshotIds.length} screenshot${_selectedScreenshotIds.length > 1 ? 's' : ''} from the app\n'
          '2. Delete the image file${_selectedScreenshotIds.length > 1 ? 's' : ''} from your device\n\n'
          'This action cannot be undone. Continue?'
          '\n if you do not want to delete the files from your device, disable hard delete in settings.';
    }

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            dialogTitle,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
          ),
          content: Text(
            dialogContent,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onTertiaryContainer,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await _performBulkDelete();
    } else {
      AnalyticsService().logFeatureUsed(
        'collection_screenshot_bulk_delete_cancelled',
      );
    }
  }

  /// Perform the actual bulk deletion (soft delete + optional hard delete)
  Future<void> _performBulkDelete() async {
    try {
      // Provide haptic feedback for bulk delete
      HapticFeedback.heavyImpact();

      // Log bulk delete analytics
      AnalyticsService().logFeatureUsed(
        'collection_screenshot_bulk_delete_confirmed',
      );

      final selectedIds = List<String>.from(_selectedScreenshotIds);

      // Step 1: Perform soft delete first (remove from collection and mark as deleted)
      setState(() {
        _currentScreenshotIds.removeWhere((id) => selectedIds.contains(id));
      });

      // Delete screenshots completely using the parent's delete callback
      for (String screenshotId in selectedIds) {
        widget.onDeleteScreenshot(screenshotId);
      }

      // Step 2: Attempt hard delete if enabled and available
      String deleteMessage =
          '${selectedIds.length} screenshot${selectedIds.length > 1 ? 's' : ''} deleted successfully';

      if (_hardDeleteEnabled && HardDeleteService.isHardDeleteAvailable()) {
        LoggerService.log(
          'HardDeleteService: Attempting bulk hard delete for ${selectedIds.length} screenshots',
        );

        // Get the screenshots to delete
        final screenshotsToDelete =
            widget.allScreenshots
                .where((s) => selectedIds.contains(s.id))
                .toList();

        if (screenshotsToDelete.isNotEmpty) {
          final bulkDeleteResult =
              await HardDeleteService.hardDeleteScreenshots(
                screenshotsToDelete,
              );

          if (bulkDeleteResult.successCount > 0) {
            if (bulkDeleteResult.failureCount == 0) {
              deleteMessage =
                  '${selectedIds.length} screenshot${selectedIds.length > 1 ? 's' : ''} deleted from app and device';
            } else {
              deleteMessage =
                  '${bulkDeleteResult.successCount} screenshot${bulkDeleteResult.successCount > 1 ? 's' : ''} deleted completely, ${bulkDeleteResult.failureCount} removed from app only';
            }
            LoggerService.log(
              'HardDeleteService: Bulk hard delete completed - ${bulkDeleteResult.successCount}/${selectedIds.length} successful',
            );
          } else {
            deleteMessage =
                '${selectedIds.length} screenshot${selectedIds.length > 1 ? 's' : ''} deleted from app, but file deletion failed';
            LoggerService.error(
              'HardDeleteService: Bulk hard delete failed for all files',
            );
          }

          LoggerService.log(
            'HardDeleteService: Bulk hard delete result: $bulkDeleteResult',
          );
        }
      } else {
        LoggerService.log(
          'HardDeleteService: Hard delete not available or disabled for bulk operation',
        );
      }

      // Save changes
      await _saveChanges();

      // Exit selection mode
      _exitSelectionMode();

      // Show success message
      if (mounted) {
        SnackbarService().showSuccess(context, deleteMessage);
      }

      // Log analytics for the number of screenshots deleted
      AnalyticsService().logFeatureUsed(
        'collection_screenshot_bulk_delete_count_${selectedIds.length}',
      );
    } catch (e) {
      LoggerService.error('Error during bulk delete operation', e);

      // Exit selection mode even on error
      _exitSelectionMode();

      if (mounted) {
        SnackbarService().showError(context, 'Error during bulk delete: $e');
      }
    }
  }

  Future<void> _showExportDialog(List<Screenshot> screenshots) async {
    final ExportOptions? options = await showDialog<ExportOptions>(
      context: context,
      builder:
          (context) => ExportDialog(
            collectionName:
                _nameController.text.isEmpty
                    ? 'Collection'
                    : _nameController.text,
            screenshotCount: screenshots.length,
          ),
    );

    if (options == null) return; // User cancelled

    // Show loading indicator
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    ExportResult result;

    if (options.asZip) {
      result = await ExportService.exportAsZip(
        screenshots: screenshots,
        collectionName:
            _nameController.text.isEmpty ? 'Collection' : _nameController.text,
      );
    } else {
      result = await ExportService.exportAsFiles(
        screenshots: screenshots,
        isCut: false, // Always copy, never cut
      );
    }

    // Dismiss loading indicator
    if (mounted) {
      Navigator.of(context).pop();
    }

    // Show result message
    if (mounted) {
      if (result.success) {
        SnackbarService().showSuccess(context, result.message);
      } else {
        SnackbarService().showError(context, result.message);
      }
    }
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
    final allSelected =
        screenshotsInCollection.isNotEmpty &&
        _selectedScreenshotIds.length == screenshotsInCollection.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (_isSelectionMode) {
          _exitSelectionMode();
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _nameController.text.isEmpty
                ? 'Collection Details'
                : _nameController.text,
            style: AppTextStyles.sectionTitle(colorScheme),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed:
                  screenshotsInCollection.isNotEmpty
                      ? () => _showExportDialog(screenshotsInCollection)
                      : null,
              tooltip: 'Export Collection',
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colorScheme.error,
              ),
              onPressed: _confirmDelete,
              tooltip: 'Delete Collection',
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: _editCollection,
              tooltip: 'Edit Collection',
            ),
            if (_isAutoAddEnabled)
              IconButton(
                icon: Icon(
                  _aiCategorizer.isRunning
                      ? Icons.stop_circle_outlined
                      : Icons.auto_awesome_rounded,
                ),
                onPressed: () async {
                  if (_aiCategorizer.isRunning) {
                    _stopScanning();
                  } else {
                    final prefs = await SharedPreferences.getInstance();
                    final shouldShow =
                        !(prefs.getBool('scan_dialog_dont_show_again') ??
                            false);

                    if (!context.mounted) return;
                    if (shouldShow) {
                      showDialog(
                        context: context,
                        builder:
                            (context) => ScanConfirmationDialog(
                              onConfirm: _startScanning,
                              collectionName:
                                  _nameController.text.isEmpty
                                      ? 'this collection'
                                      : _nameController.text,
                            ),
                      );
                    } else {
                      _startScanning();
                    }
                  }
                },
                tooltip:
                    _aiCategorizer.isRunning
                        ? 'Stop Scanning'
                        : 'Find Matching Screenshots',
              ),
          ],
        ),
        body: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _nameController.text.isEmpty
                                    ? 'Collection Name'
                                    : _nameController.text,
                                style: AppTextStyles.displayHeader(
                                  colorScheme,
                                ).copyWith(fontSize: 24),
                              ),
                            ),
                            TonalBadge(
                              label: '${screenshotsInCollection.length}',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _descriptionController,
                          style: AppTextStyles.body(
                            colorScheme,
                          ).copyWith(color: colorScheme.onSurface),
                          decoration: InputDecoration(
                            hintText: 'Collection description',
                            hintStyle: AppTextStyles.body(colorScheme),
                          ),
                          maxLines: 3,
                          readOnly: true,
                          enableInteractiveSelection: true,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Tooltip(
                                      message:
                                          'AI will automatically add matching screenshots to this collection',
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
                                    onChanged: (bool value) async {
                                      setState(() {
                                        _isAutoAddEnabled = value;
                                      });

                                      AnalyticsService().logFeatureUsed(
                                        value
                                            ? 'auto_categorization_enabled'
                                            : 'auto_categorization_disabled',
                                      );

                                      await _saveChanges();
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
                                    'AI will automatically sort new screenshots into this collection',
                                    style: AppTextStyles.badge(colorScheme),
                                  ),
                                ),
                              if (_isAutoAddEnabled && _aiCategorizer.isRunning)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.xs,
                                    bottom: AppSpacing.xs,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Finding matching screenshots...',
                                            style: AppTextStyles.badge(
                                              colorScheme,
                                            ),
                                          ),
                                          Text(
                                            '${_aiCategorizer.processedCount}/${_aiCategorizer.totalCount}',
                                            style: AppTextStyles.badge(
                                              colorScheme,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      ClipRRect(
                                        borderRadius: AppRadii.pillBorder,
                                        child: LinearProgressIndicator(
                                          value:
                                              _aiCategorizer.totalCount > 0
                                                  ? _aiCategorizer
                                                          .processedCount /
                                                      _aiCategorizer.totalCount
                                                  : null,
                                          backgroundColor:
                                              colorScheme
                                                  .surfaceContainerHighest,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SectionHeader(
                          title: 'Screenshots in Collection',
                          badgeText:
                              _isSelectionMode
                                  ? '${_selectedScreenshotIds.length} selected'
                                  : '${screenshotsInCollection.length}',
                          padding: EdgeInsets.zero,
                          trailing:
                              _isSelectionMode
                                  ? null
                                  : IconButton.filledTonal(
                                    icon: const Icon(
                                      Icons.add_photo_alternate_outlined,
                                    ),
                                    onPressed: _addOrManageScreenshots,
                                    tooltip: 'Add/Manage Screenshots',
                                  ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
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
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: tokens.subtleBadgeSurface,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.photo_library_outlined,
                                  size: 30,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'No screenshots yet. Tap + to add some.',
                                style: AppTextStyles.body(colorScheme),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              FilledButton.tonalIcon(
                                onPressed: _addOrManageScreenshots,
                                icon: const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 18,
                                ),
                                label: const Text('Add Screenshots'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    : SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      sliver: SliverGrid(
                        gridDelegate: ResponsiveUtils.getResponsiveGridDelegate(
                          context,
                        ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final screenshot = screenshotsInCollection[index];
                          final isSelected = _selectedScreenshotIds.contains(
                            screenshot.id,
                          );

                          return ScreenshotCard(
                            screenshot: screenshot,
                            isSelectionMode: _isSelectionMode,
                            isSelected: isSelected,
                            onLongPress:
                                () => _enterSelectionMode(screenshot.id),
                            onSelectionToggle:
                                () => _toggleScreenshotSelection(screenshot.id),
                            onCorruptionDetected: () {
                              setState(() {});
                            },
                            destinationBuilder:
                                !_isSelectionMode
                                    ? (context) {
                                      final int initialIndex =
                                          screenshotsInCollection.indexWhere(
                                            (s) => s.id == screenshot.id,
                                          );

                                      return ScreenshotSwipeDetailScreen(
                                        screenshots: List.from(
                                          screenshotsInCollection,
                                        ),
                                        initialIndex:
                                            initialIndex >= 0
                                                ? initialIndex
                                                : 0,
                                        allCollections: widget.allCollections,
                                        allScreenshots: widget.allScreenshots,
                                        onUpdateCollection:
                                            widget.onUpdateCollection,
                                        onCollectionAdded: null,
                                        onDeleteScreenshot: (screenshotId) {
                                          widget.onDeleteScreenshot(
                                            screenshotId,
                                          );
                                          if (mounted) {
                                            final originalCount =
                                                _currentScreenshotIds.length;
                                            _currentScreenshotIds.removeWhere((
                                              id,
                                            ) {
                                              final screenshot = widget
                                                  .allScreenshots
                                                  .firstWhere(
                                                    (s) => s.id == id,
                                                    orElse:
                                                        () => Screenshot(
                                                          id: '',
                                                          path: null,
                                                          addedOn:
                                                              DateTime.now(),
                                                          collectionIds: [],
                                                          tags: [],
                                                          links: [],
                                                          aiProcessed: false,
                                                          isDeleted: true,
                                                        ),
                                                  );
                                              return screenshot.isDeleted;
                                            });

                                            if (_currentScreenshotIds.length !=
                                                originalCount) {
                                              setState(() {});
                                              _saveChanges();
                                            }
                                          }
                                        },
                                        onScreenshotUpdated: () {
                                          if (widget.onScreenshotUpdated !=
                                              null) {
                                            widget.onScreenshotUpdated!();
                                          }
                                          setState(() {});
                                        },
                                      );
                                    }
                                    : null,
                            onTap:
                                _isSelectionMode
                                    ? () => _toggleScreenshotSelection(
                                      screenshot.id,
                                    )
                                    : null,
                          );
                        }, childCount: screenshotsInCollection.length),
                      ),
                    ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        _isSelectionMode
                            ? FloatingSelectionBar.barHeight + AppSpacing.xl
                            : AppSpacing.lg,
                  ),
                ),
              ],
            ),
            if (_isSelectionMode)
              Positioned(
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.sm,
                child: Center(
                  child: FloatingSelectionBar(
                    selectedCount: _selectedScreenshotIds.length,
                    allSelected: allSelected,
                    onClearSelection: _exitSelectionMode,
                    onToggleSelectAll: () {
                      setState(() {
                        if (allSelected) {
                          _selectedScreenshotIds.clear();
                          AnalyticsService().logFeatureUsed(
                            'collection_screenshot_deselect_all',
                          );
                        } else {
                          _selectedScreenshotIds.addAll(
                            screenshotsInCollection.map((s) => s.id),
                          );
                          AnalyticsService().logFeatureUsed(
                            'collection_screenshot_select_all',
                          );
                        }
                      });
                    },
                    onDelete: _bulkDeleteSelected,
                    deleteTooltip: 'Delete selected screenshots',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
