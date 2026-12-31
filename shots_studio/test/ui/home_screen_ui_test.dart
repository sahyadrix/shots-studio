import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/models/screenshot_model.dart';
import 'package:shots_studio/ui/components/ai_status_pill.dart';
import 'package:shots_studio/ui/components/floating_nav_dock.dart';
import 'package:shots_studio/ui/components/modern_home_scaffold.dart';
import 'package:shots_studio/utils/theme_utils.dart';
import 'package:shots_studio/widgets/collections/collections_section.dart';
import 'package:shots_studio/widgets/expandable_fab.dart';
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

  List<Collection> sampleCollections() {
    return [
      Collection(
        id: 'col-1',
        name: 'Receipts',
        description: null,
        screenshotIds: const ['shot-0'],
        lastModified: DateTime(2026, 1, 1),
        screenshotCount: 1,
      ),
    ];
  }

  Widget buildModernHomeApp({
    bool dark = false,
    bool amoled = false,
    bool isProcessingAI = false,
    int aiProcessedCount = 0,
    int aiTotalToProcess = 0,
    bool autoProcessEnabled = true,
    int activeRemindersCount = 0,
    VoidCallback? onProcessWithAI,
    VoidCallback? onStopProcessingAI,
    VoidCallback? onSearchPressed,
    VoidCallback? onCollectionsPressed,
    VoidCallback? onRemindersPressed,
    VoidCallback? onFabActionPressed,
    EdgeInsets padding = EdgeInsets.zero,
    TextScaler textScaler = TextScaler.noScaling,
    bool disableAnimations = false,
    List<Screenshot>? screenshots,
  }) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    final scheme =
        amoled ? ThemeUtils.createAmoledColorScheme(baseScheme) : baseScheme;
    final items = screenshots ?? sampleScreenshots(3);

    return MaterialApp(
      theme: ThemeUtils.createLightTheme(scheme),
      darkTheme: ThemeUtils.createDarkTheme(scheme),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        final data = MediaQuery.of(context).copyWith(
          padding: padding,
          textScaler: textScaler,
          disableAnimations: disableAnimations,
        );
        return MediaQuery(data: data, child: child!);
      },
      home: ModernHomeScaffold(
        title: 'Shots Studio',
        subtitle: '${items.length} screenshots',
        searchHint: 'Search screenshots',
        isProcessingAI: isProcessingAI,
        aiProcessedCount: aiProcessedCount,
        aiTotalToProcess: aiTotalToProcess,
        autoProcessEnabled: autoProcessEnabled,
        activeRemindersCount: activeRemindersCount,
        onProcessWithAI: onProcessWithAI,
        onStopProcessingAI: onStopProcessingAI,
        onSearchPressed: onSearchPressed ?? () {},
        onCollectionsPressed: onCollectionsPressed ?? () {},
        onRemindersPressed: onRemindersPressed ?? () {},
        drawer: const Drawer(child: Text('Drawer Menu')),
        collectionsSection: CollectionsSection(
          collections: sampleCollections(),
          screenshots: items,
          onCollectionAdded: (_) {},
          onUpdateCollection: (_) {},
          onUpdateCollections: (_) {},
          onDeleteCollection: (_) {},
          onDeleteScreenshot: (_) {},
        ),
        floatingActionButton: ExpandableFab(
          distance: 80,
          actions: [
            ExpandableFabAction(
              icon: Icons.photo_library,
              label: 'Gallery',
              onPressed: onFabActionPressed ?? () {},
            ),
          ],
          child: const Icon(Icons.add_a_photo),
        ),
        body: ScreenshotsSection(screenshots: items, onScreenshotTap: (_) {}),
      ),
    );
  }

  group('ModernHomeScaffold & FloatingNavDock integration', () {
    testWidgets(
      'renders scaffold, dock destinations, badge, and FAB without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var collectionsTapped = false;
        var remindersTapped = false;

        await tester.pumpWidget(
          buildModernHomeApp(
            activeRemindersCount: 5,
            onCollectionsPressed: () => collectionsTapped = true,
            onRemindersPressed: () => remindersTapped = true,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Shots Studio'), findsOneWidget);
        expect(find.text('3 screenshots'), findsOneWidget);
        expect(find.text('Search screenshots'), findsOneWidget);

        final dock = find.byType(FloatingNavDock);
        expect(dock, findsOneWidget);
        expect(
          find.descendant(of: dock, matching: find.text('Home')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dock, matching: find.text('Search')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dock, matching: find.text('Collections')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dock, matching: find.text('Reminders')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dock, matching: find.text('5')),
          findsOneWidget,
        );

        await tester.tap(
          find.descendant(of: dock, matching: find.text('Collections')),
        );
        await tester.pump();
        expect(collectionsTapped, isTrue);

        await tester.tap(
          find.descendant(of: dock, matching: find.text('Reminders')),
        );
        await tester.pump();
        expect(remindersTapped, isTrue);

        expect(find.byType(FloatingActionButton), findsOneWidget);
      },
    );

    testWidgets('respects gesture insets and keeps FAB above FloatingNavDock', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var fabActionTapped = false;

      await tester.pumpWidget(
        buildModernHomeApp(
          padding: const EdgeInsets.only(bottom: 34, top: 24),
          onFabActionPressed: () => fabActionTapped = true,
        ),
      );
      await tester.pumpAndSettle();

      final dockRect = tester.getRect(find.byType(FloatingNavDock));
      final fabRect = tester.getRect(find.byType(FloatingActionButton));

      expect(dockRect.bottom, lessThanOrEqualTo(844 - 34));
      expect(fabRect.bottom, lessThanOrEqualTo(dockRect.top));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();
      expect(fabActionTapped, isTrue);
    });

    testWidgets(
      'supports compact and tablet viewports with text scaling and reduced motion',
      (tester) async {
        for (final size in const [Size(360, 640), Size(800, 1280)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            buildModernHomeApp(
              textScaler: const TextScaler.linear(1.5),
              disableAnimations: true,
              activeRemindersCount: 2,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byType(FloatingNavDock), findsOneWidget);
        }

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );

    testWidgets(
      'renders cleanly across Light, Dark, and AMOLED themes and exposes semantics',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final handle = tester.ensureSemantics();
        try {
          for (final config in const [
            (dark: false, amoled: false),
            (dark: true, amoled: false),
            (dark: true, amoled: true),
          ]) {
            await tester.pumpWidget(
              buildModernHomeApp(
                dark: config.dark,
                amoled: config.amoled,
                activeRemindersCount: 3,
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(
              find.bySemanticsLabel(RegExp('Search screenshots')),
              findsOneWidget,
            );
            expect(
              find.bySemanticsLabel(RegExp(r'Reminders \(3\)')),
              findsOneWidget,
            );
          }
        } finally {
          handle.dispose();
        }
      },
    );
  });

  group('AIStatusPill states', () {
    Widget wrapPill(Widget child) {
      return MaterialApp(
        theme: ThemeUtils.createLightTheme(
          ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        home: Scaffold(body: Center(child: child)),
      );
    }

    testWidgets('shows Auto badge when auto-processing is enabled and idle', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          wrapPill(
            const AIStatusPill(isProcessing: false, autoProcessEnabled: true),
          ),
        );
        expect(find.text('Auto'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Auto AI')), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });

    testWidgets(
      'shows manual AI pill and invokes onProcess when auto-process disabled',
      (tester) async {
        var triggered = false;
        await tester.pumpWidget(
          wrapPill(
            AIStatusPill(
              isProcessing: false,
              autoProcessEnabled: false,
              onProcess: () => triggered = true,
            ),
          ),
        );
        expect(find.text('AI'), findsOneWidget);
        await tester.tap(find.text('AI'));
        await tester.pump();
        expect(triggered, isTrue);
      },
    );

    testWidgets('shows processing counter and invokes onStop when processing', (
      tester,
    ) async {
      var stopped = false;
      await tester.pumpWidget(
        wrapPill(
          AIStatusPill(
            isProcessing: true,
            processedCount: 4,
            totalCount: 10,
            onStop: () => stopped = true,
          ),
        ),
      );
      expect(find.text('4/10'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byIcon(Icons.stop_circle_outlined));
      await tester.pump();
      expect(stopped, isTrue);
    });
  });
}
