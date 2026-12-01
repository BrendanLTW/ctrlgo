import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/theme/go_colors.dart';
import 'package:ctrlgo/core/widgets/ct_button.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/auth/presentation/username_screen.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const signInPath = '/sign-in';

/// Sign in with Google or Apple (FR-06). No artboard; built from the
/// state-sheet pattern. After signing in, a new account goes on to choose
/// a username; a returning one goes back.
class SignInScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _testName = TextEditingController(text: 'Aisyah');
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _testName.dispose();
    super.dispose();
  }

  Future<void> _signIn(Future<void> Function() how) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await how();
      // Ask the repositories, not the providers: right after sign-in the
      // providers can still hold the signed-out value.
      final account = await ref
          .read(authRepositoryProvider)
          .watch()
          .firstWhere((a) => a != null);
      final profile = await ref
          .read(profileRepositoryProvider)
          .watch(account!.uid)
          .first;
      if (!mounted) return;
      if (profile == null) {
        context.pushReplacement(usernamePath);
      } else {
        context.pop();
      }
    } on Object {
      if (mounted) setState(() => _error = context.l10n.signInFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final go = context.goColors;
    final auth = ref.watch(authRepositoryProvider);
    final enabled = auth.available && !_busy;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.pop(),
          icon: CtIconView(CtIcon.back, size: 24, color: c.ink),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            CtSpacing.screenX,
            24,
            CtSpacing.screenX,
            24,
          ),
          children: [
            Center(
              child: Container(
                width: CtSize.stateIcon,
                height: CtSize.stateIcon,
                decoration: BoxDecoration(
                  color: go.goSoft,
                  shape: BoxShape.circle,
                ),
                child: CtIconView(
                  CtIcon.friends,
                  size: CtSize.stateGlyph,
                  color: go.go,
                  stroke: CtIconStroke.state,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              l10n.signInTitle,
              textAlign: TextAlign.center,
              style: CtText.heroValue.copyWith(letterSpacing: 0),
            ),
            const SizedBox(height: 8),
            Text(
              auth.available ? l10n.signInBody : l10n.accountsUnavailable,
              textAlign: TextAlign.center,
              style: CtText.body.copyWith(color: c.muted, height: 1.5),
            ),
            const SizedBox(height: 28),
            CtButton(
              label: l10n.continueWithGoogle,
              onPressed: enabled ? () => _signIn(auth.signInWithGoogle) : null,
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: enabled ? () => _signIn(auth.signInWithApple) : null,
              style: FilledButton.styleFrom(
                backgroundColor: c.fill,
                foregroundColor: c.ink,
                minimumSize: const Size.fromHeight(CtSize.button),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(CtRadius.r22),
                ),
                textStyle: CtText.button,
              ),
              child: Text(l10n.continueWithApple),
            ),
            if (auth.canSignInForTesting) ...[
              const SizedBox(height: 24),
              TextField(
                controller: _testName,
                decoration: InputDecoration(labelText: l10n.testName),
              ),
              CtTextButton(
                label: l10n.testSignIn,
                onPressed: () => unawaited(
                  _signIn(() => auth.signInForTesting(_testName.text.trim())),
                ),
              ),
            ],
            if (_error case final e?) ...[
              const SizedBox(height: 16),
              Text(
                e,
                textAlign: TextAlign.center,
                style: CtText.meta.copyWith(color: c.negative),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
