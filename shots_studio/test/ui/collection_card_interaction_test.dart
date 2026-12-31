import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shots_studio/models/collection_model.dart';
import 'package:shots_studio/utils/theme_utils.dart';
import 'package:shots_studio/widgets/collections/add_collection_button.dart';
import 'package:shots_studio/widgets/collections/collection_card.dart';

void main() {
  Widget wrap(Widget child) {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
    return MaterialApp(
      theme: ThemeUtils.createLightTheme(scheme),
      home: Scaffold(body: Center(child: SizedBox(height: 156, child: child))),
    );
  }

  group('CollectionCard and AddCollectionButton', () {
    testWidgets('renders title, count badge, auto-add icon, and handles tap', (
      tester,
    ) async {
      var tapped = false;
      final collection = Collection(
        id: 'col-1',
        name: 'Travel Receipts',
        description: null,
        screenshotIds: const [],
        lastModified: DateTime(2026, 1, 1),
        screenshotCount: 7,
        isAutoAddEnabled: true,
      );

      await tester.pumpWidget(
        wrap(
          CollectionCard(
            collection: collection,
            screenshots: const [],
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Travel Receipts'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.byIcon(Icons.auto_awesome_rounded), findsOneWidget);
      expect(find.byIcon(Icons.collections_bookmark_outlined), findsOneWidget);

      await tester.tap(find.byType(CollectionCard));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('AddCollectionButton invokes onTap', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        wrap(AddCollectionButton(onTap: () => tapped = true)),
      );
      await tester.pumpAndSettle();

      expect(find.text('New'), findsOneWidget);
      await tester.tap(find.byType(AddCollectionButton));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
