import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Seans oynatıcısının sesli rehberi. Dil uygulamanın diline göre seçilir;
/// TTS motoru o dili desteklemiyorsa sessizce susar.
class EvenlyVoice {
  final FlutterTts _tts = FlutterTts();
  bool enabled;
  bool _ready = false;

  EvenlyVoice({this.enabled = true});

  static const _locales = {'tr': 'tr-TR', 'en': 'en-US', 'de': 'de-DE', 'es': 'es-ES'};

  Future<void> init(String languageCode) async {
    try {
      final loc = _locales[languageCode] ?? 'en-US';
      final ok = await _tts.isLanguageAvailable(loc);
      await _tts.setLanguage(ok == true ? loc : 'en-US');
      if (kDebugMode) {
        // Cihaz testi: telefonda bu dil için hangi sesler var (ses seçimi için).
        final engine = await _tts.getDefaultEngine;
        final voices = (await _tts.getVoices as List?) ?? const [];
        final mine = voices.where((v) => '${(v as Map)['locale']}'.toLowerCase().startsWith(loc.substring(0, 2).toLowerCase()));
        debugPrint('EvenlyVoice engine=$engine voices(${mine.length}): ${mine.toList()}');
      }
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _ready = true;
    } catch (e) {
      if (kDebugMode) debugPrint('EvenlyVoice init: $e');
    }
  }

  Future<void> say(String text, {bool interrupt = true}) async {
    if (!enabled || !_ready || text.isEmpty) return;
    try {
      if (interrupt) await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
