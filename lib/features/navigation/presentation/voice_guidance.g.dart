// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_guidance.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(textToSpeech)
final textToSpeechProvider = TextToSpeechProvider._();

final class TextToSpeechProvider
    extends $FunctionalProvider<TextToSpeech, TextToSpeech, TextToSpeech>
    with $Provider<TextToSpeech> {
  TextToSpeechProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'textToSpeechProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$textToSpeechHash();

  @$internal
  @override
  $ProviderElement<TextToSpeech> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TextToSpeech create(Ref ref) {
    return textToSpeech(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TextToSpeech value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TextToSpeech>(value),
    );
  }
}

String _$textToSpeechHash() => r'88024ccd58d3cb9215257818c78af9a2b5ce9879';

/// Whether voice guidance is muted. Saved, so it stays muted next drive
/// (US-3: "muted from the map with one tap").

@ProviderFor(VoiceMuted)
final voiceMutedProvider = VoiceMutedProvider._();

/// Whether voice guidance is muted. Saved, so it stays muted next drive
/// (US-3: "muted from the map with one tap").
final class VoiceMutedProvider extends $NotifierProvider<VoiceMuted, bool> {
  /// Whether voice guidance is muted. Saved, so it stays muted next drive
  /// (US-3: "muted from the map with one tap").
  VoiceMutedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceMutedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceMutedHash();

  @$internal
  @override
  VoiceMuted create() => VoiceMuted();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$voiceMutedHash() => r'68eaa1976c12cba913a5a80d454ce3476fafe51f';

/// Whether voice guidance is muted. Saved, so it stays muted next drive
/// (US-3: "muted from the map with one tap").

abstract class _$VoiceMuted extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Speaks guidance for the active drive. Watch it while navigating; it
/// listens to the session and says each prompt unless muted. The state is
/// the last thing said, which is handy for tests and debugging.

@ProviderFor(VoiceGuidance)
final voiceGuidanceProvider = VoiceGuidanceProvider._();

/// Speaks guidance for the active drive. Watch it while navigating; it
/// listens to the session and says each prompt unless muted. The state is
/// the last thing said, which is handy for tests and debugging.
final class VoiceGuidanceProvider
    extends $NotifierProvider<VoiceGuidance, String?> {
  /// Speaks guidance for the active drive. Watch it while navigating; it
  /// listens to the session and says each prompt unless muted. The state is
  /// the last thing said, which is handy for tests and debugging.
  VoiceGuidanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceGuidanceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceGuidanceHash();

  @$internal
  @override
  VoiceGuidance create() => VoiceGuidance();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$voiceGuidanceHash() => r'f8957cb43b6dba16cbc8df674ba599ddb826f875';

/// Speaks guidance for the active drive. Watch it while navigating; it
/// listens to the session and says each prompt unless muted. The state is
/// the last thing said, which is handy for tests and debugging.

abstract class _$VoiceGuidance extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
