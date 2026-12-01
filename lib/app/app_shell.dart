import 'dart:async';

import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/widgets/ct_fab.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/core/widgets/ct_nav_bar.dart';
import 'package:ctrlgo/features/saved/presentation/place_edit_screen.dart';
import 'package:ctrlgo/features/search/presentation/search_screen.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The four tabs, in nav order. Their index is the shell branch index.
enum AppTab {
  explore('/explore'),
  friends('/friends'),
  saved('/saved'),
  profile('/profile');

  new(this.path);

  final String path;

  String label(AppLocalizations l10n) => switch (this) {
    explore => l10n.tabExplore,
    friends => l10n.tabFriends,
    saved => l10n.tabSaved,
    profile => l10n.tabProfile,
  };
}

/// Hosts the tab branches with the floating nav and the tab's FAB on top.
class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tab = AppTab.values[shell.currentIndex];
    // Sit 24 px up as drawn, but never inside the system gesture/nav area.
    final bottom = MediaQuery.viewPaddingOf(context).bottom
        .clamp(CtSize.navBottom, double.infinity);

    return Scaffold(
      body: Stack(
        children: [
          shell,
          Positioned(
            left: CtSpacing.screenX,
            right: CtSpacing.screenX,
            bottom: bottom,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: CtSpacing.cardGap,
              children: [
                // Shrinks on phones narrower than the canvas.
                Flexible(
                  child: CtNavBar(
                    semanticLabel: l10n.mainNavigation,
                    selectedIndex: shell.currentIndex,
                    onSelected: (i) => shell.goBranch(
                      i,
                      // Tapping the current tab returns it to its root.
                      initialLocation: i == shell.currentIndex,
                    ),
                    items: [
                      for (final t in AppTab.values)
                        CtNavItem(icon: _navIcons[t]!, label: t.label(l10n)),
                    ],
                  ),
                ),
                _fabFor(context, tab, l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  CtFab _fabFor(BuildContext context, AppTab tab, AppLocalizations l10n) =>
      switch (tab) {
        AppTab.explore || AppTab.profile => CtFab(
          icon: CtIcon.go,
          label: l10n.getDirections,
          onPressed: () => context.push(searchRoute),
        ),
        AppTab.friends => CtFab(
          icon: CtIcon.share,
          label: l10n.shareMyLocation,
          onPressed: () => unawaited(showShareSheet(context)),
        ),
        AppTab.saved => CtFab(
          icon: CtIcon.add,
          label: l10n.addSavedPlace,
          onPressed: () => context.push(placeNewRoute()),
        ),
      };
}

const Map<AppTab, CtIcon> _navIcons = {
  AppTab.explore: CtIcon.explore,
  AppTab.friends: CtIcon.friends,
  AppTab.saved: CtIcon.saved,
  AppTab.profile: CtIcon.profile,
};
