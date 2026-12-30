import '../../features/body/domain/session_maker.dart' show MakerMode;

const _devTools = bool.fromEnvironment('EVENLY_DEV_TOOLS');
const _release = bool.fromEnvironment('dart.vm.product') || bool.fromEnvironment('dart.vm.profile');

/// Yazılmadıysa: geliştirmede ve test sürümünde açık, mağaza sürümünde kapalı.
bool _open(String asked) => asked.isEmpty ? _devTools || !_release : asked == 'true';

/// Yeni Body'nin tek erişim noktası (K-52).
///
/// Geliştirme derlemesinde ve test sürümünde (`EVENLY_DEV_TOOLS=true`) açıktır; mağaza sürümünde
/// kapalıdır, orada önceki Body görünür. `--dart-define=EVENLY_BODY_V2=true|false` ikisini de
/// değiştirir. Ücret politikası belli olunca kural yalnız [canStart] ve [spendsRights]'a yazılır.
abstract final class BodyV2Access {
  static const _asked = String.fromEnvironment('EVENLY_BODY_V2');

  /// Yalnız testler için.
  static bool? debugOverride;

  static bool get on => debugOverride ?? _open(_asked);

  /// Seans kurucunun dört modu bu denetimden geçer. Henüz kota ve kilit yok.
  static bool canStart(MakerMode mode, {required bool premium}) => on;

  /// Kurulan seans hak harcar mı: kamera seansı, misafir antrenmanı, ücretsiz kalori.
  static const spendsRights = false;

  /// Seans kurucudan gelmeyen her antrenman eskisi gibi hakkını kullanır.
  static bool spends({required bool made}) => !made || spendsRights;
}

/// Journey, diğer akışlarda gerçekten yapılan kuvvet çalışmasını ara hesabında ve haftalık yükte
/// okur (K-54). Body'den bağımsız açılıp kapanır: `--dart-define=EVENLY_SHARED_LOAD=true|false`.
/// Kayıtlara bir şey yazılmaz; kapatılınca plan önceki hesabına döner.
abstract final class SharedLoad {
  static const _asked = String.fromEnvironment('EVENLY_SHARED_LOAD');

  /// Yalnız testler için.
  static bool? debugOverride;

  static bool get on => debugOverride ?? _open(_asked);
}

/// Dönen vücut ve onunla gelenler: "Özellikle odaklanmak istediğin bölgeyi seç" sorusu ile planın
/// odağa göre kurulması (K-63), "Bölge Bölge Çalış" ve İlerleme'deki vücut (K-65). Telefonda
/// denenene ve aleti olmayanların hareketleri onaylanana kadar mağaza sürümünde kapalıdır:
/// `--dart-define=EVENLY_FOCUS=true|false`.
abstract final class FocusAccess {
  static const _asked = String.fromEnvironment('EVENLY_FOCUS');

  /// Yalnız testler için.
  static bool? debugOverride;

  static bool get on => debugOverride ?? _open(_asked);
}
