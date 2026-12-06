import 'dart:math' as math;
import 'dart:typed_data';

import 'pose_frame.dart';

/// Zaman sabitli üstel düzeltme (EMA). Kare aralığı değişse de aynı
/// davranır: alpha = 1 - exp(-dt / tau). Görünürlüğü düşük noktalar daha az
/// ağırlık alır; uzun bir kesintiden sonra filtre sıfırlanır.
///
/// Neden One-Euro değil: hareketler yavaş/orta hızda ve ML Kit akış modu
/// zaten kendi içinde zamansal düzeltme yapıyor. Basit, öngörülebilir ve
/// testlenebilir bir EMA yeterli; gecikme ~tau kadardır (varsayılan 80 ms).
/// Gerçek cihazda gecikme/titreşim dengesi ölçülmelidir (docs).
class PoseFilter {
  final double tauMs;
  final int resetAfterMs;
  final double minVisibility;

  Float64List? _xy;
  Float64List? _v;
  int? _lastT;

  PoseFilter({this.tauMs = 80, this.resetAfterMs = 500, this.minVisibility = 0.3});

  void reset() {
    _xy = null;
    _v = null;
    _lastT = null;
  }

  PoseFrame apply(PoseFrame f) {
    final last = _lastT;
    if (_xy == null || last == null || f.timestampMs - last > resetAfterMs || f.timestampMs <= last) {
      _xy = Float64List.fromList(f.rawXY);
      _v = Float64List.fromList(f.rawV);
      _lastT = f.timestampMs;
      return f;
    }
    final dt = (f.timestampMs - last).toDouble();
    final alpha = 1 - math.exp(-dt / tauMs);
    final xy = _xy!;
    final v = _v!;
    for (var i = 0; i < PoseFrame.landmarkCount; i++) {
      final vis = f.rawV[i];
      // görünmeyen nokta eski değerini korur; görünürlük yine güncellenir
      final a = vis < minVisibility ? 0.0 : alpha * (0.5 + 0.5 * vis);
      xy[i * 2] += a * (f.rawXY[i * 2] - xy[i * 2]);
      xy[i * 2 + 1] += a * (f.rawXY[i * 2 + 1] - xy[i * 2 + 1]);
      v[i] += alpha * (vis - v[i]);
    }
    _lastT = f.timestampMs;
    return f.copyWith(xy: Float64List.fromList(xy), v: Float64List.fromList(v));
  }
}

/// Tek bir skaler ölçüm için zaman sabitli EMA.
class ScalarEma {
  final double tauMs;
  double? value;
  int? _t;
  ScalarEma(this.tauMs);

  double update(double x, int tMs) {
    if (x.isNaN) return value ?? x;
    final t0 = _t;
    if (value == null || t0 == null || tMs - t0 > 500 || tMs <= t0) {
      value = x;
    } else {
      final a = 1 - math.exp(-(tMs - t0) / tauMs);
      value = value! + a * (x - value!);
    }
    _t = tMs;
    return value!;
  }

  void reset() {
    value = null;
    _t = null;
  }
}
