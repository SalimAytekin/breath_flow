import 'dart:math' as math;

import 'pose_frame.dart';

/// Biyomekanik geometri yardımcıları. Tüm açılar derece cinsindendir.
/// Görüntü koordinatlarında y aşağı doğru artar; fonksiyonlar bunu hesaba katar.
abstract final class Geo {
  static const double rad2deg = 180 / math.pi;

  /// B noktasındaki iç açı (A-B-C), 0..180°. Örn. kalça-diz-ayak bileği = diz açısı.
  /// Tam ekstansiyonda ~180°, fleksiyon arttıkça küçülür.
  static double jointAngle(Vec2 a, Vec2 b, Vec2 c) {
    final ba = a - b;
    final bc = c - b;
    final den = ba.length * bc.length;
    if (den < 1e-9) return double.nan;
    final cos = (ba.dot(bc) / den).clamp(-1.0, 1.0);
    return math.acos(cos) * rad2deg;
  }

  /// Bir segmentin (from→to) dikeyden sapma açısı, 0..180°.
  /// Dik duran gövde (kalça→omuz) ≈ 0°.
  static double angleFromVertical(Vec2 from, Vec2 to) {
    final d = to - from;
    // yukarı yön görüntüde (0,-1)
    return math.atan2(d.x.abs(), -d.y) * rad2deg;
  }

  /// İşaretli dikey sapma: segment görüntüde sağa yatıyorsa pozitif.
  static double signedFromVertical(Vec2 from, Vec2 to) {
    final d = to - from;
    return math.atan2(d.x, -d.y) * rad2deg;
  }

  /// İki noktayı birleştiren çizginin yatayla işaretli açısı, -90..90°.
  /// Görüntüde sağ uç yukarıdaysa pozitif.
  static double lineTilt(Vec2 a, Vec2 b) {
    var l = a, r = b;
    if (b.x < a.x) {
      l = b;
      r = a;
    }
    final d = r - l;
    return math.atan2(-d.y, d.x) * rad2deg;
  }

  static double dist(Vec2 a, Vec2 b) => (a - b).length;

  /// Açı farkını -180..180 aralığına indirger.
  static double wrap(double deg) {
    var d = deg % 360;
    if (d > 180) d -= 360;
    if (d < -180) d += 360;
    return d;
  }
}
