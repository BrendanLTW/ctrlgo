import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/features/auth/domain/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'account_providers.g.dart';

/// Who's signed in, or null.
@Riverpod(keepAlive: true)
Stream<Account?> account(Ref ref) => ref.watch(authRepositoryProvider).watch();

/// The signed-in user's profile; null when signed out or not yet set up
/// (no username chosen).
@Riverpod(keepAlive: true)
Stream<Profile?> profile(Ref ref) {
  final account = ref.watch(accountProvider).value;
  if (account == null) return Stream.value(null);
  return ref.watch(profileRepositoryProvider).watch(account.uid);
}
