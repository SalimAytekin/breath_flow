import 'dart:io' show Platform;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/intro/ev_intros.dart';
import '../engine/specs/specs.dart';
import '../application/coach_dev.dart';
import '../application/coach_support.dart';
import 'live_coach_screen.dart';
import '../../body/application/body_state.dart';
import '../../body/domain/body_models.dart';
import '../../body/ui/body_common.dart';

/// Kamera koçunu başlatma kuralları tek yerde.
///
/// Kamera koçlu hareketler ortak Dart motorunda ([CoachSpecs]) değerlendirilir;
/// native katman yalnızca landmark üretir. Doğruluk ölçütleri karşılanana kadar
/// tüm hareketler "Beta · doğrulanmadı"dır.
///
/// Erişim kuralı (2026-12-13 kararı): ücretsiz kullanıcının ilk 2 kamera
/// seansı, sonra 7 günde 1 seansı ücretsiz; premium sınırsız. Hak, kamera
/// kişiyi takip etmeye başlayınca oturum başına bir kez harcanır
/// ([CoachAccess.claim]).
///
/// Eski native akış (ExerciseCoachingActivity + NeckSideBendAnalyzer) referans
/// olarak kodda duruyor ama buradan açılmıyor; bkz. docs/coach/ARCHITECTURE.md.
abstract final class CoachLauncher {
  /// iOS kamera köprüsü (ios/Runner/Evenly/EvenlyPoseCamera.swift) Mac'te derlendi
  /// ve iPhone'a kuruldu. Kamera/iskelet/sayım kontrol listesi henüz tamamlanmadı.
  /// Varsayılan açık; sorun çıkarsa kod değiştirmeden kapatılır:
  /// `--dart-define=EVENLY_IOS_COACH=false`. Bkz. docs/review/AI_COACH_SYSTEM_AUDIT.md.
  static const iosBridgeEnabled = bool.fromEnvironment('EVENLY_IOS_COACH', defaultValue: true);

  /// Testlerde platformu sabitlemek için ('android' / 'ios' / null = gerçek).
  @visibleForTesting
  static String? debugPlatform;

  static bool platformSupported(Exercise e) {
    final p = e.camera.platforms;
    if (p.isEmpty) return false;
    final forced = debugPlatform;
    if (forced != null) return p.contains(forced) && (forced != 'ios' || iosBridgeEnabled);
    if (kIsWeb) return false;
    return (Platform.isAndroid && p.contains('android')) || (Platform.isIOS && iosBridgeEnabled && p.contains('ios'));
  }

  /// Bu cihazda kamera koçuyla açılabilir mi. Tek kaynak: [coachSupportOf]
  /// (durum, analiz tanımı, Guided istisnaları ve platform). Üyelik ayrı.
  static bool isAvailable(Exercise e) => coachSupportOf(e) == CoachSupport.available;

  static Future<void> start(BuildContext context, Exercise e) async {
    final spec = CoachSpecs.byAnalyzerKey(e.camera.analyzerKey);
    if (!isAvailable(e) || spec == null) return;
    final beta = e.camera.status != CameraStatus.validated;
    final access = context.read<CoachAccess>();
    final premium = context.read<EvenlyAccess>().isPremium;
    if (!access.canTryMove(premium)) {
      // Tek hareket denemeleri bitti (tam seans kamera hakkından ayrıdır):
      // kamera koçunu öne çıkaran premium ekranı.
      showEvenlyPremium(context, source: 'coach');
      return;
    }
    await CoachDevSettings.instance.load();
    if (!context.mounted) return;
    // İlk kamera kullanımında kısa kurulum ve gizlilik (bir kez).
    await EvTabIntros.maybeShowCamera(context);
    if (!context.mounted) return;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: EvenlyColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => _BetaSheet(allowance: premium ? null : coachMovesText(access, false), free: false),
    );
    if (ok != true || !context.mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => CoachSetupScreen(exercise: e, spec: spec, beta: beta, creditSessionId: newCoachSessionId())));
  }
}

class _BetaSheet extends StatelessWidget {
  final String? allowance;
  final bool free;
  const _BetaSheet({this.allowance, this.free = true});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: EvenlyColors.line, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 18),
            Text('ev.coach.betaTitle'.tr(), style: EvenlyText.heading),
            const SizedBox(height: 8),
            Text('ev.coach.betaBody'.tr(), style: EvenlyText.body),
            const SizedBox(height: 12),
            EvMeta(Icons.lock_outline_rounded, 'ev.coach.privacyShort'.tr(), color: EvenlyColors.textBody),
            if (free) ...[
              const SizedBox(height: 8),
              EvMeta(Icons.card_giftcard_rounded, 'ev.coach.betaFree'.tr(), color: EvenlyColors.coach),
            ],
            if (allowance != null) ...[
              const SizedBox(height: 8),
              EvMeta(Icons.confirmation_number_outlined, allowance!, color: EvenlyColors.coach),
            ],
            const SizedBox(height: 20),
            EvButton('ev.coach.startBeta'.tr(), kind: EvButtonKind.coach, onPressed: () => Navigator.pop(context, true)),
            const SizedBox(height: 6),
            EvButton('ev.common.cancel'.tr(), kind: EvButtonKind.ghost, onPressed: () => Navigator.pop(context, false)),
          ],
        ),
      ),
    );
  }
}
