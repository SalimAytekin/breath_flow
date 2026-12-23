import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../access/evenly_access.dart';
import '../account/guest_mode.dart';
import 'evenly_paywall.dart';

/// Tanıtım premium ekranı (UX V2 §4): kullanıcı İLK BAŞARILI TAM antrenman
/// sonucunu gördükten sonra BİR KEZ gösterilir.
///
/// - Yarım seans, teknik kesinti, güvenlik durdurması, kısa nefes denemesi ya da
///   tek hareket denemesi tetiklemez.
/// - Önizlemeden geri dönüşte artık gösterilmez.
/// - Sonuç görüldü ama teklif açılamadıysa (ör. uygulama kapandı) bir sonraki
///   açılışta ana ekranda bir kez gösterilir.
/// - Eski "gösterildi" bayrağı korunur: daha önce görenler tekrar görmez.
///   Elle Premium erişimi ve kilitler değişmedi.
abstract final class IntroPaywall {
  /// Eski sürümle aynı anahtar: daha önce görenlere tekrar gösterilmez.
  static const shownKey = 'evenly_intro_paywall_shown_v1';

  /// Eski sürümde plan önizlemesi görülünce yazılırdı; artık tetiklemez (okunmaz).
  static const planSeenKey = 'evenly_plan_seen_v1';

  /// Bu çalışmada hesap ekranı açıldı (yalnız bellekte).
  static bool accountStepSeen = false;

  /// İlk başarılı tam antrenman sonucu görüldü.
  static const firstResultKey = 'evenly_first_full_result_v1';

  /// Tam antrenman sonucu mu: sonuna kadar yapıldı, kaydedilecek kadar uzun,
  /// güvenlik nedeniyle durdurulmadı ve gerçek bir seans (en az 3 adım).
  static bool qualifies({required bool full, required bool counts, required bool safetyStop, required int items}) =>
      full && counts && !safetyStop && items >= 3;

  static Future<void> markFirstFullResult() async {
    final p = await SharedPreferences.getInstance();
    if (p.getBool(firstResultKey) != true) await p.setBool(firstResultKey, true);
  }

  /// İlk tam sonuç görüldüyse ve henüz gösterilmediyse açar (Premium değilse).
  ///
  /// Misafire açılmaz (satın alma hesap ister). [atLaunch]: ana ekran açılışı;
  /// bu çalışmada hesap adımı görüldüyse ([accountStepSeen]) teklif bir sonraki
  /// açılışa ya da antrenman sonucuna kalır: iki zorunlu ekran üst üste binmez.
  static Future<void> maybeShow(BuildContext context, {bool atLaunch = false}) async {
    if (GuestMode.isGuest(context) || (atLaunch && accountStepSeen)) return;
    final p = await SharedPreferences.getInstance();
    if (p.getBool(firstResultKey) != true || p.getBool(shownKey) == true) return;
    if (!context.mounted || context.read<EvenlyAccess>().isPremium) return;
    await p.setBool(shownKey, true);
    if (!context.mounted) return;
    await EvenlyPaywall.open(context, source: 'intro');
  }
}
