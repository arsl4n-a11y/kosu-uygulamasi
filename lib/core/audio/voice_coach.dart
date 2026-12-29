import 'package:flutter_tts/flutter_tts.dart';
import '../l10n/strings.dart';
import 'sound_synth.dart';

class VoiceCoach {
  final _tts = FlutterTts();
  final _chime = SoundSynth();
  static const _voices = {
    'en': 'en-US', 'tr': 'tr-TR', 'es': 'es-ES', 'de': 'de-DE', 'fr': 'fr-FR',
    'pt': 'pt-BR', 'ru': 'ru-RU', 'ja': 'ja-JP', 'ko': 'ko-KR', 'it': 'it-IT',
  };

  /// Returns false when the phone has no voice for the language.
  Future<bool> say(String lang, String key, {Object? n}) async {
    final locale = _voices[lang] ?? 'en-US';
    await _tts.stop();
    // Google's engine, when installed, usually sounds better than the default.
    final engines = await _tts.getEngines as List;
    if (engines.contains('com.google.android.tts')) {
      await _tts.setEngine('com.google.android.tts');
    }
    if (await _tts.isLanguageAvailable(locale) != true) return false;
    await _tts.setLanguage(locale);
    // Best offline voice for this locale.
    const rank = {'very high': 2, 'high': 1};
    final voices = (await _tts.getVoices as List)
        .cast<Map>()
        .where((v) => v['locale'] == locale && v['network_required'] != '1')
        .toList()
      ..sort((a, b) => (rank[b['quality']] ?? 0) - (rank[a['quality']] ?? 0));
    if (voices.isNotEmpty) {
      await _tts.setVoice({'name': '${voices.first['name']}', 'locale': locale});
    }
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.05);
    await _chime.chime();
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await _tts.speak(tr(lang, key, n: n));
    return true;
  }
}
