import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/core/widgets/ct_toast.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/sharing/domain/share.dart';
import 'package:ctrlgo/features/sharing/presentation/share_sheet.dart';
import 'package:ctrlgo/features/sharing/presentation/sharing_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sharing_feedback.g.dart';

/// The share just stopped, while its "Sharing stopped" toast offers Undo
/// (DESIGN §5: undo over confirm). Every Stop goes through here.
@Riverpod(keepAlive: true)
class ShareStop extends _$ShareStop {
  Timer? _timer;

  @override
  Share? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  Future<void> stop(Share share) async {
    await ref.read(shareRepositoryProvider).stop(share.ownerId);
    _timer?.cancel();
    state = share;
    _timer = Timer(CtToast.duration, () => state = null);
  }

  /// Shares again with the same people, mode and end, unless that end has
  /// passed in the meantime.
  Future<void> undo() async {
    final stopped = state;
    _timer?.cancel();
    state = null;
    final now = ref.read(clockProvider).now();
    if (stopped == null || !stopped.isActiveAt(now)) return;
    await ref
        .read(shareRepositoryProvider)
        .start(stopped.copyWith(startsAt: now));
  }
}

/// A trip share (FR-17) follows the drive: its ETA is kept current, and
/// it stops itself on arrival. The state is the share that ended that way,
/// for the Arrived screen to say so. Kept alive by a listen in the app.
@Riverpod(keepAlive: true)
class TripShare extends _$TripShare {
  Share? _share;
  DateTime? _sentEta;

  @override
  Share? build() {
    // Listening (not reading) keeps the share's providers running here.
    ref
      ..listen(activeShareProvider, (_, s) => _share = s, fireImmediately: true)
      ..listen(navigationSessionProvider, (before, session) {
        unawaited(_follow(before, session));
      });
    return null;
  }

  Future<void> _follow(NavSession? before, NavSession? session) async {
    final share = _share;
    if (share == null || !share.endsOnArrival || session == null) return;
    final repo = ref.read(shareRepositoryProvider);
    if (session.arrivedAt != null && before?.arrivedAt == null) {
      _share = null;
      await repo.stop(share.ownerId);
      state = share;
      return;
    }
    // A minute's change is worth telling; every fix's jitter isn't.
    final eta = session.guidance?.eta;
    final sent = _sentEta ?? share.eta;
    if (eta == null) return;
    if (sent == null ||
        eta.difference(sent).abs() >= const Duration(minutes: 1)) {
      _sentEta = eta;
      await repo.updateEta(share.ownerId, eta);
    }
  }

  /// The Arrived screen has been seen.
  void clear() => state = null;
}

/// The "Sharing stopped" toast, over whichever screen you stopped from.
/// Sits in the app's builder, above every route.
class SharingStoppedToast extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(shareStopProvider) == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Positioned(
      left: CtSpacing.screenX,
      right: CtSpacing.screenX,
      bottom: CtSize.toastBottom,
      child: Material(
        type: MaterialType.transparency,
        child: CtToast(
          message: l10n.sharingStopped,
          actionLabel: l10n.undo,
          onAction: () =>
              unawaited(ref.read(shareStopProvider.notifier).undo()),
        ),
      ),
    );
  }
}

/// Canvas `.shr`: while you share, who sees you until when, with Stop
/// (Friends and the live map); otherwise that only you can see you, with
/// Share. [compact] is the one-line version over navigation, sized for
/// use while driving.
class SharingBanner extends ConsumerWidget {
  const new({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final share = ref.watch(activeShareProvider);
    if (share == null && compact) return const SizedBox.shrink();

    final stop = share == null
        ? null
        : () => unawaited(ref.read(shareStopProvider.notifier).stop(share));
    final live = share?.mode == ShareMode.live;

    if (compact) {
      // Its own spacing, so it takes no room at all while hidden.
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          CtSpacing.screenX,
          0,
          CtSpacing.screenX,
          CtSpacing.cardGap,
        ),
        child: _Strip(
          children: [
            const _Pulse(),
            Expanded(
              child: Text(
                live ? l10n.sharingLiveShort : l10n.sharingEtaShort,
                style: CtText.rowTitle.copyWith(fontSize: 15),
              ),
            ),
            _Pill(
              label: l10n.stop,
              semanticLabel: l10n.stopSharing,
              onPressed: stop!,
              height: CtSize.drivingTarget,
            ),
          ],
        ),
      );
    }

    if (share == null) {
      return _Strip(
        background: c.fill,
        children: [
          _Icon(CtIcon.locationOff, color: c.muted),
          Expanded(child: _Lines(l10n.notSharingTitle, l10n.notSharingBody)),
          _Pill(
            label: l10n.share,
            onPressed: () => unawaited(showShareSheet(context)),
          ),
        ],
      );
    }

    final names = {
      for (final f in ref.watch(friendsProvider).value ?? const <Friend>[])
        f.profile.uid: f.profile.displayName,
    };
    final who = [for (final id in share.audienceIds) ?names[id]].join(', ');
    final n = share.audienceIds.length;
    return _Strip(
      children: [
        _Icon(CtIcon.go, color: context.goColors.go),
        Expanded(
          child: _Lines(
            live ? l10n.sharingLiveWith(n) : l10n.sharingEtaWith(n),
            l10n.namesUntil(
              who,
              DateFormat.jm(l10n.localeName).format(share.expiresAt.toLocal()),
            ),
            pulse: true,
          ),
        ),
        _Pill(
          label: l10n.stop,
          semanticLabel: l10n.stopSharing,
          onPressed: stop!,
        ),
      ],
    );
  }
}

class _Strip extends StatelessWidget {
  const new({required this.children, this.background});

  final List<Widget> children;
  final Color? background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: background ?? context.goColors.goSoft,
      borderRadius: BorderRadius.circular(CtRadius.r24),
    ),
    child: Row(spacing: 12, children: children),
  );
}

class _Icon extends StatelessWidget {
  const new(this.icon, {required this.color});

  final CtIcon icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: CtSize.tileMd,
    height: CtSize.tileMd,
    decoration: BoxDecoration(
      color: context.ctColors.surface,
      borderRadius: BorderRadius.circular(CtRadius.r13),
    ),
    child: CtIconView(icon, size: 19, color: color),
  );
}

class _Lines extends StatelessWidget {
  const new(this.title, this.body, {this.pulse = false});

  final String title;
  final String body;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 8,
          children: [
            if (pulse) const _Pulse(),
            Flexible(
              child: Text(title, style: CtText.rowTitle.copyWith(fontSize: 15)),
            ),
          ],
        ),
        Text(
          body,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: CtText.meta.copyWith(color: c.ink2),
        ),
      ],
    );
  }
}

/// Canvas `.pulse`: a green dot with a soft halo.
class _Pulse extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final green = context.tones.green.chart;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: green,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: green.withValues(alpha: .2), spreadRadius: 4),
        ],
      ),
    );
  }
}

/// Canvas `.pill.sm`.
class _Pill extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.height = CtSize.target,
  });

  final String label;
  final VoidCallback onPressed;
  final String? semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Semantics(
      // Its own node: otherwise the whole banner reads as one button.
      container: true,
      label: semanticLabel,
      button: true,
      excludeSemantics: semanticLabel != null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.onInk,
          minimumSize: Size(0, height),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: const StadiumBorder(),
          textStyle: CtText.meta.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(label),
      ),
    );
  }
}
