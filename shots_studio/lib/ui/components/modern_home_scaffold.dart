import 'package:flutter/material.dart';
import 'package:shots_studio/ui/components/ai_status_pill.dart';
import 'package:shots_studio/ui/components/floating_nav_dock.dart';
import 'package:shots_studio/ui/components/search_pill_button.dart';
import 'package:shots_studio/ui/design_tokens.dart';

/// Modern Material 3 presentation shell for the Shots Studio home screen.
///
/// Purely compositional: accepts existing widgets and callbacks from
/// `HomeScreen` without duplicating state, services, or business logic.
class ModernHomeScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String searchHint;
  final Widget drawer;
  final Widget body;
  final Widget? topBanner;
  final Widget? collectionsSection;
  final Widget? floatingActionButton;
  final bool isLoading;
  final bool isProcessingAI;
  final int aiProcessedCount;
  final int aiTotalToProcess;
  final bool autoProcessEnabled;
  final int activeRemindersCount;
  final VoidCallback? onProcessWithAI;
  final VoidCallback? onStopProcessingAI;
  final VoidCallback onSearchPressed;
  final VoidCallback onCollectionsPressed;
  final VoidCallback onRemindersPressed;
  final String homeNavLabel;
  final String searchNavLabel;
  final String collectionsNavLabel;
  final String remindersNavLabel;
  final String processAILabel;
  final String stopAILabel;

  const ModernHomeScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.searchHint,
    required this.drawer,
    required this.body,
    this.topBanner,
    this.collectionsSection,
    this.floatingActionButton,
    this.isLoading = false,
    this.isProcessingAI = false,
    this.aiProcessedCount = 0,
    this.aiTotalToProcess = 0,
    this.autoProcessEnabled = true,
    this.activeRemindersCount = 0,
    this.onProcessWithAI,
    this.onStopProcessingAI,
    required this.onSearchPressed,
    required this.onCollectionsPressed,
    required this.onRemindersPressed,
    this.homeNavLabel = 'Home',
    this.searchNavLabel = 'Search',
    this.collectionsNavLabel = 'Collections',
    this.remindersNavLabel = 'Reminders',
    this.processAILabel = 'Process with AI',
    this.stopAILabel = 'Stop Processing',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mediaPadding = MediaQuery.paddingOf(context);
    final bottomInset = mediaPadding.bottom;
    final double dockBottomOffset = bottomInset + FloatingNavDock.bottomMargin;
    final double scrollBottomPadding =
        FloatingNavDock.totalBottomOffset(context) + AppSpacing.sm;
    final double fabBottomOffset =
        dockBottomOffset + FloatingNavDock.dockHeight + AppSpacing.sm;

    return Scaffold(
      drawer: drawer,
      body: Stack(
        children: [
          Positioned.fill(
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    pinned: true,
                    floating: false,
                    snap: false,
                    toolbarHeight: 64,
                    expandedHeight: subtitle != null ? 92 : 64,
                    backgroundColor: colorScheme.surface,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    leading: Builder(
                      builder: (scaffoldContext) {
                        return IconButton(
                          icon: const Icon(Icons.menu_rounded),
                          tooltip:
                              MaterialLocalizations.of(
                                context,
                              ).openAppDrawerTooltip,
                          onPressed:
                              () => Scaffold.of(scaffoldContext).openDrawer(),
                        );
                      },
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.displayHeader(
                            colorScheme,
                          ).copyWith(fontSize: 22, letterSpacing: -0.4),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null && !innerBoxIsScrolled)
                          Text(
                            subtitle!,
                            style: AppTextStyles.badge(colorScheme).copyWith(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    actions: [
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: Center(
                          child: AIStatusPill(
                            isProcessing: isProcessingAI,
                            processedCount: aiProcessedCount,
                            totalCount: aiTotalToProcess,
                            autoProcessEnabled: autoProcessEnabled,
                            onProcess: onProcessWithAI,
                            onStop: onStopProcessingAI,
                            processLabel: processAILabel,
                            stopLabel: stopAILabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isLoading)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: AppSpacing.xxs,
                          bottom: AppSpacing.xs,
                        ),
                        child: Column(
                          children: [
                            SearchPillButton(
                              hintText: searchHint,
                              onTap: onSearchPressed,
                            ),
                            if (topBanner != null) topBanner!,
                            if (collectionsSection != null) collectionsSection!,
                          ],
                        ),
                      ),
                    ),
                ];
              },
              body: Padding(
                padding: EdgeInsets.only(bottom: scrollBottomPadding),
                child: body,
              ),
            ),
          ),
          if (floatingActionButton != null)
            Positioned(
              right: AppSpacing.md + mediaPadding.right,
              bottom: fabBottomOffset,
              child: floatingActionButton!,
            ),
          Positioned(
            left: AppSpacing.md + mediaPadding.left,
            right: AppSpacing.md + mediaPadding.right,
            bottom: dockBottomOffset,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: FloatingNavDock(
                  activeDestination: FloatingNavDestination.home,
                  activeRemindersCount: activeRemindersCount,
                  homeLabel: homeNavLabel,
                  searchLabel: searchNavLabel,
                  collectionsLabel: collectionsNavLabel,
                  remindersLabel: remindersNavLabel,
                  onHomeTap: () {
                    final controller = PrimaryScrollController.maybeOf(context);
                    if (controller != null && controller.hasClients) {
                      controller.animateTo(
                        0,
                        duration: AppMotion.emphasized,
                        curve: AppMotion.standardCurve,
                      );
                    }
                  },
                  onSearchTap: onSearchPressed,
                  onCollectionsTap: onCollectionsPressed,
                  onRemindersTap: onRemindersPressed,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
