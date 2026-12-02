// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notify_me.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Friends you asked to hear about when they arrive (PRD US-11 "Notify
/// me"), kept on the device.
// shortcut: the choice is saved but nothing alerts yet; the arrival alert
// needs shares with a destination (3.9) and push (FCM, a real project).

@ProviderFor(NotifyMe)
final notifyMeProvider = NotifyMeProvider._();

/// Friends you asked to hear about when they arrive (PRD US-11 "Notify
/// me"), kept on the device.
// shortcut: the choice is saved but nothing alerts yet; the arrival alert
// needs shares with a destination (3.9) and push (FCM, a real project).
final class NotifyMeProvider extends $NotifierProvider<NotifyMe, Set<String>> {
  /// Friends you asked to hear about when they arrive (PRD US-11 "Notify
  /// me"), kept on the device.
  // shortcut: the choice is saved but nothing alerts yet; the arrival alert
  // needs shares with a destination (3.9) and push (FCM, a real project).
  NotifyMeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notifyMeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notifyMeHash();

  @$internal
  @override
  NotifyMe create() => NotifyMe();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$notifyMeHash() => r'7fb241ffb92b883957eed4410322ad5b308c36f5';

/// Friends you asked to hear about when they arrive (PRD US-11 "Notify
/// me"), kept on the device.
// shortcut: the choice is saved but nothing alerts yet; the arrival alert
// needs shares with a destination (3.9) and push (FCM, a real project).

abstract class _$NotifyMe extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
