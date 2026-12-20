import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show toBeginningOfSentenceCase;

import '../../constants/app_strings.dart';
import '../../data/mood_presets.dart';
import '../../data/sounds_loader.dart';
import '../../models/breathing_exercise.dart';
import '../../models/sound_item.dart';

/// Mind'ın içerik kataloğu: eski nefes/ses/ruh hali verisini (değiştirmeden)
/// Evenly ekranlarına uygun biçimde sunar.
class MindCatalog {
  MindCatalog._();

  /// Seçilebilecek seans süreleri (dakika). Rehberli yavaş nefes için
  /// 5 dakika yeterli üst sınır; daha uzun süre baş dönmesi ve sıkılma riskini
  /// artırır, ek fayda göstermez (ürün kararı 2026-12-12).
  static const durations = [1, 2, 3, 5];
  static const maxMinutes = 5;

  /// Ruh hali akışında varsayılan süre: kısa ve hemen başlanabilir.
  static const moodMinutes = 3;

  /// Eski katalogdaki 12 egzersiz, aynı sırayla. Ücretsizler önce gösterilir.
  static List<BreathingExercise> exercises() {
    final all = BreathingExercise.allExercises;
    return [...all.where((e) => !e.isPremium), ...all.where((e) => e.isPremium)];
  }

  /// Ruh hali ön ayarının işaret ettiği egzersiz (aynı tipte birden çok varsa ilki,
  /// eski MoodDetailScreen ile aynı davranış).
  static BreathingExercise? exerciseOf(BreathingType type) {
    for (final e in BreathingExercise.allExercises) {
      if (e.type == type) return e;
    }
    return null;
  }

  /// Body seanslarındaki nefes hareketinin Mind'daki karşılığı (aynı ritim).
  /// Body nefesleri Mind egzersizlerini ve Mind'ın nefes görselini kullanır.
  static const bodyBreathing = {
    'diaphragmatic_breathing': BreathingType.diaphragmaticBreathing,
    'box_breathing': BreathingType.boxBreathing,
    'extended_exhale': BreathingType.extendedExhale,
  };

  static BreathingExercise? forBodyExercise(String id) {
    final t = bodyBreathing[id];
    return t == null ? null : exerciseOf(t);
  }

  /// Bir turun süresi (sn).
  static int cycleSeconds(BreathingExercise e) => e.steps.fold<int>(0, (s, st) => s + st.duration);

  /// [minutes] dakikaya sığan tur sayısı (en az 1).
  static int cyclesFor(BreathingExercise e, int minutes) {
    final c = cycleSeconds(e);
    if (c <= 0) return 1;
    return (minutes * 60 / c).round().clamp(1, 999);
  }

  /// Kartlarda ad: sondaki "(4-4-4-4)" gibi ritim eki atılır (ritim ayrı satırda).
  static String shortName(BreathingExercise e) => e.name.replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '');

  /// "4-4-4-4" gibi ritim özeti.
  static String rhythm(BreathingExercise e) => e.steps.map((s) => s.duration).join('-');

  /// Adım adı, cümle başı büyük harfle ("al" → "Al"; eski metinler küçük harfli).
  static String phaseLabel(BreathingStepType t, [String? locale]) {
    final s = switch (t) {
      BreathingStepType.inhale => AppStrings.inhale,
      BreathingStepType.hold => AppStrings.hold,
      BreathingStepType.exhale => AppStrings.exhale,
      BreathingStepType.holdAfterExhale => AppStrings.holdAfterExhale,
    };
    return toBeginningOfSentenceCase(s, locale);
  }

  /// "Neye ihtiyacın var?" seçenekleri: sorun değil ihtiyaç üzerinden.
  static const moods = <MindMood>[
    MindMood('calm', MoodPresets.gerginim, Icons.waves_rounded, Color(0xFF8FC1A1)),
    MindMood('focus', _focus, Icons.center_focus_weak_rounded, Color(0xFF9DB8E0)),
    MindMood('energy', MoodPresets.tukendim, Icons.bolt_rounded, Color(0xFFD9A66C)),
    MindMood('clear', MoodPresets.overthinking, Icons.blur_on_rounded, Color(0xFFB9A3D6)),
    MindMood('sleep', MoodPresets.uyuyamiyorum, Icons.nightlight_round, Color(0xFF7F8FC8)),
  ];

  static const MoodPreset _focus = MoodPreset(
    moodKey: 'focus',
    defaultExercise: BreathingType.samaVritti,
    alternativeExercises: [BreathingType.boxBreathing, BreathingType.diaphragmaticBreathing],
    defaultSoundId: 'forest',
    exerciseSoundMap: {
      BreathingType.samaVritti: 'forest',
      BreathingType.boxBreathing: 'river',
      BreathingType.diaphragmaticBreathing: 'ocean',
    },
  );

  static MindMood need(String id) => moods.firstWhere((m) => m.id == id);

  /// Bugün sekmesi için saate göre üç ihtiyaç, en uygunu önce.
  static List<MindMood> forHour(int hour) {
    final ids = switch (hour) {
      >= 5 && < 11 => ['energy', 'focus', 'calm'],
      >= 11 && < 17 => ['focus', 'calm', 'clear'],
      >= 17 && < 21 => ['calm', 'clear', 'sleep'],
      _ => ['sleep', 'calm', 'clear'],
    };
    return [for (final id in ids) need(id)];
  }

  /// Ana sayfada öne çıkan sesler: ücretsizler önce.
  static List<SoundItem> sounds() {
    final all = SoundsLoader.getAllSounds();
    return [...all.where((s) => !s.isPremium), ...all.where((s) => s.isPremium)];
  }

  static SoundItem? soundById(String id) => SoundsLoader.findById(id);

  /// Teknikten açılan nefes için önerilen ses: o tekniği içeren ilk ihtiyacın
  /// sesi; yoksa ilk ücretsiz ses. (Varsayılan kapalıdır; yalnız öneri.)
  static SoundItem? recommendedSoundFor(BreathingExercise e, {SoundItem? Function(String id)? find}) {
    final f = find ?? soundById;
    for (final m in moods) {
      if (m.preset.allExercises.contains(e.type)) {
        final s = f(m.preset.getSoundForExercise(e.type));
        if (s != null) return s;
      }
    }
    return null;
  }

  /// Mind sekmesinin üstündeki öneri: saate uygun ilk ihtiyaç; kullanıcı
  /// Premium değilse ve önerinin nefesi kilitliyse ücretsiz bir ihtiyaç.
  static MindMood suggestionFor(int hour, {required bool premium}) {
    for (final m in [...forHour(hour), ...moods]) {
      final e = m.exercise;
      if (e == null) continue;
      if (e.isPremium && !premium) continue;
      return m;
    }
    return forHour(hour).first;
  }
}

/// Mind'daki bir ihtiyaç: nefes egzersizi, eşlik eden ses ve kart rengi.
class MindMood {
  final String id;
  final MoodPreset preset;
  final IconData icon;
  final Color tint;
  const MindMood(this.id, this.preset, this.icon, this.tint);

  String get labelKey => 'ev.need.$id';
  String get subtitleKey => 'ev.need.${id}Sub';

  BreathingExercise? get exercise => MindCatalog.exerciseOf(preset.defaultExercise);
  SoundItem? get sound => MindCatalog.soundById(preset.getSoundForExercise(preset.defaultExercise));
}
