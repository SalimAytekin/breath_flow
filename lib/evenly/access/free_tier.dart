/// Ücretsiz katmanın kuralları tek yerde (2026-12-13 kararı).
///
/// Saf ve yan etkisiz: hem uygulama hem testler aynı hesabı kullanır. Sayılar
/// değişirse yalnız burası değişir.
library;

abstract final class FreeTier {
  /// Kişisel yolculukta ücretsiz TAMAMLANAN seans sayısı (üçüncüsü premium).
  static const journeySessions = 2;

  /// Kamera koçu: ilk ücretsiz tam seans sayısı.
  static const coachInitialSessions = 2;

  /// Kamera koçu: ilk haklar bittikten sonra son ücretsiz kamera seansından
  /// bu kadar gün sonra yeni bir ücretsiz seans açılır (birikmez).
  static const coachRefill = Duration(days: 7);

  /// Hareket detayındaki tek hareketlik kamera denemeleri: tam seans hakkından
  /// ayrı, hesap başına toplam 3 (yenilenmez). Premium sınırsız.
  static const coachMoveTries = 3;

  /// Tutuşlu/süreli harekette hakkın düşmesi için güvenilir takiple tutulan süre.
  static const coachQualifyHold = Duration(seconds: 5);

  /// Kamera kullanımı hak düşürecek kadar gerçek mi?
  /// - Tekrarlı hareket: ilk SAYILAN tekrar (yarım tekrarlar sayılmaz).
  /// - Tutuşlu/süreli hareket: pozisyonda güvenilir takiple [coachQualifyHold].
  /// - Dönüşümlü tutuş: bir tarafın tutuşu tamamlandığında.
  /// Kalibrasyon, yalnız algılanma ya da kısa süre görünme hak düşürmez.
  static bool coachUseQualifies({required int reps, required int heldMs, int doneSides = 0}) =>
      reps >= 1 || doneSides > 0 || heldMs >= coachQualifyHold.inMilliseconds;

  /// Ücretsiz kullanıcının kayıtlı tutabileceği özel seans sayısı.
  static const customSessions = 1;

  /// Ücretsiz kullanıcının aktif özel seansını değiştirebilme aralığı.
  static const customSwitchCooldown = Duration(days: 7);

  /// Tahmini kalorisi ücretsiz gösterilen ilk tamamlanan seans sayısı.
  static const kcalFreeSessions = 3;

  /// Temel kalori gösterimi herkese açık mı? İleride A/B testi için
  /// (ör. Remote Config) çalışma zamanında değiştirilebilir; derlemede de
  /// `--dart-define=EVENLY_FREE_KCAL=true` ile açılır.
  static bool kcalBasicFree = const bool.fromEnvironment('EVENLY_FREE_KCAL');

  /// Uygulama içinde kesintisiz premium sayılan en uzun çevrimdışı süre.
  static const offlineGrace = Duration(days: 7);
}

/// Kamera koçunda harcanmış bir ücretsiz seans hakkı. [sessionId] her
/// seans için benzersizdir; aynı kimlik ikinci kez hak harcamaz. Cihazlar
/// arası birleştirme kimliğe göre birleşimdir (en büyük sayaç değil).
class CoachCredit {
  final String sessionId;
  final DateTime at;

  /// Zamanı sunucu mu verdi (`server`) yoksa cihaz saati mi (`device`).
  final String clock;
  const CoachCredit(this.sessionId, this.at, {this.clock = 'device'});

  Map<String, dynamic> toJson() => {'sid': sessionId, 'at': at.toUtc().toIso8601String(), if (clock != 'device') 'clock': clock};

  static CoachCredit? fromJson(Object? j) {
    if (j is! Map) return null;
    final sid = j['sid'], at = j['at'];
    if (sid is! String || sid.isEmpty || at is! String) return null;
    final t = DateTime.tryParse(at);
    if (t == null) return null;
    return CoachCredit(sid, t, clock: j['clock'] as String? ?? 'device');
  }
}

/// Kamera koçu hak durumu.
class CoachAllowance {
  /// İlk ücretsiz seanslardan kalan.
  final int initialLeft;

  /// Şu an bir ücretsiz kamera seansı başlatılabilir mi.
  final bool available;

  /// Hak yoksa bir sonraki ücretsiz seansın açılacağı an.
  final DateTime? nextAt;
  const CoachAllowance({required this.initialLeft, required this.available, this.nextAt});

  /// Ekranda "kalan hak" olarak gösterilen sayı (haftalık hak 1 sayılır).
  int get remaining => initialLeft > 0 ? initialLeft : (available ? 1 : 0);

  /// Hesaplama. Cihaz saati geri alınmışsa (son hak "gelecekte") yeni hak
  /// açılmaz: bekleme son hakkın zamanından sayılır.
  static CoachAllowance of(Iterable<CoachCredit> ledger, DateTime now) {
    final n = ledger.map((c) => c.sessionId).toSet().length;
    final initialLeft = (FreeTier.coachInitialSessions - n).clamp(0, FreeTier.coachInitialSessions);
    if (initialLeft > 0) return CoachAllowance(initialLeft: initialLeft, available: true);
    final last = ledger.map((c) => c.at).reduce((a, b) => a.isAfter(b) ? a : b);
    final next = last.add(FreeTier.coachRefill);
    final ok = !now.isBefore(next);
    return CoachAllowance(initialLeft: 0, available: ok, nextAt: ok ? null : next);
  }
}

/// İki cihazın hak defterini oturum kimliğine göre birleştirir; aynı kimlikte
/// sunucu saatli kayıt, o da yoksa en erken kayıt kalır. En yeni önce, [cap].
List<CoachCredit> mergeCoachCredits(Iterable<CoachCredit> a, Iterable<CoachCredit> b, {int cap = 60}) {
  final byId = <String, CoachCredit>{};
  for (final c in [...a, ...b]) {
    final old = byId[c.sessionId];
    if (old == null ||
        (c.clock == 'server' && old.clock != 'server') ||
        (c.clock == old.clock && c.at.isBefore(old.at))) {
      byId[c.sessionId] = c;
    }
  }
  final out = byId.values.toList()..sort((x, y) => y.at.compareTo(x.at));
  return out.take(cap).toList();
}
