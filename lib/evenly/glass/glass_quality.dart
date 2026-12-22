import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cam kalitesi.
/// - [full]: gerçek arka plan bulanıklığı (yalnız yüzen menü) ve yumuşak gölge.
/// - [lite]: bulanıklık ve gölge yok, neredeyse opak cam; düzen aynı.
/// - [solid]: yüksek kontrast isteyen kullanıcı: opak yüzey, belirgin kenar.
enum GlassQuality { full, lite, solid }

/// Cihazın cam kalitesine karar verir ve kararı saklar.
///
/// 1) Az çekirdekli cihaz doğrudan [GlassQuality.lite] ile başlar.
/// 2) Diğerlerinde gerçek kare süreleri ölçülür; takılma sürüyorsa lite'a
///    geçilir ve bir daha denenmez (her açılışta görünüm değişmesin).
class GlassPerformance extends ValueNotifier<bool> {
  GlassPerformance() : super(false);
  static final GlassPerformance instance = GlassPerformance();
  static const prefKey = 'evenly_glass_lite_v1';

  final FrameJudge _judge = FrameJudge();
  bool _watching = false;

  /// true: sadeleştirilmiş cam.
  bool get lite => value;

  Future<void> start() async {
    final p = await SharedPreferences.getInstance();
    if ((p.getBool(prefKey) ?? false) || (!kIsWeb && Platform.numberOfProcessors <= 4)) {
      value = true;
      return;
    }
    // Debug derlemesinin kare süreleri gerçek cihaz hızını göstermez.
    if (kDebugMode || _watching) return;
    _watching = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void stop() {
    if (!_watching) return;
    _watching = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final t in timings) {
      final verdict = _judge.add(t.rasterDuration);
      if (verdict == null) continue;
      stop();
      if (verdict) _downgrade();
      return;
    }
  }

  Future<void> _downgrade() async {
    value = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(prefKey, true);
  }
}

/// Kare sürelerinden karar: ısınma kareleri atlanır; art arda iki pencerede
/// karelerin beşte birinden fazlası 16,7 ms'yi aşarsa cihaz yavaş sayılır.
/// Yeterince temiz pencere görülünce ölçüm biter (sürekli dinleme yok).
class FrameJudge {
  static const warmup = 90, window = 120, cleanWindows = 5;
  static const budget = Duration(microseconds: 16667);
  int _seen = 0, _n = 0, _slow = 0, _badRow = 0, _clean = 0;

  /// true: yavaş, false: yeterli, null: henüz belli değil.
  bool? add(Duration raster) {
    if (_seen++ < warmup) return null;
    _n++;
    if (raster > budget) _slow++;
    if (_n < window) return null;
    final bad = _slow > window * 0.2;
    _n = _slow = 0;
    if (bad) {
      if (++_badRow >= 2) return true;
    } else {
      _badRow = 0;
      if (++_clean >= cleanWindows) return false;
    }
    return null;
  }
}

/// Alt ağacı cam kalitesine göre kurar.
class GlassQualityBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, GlassQuality quality) builder;
  const GlassQualityBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeHighContrastOf(context) ?? false) return builder(context, GlassQuality.solid);
    return ValueListenableBuilder<bool>(
      valueListenable: GlassPerformance.instance,
      builder: (context, lite, _) => builder(context, lite ? GlassQuality.lite : GlassQuality.full),
    );
  }
}
