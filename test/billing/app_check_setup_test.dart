import 'package:breathe_flow/services/app_check_setup.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('release: Play Integrity / App Attest; debug sağlayıcısı yalnız debug derlemede', () {
    expect(AppCheckSetup.androidProvider(debug: false), AndroidProvider.playIntegrity);
    expect(AppCheckSetup.appleProvider(debug: false), AppleProvider.appAttestWithDeviceCheckFallback);
    expect(AppCheckSetup.androidProvider(debug: true), AndroidProvider.debug);
  });

  test('varsayılan kapalı: mevcut derlemelerin davranışı değişmez', () {
    // Testler bayraksız çalışır (EVENLY_APP_CHECK / EVENLY_SERVER_VERIFY yok).
    expect(AppCheckSetup.enabled, isFalse);
  });
}
