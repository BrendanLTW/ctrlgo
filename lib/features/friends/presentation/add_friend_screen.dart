import 'dart:async';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/core/theme/ct_colors.dart';
import 'package:ctrlgo/core/theme/ct_radius.dart';
import 'package:ctrlgo/core/theme/ct_spacing.dart';
import 'package:ctrlgo/core/theme/ct_text.dart';
import 'package:ctrlgo/core/widgets/ct_icon.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:ctrlgo/features/auth/domain/username.dart';
import 'package:ctrlgo/features/friends/domain/friends.dart';
import 'package:ctrlgo/features/friends/presentation/friend_widgets.dart';
import 'package:ctrlgo/features/friends/presentation/friends_providers.dart';
import 'package:ctrlgo/features/friends/presentation/friends_screen.dart';
import 'package:ctrlgo/features/friends/presentation/scan_screen.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

const addFriendPath = '/friends/add';

/// Add friend for [username], e.g. from an invite link.
String addFriendRoute([String? username]) => Uri(
  path: addFriendPath,
  queryParameters: username == null ? null : {'u': username},
).toString();

/// `AddFriend` artboard: find someone by username, show your code, scan
/// theirs, or send an invite link. (The canvas's contacts list is dropped:
/// PRD US-9, 2026-12-01.)
class AddFriendScreen extends ConsumerStatefulWidget {
  const new({this.username, super.key});

  /// Look this person up straight away (invite link or scan).
  final String? username;

  @override
  ConsumerState<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends ConsumerState<AddFriendScreen> {
  late final _query = TextEditingController(text: widget.username);
  Timer? _debounce;

  /// The lookup for the current text: who, and how you're related.
  ({String name, Profile? who, Relation relation})? _found;

  /// Bumped per lookup, so a slow answer for old text is dropped.
  var _asked = 0;

  @override
  void initState() {
    super.initState();
    if (widget.username != null) unawaited(_lookUp());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _lookUp);
  }

  Future<void> _lookUp() async {
    final name = normalizeUsername(_query.text).replaceFirst('@', '');
    final ask = ++_asked;
    if (checkUsername(name) != null) {
      setState(() => _found = null);
      return;
    }
    final me = ref.read(meProvider);
    final repo = ref.read(friendsRepositoryProvider);
    final who = await repo.findByUsername(name);
    final relation = who == null || me == null || who.uid == me.uid
        ? Relation.none
        : await repo.relation(me.uid, who.uid);
    if (!mounted || ask != _asked) return;
    setState(() => _found = (name: name, who: who, relation: relation));
  }

