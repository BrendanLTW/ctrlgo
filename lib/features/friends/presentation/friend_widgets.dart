import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/ct_tones.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:flutter/material.dart';

/// Each friend keeps one tone (DESIGN §2.3), picked from their uid so it's
/// the same on every screen and device.
ToneSet friendTone(BuildContext context, String uid) =>
    friendToneOf(context.tones, uid);

/// [friendTone] from a given palette (painting map pins has no context).
ToneSet friendToneOf(CtTones t, String uid) {
  final tones = [t.orange, t.yellow, t.green, t.blue, t.purple, t.pink];
  // A stable hash: String.hashCode may differ between runs.
  final h = uid.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);
  return tones[h % tones.length];
}

/// Canvas `.fav`: a friend's initial on their tone.
class FriendAvatar extends StatelessWidget {
  const new(this.profile, {this.size = 40, this.live, super.key});

  final Profile profile;
  final double size;

  /// Null: not sharing. True: a green dot. False: stale, so faded with a
  /// grey dot (the row also says how old; colour is never the only sign).
  final bool? live;

  @override
  Widget build(BuildContext context) {
    final tone = friendTone(context, profile.uid);
    final name = profile.displayName.isEmpty
        ? profile.username
        : profile.displayName;
    final c = context.ctColors;
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tone.tile, shape: BoxShape.circle),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: CtText.rowTitle.copyWith(
          color: tone.fg,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return ExcludeSemantics(
      child: live == null
          ? avatar
          : Stack(
              clipBehavior: Clip.none,
              children: [
                Opacity(opacity: live! ? 1 : 0.45, child: avatar),
                // Canvas `.fav .live`: 14 px dot in a surface ring.
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    key: ValueKey(live! ? 'live-dot' : 'stale-dot'),
                    width: size * 0.35,
                    height: size * 0.35,
                    decoration: BoxDecoration(
                      color: live! ? context.tones.green.chart : c.border,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.surface, width: 2.5),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Canvas `.sec .lbl`: an uppercase section label.
class SectionLabel extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: CtText.label.copyWith(color: context.ctColors.muted),
      ),
    ),
  );
}

/// Canvas `.group`: rows on one rounded surface, divided by lines.
class RowGroup extends StatelessWidget {
  const new(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CtRadius.r28),
        child: Material(
          color: c.surface,
          child: Column(
            children: [
              for (final (i, w) in children.indexed) ...[
                if (i > 0) Divider(height: 1, color: c.fill),
                w,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Canvas `.gi` with a friend: avatar, name, a line under it, and
/// whatever goes on the right.
class PersonRow extends StatelessWidget {
  const new({
    required this.profile,
    required this.subtitle,
    this.trailing = const [],
    this.onTap,
    this.live,
    super.key,
  });

  final Profile profile;
  final String subtitle;

  /// Passed to [FriendAvatar.live].
  final bool? live;
  final List<Widget> trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: CtSize.row),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
          child: Row(
            spacing: 12,
            children: [
              FriendAvatar(profile, live: live),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CtText.rowTitle.copyWith(color: c.ink),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CtText.meta.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              ...trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Canvas `.pill.sm` (ink) or `.pill.sm.soft` (grey).
class SmallPill extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.soft = false,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool soft;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      button: true,
      enabled: onPressed != null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: soft ? c.fill : c.ink,
          foregroundColor: soft ? c.ink : c.onInk,
          disabledBackgroundColor: c.fill,
          disabledForegroundColor: c.muted,
          minimumSize: const Size(0, CtSize.target),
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

/// Canvas `.dlg`: confirm a destructive action (DESIGN `ConfirmDialog`).
/// Resolves true when confirmed.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  required String cancel,
  required Widget icon,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      final c = context.ctColors;
      final red = context.tones.red;
      final button = FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CtRadius.r18),
        ),
        textStyle: CtText.button.copyWith(fontSize: 16),
      );
      return Dialog(
        backgroundColor: c.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CtRadius.r28),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: red.tile,
                  shape: BoxShape.circle,
                ),
                child: IconTheme(
                  data: IconThemeData(color: red.fg),
                  child: icon,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: CtText.heroValue.copyWith(
                  fontSize: 20,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: CtText.body.copyWith(color: c.muted, height: 1.5),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: button.copyWith(
                  backgroundColor: WidgetStatePropertyAll(c.negative),
                  foregroundColor: WidgetStatePropertyAll(c.onInk),
                ),
                child: Text(confirm),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.pop(context, false),
                style: button.copyWith(
                  backgroundColor: WidgetStatePropertyAll(c.fill),
                  foregroundColor: WidgetStatePropertyAll(c.ink),
                ),
                child: Text(cancel),
              ),
            ],
          ),
        ),
      );
    },
  );
  return ok ?? false;
}
