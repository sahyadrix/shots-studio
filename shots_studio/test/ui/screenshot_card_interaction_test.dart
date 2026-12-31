import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/utils/theme_utils.dart';
import 'package:shots_studio/widgets/screenshots/screenshot_card.dart';

void main() {
  Screenshot buildTestScreenshot({
    String id = 'shot-1',
    String? path,
    bool aiProcessed = false,
  }) {
    return Screenshot(
      id: id,
      path: path,
      addedOn: DateTime(2026, 1, 1),
      collectionIds: const [],
      tags: const [],
      aiProcessed: aiProcessed,
    );
  }

  Widget wrapWithTheme(Widget child, {bool dark = false, bool amoled = false}) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    final scheme =
        amoled ? ThemeUtils.createAmoledColorScheme(baseScheme) : baseScheme;
    return MaterialApp(
      theme:
          dark
              ? ThemeUtils.createDarkTheme(scheme)
              : ThemeUtils.createLightTheme(scheme),
      home: Scaffold(
        body: Center(child: SizedBox(width: 120, height: 180, child: child)),
      ),
    );
  }

  group('ScreenshotCard interactions', () {
    testWidgets('invokes onTap and onLongPress callbacks', (tester) async {
      var tapped = false;
      var longPressed = false;

      await tester.pumpWidget(
        wrapWithTheme(
          ScreenshotCard(
            screenshot: buildTestScreenshot(path: 'nonexistent/missing.png'),
            onTap: () => tapped = true,
            onLongPress: () => longPressed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ScreenshotCard));
      await tester.pump();
      expect(tapped, isTrue);

      await tester.longPress(find.byType(ScreenshotCard));
      await tester.pump();
      expect(longPressed, isTrue);
    });

    testWidgets('renders graceful fallback for missing file and null image', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTheme(
          ScreenshotCard(
            screenshot: buildTestScreenshot(path: 'does/not/exist.png'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('File not found'), findsOneWidget);
      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);

      await tester.pumpWidget(
        wrapWithTheme(
          ScreenshotCard(
            screenshot: buildTestScreenshot(id: 'shot-2', path: null),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    });

    testWidgets(
      'shows selection checkmark and suppresses AI badge in selection mode',
      (tester) async {
        await tester.pumpWidget(
          wrapWithTheme(
            ScreenshotCard(
              screenshot: buildTestScreenshot(aiProcessed: true),
              isSelectionMode: true,
              isSelected: true,
            ),
            dark: true,
            amoled: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
      },
    );

    testWidgets('shows AI processed indicator outside selection mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTheme(
          ScreenshotCard(
            screenshot: buildTestScreenshot(aiProcessed: true),
            isSelectionMode: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });
  });
}
