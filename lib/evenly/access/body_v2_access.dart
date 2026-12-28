import '../../features/body/domain/session_maker.dart' show MakerMode;

/// Yeni Body'nin tek erişim noktası (K-52).
///
/// Geliştirme derlemesinde ve test sürümünde (`EVENLY_DEV_TOOLS=true`) açıktır; mağaza sürümünde
/// kapalıdır, orada önceki Body görünür. `--dart-define=EVENLY_BODY_V2=true|false` ikisini de
/// değiştirir. Ücret politikası belli olunca kural yalnız [canStart] ve [spendsRights]'a yazılır.
abstract final class BodyV2Access {
  static const _asked = String.fromEnvironment('EVENLY_BODY_V2');
  static const _devTools = bool.fromEnvironment('EVENLY_DEV_TOOLS');
  static const _release = bool.fromEnvironment('dart.vm.product') || bool.fromEnvironment('dart.vm.profile');

  /// Yalnız testler için.
  static bool? debugOverride;

  static bool get on => debugOverride ?? (_asked.isEmpty ? _devTools || !_release : _asked == 'true');

  /// Seans kurucunun dört modu bu denetimden geçer. Henüz kota ve kilit yok.
  static bool canStart(MakerMode mode, {required bool premium}) => on;

  /// Kurulan seans hak harcar mı: kamera seansı, misafir antrenmanı, ücretsiz kalori.
  static const spendsRights = false;

  /// Seans kurucudan gelmeyen her antrenman eskisi gibi hakkını kullanır.
  static bool spends({required bool made}) => !made || spendsRights;
}
