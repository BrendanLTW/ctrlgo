import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const friendManagePath = '/friends/:uid';

String friendManageRoute(String uid) => '/friends/$uid';

/// `FriendManage` artboard, for now its header and Remove / Block (FR-07).
/// The sharing, arrival and emergency rows arrive with their tasks.
class FriendManageScreen extends ConsumerWidget {
  const new({required this.uid, super.key});

  final String uid;

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref, {
    required bool block,
    required String name,
  }) async {
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: block ? l10n.blockTitle(name) : l10n.removeTitle(name),
      body: block ? l10n.blockBody : l10n.removeBody,
      confirm: block ? l10n.block : l10n.remove,
      cancel: l10n.cancel,
      icon: Builder(
        builder: (context) => CtIconView(
          CtIcon.block,
          size: 28,
          color: IconTheme.of(context).color,
        ),
      ),
    );
    final me = ref.read(meProvider);
    if (!ok || me == null || !context.mounted) return;
    final repo = ref.read(friendsRepositoryProvider);
    await (block ? repo.block(me.uid, uid) : repo.remove(me.uid, uid));
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final friend = (ref.watch(friendsProvider).value ?? const [])
        .where((f) => f.profile.uid == uid)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.pop(),
          icon: CtIconView(CtIcon.back, size: 24, color: c.ink),
        ),
      ),
      body: friend == null
          ? const SizedBox.shrink()
          : ListView(
              children: [
                Center(child: FriendAvatar(friend.profile, size: 88)),
                const SizedBox(height: 12),
                Text(
                  friend.profile.displayName,
                  textAlign: TextAlign.center,
                  style: CtText.heroValue.copyWith(
                    fontSize: 22,
                    letterSpacing: 0,
                  ),
                ),
                Text(
                  friend.since == null
                      ? l10n.atUsername(friend.profile.username)
                      : l10n.friendsSince(
                          friend.profile.username,
                          friend.since!,
                        ),
                  textAlign: TextAlign.center,
                  style: CtText.body.copyWith(color: c.muted),
                ),
                const SizedBox(height: 24),
                RowGroup([
                  _DangerRow(
                    label: l10n.removeFriend,
                    onTap: () => unawaited(
                      _confirm(
                        context,
                        ref,
                        block: false,
                        name: friend.profile.displayName,
                      ),
                    ),
                  ),
                  _DangerRow(
                    label: l10n.blockName(friend.profile.displayName),
                    onTap: () => unawaited(
                      _confirm(
                        context,
                        ref,
                        block: true,
                        name: friend.profile.displayName,
                      ),
                    ),
                  ),
                ]),
              ],
            ),
    );
  }
}

/// A red text row (canvas `.gi` with `--neg`).
class _DangerRow extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: CtSize.row),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Semantics(
        button: true,
        child: Text(
          label,
          style: CtText.rowTitle.copyWith(
            fontSize: 15,
            color: context.ctColors.negative,
          ),
        ),
      ),
    ),
  );
}
