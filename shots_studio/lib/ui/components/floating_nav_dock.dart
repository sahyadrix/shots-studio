import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shots_studio/ui/design_tokens.dart';
import 'package:shots_studio/ui/theme/modern_theme_extensions.dart';

/// Destinations exposed by the floating home navigation pill.
enum FloatingNavDestination { home, search, collections, reminders }

/// Material 3 floating bottom navigation pill providing ergonomic one-handed
/// access to Home, Search, Collections, and Reminders.
///
/// Presentation-only: all actions delegate to existing screen callbacks.
class FloatingNavDock extends StatelessWidget {
  static const double dockHeight = 64.0;
  static const double bottomMargin = 12.0;

  final FloatingNavDestination activeDestination;
  final int activeRemindersCount;
  final VoidCallback onHomeTap;
  final VoidCallback onSearchTap;
  final VoidCallback onCollectionsTap;
  final VoidCallback onRemindersTap;
  final String homeLabel;
  final String searchLabel;
  final String collectionsLabel;
  final String remindersLabel;

  const FloatingNavDock({
    super.key,
    this.activeDestination = FloatingNavDestination.home,
    this.activeRemindersCount = 0,
    required this.onHomeTap,
    required this.onSearchTap,
    required this.onCollectionsTap,
    required this.onRemindersTap,
    this.homeLabel = 'Home',
    this.searchLabel = 'Search',
    this.collectionsLabel = 'Collections',
    this.remindersLabel = 'Reminders',
  });

  /// Total bottom clearance needed so scrollable content never hides behind
  /// the floating dock or Android gesture navigation bar.
  static double totalBottomOffset(BuildContext context) {
    return dockHeight + bottomMargin + MediaQuery.paddingOf(context).bottom;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = ModernThemeTokens.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    final dockContent = Container(
      height: dockHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: tokens.dockSurface,
        borderRadius: AppRadii.pillBorder,
        border: Border.all(
          color: tokens.hairlineOutline,
          width: tokens.hairlineWidth,
        ),
        boxShadow:
            tokens.isAmoled
                ? null
                : [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: _DockItem(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: homeLabel,
              selected: activeDestination == FloatingNavDestination.home,
              onTap: onHomeTap,
            ),
          ),
          Expanded(
            child: _DockItem(
              icon: Icons.search_rounded,
              selectedIcon: Icons.search_rounded,
              label: searchLabel,
              selected: activeDestination == FloatingNavDestination.search,
              onTap: onSearchTap,
            ),
          ),
          Expanded(
            child: _DockItem(
              icon: Icons.collections_bookmark_outlined,
              selectedIcon: Icons.collections_bookmark_rounded,
              label: collectionsLabel,
              selected: activeDestination == FloatingNavDestination.collections,
              onTap: onCollectionsTap,
            ),
          ),
          Expanded(
            child: _DockItem(
              icon: Icons.notifications_outlined,
              selectedIcon: Icons.notifications_rounded,
              label: remindersLabel,
              selected: activeDestination == FloatingNavDestination.reminders,
              badgeCount: activeRemindersCount,
              onTap: onRemindersTap,
            ),
          ),
        ],
      ),
    );

    if (tokens.isAmoled) {
      return dockContent;
    }

    return ClipRRect(
      borderRadius: AppRadii.pillBorder,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: dockContent,
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  const _DockItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final fgColor =
        selected
            ? colorScheme.onSecondaryContainer
            : colorScheme.onSurfaceVariant;

    Widget iconWidget = Icon(
      selected ? selectedIcon : icon,
      size: 22,
      color: fgColor,
    );

    if (badgeCount > 0) {
      iconWidget = Badge.count(
        count: badgeCount,
        backgroundColor: colorScheme.primary,
        textColor: colorScheme.onPrimary,
        child: iconWidget,
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: badgeCount > 0 ? '$label ($badgeCount)' : label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.pillBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxs,
            vertical: AppSpacing.xxs,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: disableAnimations ? Duration.zero : AppMotion.fast,
                curve: AppMotion.standardCurve,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      selected
                          ? colorScheme.secondaryContainer
                          : Colors.transparent,
                  borderRadius: AppRadii.pillBorder,
                ),
                child: iconWidget,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTextStyles.badge(colorScheme).copyWith(
                  fontSize: 10.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color:
                      selected
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
