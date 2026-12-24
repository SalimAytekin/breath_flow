/// Başlangıç kapasitesi (plan §4.3, K-14). Yaş bilinçli olarak girdi değildir.
library;

import '../body_models.dart';

enum Tier { c0, c1, c2, c3 }

class Capacity {
  /// Hacim kademesi (haftalık set, Temel faz uzunluğu).
  final Tier tier;

  /// Temel fazda izin verilen başlangıç seviyesi (beceri). Hacimden ayrıdır:
  /// "yeni ama aktif" kullanıcı daha çok hacim alır, ama zor varyant almaz.
  final int startLevel;

  /// Uygunluk taramasından muhafazakâr mod.
  final bool conservative;

  const Capacity(this.tier, this.startLevel, {this.conservative = false});

  /// Temel faz süresi (hafta). Muhafazakâr modda +2.
  int get foundationWeeks => switch (tier) { Tier.c0 => 4, Tier.c1 => 3, Tier.c2 => 2, Tier.c3 => 2 } + (conservative ? 2 : 0);

  static Capacity of(Experience e, int activeDays, {bool conservative = false}) {
    if (conservative) return const Capacity(Tier.c0, 1, conservative: true);
    final active = activeDays >= 3 ? 2 : (activeDays >= 1 ? 1 : 0);
    return switch (e) {
      // Yeni başlayan: aktifse hacim artar, beceri seviyesi 1 kalır.
      Experience.newcomer => Capacity(const [Tier.c0, Tier.c1, Tier.c2][active], 1),
      Experience.returning => Capacity(const [Tier.c1, Tier.c2, Tier.c2][active], 1),
      // Haftada 1–2 gün de olsa düzenli çalışan sporcu hareketlerinden başlar (K-42).
      // "Düzenli" ama hareketsiz: çelişki, bir kademe aşağı (eskiden düzenliydi).
      Experience.regular => Capacity(const [Tier.c2, Tier.c2, Tier.c3][active], active >= 1 ? 2 : 1),
    };
  }
}
