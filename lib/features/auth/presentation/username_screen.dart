import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_button.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/auth/domain/username.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const usernamePath = '/username';

/// Choose the name friends add you by (FR-06). Checks the rules as you
/// type, then whether it's free; the claim itself is a transaction, so a
/// name taken in the meantime is caught and said.
class UsernameScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<UsernameScreen> createState() => _UsernameScreenState();
}

enum _Check { idle, checking, free, problem }

class _UsernameScreenState extends ConsumerState<UsernameScreen> {
  final _name = TextEditingController();
  Timer? _debounce;
  _Check _check = _Check.idle;
  UsernameProblem? _problem;
  var _saving = false;

  /// Bumped per keystroke, so a slow availability answer for an old name
  /// can't overwrite the current one.
  var _asked = 0;

  String get _username => normalizeUsername(_name.text);

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    final name = _username;
    final problem = name.isEmpty ? null : checkUsername(name);
    setState(() {
      _problem = problem;
      _check = name.isEmpty
          ? _Check.idle
          : (problem == null ? _Check.checking : _Check.problem);
    });
    if (name.isEmpty || problem != null) return;
    final ask = ++_asked;
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final free = await ref.read(profileRepositoryProvider).isFree(name);
      if (!mounted || ask != _asked) return;
      setState(() {
        _check = free ? _Check.free : _Check.problem;
        _problem = free ? null : UsernameProblem.taken;
      });
    });
  }

  Future<void> _claim() async {
    // From the repository: accountProvider is paused while only the Profile
    // tab underneath watches it, so it can still say signed out.
    final account = await ref.read(authRepositoryProvider).watch().first;
    if (account == null) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(profileRepositoryProvider)
          .claim(
            uid: account.uid,
            displayName: account.displayName.isEmpty
                ? _username
                : account.displayName,
            username: _username,
          );
      if (mounted) context.pop();
    } on UsernameTaken {
      if (mounted) {
        setState(() {
          _check = _Check.problem;
          _problem = UsernameProblem.taken;
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final (help, colour) = switch ((_check, _problem)) {
      (_Check.idle, _) => (l10n.usernameRules, c.muted),
      (_Check.checking, _) => (l10n.usernameChecking, c.muted),
      (_Check.free, _) => (l10n.usernameAvailable(_username), c.positive),
      (_, UsernameProblem.tooShort) => (l10n.usernameTooShort, c.negative),
      (_, UsernameProblem.tooLong) => (l10n.usernameTooLong, c.negative),
      (_, UsernameProblem.badCharacters) => (
        l10n.usernameBadCharacters,
        c.negative,
      ),
      (_, _) => (l10n.usernameTaken, c.negative),
    };

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(CtSpacing.screenX),
          children: [
            Text(l10n.chooseUsername, style: CtText.pageTitle),
            const SizedBox(height: 6),
            Text(
              l10n.usernameBody,
              style: CtText.body.copyWith(color: c.muted),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _name,
              autofocus: true,
              autocorrect: false,
              onChanged: _onChanged,
              style: CtText.body.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                prefixText: '@',
                filled: true,
                fillColor: c.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(CtRadius.r18),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(CtRadius.r18),
                  borderSide: BorderSide(color: c.ink, width: 2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Semantics(
                liveRegion: true,
                child: Text(help, style: CtText.meta.copyWith(color: colour)),
              ),
            ),
            const SizedBox(height: 24),
            CtButton(
              label: l10n.continueLabel,
              onPressed: _check == _Check.free && !_saving ? _claim : null,
            ),
          ],
        ),
      ),
    );
  }
}
