import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

/// Hatırlatmalar (yerel bildirim). Metin çağıran tarafta çevrilir.
///
/// Android'de zamanlanmış bildirim, AndroidManifest'teki iki alıcı olmadan
/// sessizce hiç gösterilmez (bkz. test/evenly/reminder_setup_test.dart).
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static NotificationService get instance => _instance;

  /// Tek renkli durum çubuğu simgesi (renkli uygulama simgesi beyaz kare görünür).
  static const smallIcon = 'ic_stat_evenly';

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    try {
      // İzin burada istenmez: kişi hatırlatmayı açınca sorulur.
      const settings = InitializationSettings(
        android: AndroidInitializationSettings(smallIcon),
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      );
      _isInitialized = await _plugin.initialize(settings, onDidReceiveNotificationResponse: (r) => opened.value = r.payload) != false;
      // Uygulama kapalıyken bildirime dokunuldu.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) opened.value = launch!.notificationResponse?.payload;
      // Eski sürümün her günkü nefes ve uyku bildirimleri: kapatacak ayarları kalmadı.
      for (final id in legacyIds) {
        await cancelReminder(id);
      }
    } catch (_) {
      _isInitialized = false;
    }
  }

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  /// Bildirim izni ister; izin varsa doğrudan `true`.
  Future<bool> requestPermissions() async {
    try {
      // iOS'ta permission_handler'ın bildirim bölümü derlemede kapalı (Podfile).
      if (Platform.isIOS) return await _ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
      if (await Permission.notification.isGranted) return true;
      return (await Permission.notification.request()).isGranted;
    } catch (_) {
      return false;
    }
  }

  /// İzin var mı (sormadan).
  Future<bool> checkNotificationsEnabled() async {
    try {
      if (Platform.isIOS) return (await _ios?.checkPermissions())?.isEnabled ?? false;
      if (Platform.isAndroid) return await Permission.notification.isGranted;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Hatırlatma takviminin kimlikleri (bkz. ReminderPlanner). Eski sürümün haftalık
  /// yedi bildirimi de bu aralıktadır; takvim kurulurken silinir.
  static const reminderIds = (40, 63);
  static const legacyIds = [0, 1];

  /// Dokunulan bildirimin açacağı sekmenin adı; ana ekran okuyunca boşaltır.
  static final ValueNotifier<String?> opened = ValueNotifier(null);

  Future<void> cancelReminders() async {
    for (var id = reminderIds.$1; id <= reminderIds.$2; id++) {
      await cancelReminder(id);
    }
  }

  /// Tek seferlik bildirim; tam zamanlı alarm izni gerektirmez.
  Future<bool> schedule(
    int id, {
    required DateTime at,
    required String title,
    required String body,
    required String channelName,
    String? tab,
  }) async {
    try {
      if (!_isInitialized) return false;
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        // Cihaz saatindeki an, saat dilimi bilgisinden bağımsız olarak doğru anı verir.
        tz.TZDateTime.from(at, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'evenly_journey',
            channelName,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: tab,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancelReminder(int notificationId) async {
    try {
      await _plugin.cancel(notificationId);
    } catch (_) {}
  }

  Future<void> cancelAllReminders() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
