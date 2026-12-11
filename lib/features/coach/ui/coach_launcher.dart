import 'dart:io' show Platform;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/access/evenly_access.dart';
import '../engine/specs/specs.dart';
import '../application/coach_catalog.dart';
import '../application/coach_dev.dart';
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
/// Erişim kuralı: beta hareketler ücretsiz deneme hakkını HARCAMAZ ve premium
/// gerektirmez (henüz doğrulanmamış bir özellik için hak tüketmek adil değil).
/// Hak/premium kontrolü yalnızca doğrulanmış hareketlerde uygulanır.
///
/// Eski native akış (ExerciseCoachingActivity + NeckSideBendAnalyzer) referans
/// olarak kodda duruyor ama buradan açılmıyor; bkz. docs/coach/ARCHITECTURE.md.
abstract final class CoachLauncher {
  /// iOS kamera köprüsü (ios/Runner/Evenly/EvenlyPoseCamera.swift) Mac'te derlendi
  /// ve iPhone'a kuruldu. Kamera/iskelet/sayım kontrol listesi henüz tamamlanmadı.
  /// Varsayılan açık; sorun çıkarsa kod değiştirmeden kapatılır:
  /// `--dart-define=EVENLY_IOS_COACH=false`. Bkz. docs/review/AI_COACH_SYSTEM_AUDIT.md.
  static const iosBridgeEnabled = bool.fromEnvironment('EVENLY_IOS_COACH', defaultValue: true);

  static bool platformSupported(Exercise e) {
    if (kIsWeb) return false;
    final p = e.camera.platforms;
    if (p.isEmpty) return false;
    return (Platform.isAndroid && p.contains('android')) || (Platform.isIOS && iosBridgeEnabled && p.contains('ios'));
  }

  static bool isAvailable(Exercise e) {
    final s = e.camera.status;
    // Guided moddaki hareketler kamera koçuyla açılmaz (bkz. coachGuidedOverrides).
    return (s == CameraStatus.beta || s == CameraStatus.validated) &&
        CoachSpecs.byAnalyzerKey(e.camera.analyzerKey) != null &&
        coachModeOf(e) != CoachMode.guided &&
        platformSupported(e);
  }

  /// Bu hareket deneme hakkı tüketir mi? Yalnızca doğrulanmış hareketler.
  static bool consumesTrial(Exercise e) => e.camera.status == CameraStatus.validated;

  static Future<void> start(BuildContext context, Exercise e) async {
    final spec = CoachSpecs.byAnalyzerKey(e.camera.analyzerKey);
    if (!isAvailable(e) || spec == null) return;
    final beta = e.camera.status != CameraStatus.validated;
    final access = context.read<CoachAccess>();
    final premium = context.read<EvenlyAccess>().isPremium;
    if (consumesTrial(e) && !access.canStart(premium)) {
      showEvenlyPremium(context);
      return;
    }
    await CoachDevSettings.instance.load();
    if (!context.mounted) return;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: EvenlyColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => _BetaSheet(remaining: premium || !consumesTrial(e) ? null : access.remaining, free: beta),
    );
    if (ok != true || !context.mounted) return;
    if (consumesTrial(e)) await access.consume(premium);
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => CoachSetupScreen(exercise: e, spec: spec, beta: beta)));
  }
}

class _BetaSheet extends StatelessWidget {
  final int? remaining;
  final bool free;
  const _BetaSheet({this.remaining, this.free = true});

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
            EvTag('ev.camera.beta'.tr(), color: EvenlyColors.coach),
            const SizedBox(height: 10),
            Text('ev.coach.betaTitle'.tr(), style: EvenlyText.heading),
            const SizedBox(height: 8),
            Text('ev.coach.betaBody'.tr(), style: EvenlyText.body),
            const SizedBox(height: 12),
            EvMeta(Icons.lock_outline_rounded, 'ev.coach.privacyShort'.tr(), color: EvenlyColors.textBody),
            if (free) ...[
              const SizedBox(height: 8),
              EvMeta(Icons.card_giftcard_rounded, 'ev.coach.betaFree'.tr(), color: EvenlyColors.coach),
            ],
            if (remaining != null) ...[
              const SizedBox(height: 8),
              EvMeta(Icons.confirmation_number_outlined, 'ev.coach.trialsLeft'.tr(args: ['$remaining']), color: EvenlyColors.coach),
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
