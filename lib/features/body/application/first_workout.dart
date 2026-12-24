import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/analytics/analytics_service.dart';
import 'body_state.dart';

/// İlk antrenman hunisi: başladı, gerçekten bitti, erken bitirildi ayrı olaylar.
///
/// Cihaz başına: "başladı" ve "bitti" birer kez; erken bitirme, tamamlanana kadar
/// her seferinde. Daha önce tam antrenmanı olan (güncelleyen ya da hesabı geri
/// gelen) kullanıcıda hiçbiri gönderilmez. Durma nedeni (ağrı, güvenlik), zorluk
/// ve hareket adları gönderilmez.
abstract final class FirstWorkout {
  static const key = 'evenly_first_workout_v1'; // 1 başladı, 2 bitti

  static bool _never(BodyProgress p) => !p.history.any((r) => !r.isMind && r.full);

  static Future<void> started(BodyProgress progress, {required bool guest}) async {
    if (!_never(progress)) return;
    final p = await SharedPreferences.getInstance();
    if ((p.getInt(key) ?? 0) >= 1) return;
    await p.setInt(key, 1);
    _log('first_workout_start', {'guest': guest ? 1 : 0});
  }

  /// Sonuç, seans geçmişe yazılmadan önce bildirilir.
  static Future<void> ended(BodyProgress progress, {required bool full, required int seconds, required bool guest}) async {
    if (!_never(progress)) return;
    final p = await SharedPreferences.getInstance();
    if ((p.getInt(key) ?? 0) != 1) return;
    if (full) await p.setInt(key, 2);
    _log(full ? 'first_workout_complete' : 'first_workout_early_finish', {'duration_s': seconds, 'guest': guest ? 1 : 0});
  }

  /// Kaba kullanım basamağı (kullanıcı özelliği): Analytics'te "ilk antrenmandan
  /// sonra kaç kişi devam ediyor" sorusunu cevaplar.
  static void reportStage(BodyProgress p) {
    final n = p.history.where((r) => !r.isMind).length;
    final stage = n == 0 ? '0' : n == 1 ? '1' : n < 5 ? '2-4' : n < 10 ? '5-9' : '10+';
    AnalyticsService.instance.setUserProperty('workouts_done', stage);
  }

  static void _log(String name, Map<String, Object> params) => AnalyticsService.instance.logEvent(name, params);
}
