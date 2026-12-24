import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Telefonda seçilebilecek bir TTS sesi.
@immutable
class VoiceOption {
  final String name;
  final String locale;

  /// İnternet gerektiren (sunucu) ses; yerel karşılığı yoksa listelenir.
  final bool online;
  const VoiceOption(this.name, this.locale, {this.online = false});

  Map<String, String> get asMap => {'name': name, 'locale': locale};

  @override
  bool operator ==(Object other) => other is VoiceOption && other.name == name && other.locale == locale;

  @override
  int get hashCode => Object.hash(name, locale);
}

/// Motorun döndürdüğü ham ses listesinden kullanıcıya gösterilecek sesleri çıkarır.
///
/// Cihaz testi (2026-12-06, Google TTS, tr-TR): 11 kayıt döndü ama yalnız 4 farklı
/// ses var (cfs, efu, mfm, tmc); çoğunun "-local" ve "-network" eşi var, ayrıca
/// eski API'nin "tr-TR-language" takma adı. Her ses bir kez listelenir; yerel eşi
/// varsa o seçilir (koç komutları gecikmesiz ve internetsiz çalışmalı).
List<VoiceOption> pickVoices(List<dynamic> raw, String locale) {
  final lang = locale.substring(0, 2).toLowerCase();
  final byId = <String, VoiceOption>{};
  for (final v in raw) {
    if (v is! Map) continue;
    final name = '${v['name'] ?? ''}';
    final loc = '${v['locale'] ?? ''}';
    if (name.isEmpty || !loc.toLowerCase().startsWith(lang)) continue;
    final features = '${v['features'] ?? ''}';
    if (features.contains('notInstalled') || features.contains('legacySetLanguageVoice')) continue;
    final online = '${v['network_required']}' == '1' || '${v['network_required']}' == 'true';
    final id = name.replaceAll(RegExp(r'-(local|network)$'), '');
    final prev = byId[id];
    if (prev == null || (prev.online && !online)) byId[id] = VoiceOption(name, loc, online: online);
  }
  final list = byId.values.toList()
    ..sort((a, b) {
      if (a.online != b.online) return a.online ? 1 : -1; // önce internetsiz olanlar
      return a.name.compareTo(b.name);
    });
  return list;
}

/// Kullanılacak ses: kullanıcının seçimi; seçim yoksa dilin önerilen sesi;
/// "telefonun varsayılanı" seçildiyse ya da ses telefonda yoksa null (motorun varsayılanı).
VoiceOption? resolveVoice(List<VoiceOption> options, String? saved, String languageCode) {
  if (saved == EvenlyVoice.defaultChoice) return null;
  if (saved != null && saved.isNotEmpty) {
    for (final o in options) {
      if (o.name == saved) return o;
    }
  }
  final id = EvenlyVoice.defaultVoiceIds[languageCode];
  if (id == null) return null;
  for (final o in options) {
    if (o.name.startsWith(id)) return o;
  }
  return null;
}

/// Seans oynatıcısının ve kamera koçunun sesli rehberi. Dil uygulamanın diline
/// göre seçilir; TTS motoru o dili desteklemiyorsa sessizce susar.
///
/// Ses seçimi: telefonda Google TTS varsa o motor kullanılır (Samsung vb. kendi
/// motorlarında çoğu zaman Türkçe yok); kullanıcı "Koç sesi" ayarından bir ses
/// seçtiyse o ses, seçmediyse motorun varsayılanı.
class EvenlyVoice {
  final FlutterTts _tts = FlutterTts();
  bool enabled;
  bool _ready = false;
  String _locale = 'en-US';

  EvenlyVoice({this.enabled = true});

  static const googleEngine = 'com.google.android.tts';
  static const _locales = {'tr': 'tr-TR', 'en': 'en-US', 'de': 'de-DE', 'es': 'es-ES'};
  static String prefKey(String languageCode) => 'ev_voice_$languageCode';

  /// Kullanıcı ses seçmemişse dil başına önerilen ses (telefonda varsa).
  /// tr: Google "efu" — ürün sahibi cihazda 5 sesi dinleyip seçti (2026-12-06;
  /// o telefonda listede "Ses 3": ama, cfs, efu, mfm, tmc).
  static const defaultVoiceIds = {'tr': 'tr-tr-x-efu'};

  /// Kayıtlı ad, telefonun varsayılanı için [defaultChoice] olabilir.
  static const defaultChoice = 'default';

  Future<void> init(String languageCode) async {
    try {
      if (!kIsWeb && Platform.isAndroid) await _preferGoogleEngine();
      final loc = _locales[languageCode] ?? 'en-US';
      final ok = await _tts.isLanguageAvailable(loc);
      _locale = ok == true ? loc : 'en-US';
      await _tts.setLanguage(_locale);
      final prefs = await SharedPreferences.getInstance();
      final chosen = resolveVoice(await voices(), prefs.getString(prefKey(languageCode)), languageCode);
      if (chosen != null) await _tts.setVoice(chosen.asMap);
      // Android'de sıradaki cümle, söylenmekte olanı kesmesin ([say] interrupt: false);
      // kesmek gerektiğinde önce susturulur.
      if (!kIsWeb && Platform.isAndroid) await _tts.setQueueMode(1);
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _ready = true;
    } catch (e) {
      if (kDebugMode) debugPrint('EvenlyVoice init: $e');
    }
  }

  Future<void> _preferGoogleEngine() async {
    try {
      final current = await _tts.getDefaultEngine;
      if (current == googleEngine) return;
      final engines = (await _tts.getEngines as List?) ?? const [];
      if (engines.map((e) => '$e').contains(googleEngine)) await _tts.setEngine(googleEngine);
    } catch (_) {}
  }

  /// Bu dil için seçilebilecek sesler (init'ten sonra).
  Future<List<VoiceOption>> voices() async {
    try {
      final raw = (await _tts.getVoices as List?) ?? const [];
      return pickVoices(raw, _locale);
    } catch (_) {
      return const [];
    }
  }

  /// Sesi hemen uygular (önizleme). null: motorun varsayılanı.
  Future<void> useVoice(VoiceOption? v) async {
    try {
      if (v == null) {
        await _tts.setLanguage(_locale);
      } else {
        await _tts.setVoice(v.asMap);
      }
    } catch (_) {}
  }

  static Future<void> saveChoice(String languageCode, VoiceOption? v) async {
    final prefs = await SharedPreferences.getInstance();
    if (v == null) {
      await prefs.setString(prefKey(languageCode), defaultChoice);
    } else {
      await prefs.setString(prefKey(languageCode), v.name);
    }
  }

  static Future<String?> savedChoice(String languageCode) async =>
      (await SharedPreferences.getInstance()).getString(prefKey(languageCode));

  /// [stop] ya da araya giren yeni cümle, söylenmek üzere bekleyenleri düşürür.
  int _turn = 0;

  /// Motora giden çağrılar sırayla yapılır: susturma beklenirken arkadan gelen cümle öne geçmez.
  Future<void> _last = Future.value();

  Future<void> say(String text, {bool interrupt = true}) {
    if (!enabled || !_ready || text.isEmpty) return Future.value();
    if (interrupt) _turn++;
    final turn = _turn;
    return _last = _last.then((_) async {
      if (turn != _turn) return;
      try {
        if (interrupt) await _tts.stop();
        if (turn != _turn) return;
        await _tts.speak(text);
      } catch (_) {}
    });
  }

  Future<void> stop() async {
    _turn++;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
