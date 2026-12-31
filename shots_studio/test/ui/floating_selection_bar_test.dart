import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shots_studio/ui/components/floating_selection_bar.dart';
import 'package:shots_studio/utils/theme_utils.dart';

void main() {
  Widget wrap(Widget child) {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
    return MaterialApp(
      theme: ThemeUtils.createLightTheme(scheme),
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('FloatingSelectionBar', () {
    testWidgets('triggers clear, toggle select all, and delete callbacks', (
      tester,
    ) async {
      var cleared = false;
      var toggledAll = false;
      var deleted = false;
      var shared = false;
      var addedToCollection = false;

      await tester.pumpWidget(
        wrap(
          FloatingSelectionBar(
            selectedCount: 3,
            allSelected: false,
            onClearSelection: () => cleared = true,
            onToggleSelectAll: () => toggledAll = true,
            onShare: () => shared = true,
            onAddToCollection: () => addedToCollection = true,
            onDelete: () => deleted = true,
          ),
        ),
      );

      expect(find.text('3'), findsOneWidget);
      expect(find.text('Select All'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      expect(cleared, isTrue);

      await tester.tap(find.text('Select All'));
      expect(toggledAll, isTrue);

      await tester.tap(find.byIcon(Icons.share_outlined));
      expect(shared, isTrue);

      await tester.tap(find.byIcon(Icons.create_new_folder_outlined));
      expect(addedToCollection, isTrue);

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      expect(deleted, isTrue);
    });

    testWidgets('shows Deselect All and disables delete when count is 0', (
      tester,
    ) async {
      var deleteCalls = 0;

      await tester.pumpWidget(
        wrap(
          FloatingSelectionBar(
            selectedCount: 0,
            allSelected: true,
            onClearSelection: () {},
            onToggleSelectAll: () {},
            onDelete: () => deleteCalls++,
          ),
        ),
      );

      expect(find.text('Deselect All'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      expect(deleteCalls, equals(0));
    });
  });
}
