import 'package:flutter/services.dart';

import '../engine/movement_analyzer.dart';

/// Kamera koçunun ölçüm kanalı. Koç kodu Firebase'e bağlı değildir:
/// uygulama açılışında [eventSink] ve [errorSink] bağlanır, testlerde
/// boş kalır (ya da belleğe yazan bir sahte bağlanır).
///
/// Gönderilenler: hareket kimliği, form düzeltmesinin sabit kimliği,
/// sayılmayan tekrar nedeni, tekrar sayısı, süre, izleme oranı, hareket
/// açıklığı (ROM ortalama/en iyi, sağ/sol tepe), tempo, kamera durumu ve
/// hata kodu. Landmark ve görüntü GÖNDERİLMEZ (bkz. `analytics_privacy.dart`).
abstract final class CoachTelemetry {
  static void Function(String event, Map<String, Object?> params)? eventSink;
  static void Function(Object error, StackTrace? stack, String reason)? errorSink;

  /// Seans sonunda en fazla bu kadar farklı form düzeltmesi gönderilir.
  static const maxIssues = 8;

  static void event(String name, Map<String, Object?> params) {
    try {
      eventSink?.call(name, params);
    } catch (_) {}
  }

  static void error(Object e, StackTrace? st, String reason) {
    try {
      errorSink?.call(e, st, reason);
    } catch (_) {}
  }

  /// Açılar tam sayıya, oranlar (|x| < 10) iki haneye yuvarlanır.
  static num _num(double v) => v.abs() < 10 ? (v * 100).round() / 100 : v.round();

  /// Hata için kısa, kişisel veri taşımayan kod.
  static String codeOf(Object e) {
    if (e is PlatformException) return e.code;
    final s = e.runtimeType.toString();
    return s.length > 40 ? s.substring(0, 40) : s;
  }

  /// Bir hareketin (segment) özetini gönderir. [outcome]: finish (koç
  /// ekranı bitirildi), next (seansta sonraki harekete geçildi), close
  /// (kamera kapatıldı ya da ekrandan çıkıldı).
  static void segment(
    MovementSummary s, {
    required String outcome,
    required String model,
    required bool helpShown,
    required int recalibrations,
    required int interruptions,
    double? fps,
  }) {
    final exercise = s.specId;
    event('coach_exercise_end', {
      'exercise': exercise,
      'outcome': outcome,
      'model': model,
      'reps': s.reps,
      'partial': s.partialAttempts,
      'duration_s': (s.durationMs / 1000).round(),
      'active_s': (s.activeMs / 1000).round(),
      // %10'luk dilimler: kesin değer gerekmez.
      'tracking_pct': ((s.trackingCoverage.clamp(0, 1) * 10).round() * 10),
      'help_shown': helpShown ? 1 : 0,
      'recalibrations': recalibrations,
      'interruptions': interruptions,
      if (fps != null) 'fps': fps.round(),
      // Hareket açıklığı (eşikleri gerçek kullanıcılara göre ayarlamak için).
      if (s.romMetric != null) 'rom_metric': s.romMetric,
      if (s.romMean != null) 'rom_mean': _num(s.romMean!),
      if (s.romBest != null) 'rom_best': _num(s.romBest!),
      if (s.leftPeakMean != null) 'left_peak': _num(s.leftPeakMean!),
      if (s.rightPeakMean != null) 'right_peak': _num(s.rightPeakMean!),
      if (s.meanRepMs != null) 'rep_ms': s.meanRepMs!.round(),
      if (s.heldMs > 0) 'held_s': (s.heldMs / 1000).round(),
    });
    final issues = s.faultCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    for (final f in issues.take(maxIssues)) {
      event('coach_form_issue', {
        'exercise': exercise,
        'issue': f.key,
        'count': f.value,
        'low_conf': s.lowConfidenceFaults.contains(f.key) ? 1 : 0,
      });
    }
    for (final r in s.rejectedReps.entries) {
      if (r.value <= 0) continue;
      event('coach_rep_rejected', {'exercise': exercise, 'reason': r.key, 'count': r.value});
    }
  }
}
