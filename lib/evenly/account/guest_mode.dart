import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/session_builder.dart';
import '../../providers/auth_provider.dart';
import '../widgets/evenly_widgets.dart' show EvPageRoute;
import 'account_gate_screen.dart';

/// Hesapsız kullanım: ilk tam antrenman hesapsız yapılır, bir sonraki
/// antrenmanı başlatırken hesap istenir. Kayıtlar yalnız cihazdadır; Firebase'de
/// anonim hesap açılmaz.
///
/// Hesap istenmeyenler: Mind, hareket kütüphanesi, tek hareket denemesi, kısa
/// molalar, önizlemeler, başlangıç testi ve yarım kalan ilk antrenmana devam.
/// Premium kuralları ve ücretsiz hakların miktarı ([FreeTier]) değişmez.
abstract final class GuestMode {
  /// Bu cihazda hesapsız tamamlanan antrenman sayısı. Çıkışta silinmez.
  static const key = 'evenly_guest_workouts_v1';
  static const workouts = 1;

  /// En az bu kadar adımı olan seans antrenmandır (tek hareket denemesi değildir).
  static const minItems = 3;

  static bool isGuest(BuildContext context) => !(context.read<AuthProvider?>()?.isSignedIn ?? true);

  /// Yolculuk, çok haftalı program ya da özel seans. Kısa molalar sayılmaz.
  static bool isWorkout(BuildContext context, BuiltSession s) {
    if (s.items.length < minItems) return false;
    final id = s.programId;
    if (id == null || id == BodyProgress.journeyId) return true;
    return context.read<BodyContent>().program(id)?.isPlan ?? true;
  }

  static Future<int> done() async => (await SharedPreferences.getInstance()).getInt(key) ?? 0;

  /// Misafir tam bir antrenman bitirdi.
  static Future<void> record() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(key, (p.getInt(key) ?? 0) + 1);
  }

  /// Seans başlayabilir mi. Misafirin hakkı bittiyse hesap ekranını açar.
  static Future<bool> mayStart(BuildContext context, BuiltSession s) async {
    if (!isGuest(context) || !isWorkout(context, s)) return true;
    if (await done() < workouts) return true;
    if (context.mounted) await openGate(context, AccountPrompt.nextWorkout);
    return false;
  }

  static Future<void> openGate(BuildContext context, AccountPrompt prompt) =>
      Navigator.of(context).push(EvPageRoute(builder: (_) => AccountGateScreen(prompt: prompt)));
}
