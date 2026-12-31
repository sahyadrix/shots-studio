import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/screens/all_collections_screen.dart';
import 'package:shots_studio/screens/collection_detail_screen.dart';
import 'package:shots_studio/screens/create_collection_screen.dart';
import 'package:shots_studio/screens/edit_collection_screen.dart';
import 'package:shots_studio/screens/manage_collection_screenshots_screen.dart';
import 'package:shots_studio/ui/components/floating_selection_bar.dart';
import 'package:shots_studio/utils/theme_utils.dart';
import 'package:shots_studio/widgets/screenshots/screenshot_card.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  List<Screenshot> sampleScreenshots() {
    return [
      Screenshot(
        id: 'shot-1',
        title: 'Boarding Pass',
        tags: ['travel'],
        collectionIds: ['col-1'],
        aiProcessed: false,
        addedOn: DateTime(2026, 1, 1),
      ),
      Screenshot(
        id: 'shot-2',
        title: 'Hotel Booking',
        tags: ['travel'],
        collectionIds: [],
        aiProcessed: false,
        addedOn: DateTime(2026, 1, 2),
      ),
    ];
  }

  List<Collection> sampleCollections() {
    return [
      Collection(
        id: 'col-1',
        name: 'Travel',
        description: 'Flights and hotels',
        screenshotIds: const ['shot-1'],
        lastModified: DateTime(2026, 1, 1),
        screenshotCount: 1,
        isAutoAddEnabled: true,
        displayOrder: 0,
      ),
      Collection(
        id: 'col-2',
        name: 'Receipts',
        description: null,
        screenshotIds: const [],
        lastModified: DateTime(2026, 1, 2),
        screenshotCount: 0,
        isAutoAddEnabled: false,
        displayOrder: 1,
      ),
    ];
  }

  Widget wrap(Widget home) {
    return MaterialApp(
      theme: ThemeUtils.createLightTheme(
        ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: home,
    );
  }

  group('AllCollectionsScreen & navigation', () {
    testWidgets('renders empty state when no collections exist', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          AllCollectionsScreen(
            collections: const [],
            allScreenshots: const [],
            onUpdateCollection: (_) {},
            onUpdateCollections: (_) {},
            onDeleteCollection: (_) {},
            onDeleteScreenshot: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No collections yet. Create one from the home screen!'),
        findsOneWidget,
      );
    });

    testWidgets(
      'renders collection cards, toggles reorder mode, and opens CollectionDetailScreen',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          wrap(
            AllCollectionsScreen(
              collections: sampleCollections(),
              allScreenshots: sampleScreenshots(),
              onUpdateCollection: (_) {},
              onUpdateCollections: (_) {},
              onDeleteCollection: (_) {},
              onDeleteScreenshot: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Travel'), findsOneWidget);
        expect(find.text('Receipts'), findsOneWidget);
        expect(find.byIcon(Icons.auto_awesome_rounded), findsOneWidget);

        // Toggle reorder mode and cancel
        await tester.tap(find.byIcon(Icons.swap_vert_rounded));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.drag_handle_rounded), findsNWidgets(2));

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // Open CollectionDetailScreen
        await tester.tap(find.text('Travel'));
        await tester.pumpAndSettle();
        expect(find.byType(CollectionDetailScreen), findsOneWidget);
        expect(find.text('Screenshots in Collection'), findsOneWidget);
      },
    );
  });

  group('CollectionDetailScreen, Create, Edit & Manage flows', () {
    testWidgets(
      'CollectionDetailScreen toggles Smart Categorization, manages screenshots, and enters selection mode',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Collection? latestUpdate;
        final screenshots = sampleScreenshots();
        final collection = sampleCollections().first;

        await tester.pumpWidget(
          wrap(
            CollectionDetailScreen(
              collection: collection,
              allCollections: sampleCollections(),
              allScreenshots: screenshots,
              onUpdateCollection: (c) => latestUpdate = c,
              onDeleteCollection: (_) {},
              onDeleteScreenshot: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Smart Categorization switch updates collection
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();
        expect(latestUpdate?.isAutoAddEnabled, isFalse);

        // Long press ScreenshotCard to activate FloatingSelectionBar
        await tester.longPress(find.byType(ScreenshotCard).first);
        await tester.pumpAndSettle();
        expect(find.byType(FloatingSelectionBar), findsOneWidget);

        // Exit selection mode
        await tester.tap(find.byTooltip('Cancel selection'));
        await tester.pumpAndSettle();
        expect(find.byType(FloatingSelectionBar), findsNothing);

        // Navigate to ManageCollectionScreenshotsScreen and assign second screenshot
        await tester.tap(find.byIcon(Icons.add_photo_alternate_outlined));
        await tester.pumpAndSettle();
        expect(find.byType(ManageCollectionScreenshotsScreen), findsOneWidget);
        expect(find.text('1 selected'), findsOneWidget);

        await tester.tap(find.byType(ScreenshotCard).last);
        await tester.pumpAndSettle();
        expect(find.text('2 selected'), findsOneWidget);

        await tester.tap(find.byTooltip('Save'));
        await tester.pumpAndSettle();
        expect(latestUpdate?.screenshotIds, containsAll(['shot-1', 'shot-2']));
      },
    );

    testWidgets(
      'CreateCollectionScreen creates collection with selected screenshots',
      (tester) async {
        Collection? created;

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        created = await Navigator.of(context).push<Collection>(
                          MaterialPageRoute(
                            builder:
                                (_) => CreateCollectionScreen(
                                  availableScreenshots: sampleScreenshots(),
                                ),
                          ),
                        );
                      },
                      child: const Text('New Collection'),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('New Collection'));
        await tester.pumpAndSettle();
        expect(find.byType(CreateCollectionScreen), findsOneWidget);

        await tester.enterText(find.byType(TextField).first, 'Trips');
        await tester.tap(find.byType(ScreenshotCard).first);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Save'));
        await tester.pumpAndSettle();

        expect(created, isNotNull);
        expect(created!.name, equals('Trips'));
        expect(created!.screenshotIds, equals(['shot-1']));
      },
    );

    testWidgets(
      'EditCollectionScreen removes screenshot and saves updated collection',
      (tester) async {
        Collection? saved;

        await tester.pumpWidget(
          wrap(
            EditCollectionScreen(
              collection: sampleCollections().first,
              allScreenshots: sampleScreenshots(),
              onUpdateCollection: (c) => saved = c,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ScreenshotCard), findsOneWidget);
        await tester.tap(find.byTooltip('Remove from collection'));
        await tester.pumpAndSettle();
        expect(find.text('No screenshots in this collection.'), findsOneWidget);

        await tester.enterText(find.byType(TextField).first, 'Trips Updated');
        await tester.tap(find.byIcon(Icons.check_rounded));
        await tester.pumpAndSettle();

        expect(saved, isNotNull);
        expect(saved!.name, equals('Trips Updated'));
        expect(saved!.screenshotIds, isEmpty);
      },
    );
  });
}
