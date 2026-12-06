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

  /// Seçilebilecek seans süreleri (dakika).
  static const durations = [1, 3, 5, 10];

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

  static const moods = <MindMood>[
    MindMood(MoodPresets.gerginim, 'moodAnxiousLabel', 'home_mood_anxious_short', Icons.waves_rounded),
    MindMood(MoodPresets.overthinking, 'moodOverthinkingLabel', 'home_mood_overthinking_short', Icons.blur_on_rounded),
    MindMood(MoodPresets.uyuyamiyorum, 'moodSleeplessLabel', 'home_mood_sleepless_short', Icons.nightlight_round),
    MindMood(MoodPresets.tukendim, 'moodBurnoutLabel', 'home_mood_burnout_short', Icons.battery_charging_full_rounded),
  ];

  /// Ana sayfada öne çıkan sesler: ücretsizler önce.
  static List<SoundItem> sounds() {
    final all = SoundsLoader.getAllSounds();
    return [...all.where((s) => !s.isPremium), ...all.where((s) => s.isPremium)];
  }

  static SoundItem? soundById(String id) => SoundsLoader.findById(id);
}

/// Ana sayfadaki "Şu an nasılsın?" seçeneği.
class MindMood {
  final MoodPreset preset;
  final String labelKey;
  final String subtitleKey;
  final IconData icon;
  const MindMood(this.preset, this.labelKey, this.subtitleKey, this.icon);

  BreathingExercise? get exercise => MindCatalog.exerciseOf(preset.defaultExercise);
  SoundItem? get sound => MindCatalog.soundById(preset.getSoundForExercise(preset.defaultExercise));
}
