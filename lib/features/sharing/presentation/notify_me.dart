import 'package:ctrlgo/app/dependencies.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notify_me.g.dart';

/// Friends you asked to hear about when they arrive (PRD US-11 "Notify
/// me"), kept on the device.
// shortcut: the choice is saved but nothing alerts yet; the arrival alert
// needs shares with a destination (3.9) and push (FCM, a real project).
@Riverpod(keepAlive: true)
class NotifyMe extends _$NotifyMe {
  static const _key = 'notifyMe';

  @override
  Set<String> build() => {
    ...?ref.watch(sharedPreferencesProvider).getStringList(_key),
  };

  Future<void> toggle(String uid) async {
    final next = {...state};
    if (!next.remove(uid)) next.add(uid);
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(_key, next.toList());
  }
}
