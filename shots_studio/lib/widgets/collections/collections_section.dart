import 'package:flutter/material.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/screens/create_collection_screen.dart';
import 'package:shots_studio/screens/collection_detail_screen.dart';
import 'package:shots_studio/screens/all_collections_screen.dart';
import 'package:shots_studio/widgets/collections/collection_card.dart';
import 'package:shots_studio/widgets/collections/add_collection_button.dart';
import 'package:shots_studio/l10n/app_localizations.dart';
import 'package:shots_studio/ui/components/modern_card_shell.dart';
import 'package:shots_studio/ui/components/section_header.dart';
import 'package:shots_studio/ui/design_tokens.dart';

class CollectionsSection extends StatelessWidget {
  final List<Collection> collections;
  final List<Screenshot> screenshots;
  final Function(Collection) onCollectionAdded;
  final Function(Collection) onUpdateCollection;
  final Function(List<Collection>) onUpdateCollections;
  final Function(String) onDeleteCollection;
  final Function(String) onDeleteScreenshot;

  const CollectionsSection({
    super.key,
    required this.collections,
    required this.screenshots,
    required this.onCollectionAdded,
    required this.onUpdateCollection,
    required this.onUpdateCollections,
    required this.onDeleteCollection,
    required this.onDeleteScreenshot,
  });

  Future<void> _createCollection(BuildContext context) async {
    final Collection? newCollection = await Navigator.of(
      context,
    ).push<Collection>(
      MaterialPageRoute(
        builder:
            (context) =>
                CreateCollectionScreen(availableScreenshots: screenshots),
      ),
    );

    if (newCollection != null) {
      onCollectionAdded(newCollection);

      // Navigate to the newly created collection detail screen
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) => CollectionDetailScreen(
                  collection: newCollection,
                  allCollections: collections,
                  allScreenshots: screenshots,
                  onUpdateCollection: onUpdateCollection,
                  onDeleteCollection: onDeleteCollection,
                  onDeleteScreenshot: onDeleteScreenshot,
                ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sort collections by displayOrder for consistent display
    final sortedCollections = List<Collection>.from(collections)
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: AppLocalizations.of(context)?.collections ?? 'Collections',
          badgeText:
              sortedCollections.isNotEmpty
                  ? '${sortedCollections.length}'
                  : null,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            tooltip: AppLocalizations.of(context)?.collections ?? 'Collections',
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder:
                      (context) => AllCollectionsScreen(
                        collections: sortedCollections,
                        allScreenshots: screenshots,
                        onUpdateCollection: onUpdateCollection,
                        onUpdateCollections: onUpdateCollections,
                        onDeleteCollection: onDeleteCollection,
                        onDeleteScreenshot: onDeleteScreenshot,
                      ),
                ),
              );
            },
          ),
        ),
        SizedBox(
          height: 156,
          child:
              sortedCollections.isEmpty
                  ? ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    children: [
                      _buildCreateFirstCollectionCard(context),
                      const SizedBox(width: AppSpacing.xs),
                      AddCollectionButton(
                        onTap: () => _createCollection(context),
                      ),
                    ],
                  )
                  : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    itemCount: sortedCollections.length + 1,
                    separatorBuilder:
                        (_, _) => const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      if (index < sortedCollections.length) {
                        return CollectionCard(
                          collection: sortedCollections[index],
                          screenshots: screenshots,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder:
                                    (context) => CollectionDetailScreen(
                                      collection: sortedCollections[index],
                                      allCollections: sortedCollections,
                                      allScreenshots: screenshots,
                                      onUpdateCollection: onUpdateCollection,
                                      onDeleteCollection: onDeleteCollection,
                                      onDeleteScreenshot: onDeleteScreenshot,
                                    ),
                              ),
                            );
                          },
                        );
                      } else {
                        return AddCollectionButton(
                          onTap: () => _createCollection(context),
                        );
                      }
                    },
                  ),
        ),
      ],
    );
  }

  Widget _buildCreateFirstCollectionCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ModernCardShell(
      color: colorScheme.secondaryContainer,
      borderRadius: AppRadii.cardBorder,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: SizedBox(
        width: 210,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.collections_bookmark_outlined,
              size: 24,
              color: colorScheme.onSecondaryContainer,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppLocalizations.of(context)?.createFirstCollection ??
                  'Create your first collection to',
              style: AppTextStyles.cardTitle(
                colorScheme,
              ).copyWith(color: colorScheme.onSecondaryContainer),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              AppLocalizations.of(context)?.organizeScreenshots ??
                  'organize your screenshots',
              style: AppTextStyles.body(colorScheme).copyWith(
                fontSize: 13,
                color: colorScheme.onSecondaryContainer.withValues(alpha: 0.85),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
