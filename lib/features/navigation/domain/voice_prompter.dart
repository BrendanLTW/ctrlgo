import 'package:ctrlgo/features/navigation/domain/guidance_engine.dart';
import 'package:ctrlgo/features/routes/domain/route_option.dart';

/// Speaks through the device, injected so tests can listen instead.
abstract interface class TextToSpeech {
  Future<void> speak(String text);

  /// Cuts off anything being said (mute, End).
  Future<void> stop();
}

enum PromptMoment {
  /// "In 200 metres, turn right onto …"
  approaching,

  /// "Turn right onto …", or arrival.
  now,
}

/// Something to say. `metres` is already rounded for speech.
typedef VoicePrompt = ({PromptMoment moment, RouteStep step, int metres});

/// Decides when guidance speaks (FR-15): at 500 m, at 200 m and at the
/// turn, each once per manoeuvre. Pure Dart: feed it guidance, it answers
/// what to say, if anything.
class VoicePrompter {
  /// Distances that trigger a heads-up, nearest last.
  static const thresholdsM = [500, 200];

  /// Close enough to say "turn now".
  static const nowM = 30.0;

  RouteStep? _step;
  final _spoken = <int>{};
  var _saidNow = false;
  var _saidArrived = false;

  VoicePrompt? update(GuidanceState g) {
    if (g.arrived) {
      if (_saidArrived) return null;
      _saidArrived = true;
      return (moment: PromptMoment.now, step: g.next, metres: 0);
    }
    if (g.next != _step) {
      // A new manoeuvre ahead: its prompts haven't been said yet.
      _step = g.next;
      _spoken.clear();
      _saidNow = false;
    }
    if (g.toNextM <= nowM) {
      if (_saidNow) return null;
      _saidNow = true;
      _spoken.addAll(thresholdsM);
      return (moment: PromptMoment.now, step: g.next, metres: 0);
    }
    // The nearest threshold you're inside, e.g. 200 when 180 m away.
    final inside = thresholdsM.where((t) => g.toNextM <= t).lastOrNull;
    if (inside == null || _spoken.contains(inside)) return null;
    // Saying 200 makes 500 moot, so a late start doesn't speak both.
    _spoken.addAll(thresholdsM.where((t) => t >= inside));
    return (
      moment: PromptMoment.approaching,
      step: g.next,
      metres: roundForSpeech(g.toNextM),
    );
  }
}

/// Distances as a driver hears them: to 50 m from 100 m up, else to 10 m.
/// Just past a turn into a short street that's "In 300 metres", not a
/// misleading "In 500 metres".
int roundForSpeech(double metres) =>
    metres >= 100 ? (metres / 50).round() * 50 : (metres / 10).round() * 10;
