import 'package:ctrlgo/features/navigation/domain/voice_prompter.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// On-device speech (PRD §9: flutter_tts). Not unit tested: it's a thin
/// pass-through; guidance logic is tested against a fake.
class FlutterTtsSpeaker implements TextToSpeech {
  new([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  var _ready = false;

  @override
  Future<void> speak(String text) async {
    if (!_ready) {
      // British English reads Malaysian road names closest of the
      // built-in voices; Bahasa Melayu voices arrive with FR-29.
      await _tts.setLanguage('en-GB');
      _ready = true;
    }
    // Drop a prompt still being read: the newer one is more accurate.
    await _tts.stop();
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}
