import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/widgets/ct_button.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/add_friend_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// A drive to share the ETA of (FR-17), from Routes.
typedef ShareTrip = ({String destination, DateTime eta});

/// Opens the `ShareSheet`: pick duration, mode and friends, or, while
/// sharing, see who and stop. With [trip], it shares that drive's ETA
/// until you arrive instead of for a chosen time.
Future<void> showShareSheet(BuildContext context, {ShareTrip? trip}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.ctColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(CtRadius.r32)),
      ),
      builder: (_) => ShareSheet(trip: trip),
    );

/// `ShareSheet` artboard (FR-08), both states: choosing, and sharing.
class ShareSheet extends ConsumerStatefulWidget {
  const new({this.trip, super.key});

  final ShareTrip? trip;

  @override
  ConsumerState<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<ShareSheet> {
  ShareDuration _duration = ShareDuration.hour1;
  // A trip shares its ETA by default (the Routes button says "Share ETA").
  late ShareMode _mode = widget.trip == null ? ShareMode.live : ShareMode.eta;

  /// Starts empty: you pick each person on purpose.
  final _selected = <String>{};

  Future<void> _share(Profile me) async {
    final now = ref.read(clockProvider).now();
    final trip = widget.trip;
    await ref
        .read(shareRepositoryProvider)
        .start(
          Share(
            ownerId: me.uid,
            audienceIds: _selected.toList(),
            mode: _mode,
            startsAt: now,
            expiresAt: trip == null
                ? expiresAtFor(_duration, now)
                : tripShareExpiry(trip.eta, now),
            untilStopped: trip == null && _duration == ShareDuration.always,
            destination: trip?.destination,
            eta: trip?.eta,
            endsOnArrival: trip != null,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider);
    final share = ref.watch(activeShareProvider);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Handle(),
          if (me == null)
            const SizedBox.shrink()
          else if (share != null)
            _Sharing(share)
          else
            Flexible(child: _choose(context, me)),
        ],
      ),
    );
  }

  Widget _choose(BuildContext context, Profile me) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final friends = ref.watch(friendsProvider).value ?? const [];
    final now = ref.watch(clockProvider).now();
    final time = DateFormat.jm(l10n.localeName);
    final ends = expiresAtFor(_duration, now);
    final n = _selected.length;

    return ListView(
      shrinkWrap: true,
      children: [
        _Header(
          widget.trip == null
              ? l10n.shareMyLocationTitle
              : l10n.shareMyEtaTitle,
        ),
        _Label(l10n.forHowLong),
        if (widget.trip != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
            child: _DurationButton(
              label: l10n.untilYouArrive,
              detail: widget.trip!.destination,
              selected: true,
              onTap: () {},
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
            child: Row(
              spacing: 8,
              children: [
                for (final d in ShareDuration.values)
                  Expanded(
                    child: _DurationButton(
                      label: switch (d) {
                        ShareDuration.minutes15 => l10n.duration15,
                        ShareDuration.hour1 => l10n.duration1h,
                        ShareDuration.today => l10n.durationToday,
                        ShareDuration.always => l10n.durationAlways,
                      },
                      detail: d == ShareDuration.always
                          ? l10n.for24Hours
                          : l10n.untilTime(time.format(expiresAtFor(d, now))),
                      selected: d == _duration,
                      onTap: () => setState(() => _duration = d),
                    ),
                  ),
              ],
            ),
          ),
        _Label(l10n.whatTheySee),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
          child: SegmentedButton<ShareMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ShareMode.live,
                label: Text(l10n.liveLocation),
              ),
              ButtonSegment(value: ShareMode.eta, label: Text(l10n.etaOnly)),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.single),
            style: SegmentedButton.styleFrom(
              backgroundColor: c.fill2,
              foregroundColor: c.muted,
              selectedBackgroundColor: c.ink,
              selectedForegroundColor: c.onInk,
              side: BorderSide.none,
              minimumSize: const Size.fromHeight(CtSize.target),
              textStyle: CtText.meta.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.shareWith.toUpperCase(),
                  style: CtText.label.copyWith(color: c.muted),
                ),
              ),
              Text(
                l10n.selectedCount(n),
                style: CtText.meta.copyWith(
                  color: c.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (friends.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.noFriendsToShare,
                  style: CtText.body.copyWith(color: c.muted),
                ),
                CtTextButton(
                  label: l10n.addFriends,
                  onPressed: () {
                    Navigator.pop(context);
                    unawaited(context.push(addFriendPath));
                  },
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(CtRadius.r28),
              child: Material(
                color: c.fill2,
                child: Column(
                  children: [
                    for (final f in friends)
                      _PickRow(
                        profile: f.profile,
                        selected: _selected.contains(f.profile.uid),
                        onTap: () => setState(() {
                          if (!_selected.remove(f.profile.uid)) {
                            _selected.add(f.profile.uid);
                          }
                        }),
                      ),
                  ],
                ),
              ),
            ),
          ),
        _Info(
          widget.trip != null
              ? l10n.untilYouArriveAt(widget.trip!.destination)
              : _duration == ShareDuration.always
              ? l10n.shareAlwaysNote
              : l10n.shareStopsAt(time.format(ends)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CtSpacing.screenX,
            14,
            CtSpacing.screenX,
            0,
          ),
          child: CtButton(
            label: n == 0 ? l10n.pickSomeone : l10n.shareWithCount(n),
            onPressed: n == 0 ? null : () => unawaited(_share(me)),
          ),
        ),
      ],
    );
  }
}

