# Phase 2B — Screenshot Gallery, Collections & Selection UI

- **Branch:** `feature/ui-modernization`
- **Starting Checkpoint:** `4e407a27b96e0569ec7cc48fa0ce200fee3487ac`

## Scope
Modernized screenshot gallery cards, date headers, collection carousel cards, the add-collection button, the expandable FAB, and added a reusable floating selection toolbar integrated with existing multi-select state.

## Implementation Details
- **FloatingSelectionBar** (`lib/ui/components/floating_selection_bar.dart`): Translucent M3 pill toolbar (solid hairline surface in AMOLED mode) anchored at the bottom of `ScreenshotsSection`—above `FloatingNavDock` and `ExpandableFab` clearance—supporting Clear, Select All/Deselect All, Delete, and optional Share/Add-to-Collection slots.
- **ScreenshotCard** (`lib/widgets/screenshots/screenshot_card.dart`): `16dp` rounded edge-to-edge tiles using `AppRadii.tile` and `ModernThemeTokens`, clean selection checkmark pill with `Semantics`, subtle AI-processed badge, unified fallback tile helper, reduced-motion awareness, and zero deprecated `.withOpacity` calls. Preserved `OpenContainer`, `RepaintBoundary`, `cacheWidth: 300`, and `ValueKey`.
- **ScreenshotsSection** (`lib/widgets/screenshots/screenshots_section.dart`): Editorial `SectionHeader` with count badge, refined sort/group menu, selection count badge, and bottom `FloatingSelectionBar` integration. Preserved pagination, selection state, and bulk-delete/hard-delete logic.
- **DateGroupHeader** (`lib/widgets/screenshots/date_group_header.dart`): Clean editorial label with `TonalBadge` count pill.
- **CollectionsSection / CollectionCard / AddCollectionButton**: Modern `20dp` `ModernCardShell` cards, `156dp` carousel height, empty-collection placeholder icon, `TonalBadge` count, circular auto-add sparkle badge, and accessible `New` card button. Preserved all caching and navigation callbacks.
- **ExpandableFab** (`lib/widgets/expandable_fab.dart`): `20dp` rounded-square M3 tonal primary FAB with hairline-bordered pill action chips, reduced-motion awareness, and zero deprecated `.withOpacity` calls. Preserved all 4 actions (`Gallery`, `Camera`, `Load Screenshots`, `Custom Paths`).

## Changed Files
- Created: `shots_studio/lib/ui/components/floating_selection_bar.dart`
- Modified:
  - `shots_studio/lib/widgets/screenshots/screenshot_card.dart`
  - `shots_studio/lib/widgets/screenshots/screenshots_section.dart`
  - `shots_studio/lib/widgets/screenshots/date_group_header.dart`
  - `shots_studio/lib/widgets/collections/collections_section.dart`
  - `shots_studio/lib/widgets/collections/collection_card.dart`
  - `shots_studio/lib/widgets/collections/add_collection_button.dart`
  - `shots_studio/lib/widgets/expandable_fab.dart`
- Tests added:
  - `shots_studio/test/ui/screenshot_card_interaction_test.dart`
  - `shots_studio/test/ui/floating_selection_bar_test.dart`
  - `shots_studio/test/ui/collection_card_interaction_test.dart`
- Docs added:
  - `docs/ui-modernization/phase-01-foundation.md`
  - `docs/ui-modernization/phase-02a-home-navigation.md`
  - `docs/ui-modernization/phase-02b-gallery-collections.md`

## Known Limitations
- `ScreenshotsSection` does not currently have bulk **Share** or bulk **Add to Collection** handlers in existing business logic. To strictly preserve functionality without modifying services/business logic, `FloatingSelectionBar` exposes optional `onShare` and `onAddToCollection` callbacks ready for future wiring, while displaying the existing `Clear`, `Select All / Deselect All`, and `Delete` actions.

## Upstream Compatibility Considerations
- All existing widget constructor signatures, callbacks, image caches, and `SharedPreferences` keys remain unchanged.
- No modifications to `lib/services/`, `lib/models/`, `lib/main.dart`, `pubspec.yaml`, or Android build files.
