import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

import 'purchase_verifier.dart';

/// Firebase App Check kurulumu.
///
/// - Release/profile Android: Play Integrity. iOS: App Attest (DeviceCheck yedeği).
/// - Debug derleme: debug sağlayıcısı. `kDebugMode` derleme sabiti olduğu için
///   release derlemede debug dalı derlenmez; debug sağlayıcısı release'te
///   hiçbir koşulda etkinleşmez. Debug token'ı repoya yazılmaz: ilk çalıştırmada
///   logcat'te "Enter this debug secret into the allow list" satırı çıkar;
///   Firebase Console → App Check → Manage debug tokens'a elle eklenir.
///
/// Varsayılan olarak KAPALI: mevcut derlemelerin davranışı değişmez. Sunucu
/// doğrulaması (EVENLY_SERVER_VERIFY) açıkken otomatik açılır, çünkü callable
/// fonksiyonlar App Check ister. Yalnız ölçüm için ayrıca
/// `--dart-define=EVENLY_APP_CHECK=true` ile açılabilir. Console'da zorunlu
/// kılma (enforcement) ayrı bir karardır; bu kod onu değiştirmez.
class AppCheckSetup {
  static const flag = bool.fromEnvironment('EVENLY_APP_CHECK');

  static bool get enabled => flag || PurchaseVerifier.enabled;

  /// Hangi sağlayıcının kullanılacağı (test edilebilir saf karar).
  static AndroidProvider androidProvider({bool debug = kDebugMode}) => debug ? AndroidProvider.debug : AndroidProvider.playIntegrity;

  static AppleProvider appleProvider({bool debug = kDebugMode}) => debug ? AppleProvider.debug : AppleProvider.appAttestWithDeviceCheckFallback;

  /// Firebase.initializeApp sonrasında çağrılır. Hata uygulamayı durdurmaz:
  /// App Check zorunlu değilken diğer Firebase servisleri etkilenmez.
  static Future<void> activate() async {
    if (!enabled || kIsWeb) return;
    try {
      await FirebaseAppCheck.instance.activate(
        androidProvider: androidProvider(),
        appleProvider: appleProvider(),
      );
      await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);
    } catch (e) {
      if (kDebugMode) debugPrint('App Check etkinleştirilemedi: $e');
    }
  }
}
