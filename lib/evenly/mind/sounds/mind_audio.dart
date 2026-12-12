import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../features/body/ui/body_common.dart' show isPremium, showEvenlyPremium;
import '../../../models/sound_item.dart';
import '../../../providers/audio_provider.dart';

/// Mind ses ekranlarının [AudioProvider] ile konuştuğu ince katman.
/// Sağlayıcı değişmedi; burada yalnız ekranların ihtiyaç duyduğu okuma ve
/// küçük yardımcılar var. Sağlayıcı yoksa (testler) ekranlar sessizce çizilir.
AudioProvider? maybeAudio(BuildContext context, {bool listen = false}) {
  try {
    return listen ? context.watch<AudioProvider>() : context.read<AudioProvider>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Uyku zamanlayıcısı seçenekleri (dakika). 0 = kapalı.
const sleepTimerOptions = [0, 15, 30, 45, 60];

/// Kalan süre "12:05" ya da "1:02:05" biçiminde.
String formatClock(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = (s % 60).toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$sec';
  return '$m:$sec';
}

/// "Şu an çalıyor" çubuğunun gösterdiği durum. Sağlayıcıdan bağımsız, saf veri.
class NowPlaying {
  /// Tek başına çalan ses (oynatıcıdan açılan).
  final SoundItem? single;
  final bool paused;

  /// Karıştırıcıdaki sesler.
  final List<SoundItem> mix;

  /// Uyku zamanlayıcısında kalan saniye; 0 = zamanlayıcı yok.
  final int timerSeconds;

  const NowPlaying({this.single, this.paused = false, this.mix = const [], this.timerSeconds = 0});

  static const idle = NowPlaying();

  factory NowPlaying.of(AudioProvider a) => NowPlaying(
    single: a.exclusiveSound,
    paused: a.exclusivePlayerState == PlayerState.paused,
    mix: a.mixerSounds,
    timerSeconds: a.isTimerActive ? a.remainingSeconds : 0,
  );

  bool get isActive => single != null || mix.isNotEmpty;
  bool get isMix => single == null && mix.isNotEmpty;

  /// Çubuktaki başlık: tek sesin adı ya da karışımdaki seslerin adları.
  String get title => single?.name ?? mix.map((s) => s.name).join(' · ');

  /// Kapak resmi: tek ses ya da karışımın ilk sesi.
  String get imagePath => (single ?? (mix.isEmpty ? null : mix.first))?.imagePath ?? '';
}

/// Uyku zamanlayıcısını [minutes] dakikaya kurar (0 = kapat). Sağlayıcı
/// çalışan bir zamanlayıcıyı yeniden kurmadığı için önce durdurulur.
void setSleepTimer(AudioProvider a, int minutes) {
  a.stopTimer();
  a.setTimerDuration(minutes);
  if (minutes > 0) a.startTimer();
}

/// Premium sesse ve kullanıcı premium değilse satın alma penceresini açar.
/// true: ses kullanılabilir.
bool canUseSound(BuildContext context, SoundItem s) {
  if (s.isPremium && !isPremium(context)) {
    showEvenlyPremium(context, source: 'sounds');
    return false;
  }
  return true;
}

/// Kalan zamanlayıcı süresi metni ("12:05 sonra kapanır").
String timerLeftText(int seconds) => 'ev.sound.timerLeft'.tr(args: [formatClock(seconds)]);
