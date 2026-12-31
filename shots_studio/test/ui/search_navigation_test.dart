import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shots_studio/ui/components/floating_nav_dock.dart';
import 'package:shots_studio/ui/components/modern_home_scaffold.dart';
import 'package:shots_studio/ui/components/search_pill_button.dart';
import 'package:shots_studio/utils/theme_utils.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Search navigation interactions', () {
    testWidgets(
      'SearchPillButton enforces 52dp min height and triggers onTap',
      (tester) async {
        var tapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeUtils.createLightTheme(
              ColorScheme.fromSeed(seedColor: Colors.blue),
            ),
            home: Scaffold(
              body: Center(
                child: SearchPillButton(
                  hintText: 'Search screenshots',
                  onTap: () => tapped = true,
                ),
              ),
            ),
          ),
        );

        final handle = tester.ensureSemantics();
        try {
          final pillRect = tester.getRect(find.byType(SearchPillButton));
          expect(pillRect.height, greaterThanOrEqualTo(52.0));
          expect(
            find.bySemanticsLabel(RegExp('Search screenshots')),
            findsOneWidget,
          );

          await tester.tap(find.byType(SearchPillButton));
          await tester.pump();
          expect(tapped, isTrue);
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets(
      'tapping SearchPillButton and dock Search both navigate to search route',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var searchCalls = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeUtils.createLightTheme(
              ColorScheme.fromSeed(seedColor: Colors.blue),
            ),
            home: Builder(
              builder: (context) {
                return ModernHomeScaffold(
                  title: 'Shots Studio',
                  searchHint: 'Search screenshots',
                  drawer: const Drawer(),
                  body: const SizedBox.shrink(),
                  onSearchPressed: () {
                    searchCalls++;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder:
                            (_) => const Scaffold(
                              body: Center(child: Text('Search Destination')),
                            ),
                      ),
                    );
                  },
                  onCollectionsPressed: () {},
                  onRemindersPressed: () {},
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Trigger via SearchPillButton
        await tester.tap(find.byType(SearchPillButton));
        await tester.pumpAndSettle();
        expect(searchCalls, equals(1));
        expect(find.text('Search Destination'), findsOneWidget);

        // Return to home
        Navigator.of(tester.element(find.text('Search Destination'))).pop();
        await tester.pumpAndSettle();

        // 2. Trigger via FloatingNavDock Search destination
        final dock = find.byType(FloatingNavDock);
        await tester.tap(
          find.descendant(of: dock, matching: find.text('Search')),
        );
        await tester.pumpAndSettle();
        expect(searchCalls, equals(2));
        expect(find.text('Search Destination'), findsOneWidget);
      },
    );
  });
}