  Future<void> _act(Future<void> Function() action) async {
    try {
      await action();
      await _lookUp();
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.somethingWentWrong)));
    }
  }

  Future<void> _scan() async {
    final name = await context.push<String>(scanPath);
    if (name == null || !mounted) return;
    _query.text = name;
    await _lookUp();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    final me = ref.watch(meProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(l10n.addFriend, style: CtText.header),
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.pop(),
          icon: CtIconView(CtIcon.back, size: 24, color: c.ink),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 6, bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
            child: TextField(
              controller: _query,
              onChanged: _onChanged,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => unawaited(_lookUp()),
              style: CtText.body.copyWith(fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: l10n.findByUsername,
                semanticCounterText: l10n.findByUsernameLabel,
                filled: true,
                fillColor: c.surface,
                constraints: const BoxConstraints(
                  minHeight: CtSize.searchField,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 18, right: 12),
                  child: CtIconView(CtIcon.search, size: 22, color: c.muted),
                ),
                prefixIconConstraints: const BoxConstraints(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(CtRadius.pill),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (_found case final f?) ...[
            const SizedBox(height: 12),
            if (f.who case final who?)
              RowGroup([
                PersonRow(
                  profile: who,
                  subtitle: l10n.atUsername(who.username),
                  trailing: [
                    _RelationButton(
                      relation: who.uid == me?.uid ? null : f.relation,
                      onAdd: () => _act(
                        () => ref
                            .read(friendsRepositoryProvider)
                            .request(me!.uid, who.uid),
                      ),
                      onAccept: () => _act(
                        () => ref
                            .read(friendsRepositoryProvider)
                            .accept(me!.uid, who.uid),
                      ),
                    ),
                  ],
                ),
              ])
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  l10n.noUserFound,
                  style: CtText.body.copyWith(color: c.muted),
                ),
              ),
          ],
          if (me != null) ...[
            const SizedBox(height: 14),
            _MyCode(me.username),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CtSpacing.screenX,
                10,
                CtSpacing.screenX,
                0,
              ),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: _SoftWideButton(
                      icon: CtIcon.scan,
                      label: l10n.scanCode,
                      onPressed: () => unawaited(_scan()),
                    ),
                  ),
                  Expanded(
                    child: _SoftWideButton(
                      icon: CtIcon.share,
                      label: l10n.inviteLink,
                      onPressed: () =>
                          unawaited(shareInvite(context, me.username)),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Text(
              l10n.addFriendHelp,
              style: CtText.meta.copyWith(color: c.muted, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// The button for what you can do next with someone you found.
class _RelationButton extends StatelessWidget {
  const new({
    required this.relation,
    required this.onAdd,
    required this.onAccept,
  });

  /// Null when it's you.
  final Relation? relation;
  final VoidCallback onAdd;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (relation) {
      null => SmallPill(label: l10n.you, onPressed: null, soft: true),
      Relation.none => SmallPill(label: l10n.add, onPressed: onAdd),
      Relation.theyAsked => SmallPill(label: l10n.accept, onPressed: onAccept),
      Relation.friends => SmallPill(
        label: l10n.alreadyFriends,
        onPressed: null,
        soft: true,
      ),
      // Declined looks the same as waiting: they aren't told either way.
      Relation.requested || Relation.declined => SmallPill(
        label: l10n.requested,
        onPressed: null,
        soft: true,
      ),
    };
  }
}

/// Canvas card "Your ctrlGo ID": tap to show the code full size.
class _MyCode extends StatelessWidget {
  const new(this.username);

  final String username;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.ctColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: CtSpacing.screenX),
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(CtRadius.r28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(
            showDialog<void>(
              context: context,
              builder: (_) => _CodeDialog(username),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              spacing: 16,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: friendTone(context, username).tile,
                    borderRadius: BorderRadius.circular(CtRadius.r22),
                  ),
                  child: CtIconView(
                    CtIcon.qr,
                    size: 30,
                    color: friendTone(context, username).fg,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.yourCtrlGoId.toUpperCase(),
                        style: CtText.label.copyWith(
                          color: c.muted,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        l10n.atUsername(username),
                        style: CtText.rowTitle.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.letFriendScan,
                        style: CtText.meta.copyWith(color: c.muted),
                      ),
                    ],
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

/// Your invite link as a QR code, big enough to scan.
class _CodeDialog extends StatelessWidget {
  const new(this.username);

  final String username;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CtRadius.r28),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Semantics(
              label: context.l10n.showMyCode,
              image: true,
              child: QrImageView(
                data: inviteLink(username).toString(),
                size: 220,
                // Ink on a white field in both themes: scanners need the
                // contrast.
                backgroundColor: const Color(0xFFFFFFFF),
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF0B1018),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(0xFF0B1018),
                ),
              ),
            ),
            Text(
              context.l10n.atUsername(username),
              style: CtText.rowTitle.copyWith(fontSize: 19),
            ),
          ],
        ),
      ),
    );
  }
}

/// Canvas `.pill.soft.grow`: icon and label on grey, full width.
class _SoftWideButton extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onPressed});

  final CtIcon icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ctColors;
    return FilledButton.icon(
      onPressed: onPressed,
      icon: CtIconView(icon, size: 18, color: c.ink),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: c.fill,
        foregroundColor: c.ink,
        minimumSize: const Size.fromHeight(CtSize.mapButton),
        shape: const StadiumBorder(),
        textStyle: CtText.meta.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
