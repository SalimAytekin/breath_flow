/// Egzersiz öncesi uygunluk taraması (plan §4.14; K-37, K-38).
///
/// Sorular PAR-Q+ birinci sayfasındaki konular temel alınarak sadeleştirildi.
/// Tanı koymaz. Cevaplar SAKLANMAZ; yalnızca [ScreeningResult] cihazda tutulur.
library;

enum ScreeningQ {
  heartCondition,
  chestPain,
  dizziness,
  supervisedOnly,
  bloodPressure,
  chronicCondition,
  boneJoint,
  pregnancySurgery,
}

/// Ciddi riskli cevaplar: yolculuk seansları sağlık profesyoneli onayına kadar durur.
const seriousQuestions = {ScreeningQ.heartCondition, ScreeningQ.chestPain, ScreeningQ.dizziness, ScreeningQ.supervisedOnly};

enum ScreeningResult {
  /// Hepsi "hayır".
  clear,

  /// Ciddi olmayan "evet": muhafazakâr mod (C0, darbe yok, seviye tavanı 1, uzun Temel faz).
  conservative,

  /// Ciddi riskli "evet": seans üretilmez, önce sağlık profesyoneli onayı.
  needsClearance,

  /// Kullanıcı sağlık profesyonelinden onay aldığını beyan etti: muhafazakâr modla devam.
  cleared,
}

ScreeningResult evaluateScreening(Set<ScreeningQ> yes) {
  if (yes.any(seriousQuestions.contains)) return ScreeningResult.needsClearance;
  if (yes.isNotEmpty) return ScreeningResult.conservative;
  return ScreeningResult.clear;
}

ScreeningResult? parseScreening(String? raw) {
  for (final r in ScreeningResult.values) {
    if (r.name == raw) return r;
  }
  return null;
}

extension ScreeningResultX on ScreeningResult {
  bool get conservativeMode => this == ScreeningResult.conservative || this == ScreeningResult.cleared;
  bool get blocksSessions => this == ScreeningResult.needsClearance;
}
