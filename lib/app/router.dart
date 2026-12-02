import 'package:ctrlgo/app/app_shell.dart';
import 'package:ctrlgo/features/auth/presentation/profile_screen.dart';
import 'package:ctrlgo/features/auth/presentation/sign_in_screen.dart';
import 'package:ctrlgo/features/auth/presentation/username_screen.dart';
import 'package:ctrlgo/features/friends/presentation/add_friend_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friend_manage_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friends_screen.dart';
import 'package:ctrlgo/features/friends/presentation/scan_screen.dart';
import 'package:ctrlgo/features/map/presentation/explore_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/arrived_screen.dart';
import 'package:ctrlgo/features/navigation/presentation/navigate_screen.dart';
import 'package:ctrlgo/features/routes/presentation/route_destination.dart';
import 'package:ctrlgo/features/routes/presentation/route_prefs_screen.dart';
import 'package:ctrlgo/features/routes/presentation/routes_screen.dart';
import 'package:ctrlgo/features/saved/domain/saved_place.dart';
import 'package:ctrlgo/features/saved/presentation/place_edit_screen.dart';
import 'package:ctrlgo/features/saved/presentation/saved_screen.dart';
import 'package:ctrlgo/features/search/presentation/search_screen.dart';
import 'package:ctrlgo/features/settings/presentation/privacy_screen.dart';
import 'package:ctrlgo/features/sharing/presentation/live_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) => buildRouter();

/// [tabRoot] builds each tab's first screen; tests swap in their own.
GoRouter buildRouter({Widget Function(AppTab tab) tabRoot = _tabRoot}) {
  return GoRouter(
    initialLocation: AppTab.explore.path,
    routes: [
      // indexedStack keeps every tab alive, so each keeps its scroll
      // position and navigation stack while another tab is showing.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(path: tab.path, builder: (_, _) => tabRoot(tab)),
              ],
            ),
        ],
      ),
      // Above the shell: Search covers the tabs and nav, as on the canvas.
      GoRoute(path: searchRoute, builder: (_, _) => const SearchScreen()),
      GoRoute(path: navigatePath, builder: (_, _) => const NavigateScreen()),
      GoRoute(path: arrivedPath, builder: (_, _) => const ArrivedScreen()),
      GoRoute(path: signInPath, builder: (_, _) => const SignInScreen()),
      GoRoute(path: usernamePath, builder: (_, _) => const UsernameScreen()),
      // Before friendManagePath, which would match them as a uid.
      GoRoute(
        path: addFriendPath,
        builder: (_, state) =>
            AddFriendScreen(username: state.uri.queryParameters['u']),
      ),
      GoRoute(path: scanPath, builder: (_, _) => const ScanScreen()),
      GoRoute(path: privacyPath, builder: (_, _) => const PrivacyScreen()),
      GoRoute(
        path: routePrefsPath,
        builder: (_, state) => RoutePrefsScreen(
          hasTolls: switch (state.uri.queryParameters['tolls']) {
            'true' => true,
            'false' => false,
            _ => null,
          },
        ),
      ),
      GoRoute(
        path: liveMapPath,
        builder: (_, state) =>
            LiveMapScreen(friend: state.uri.queryParameters['friend']),
      ),
      GoRoute(
        path: friendManagePath,
        builder: (_, state) =>
            FriendManageScreen(uid: state.pathParameters['uid']!),
      ),
      // Invite links (https://ctrlgo.app/u/<username>) arrive as this path
      // through Flutter's deep linking.
      GoRoute(
        path: '/u/:username',
        redirect: (_, state) =>
            addFriendRoute(state.pathParameters['username']),
      ),
      GoRoute(
        path: routesPath,
        // A link without a destination has nothing to route to.
        redirect: (_, state) =>
            RouteDestination.fromQuery(state.uri.queryParameters) == null
            ? AppTab.explore.path
            : null,
        builder: (_, state) => RoutesScreen(
          destination: RouteDestination.fromQuery(state.uri.queryParameters)!,
        ),
      ),
      GoRoute(
        path: placeNewPath,
        builder: (_, state) => PlaceEditScreen(
          kind:
              PlaceKind.values.asNameMap()[state.uri.queryParameters['kind']] ??
              PlaceKind.favourite,
          prefill: prefillFromQuery(state.uri.queryParameters),
        ),
      ),
      GoRoute(
        path: placeEditPath,
        builder: (_, state) =>
            PlaceEditScreen(id: int.parse(state.pathParameters['id']!)),
      ),
    ],
  );
}

Widget _tabRoot(AppTab tab) => switch (tab) {
  AppTab.explore => const ExploreScreen(),
  AppTab.saved => const SavedScreen(),
  AppTab.profile => const ProfileScreen(),
  AppTab.friends => const FriendsScreen(),
};
