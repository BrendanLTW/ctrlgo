import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/auth/presentation/account_providers.dart';
import 'package:ctrlgo/features/auth/presentation/sign_in_screen.dart';
import 'package:ctrlgo/features/auth/presentation/username_screen.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/settings/presentation/privacy_screen.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Profile tab (`Profile` artboard): the account card (sign in, finish
/// setting up, or who you are with Sign out) and Privacy & location. More
/// settings rows arrive with the features they control.
class ProfileScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final account = ref.watch(accountProvider).value;
    final profile = ref.watch(profileProvider).value;

    final card = switch ((account, profile)) {
      (null, _) => _AccountCard(
        initial: null,
        title: l10n.signIn,
        subtitle: l10n.signInCardBody,
        onTap: () => context.push(signInPath),
      ),
      (final a?, null) => _AccountCard(
        initial: _initial(a.displayName),
        title: l10n.finishAccount,
        subtitle: l10n.finishAccountBody,
        onTap: () => context.push(usernamePath),
      ),
      (_, final p?) => _AccountCard(
        initial: _initial(p.displayName),
        title: p.displayName,
        subtitle: l10n.atUsername(p.username),
      ),
    };

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 180),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(l10n.tabProfile, style: CtText.pageTitle),
            ),
            card,
            const SizedBox(height: 16),
            RowGroup([
              InkWell(
                onTap: () => context.push(privacyPath),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: CtSize.row),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 14, 10),
                    child: Row(
                      spacing: 14,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.privacyTitle,
                                style: CtText.rowTitle.copyWith(fontSize: 15),
                              ),
                              Text(
                                l10n.privacyRowBody,
                                style: CtText.meta.copyWith(color: c.muted),
                              ),
                            ],
                          ),
                        ),
                        CtIconView(
                          CtIcon.chevronRight,
                          size: 20,
                          color: c.muted,
                          stroke: CtIconStroke.chevron,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
            if (account != null)
              TextButton(
                onPressed: () =>
                    unawaited(ref.read(authRepositoryProvider).signOut()),
                style: TextButton.styleFrom(
                  foregroundColor: c.negative,
                  minimumSize: const Size.fromHeight(CtSize.textButton),
                  textStyle: CtText.rowTitle,
                ),
                child: Text(l10n.signOut),
              ),
          ],
        ),
      ),
    );
  }

  static String _initial(String name) =>
      name.isEmpty ? '?' : name.characters.first.toUpperCase();
}

/// Canvas Profile card: avatar, name and handle.
class _AccountCard extends StatelessWidget {
  const new({
    required this.initial,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  /// Null when signed out: the avatar shows a person outline instead.
  final String? initial;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(CtRadius.r28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: initial == null ? c.fill : c.ink,
                    shape: BoxShape.circle,
                  ),
                  child: initial == null
                      ? CtIconView(CtIcon.profile, size: 26, color: c.ink)
                      : Text(
                          initial!,
                          style: CtText.heroValue.copyWith(color: c.onInk),
                        ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: CtText.rowTitle.copyWith(fontSize: 18),
                      ),
                      Text(
                        subtitle,
                        style: CtText.meta.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  CtIconView(
                    CtIcon.chevronRight,
                    size: 20,
                    color: c.ink,
                    stroke: CtIconStroke.chevron,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
