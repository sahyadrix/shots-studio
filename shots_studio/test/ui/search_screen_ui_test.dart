import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/screens/search_screen.dart';
import 'package:shots_studio/ui/components/tonal_badge.dart';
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
        title: 'Flight Boarding Pass',
        description: 'Airline ticket confirmation',
        notes: 'Gate B12',
        tags: const ['travel', 'flight'],
        collectionIds: const [],
        aiProcessed: true,
        addedOn: DateTime(2026, 1, 10),
      ),
      Screenshot(
        id: 'shot-2',
        title: 'Coffee Receipt',
        description: 'Cafe purchase invoice',
        notes: 'Paid by card',
        tags: const ['receipt', 'food'],
        collectionIds: const [],
        aiProcessed: false,
        addedOn: DateTime(2026, 1, 11),
      ),
    ];
  }

  Widget wrapSearch({
    required List<Screenshot> screenshots,
    String? initialQuery,
    bool dark = false,
    bool amoled = false,
    Function(Collection)? onCollectionAdded,
  }) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    final scheme =
        amoled ? ThemeUtils.createAmoledColorScheme(baseScheme) : baseScheme;

    return MaterialApp(
      theme: ThemeUtils.createLightTheme(scheme),
      darkTheme: ThemeUtils.createDarkTheme(scheme),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: SearchScreen(
        allScreenshots: screenshots,
        allCollections: const [],
        onUpdateCollection: (_) {},
        onCollectionAdded: onCollectionAdded ?? (_) {},
        onDeleteScreenshot: (_) {},
        initialSearchQuery: initialQuery,
      ),
    );
  }

  group('SearchScreen UI & filtering preservation', () {
    testWidgets('renders pill search input and all screenshots initially', (
      tester,
    ) async {
      await tester.pumpWidget(wrapSearch(screenshots: sampleScreenshots()));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(ScreenshotCard), findsNWidgets(2));
      expect(find.byIcon(Icons.create_new_folder_outlined), findsOneWidget);
    });

    testWidgets(
      'filters by query, preserves matching, and clears back to full list',
      (tester) async {
        await tester.pumpWidget(wrapSearch(screenshots: sampleScreenshots()));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'receipt');
        await tester.pumpAndSettle();

        expect(find.byType(ScreenshotCard), findsOneWidget);
        expect(find.text('Results'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(TonalBadge),
            matching: find.text('receipt'),
          ),
          findsOneWidget,
        );

        // Clear via inline clear button
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(ScreenshotCard), findsNWidgets(2));
      },
    );

    testWidgets(
      'renders empty state with Clear search CTA when no results match',
      (tester) async {
        await tester.pumpWidget(
          wrapSearch(
            screenshots: sampleScreenshots(),
            initialQuery: 'nonexistent',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ScreenshotCard), findsNothing);
        expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
        expect(
          find.text('No screenshots found for "nonexistent"'),
          findsOneWidget,
        );

        await tester.tap(find.text('Clear search'));
        await tester.pumpAndSettle();
        expect(find.byType(ScreenshotCard), findsNWidgets(2));
      },
    );

    testWidgets('renders cleanly across Light, Dark, and AMOLED themes', (
      tester,
    ) async {
      for (final cfg in const [
        (dark: false, amoled: false),
        (dark: true, amoled: false),
        (dark: true, amoled: true),
      ]) {
        await tester.pumpWidget(
          wrapSearch(screenshots: const [], dark: cfg.dark, amoled: cfg.amoled),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('No screenshots available to search'), findsOneWidget);
      }
    });
  });
}
