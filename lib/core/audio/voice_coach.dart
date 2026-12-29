import 'package:flutter_tts/flutter_tts.dart';
import '../l10n/strings.dart';

class VoiceCoach {
  final _tts = FlutterTts();
  static const _voices = {
    'en': 'en-US', 'tr': 'tr-TR', 'es': 'es-ES', 'de': 'de-DE', 'fr': 'fr-FR',
    'pt': 'pt-BR', 'ru': 'ru-RU', 'ar': 'ar-SA', 'hi': 'hi-IN', 'zh': 'zh-CN',
    'ja': 'ja-JP', 'ko': 'ko-KR', 'it': 'it-IT',
  };

  /// Keys: water, slow, km (with n), stretch.
  Future<void> say(String lang, String key, {Object? n}) async {
    await _tts.stop();
    await _tts.setLanguage(_voices[lang] ?? 'en-US');
    await _tts.speak(tr(lang, key, n: n));
  }
}
