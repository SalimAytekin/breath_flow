import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../access/evenly_access.dart';
import 'evenly_paywall.dart';

/// Tanıtım premium ekranı: kullanıcı kişisel programını (yolculuk ön
/// izlemesi) gördükten sonra BİR KEZ gösterilir.
///
/// - Ön izlemeden seansa başlamadan geri dönünce hemen,
/// - doğrudan seansa başladıysa egzersizi bölmemek için bir sonraki açılışta
///   ana ekranda gösterilir. Seans sonunda otomatik gösterilmez.
abstract final class IntroPaywall {
  /// Eski sürümle aynı anahtar: daha önce görenlere tekrar gösterilmez.
  static const shownKey = 'evenly_intro_paywall_shown_v1';
  static const planSeenKey = 'evenly_plan_seen_v1';

  static Future<void> markPlanSeen() async {
    final p = await SharedPreferences.getInstance();
    if (p.getBool(planSeenKey) != true) await p.setBool(planSeenKey, true);
  }

  /// Plan görüldüyse ve henüz gösterilmediyse açar.
  static Future<void> maybeShow(BuildContext context) async {
    final p = await SharedPreferences.getInstance();
    if (p.getBool(planSeenKey) != true || p.getBool(shownKey) == true) return;
    if (!context.mounted || context.read<EvenlyAccess>().isPremium) return;
    await p.setBool(shownKey, true);
    if (!context.mounted) return;
    await EvenlyPaywall.open(context, source: 'intro');
  }
}
