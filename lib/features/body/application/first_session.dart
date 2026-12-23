/// Tanışmanın sonunda "İlk antrenmanıma başla" seçildi: ana ekran açılınca
/// seans önizlemesi bir kez açılır. Yalnız bellekte; uygulama kapanırsa ilk
/// antrenman Bugün ekranında bekler.
abstract final class FirstSession {
  static bool openOnHome = false;

  /// Bayrağı okur ve kapatır.
  static bool take() {
    final v = openOnHome;
    openOnHome = false;
    return v;
  }
}