/// The sharing state: what, to whom, until when; keep going or stop.
class _Sharing extends ConsumerWidget {
  const new(this.share);

  final Share share;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final names = {
      for (final f in ref.watch(friendsProvider).value ?? const <Friend>[])
        // Full names: "first name" isn't the first word for many
        // Malaysian names (Wei Jie Tan).
        f.profile.uid: f.profile.displayName,
    };
    final who = [for (final id in share.audienceIds) names[id] ?? '']
        .where((n) => n.isNotEmpty)
        .toList();
    final whoText = who.length < 2
        ? who.join()
        : l10n.andJoin(who.sublist(0, who.length - 1).join(', '), who.last);
    final repo = ref.read(shareRepositoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        Center(
          child: Container(
            width: CtSize.stateIcon,
            height: CtSize.stateIcon,
            decoration: BoxDecoration(
              color: context.tones.green.tile,
              shape: BoxShape.circle,
            ),
            child: CtIconView(
              CtIcon.check,
              size: 44,
              color: c.positive,
              stroke: 2.2,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 22, 32, 0),
          child: Text(
            l10n.youreSharing,
            textAlign: TextAlign.center,
            style: CtText.heroValue.copyWith(fontSize: 22, letterSpacing: 0),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
          child: Text(
            share.endsOnArrival
                ? l10n.sharingVisibleUntilArrive(
                    share.mode == ShareMode.live
                        ? l10n.liveLocation
                        : l10n.yourEta,
                    whoText,
                  )
                : l10n.sharingVisibleUntil(
                    share.mode == ShareMode.live
                        ? l10n.liveLocation
                        : l10n.yourEta,
                    whoText,
                    DateFormat.jm(l10n.localeName)
                        .format(share.expiresAt.toLocal()),
                  ),
            textAlign: TextAlign.center,
            style: CtText.body.copyWith(color: c.muted, height: 1.5),
          ),
        ),
        const SizedBox(height: 22),
        if (share.untilStopped)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
            child: CtButton(
              label: l10n.keepSharing,
              onPressed: () => unawaited(
                repo.extend(
                  share.ownerId,
                  ref.read(clockProvider).now().add(alwaysWindow),
                ),
              ),
            ),
          ),
        TextButton(
          onPressed: () async {
            await ref.read(shareStopProvider.notifier).stop(share);
            if (context.mounted) Navigator.pop(context);
          },
          style: TextButton.styleFrom(
            foregroundColor: c.negative,
            minimumSize: const Size.fromHeight(CtSize.textButton),
            textStyle: CtText.rowTitle,
          ),
          child: Text(l10n.stopSharingNow),
        ),
      ],
    );
  }
}

class _Handle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 5,
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: context.ctColors.border,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}

/// Canvas `.shh`: the title and Close.
class _Header extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: CtText.header.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: context.l10n.close,
            onPressed: () => Navigator.pop(context),
            icon: CtIconView(CtIcon.close, size: 24, color: c.ink),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: CtText.label.copyWith(color: context.ctColors.muted),
      ),
    ),
  );
}

/// Canvas `.dur button`: a duration and when it would end.
class _DurationButton extends StatelessWidget {
  const new({
    required this.label,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final fg = selected ? c.onInk : c.ink;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: selected ? c.ink : c.fill2,
        borderRadius: BorderRadius.circular(CtRadius.r18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CtRadius.r18),
          child: SizedBox(
            height: CtSize.drivingTarget,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: CtText.meta.copyWith(
                    color: fg,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CtText.small.copyWith(
                    color: selected ? c.onInk.withValues(alpha: .75) : c.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A friend with a checkbox (canvas `.gi` + `.ckb`).
class _PickRow extends StatelessWidget {
  const new({
    required this.profile,
    required this.selected,
    required this.onTap,
  });

  final Profile profile;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Semantics(
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          child: Row(
            spacing: 14,
            children: [
              FriendAvatar(profile),
              Expanded(
                child: Text(
                  profile.displayName,
                  style: CtText.rowTitle.copyWith(fontSize: 15),
                ),
              ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: selected ? c.ink : null,
                  border: Border.all(
                    color: selected ? c.ink : c.border,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(CtRadius.r9),
                ),
                child: selected
                    ? CtIconView(
                        CtIcon.check,
                        size: 15,
                        color: c.onInk,
                        stroke: 3,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Canvas `.info`: a shield and a note.
class _Info extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        CtSpacing.screenX,
        14,
        CtSpacing.screenX,
        0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.fill,
        borderRadius: BorderRadius.circular(CtRadius.r18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          CtIconView(CtIcon.shield, size: 20, color: c.ink2),
          Expanded(
            child: Text(
              text,
              style: CtText.meta.copyWith(
                color: c.ink2,
                fontWeight: FontWeight.w500,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
