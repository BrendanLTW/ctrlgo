import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/location/location_access.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/map/presentation/location_access_controller.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_feedback.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

const privacyPath = '/privacy';

/// `Privacy` artboard (FR-10): who can see you, with Stop all; the location
/// permission and what each level means; and your data.
class PrivacyScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final share = ref.watch(activeShareProvider);
    final friends = ref.watch(friendsProvider).value ?? const <Friend>[];
    final until = share == null
        ? null
        : DateFormat.jm(l10n.localeName).format(share.expiresAt.toLocal());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(l10n.privacyTitle, style: CtText.header),
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.pop(),
          icon: CtIconView(CtIcon.back, size: 24, color: c.ink),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 40),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
            child: share == null
                ? const _NobodySees()
                : _StopAll(share: share, until: until!),
          ),
          if (friends.isNotEmpty) ...[
            SectionLabel(l10n.whoCanSee),
            RowGroup([
              for (final f in friends)
                _PersonSwitch(friend: f, share: share, until: until),
            ]),
          ],
          SectionLabel(l10n.locationPermission),
          const _Permission(),
          SectionLabel(l10n.dataSection),
          const _Data(),
        ],
      ),
    );
  }
}

/// Canvas `.shr` with a red Stop all.
class _StopAll extends ConsumerWidget {
  const new({required this.share, required this.until});

  final Share share;
  final String until;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final n = share.audienceIds.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.goColors.goSoft,
        borderRadius: BorderRadius.circular(CtRadius.r24),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  share.mode == ShareMode.live
                      ? l10n.sharingLiveWith(n)
                      : l10n.sharingEtaWith(n),
                  style: CtText.rowTitle.copyWith(fontSize: 15),
                ),
                Text(
                  l10n.endsAt(until),
                  style: CtText.meta.copyWith(color: c.ink2),
                ),
              ],
            ),
          ),
          Semantics(
            container: true,
            label: l10n.stopAllLabel,
            button: true,
            excludeSemantics: true,
            child: FilledButton(
              onPressed: () =>
                  unawaited(ref.read(shareStopProvider.notifier).stop(share)),
              style: FilledButton.styleFrom(
                backgroundColor: c.negative,
                foregroundColor: c.onInk,
                minimumSize: const Size(0, CtSize.target),
                shape: const StadiumBorder(),
                textStyle: CtText.meta.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(l10n.stopAll),
            ),
          ),
        ],
      ),
    );
  }
}

