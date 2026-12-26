/// Telefonda henüz doğrulanmamış kamera denemeleri.
///
/// Geliştirme derlemesinde ve `--dart-define=EVENLY_DEV_TOOLS=true` ile kurulan
/// test sürümünde açıktır, mağaza sürümünde kapalıdır. Sürüme 7 dokunuşla
/// açılan geliştirici menüsü bunu değiştirmez: o menü mağaza sürümünde de var.
///
/// Açıkken: durumu `inDevelopment` olan hareketlerde kamera çalışır ve
/// `CoachFamilies.trial` içindeki deneme değerleri kullanılır.
abstract final class CoachTrial {
  /// `--dart-define=EVENLY_DEV_TOOLS=true`
  static const testBuild = bool.fromEnvironment('EVENLY_DEV_TOOLS');

  /// Yalnız testler için.
  static bool? debugOverride;

  static bool get on => debugOverride ?? (testBuild || !(const bool.fromEnvironment('dart.vm.product') || const bool.fromEnvironment('dart.vm.profile')));
}
