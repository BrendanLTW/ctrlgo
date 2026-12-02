import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/format/distance.dart';
import 'package:ctrlgo/core/format/duration.dart';
import 'package:ctrlgo/core/location/geo_math.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/widgets/ct_button.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/auth/presentation/account_providers.dart';
import 'package:ctrlgo/features/auth/presentation/sign_in_screen.dart';
import 'package:ctrlgo/features/auth/presentation/username_screen.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/add_friend_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friend_manage_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/map/presentation/current_position.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/live_map_screen.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart' show ShareParams, SharePlus;

/// Friends tab (`Friends` artboard, or `FriendsEmpty` with nobody yet).
/// Requests to answer, requests you sent, friends sharing with you, and
/// the rest, under the sharing banner.
class FriendsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(meProvider);
    final signedIn = ref.watch(accountProvider).value != null;
    final friends = ref.watch(friendsProvider).value ?? const [];
    final incoming = ref.watch(incomingRequestsProvider).value ?? const [];
    final outgoing = ref.watch(outgoingRequestsProvider).value ?? const [];
    final empty = friends.isEmpty && incoming.isEmpty && outgoing.isEmpty;
    final shares = ref.watch(sharesWithMeProvider);
    final sharing = [
      for (final f in friends)
        if (shares.containsKey(f.profile.uid)) f,
    ];
    final notSharing = [
      for (final f in friends)
        if (!shares.containsKey(f.profile.uid)) f,
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          // Clear of the floating nav and FAB.
          padding: const EdgeInsets.only(bottom: 180),
          children: [
            _Top(
              canAdd: me != null && !empty,
              showMap: shares.values.any((s) => s.mode == ShareMode.live),
            ),
            if (me == null)
              _Empty(
                action: signedIn ? l10n.finishAccount : l10n.signIn,
                onAction: () =>
                    context.push(signedIn ? usernamePath : signInPath),
                title: l10n.friendsSignInTitle,
              )
            else if (empty)
              _Empty(
                action: l10n.addFriends,
                onAction: () => context.push(addFriendPath),
                title: l10n.friendsEmptyTitle,
                inviteUsername: me.username,
              )
            else ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  CtSpacing.screenX,
                  4,
                  CtSpacing.screenX,
                  0,
                ),
                child: SharingBanner(),
              ),
              if (incoming.isNotEmpty) ...[
                SectionLabel(l10n.requestsSection),
                RowGroup([for (final r in incoming) _IncomingRow(r)]),
              ],
              if (outgoing.isNotEmpty) ...[
                SectionLabel(l10n.sentSection),
                RowGroup([for (final r in outgoing) _OutgoingRow(r)]),
              ],
              if (sharing.isNotEmpty) ...[
                SectionLabel(l10n.sharingWithYouSection(sharing.length)),
                RowGroup([
                  for (final f in sharing)
                    _SharingRow(friend: f, share: shares[f.profile.uid]!),
                ]),
              ],
              if (notSharing.isNotEmpty) ...[
                SectionLabel(
                  sharing.isEmpty
                      ? l10n.friendsSection(notSharing.length)
                      : l10n.notSharingSection,
                ),
                RowGroup([
                  for (final f in notSharing)
                    Semantics(
                      label: l10n.friendOptions(f.profile.displayName),
                      button: true,
                      excludeSemantics: true,
                      child: PersonRow(
                        profile: f.profile,
                        subtitle: l10n.atUsername(f.profile.username),
                        onTap: () =>
                            context.push(friendManageRoute(f.profile.uid)),
                        trailing: [
                          CtIconView(
                            CtIcon.chevronRight,
                            size: 20,
                            color: context.ctColors.muted,
                            stroke: CtIconStroke.chevron,
                          ),
                        ],
                      ),
                    ),
                ]),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Canvas `.top`: the title, and Add friend once you have people.
class _Top extends StatelessWidget {
  const new({required this.canAdd, required this.showMap});

  final bool canAdd;

  /// Someone shares live: the map has something to show.
  final bool showMap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, CtSpacing.screenX, 0),
        child: Row(
          children: [
            Expanded(child: Text(l10n.tabFriends, style: CtText.pageTitle)),
            if (showMap)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton.filled(
                  tooltip: l10n.friendsOnMap,
                  onPressed: () => context.push(liveMapRoute()),
                  style: IconButton.styleFrom(
                    backgroundColor: c.fill,
                    fixedSize: const Size.square(CtSize.mapButton),
                  ),
                  icon: CtIconView(CtIcon.map, size: 24, color: c.ink),
                ),
              ),
            if (canAdd)
              IconButton.filled(
                tooltip: l10n.addFriend,
                onPressed: () => context.push(addFriendPath),
                style: IconButton.styleFrom(
                  backgroundColor: c.fill,
                  fixedSize: const Size.square(CtSize.mapButton),
                ),
                icon: CtIconView(CtIcon.personAdd, size: 24, color: c.ink),
              ),
          ],
        ),
      ),
    );
  }
}

