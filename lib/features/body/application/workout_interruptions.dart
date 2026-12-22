import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Antrenmanı duraklatması gereken kesintiler.
///
/// **Android:** ekran kilidi, uygulamadan çıkma ve tam ekran arama `hidden`/`paused`
/// üretir. `inactive` yalnız odak kaybıdır (bildirim paneli, izin penceresi, bölünmüş
/// ekran); antrenman ekranda durur, bu yüzden duraklatmaz.
///
/// **iOS:** `inactive` denetim merkezinde de çalan aramada da gelir; ayırt etmek için
/// [inactiveGrace] kadar sürmesi beklenir. Uygulamadan çıkmadan yanıtlanan aramada
/// (üstteki bant) yaşam döngüsü değişmeyebilir; ses oturumu kesintisi de dinlenir.
/// Oturum yalnız dinlenir: yapılandırılmaz, etkinleştirilmez (Mind sesleri etkilenmez).
class WorkoutInterruptions with WidgetsBindingObserver {
  static const inactiveGrace = Duration(seconds: 5);

  /// Uygulama görünmez oldu (bir kez); [onForeground] gelene dek yinelenmez.
  final VoidCallback onBackground;

  /// Uygulama geri geldi (yalnız [onBackground]'dan sonra).
  final VoidCallback onForeground;

  /// Uygulama önde ama antrenman kesildi (iOS'ta süren arama).
  final VoidCallback onInterrupted;

  WorkoutInterruptions({required this.onBackground, required this.onForeground, required this.onInterrupted});

  bool _background = false;
  bool get inBackground => _background;
  Timer? _inactive;
  StreamSubscription<AudioInterruptionEvent>? _audio;
  bool _disposed = false;

  /// Testte ses oturumunun yerine geçer (eklenti yalnız gerçek iOS'ta olay üretir).
  @visibleForTesting
  static Stream<AudioInterruptionEvent>? debugAudio;

  static bool get _ios => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    if (_ios) _listenAudio();
  }

  Future<void> _listenAudio() async {
    try {
      final events = debugAudio ?? (await AudioSession.instance).interruptionEventStream;
      if (_disposed) return;
      _audio = events.listen((e) {
        // duck: başka ses kısa süre araya girdi (yol tarifi gibi); antrenmanı kesmez.
        if (e.begin && e.type != AudioInterruptionType.duck && !_background) onInterrupted();
      });
    } catch (_) {
      // Ses oturumu yoksa yaşam döngüsü yeterlidir.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused || AppLifecycleState.detached:
        _inactive?.cancel();
        _inactive = null;
        if (_background) return;
        _background = true;
        onBackground();
      case AppLifecycleState.inactive:
        if (!_ios || _background || _inactive != null) return;
        _inactive = Timer(inactiveGrace, onInterrupted);
      case AppLifecycleState.resumed:
        _inactive?.cancel();
        _inactive = null;
        if (!_background) return;
        _background = false;
        onForeground();
    }
  }

  void dispose() {
    _disposed = true;
    _inactive?.cancel();
    _audio?.cancel();
    WidgetsBinding.instance.removeObserver(this);
  }
}