/// Canvas `.okb`: nobody can see you.
class _NobodySees extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.tones.green.tile,
        borderRadius: BorderRadius.circular(CtRadius.r24),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: CtSize.tileMd,
            height: CtSize.tileMd,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(CtRadius.r13),
            ),
            child: CtIconView(CtIcon.check, size: 19, color: c.positive),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.noOneCanSeeYou,
                  style: CtText.rowTitle.copyWith(fontSize: 15),
                ),
                Text(
                  l10n.noOneCanSeeYouBody,
                  style: CtText.meta.copyWith(color: c.ink2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One friend: whether they're in your share. On while not sharing opens
/// the ShareSheet, so the duration is always chosen on purpose.
class _PersonSwitch extends ConsumerWidget {
  const new({required this.friend, required this.share, required this.until});

  final Friend friend;
  final Share? share;
  final String? until;

  Future<void> _flip(BuildContext context, WidgetRef ref, bool on) async {
    final share = this.share;
    final uid = friend.profile.uid;
    if (share == null) {
      if (on) await showShareSheet(context);
      return;
    }
    final next = [...share.audienceIds.where((id) => id != uid), if (on) uid];
    if (next.isEmpty) {
      // A share needs someone: the last one off stops it, with Undo.
      await ref.read(shareStopProvider.notifier).stop(share);
    } else {
      await ref.read(shareRepositoryProvider).setAudience(share.ownerId, next);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = friend.profile;
    final share = this.share;
    final on = share?.audienceIds.contains(p.uid) ?? false;
    return PersonRow(
      profile: p,
      subtitle: !on
          ? l10n.notSharingShort
          : share!.mode == ShareMode.live
          ? l10n.liveUntil(until!)
          : l10n.etaUntil(until!),
      onTap: () => unawaited(_flip(context, ref, !on)),
      trailing: [
        CtToggle(
          value: on,
          label: l10n.shareWithName(p.displayName),
          onChanged: (v) => unawaited(_flip(context, ref, v)),
        ),
      ],
    );
  }
}

/// The permission as a radio. The app can't change it itself: picking
/// another level asks (first time) or opens Settings.
class _Permission extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final access = ref.watch(locationAccessControllerProvider).value;
    final controller = ref.read(locationAccessControllerProvider.notifier);
    // "Never" covers both refused and not yet asked.
    final current = switch (access) {
      LocationAccess.always => LocationAccess.always,
      LocationAccess.whileUsing => LocationAccess.whileUsing,
      _ => LocationAccess.denied,
    };

    Future<void> pick(LocationAccess level) async {
      if (level == current) return;
      if (access == LocationAccess.notAsked &&
          level == LocationAccess.whileUsing) {
        await controller.request();
      } else {
        await controller.openSettings();
      }
    }

    final options = [
      (LocationAccess.always, l10n.permissionAlways, l10n.permissionAlwaysBody),
      (
        LocationAccess.whileUsing,
        l10n.permissionWhileUsing,
        l10n.permissionWhileUsingBody,
      ),
      (LocationAccess.denied, l10n.permissionNever, l10n.permissionNeverBody),
    ];

    return Column(
      children: [
        RowGroup([
          for (final (level, title, body) in options)
            Semantics(
              inMutuallyExclusiveGroup: true,
              checked: level == current,
              button: true,
              child: InkWell(
                onTap: () => unawaited(pick(level)),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: CtSize.row),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    child: Row(
                      spacing: 14,
                      children: [
                        Expanded(child: _TitleBody(title, body)),
                        _Radio(selected: level == current),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ]),
        // Canvas `.info`: what the current level means.
        Container(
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
          child: Text(
            switch (current) {
              LocationAccess.always => l10n.permissionAlwaysNote,
              LocationAccess.whileUsing => l10n.permissionWhileUsingNote,
              _ => l10n.permissionNeverNote,
            },
            style: CtText.meta.copyWith(
              color: c.ink2,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

/// Precise location (from the permission), history (off: there is none),
/// and deleting recent searches.
class _Data extends ConsumerWidget {
  const new();

  Future<void> _deleteRecents(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.deleteRecentsTitle,
      body: l10n.deleteRecentsBody,
      confirm: l10n.delete,
      cancel: l10n.cancel,
      icon: Builder(
        builder: (context) => CtIconView(
          CtIcon.close,
          size: 28,
          color: IconTheme.of(context).color,
        ),
      ),
    );
    if (!ok) return;
    await ref.read(recentSearchRepositoryProvider).clear();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.recentsDeleted)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final granted =
        ref.watch(locationAccessControllerProvider).value?.granted ?? false;
    Widget row(Widget left, Widget right, {VoidCallback? onTap}) => InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: CtSize.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            spacing: 14,
            children: [
              Expanded(child: left),
              right,
            ],
          ),
        ),
      ),
    );
    return RowGroup([
      row(
        _TitleBody(l10n.preciseLocation, l10n.preciseLocationBody),
        // Read from the system; changed in Settings.
        CtToggle(
          value: granted,
          label: l10n.preciseLocation,
          onChanged: (_) => unawaited(
            ref.read(locationAccessControllerProvider.notifier).openSettings(),
          ),
        ),
      ),
      row(
        _TitleBody(l10n.locationHistory, l10n.locationHistoryBody),
        // ctrlGo keeps no history (PRD privacy): nothing to turn on.
        CtToggle(value: false, label: l10n.locationHistory, onChanged: null),
      ),
      Semantics(
        button: true,
        child: row(
          Text(
            l10n.deleteRecents,
            style: CtText.rowTitle.copyWith(fontSize: 15, color: c.negative),
          ),
          const SizedBox.shrink(),
          onTap: () => unawaited(_deleteRecents(context, ref)),
        ),
      ),
    ]);
  }
}

class _TitleBody extends StatelessWidget {
  const new(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: CtText.rowTitle.copyWith(fontSize: 15)),
      Text(body, style: CtText.meta.copyWith(color: context.ctColors.muted)),
    ],
  );
}

/// Canvas `.radio`: a ring, filled thick when selected.
class _Radio extends StatelessWidget {
  const new({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? c.ink : c.border,
          width: selected ? 7 : 2,
        ),
      ),
    );
  }
}

/// Canvas `.tg`: a 52 × 32 switch, ink when on.
class CtToggle extends StatelessWidget {
  const new({
    required this.value,
    required this.label,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final String label;

  /// Null: shown, but can't be changed.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    final enabled = onChanged != null;
    return Semantics(
      container: true,
      toggled: value,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? () => onChanged!(!value) : null,
      child: GestureDetector(
        onTap: enabled ? () => onChanged!(!value) : null,
        child: SizedBox(
          // A 44 px target round the 32 px track.
          width: 56,
          height: CtSize.target,
          child: Center(
            child: Opacity(
              opacity: enabled ? 1 : 0.5,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52,
                height: 32,
                padding: const EdgeInsets.all(3),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value ? c.ink : c.border,
                  borderRadius: BorderRadius.circular(CtRadius.pill),
                ),
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: value ? c.onInk : c.surface,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
