import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/ui/components/floating_selection_bar.dart';
import 'package:shots_studio/utils/theme_utils.dart';
import 'package:shots_studio/widgets/screenshots/screenshot_card.dart';
import 'package:shots_studio/widgets/screenshots/screenshots_section.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  List<Screenshot> sampleScreenshots(int count) {
    return List.generate(
      count,
      (index) => Screenshot(
        id: 'shot-$index',
        path: null,
        addedOn: DateTime(2026, 1, index + 1),
        collectionIds: const [],
        tags: const [],
        aiProcessed: false,
      ),
    );
  }

  Widget wrapSection({
    required List<Screenshot> screenshots,
    Function(List<String>)? onBulkDelete,
  }) {
    return MaterialApp(
      theme: ThemeUtils.createLightTheme(
        ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: Scaffold(
        body: ScreenshotsSection(
          screenshots: screenshots,
          onScreenshotTap: (_) {},
          onBulkDelete: onBulkDelete,
        ),
      ),
    );
  }

  group('ScreenshotsSection selection & empty states', () {
    testWidgets('renders empty state cleanly without errors', (tester) async {
      await tester.pumpWidget(wrapSection(screenshots: const []));
      await tester.pumpAndSettle();

      expect(find.text('Screenshots'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.byType(FloatingSelectionBar), findsNothing);
    });

    testWidgets(
      'long-press enters selection mode with single FloatingSelectionBar and no duplicate controls',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        List<String>? deletedIds;

        await tester.pumpWidget(
          wrapSection(
            screenshots: sampleScreenshots(3),
            onBulkDelete: (ids) => deletedIds = ids,
          ),
        );
        await tester.pumpAndSettle();

        // Long-press first ScreenshotCard to enter selection mode
        await tester.longPress(find.byType(ScreenshotCard).first);
        await tester.pumpAndSettle();

        // Exactly one FloatingSelectionBar and no duplicate close/delete controls
        expect(find.byType(FloatingSelectionBar), findsOneWidget);
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
        expect(find.byIcon(Icons.close), findsNothing);
        expect(find.byIcon(Icons.delete), findsNothing);
        expect(find.text('1 selected'), findsOneWidget);

        // Optional Share / Add-to-Collection remain unconnected & hidden
        expect(find.byIcon(Icons.share_outlined), findsNothing);
        expect(find.byIcon(Icons.create_new_folder_outlined), findsNothing);

        // Select all via FloatingSelectionBar
        await tester.tap(find.text('Select All'));
        await tester.pumpAndSettle();
        expect(find.text('3 selected'), findsOneWidget);
        expect(find.text('Deselect All'), findsOneWidget);

        // Confirm bulk delete via FloatingSelectionBar
        await tester.tap(find.byIcon(Icons.delete_outline_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Delete 3 Screenshots?'), findsOneWidget);

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(deletedIds, hasLength(3));
        expect(find.byType(FloatingSelectionBar), findsNothing);
      },
    );
  });
}
