import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

/// Antrenman günü hatırlatmaları (yerel bildirim). Metin çağıran tarafta çevrilir.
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
      _isInitialized = await _plugin.initialize(settings) != false;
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

  static const journeyReminderId = 40;

  /// Antrenman günü hatırlatmaları 40..46 kimliklerini kullanır (gün başına bir).
  static const journeyReminderIds = [40, 41, 42, 43, 44, 45, 46];
  static const legacyIds = [0, 1];

  Future<void> cancelJourneyReminders() async {
    for (final id in journeyReminderIds) {
      await cancelReminder(id);
    }
  }

  /// Her hafta aynı gün ve saatte; tam zamanlı alarm izni gerektirmez.
  Future<bool> scheduleWeeklyJourneyReminder({
    int id = journeyReminderId,
    required DateTime firstAt,
    required String title,
    required String body,
    required String channelName,
  }) async {
    try {
      if (!_isInitialized || !await checkNotificationsEnabled()) return false;
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        // Cihaz saatindeki an, saat dilimi bilgisinden bağımsız olarak doğru anı verir.
        tz.TZDateTime.from(firstAt, tz.local),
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
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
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
