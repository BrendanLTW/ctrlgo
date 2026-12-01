import 'dart:async';
import 'dart:ui';

import 'package:ctrlgo/app/dependencies.dart';
import 'package:ctrlgo/features/navigation/data/flutter_tts_speaker.dart';
import 'package:ctrlgo/features/navigation/domain/voice_prompter.dart';
import 'package:ctrlgo/features/navigation/presentation/guidance_widgets.dart';
import 'package:ctrlgo/features/navigation/presentation/navigation_session.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';
import 'package:ctrlgo/l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'voice_guidance.g.dart';

@Riverpod(keepAlive: true)
TextToSpeech textToSpeech(Ref ref) => FlutterTtsSpeaker();

/// Whether voice guidance is muted. Saved, so it stays muted next drive
/// (US-3: "muted from the map with one tap").
@Riverpod(keepAlive: true)
class VoiceMuted extends _$VoiceMuted {
  static const key = 'voice.muted';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(key) ?? false;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPreferencesProvider).setBool(key, state);
    if (state) await ref.read(textToSpeechProvider).stop();
  }
}

/// Speaks guidance for the active drive. Watch it while navigating; it
/// listens to the session and says each prompt unless muted. The state is
/// the last thing said, which is handy for tests and debugging.
@Riverpod(keepAlive: true)
class VoiceGuidance extends _$VoiceGuidance {
  var _prompter = VoicePrompter();
  RouteOption? _route;

  // shortcut: English only until the app has a locale setting (FR-29).
  final AppLocalizations _l10n = lookupAppLocalizations(const Locale('en'));

  @override
  String? build() {
    ref.listen(navigationSessionProvider, (_, session) {
      if (session == null) {
        _route = null;
        unawaited(ref.read(textToSpeechProvider).stop());
        return;
      }
      if (session.route != _route) {
        // A new drive or a reroute starts its prompts afresh.
        final rerouted = _route != null;
        _route = session.route;
        _prompter = VoicePrompter();
        if (session.notice case final n?
            when rerouted && !ref.read(voiceMutedProvider)) {
          _say(newRouteSpoken(n.change, _l10n));
        }
      }
      final g = session.guidance;
      if (g == null) return;
      final prompt = _prompter.update(g);
      if (prompt == null || ref.read(voiceMutedProvider)) return;
      _say(spokenPrompt(prompt, _l10n, destination: session.destination));
    });
    return null;
  }

  void _say(String text) {
    state = text;
    unawaited(ref.read(textToSpeechProvider).speak(text));
  }
}

/// What a prompt sounds like (DESIGN §8): "In 300 metres, turn left onto
/// Jalan Travers." No abbreviations: "metres", not "m".
String spokenPrompt(
  VoicePrompt p,
  AppLocalizations l10n, {
  required String destination,
}) {
  final instruction = instructionFor(p.step, l10n, destination: destination);
  return switch (p.moment) {
    PromptMoment.now when p.step.maneuver == Maneuver.arrive =>
      l10n.voiceArrived(destination),
    PromptMoment.now => instruction,
    PromptMoment.approaching => l10n.voiceIn(
      l10n.voiceMetres(p.metres),
      // Mid-sentence: "In 200 metres, turn right …".
      instruction.isEmpty
          ? instruction
          : instruction[0].toLowerCase() + instruction.substring(1),
    ),
  };
}

/// US-3: a reroute is announced, with how it changes the arrival.
String newRouteSpoken(Duration change, AppLocalizations l10n) {
  final minutes = (change.inSeconds / 60).round();
  if (minutes > 0) return l10n.voiceNewRouteLonger(minutes);
  if (minutes < 0) return l10n.voiceNewRouteShorter(-minutes);
  return l10n.voiceNewRouteSame;
}
