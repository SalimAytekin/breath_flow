// Android'de zamanlanmış bildirim, manifestte alıcıları tanımlı değilse hata
// vermeden hiç gösterilmez; simge de ada göre arandığı için küçültmede silinir.
import 'dart:io';

import 'package:breathe_flow/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const main = 'android/app/src/main';
  final manifest = File('$main/AndroidManifest.xml').readAsStringSync();

  test('hatırlatmayı gösteren ve telefon açılınca yeniden kuran alıcılar tanımlı', () {
    const plugin = 'com.dexterous.flutterlocalnotifications';
    expect(manifest, contains('$plugin.ScheduledNotificationReceiver"'));
    expect(manifest, contains('$plugin.ScheduledNotificationBootReceiver"'));
    for (final p in ['POST_NOTIFICATIONS', 'RECEIVE_BOOT_COMPLETED']) {
      expect(manifest, contains('<uses-permission android:name="android.permission.$p"'));
    }
    for (final a in ['BOOT_COMPLETED', 'MY_PACKAGE_REPLACED']) {
      expect(manifest, contains('<action android:name="android.intent.action.$a"'));
    }
  });

  test('bildirim simgesi var ve kaynak küçültmede korunuyor', () {
    expect(File('$main/res/drawable/${NotificationService.smallIcon}.xml').existsSync(), isTrue);
    expect(File('$main/res/raw/keep.xml').readAsStringSync(), contains('@drawable/${NotificationService.smallIcon}'));
  });
}