/// `FriendsEmpty`: why friends are worth adding, then the way in. Signed
/// out, the same page asks you to sign in first.
class _Empty extends StatelessWidget {
  const new({
    required this.title,
    required this.action,
    required this.onAction,
    this.inviteUsername,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  /// Set when you can invite: shows "Invite with a link".
  final String? inviteUsername;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final t = context.tones;
    return Column(
      children: [
        const SizedBox(height: 28),
        Container(
          width: CtSize.stateIcon,
          height: CtSize.stateIcon,
          decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
          child: CtIconView(
            CtIcon.friends,
            size: CtSize.stateGlyph,
            color: c.ink,
            stroke: CtIconStroke.state,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: CtText.heroValue.copyWith(
                  fontSize: 22,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.friendsEmptyBody,
                textAlign: TextAlign.center,
                style: CtText.body.copyWith(color: c.muted, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(CtRadius.r28),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  _Point(
                    tone: t.green,
                    icon: CtIcon.shield,
                    title: l10n.friendsPointChooseTitle,
                    body: l10n.friendsPointChooseBody,
                  ),
                  _Point(
                    tone: t.blue,
                    icon: CtIcon.clock,
                    title: l10n.friendsPointEtaTitle,
                    body: l10n.friendsPointEtaBody,
                  ),
                  _Point(
                    tone: t.orange,
                    icon: CtIcon.close,
                    title: l10n.friendsPointStopTitle,
                    body: l10n.friendsPointStopBody,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CtSpacing.screenX,
            20,
            CtSpacing.screenX,
            0,
          ),
          child: CtButton(label: action, onPressed: onAction),
        ),
        if (inviteUsername case final name?)
          CtTextButton(
            label: l10n.inviteWithLink,
            onPressed: () => unawaited(shareInvite(context, name)),
          ),
      ],
    );
  }
}

/// Opens the share sheet with your invite link.
Future<void> shareInvite(BuildContext context, String username) =>
    SharePlus.instance.share(
      ShareParams(
        text: context.l10n.inviteMessage(inviteLink(username).toString()),
      ),
    );

/// Canvas `.pt`: an icon tile, a title and a line about it.
class _Point extends StatelessWidget {
  const new({
    required this.tone,
    required this.icon,
    required this.title,
    required this.body,
  });

  final ToneSet tone;
  final CtIcon icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Container(
          width: CtSize.tileMd,
          height: CtSize.tileMd,
          decoration: BoxDecoration(
            color: tone.tile,
            borderRadius: BorderRadius.circular(CtRadius.r13),
          ),
          child: CtIconView(
            icon,
            size: 19,
            color: tone.fg,
            stroke: CtIconStroke.tile,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: CtText.rowTitle.copyWith(fontSize: 15)),
              Text(
                body,
                style: CtText.meta.copyWith(
                  color: context.ctColors.muted,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Someone asking you: Decline or Accept.
class _IncomingRow extends ConsumerWidget {
  const new(this.request);

  final FriendRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final repo = ref.read(friendsRepositoryProvider);
    final from = request.from;
    return PersonRow(
      profile: from,
      subtitle: l10n.atUsername(from.username),
      trailing: [
        SmallPill(
          label: l10n.decline,
          semanticLabel: l10n.declineFrom(from.displayName),
          soft: true,
          onPressed: () => unawaited(repo.decline(request.to.uid, from.uid)),
        ),
        SmallPill(
          label: l10n.accept,
          semanticLabel: l10n.acceptFrom(from.displayName),
          onPressed: () => unawaited(repo.accept(request.to.uid, from.uid)),
        ),
      ],
    );
  }
}

/// A request you sent, still waiting: Cancel.
class _OutgoingRow extends ConsumerWidget {
  const new(this.request);

  final FriendRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final to = request.to;
    return PersonRow(
      profile: to,
      subtitle: l10n.requested,
      trailing: [
        SmallPill(
          label: l10n.cancelRequest,
          semanticLabel: l10n.cancelRequestTo(to.displayName),
          soft: true,
          onPressed: () => unawaited(
            ref
                .read(friendsRepositoryProvider)
                .cancel(request.from.uid, to.uid),
          ),
        ),
      ],
    );
  }
}

/// A friend sharing with you (canvas "Sharing with you" row): how fresh
/// their position is and how far away. Stale ones fade and say how old.
class _SharingRow extends ConsumerWidget {
  const new({required this.friend, required this.share});

  final Friend friend;
  final Share share;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final p = friend.profile;
    final live = share.mode == ShareMode.live;
    final position = live
        ? ref.watch(friendPositionProvider(p.uid)).value
        : null;
    final now =
        ref.watch(minuteTickProvider).value ?? ref.watch(clockProvider).now();
    final here = ref.watch(currentPositionProvider).value;
    final stale = position != null && position.isStaleAt(now);
    final age = position == null ? null : now.difference(position.updatedAt);

    final status = !live
        ? switch ((share.destination, share.eta)) {
            (final place?, final eta?) => l10n.etaToPlace(
              place,
              DateFormat.jm(l10n.localeName).format(eta.toLocal()),
            ),
            _ => l10n.sharingEtaOnly,
          }
        : age == null
        ? l10n.waitingForLocation
        : age.inMinutes < 1
        ? l10n.updatedNow
        : l10n.updatedAgo(formatDuration(age));
    final distance = position == null || here == null
        ? null
        : formatDistance(
            distanceMeters(
              here.lat,
              here.lng,
              position.lat,
              position.lng,
            ).round(),
          );

    return Semantics(
      label: [
        if (stale)
          l10n.friendStaleLabel(p.displayName, status)
        else
          l10n.friendLiveLabel(p.displayName, status),
        ?distance,
      ].join(', '),
      button: true,
      excludeSemantics: true,
      child: PersonRow(
        profile: p,
        subtitle: status,
        live: position == null ? null : !stale,
        // Live: see them on the map; ETA only: their settings.
        onTap: () =>
            context.push(live ? liveMapRoute(p.uid) : friendManageRoute(p.uid)),
        trailing: [
          if (distance != null)
            Text(
              distance,
              style: CtText.rowTitle.copyWith(
                fontSize: 14,
                color: stale ? c.muted : c.ink,
              ),
            ),
        ],
      ),
    );
  }
}
