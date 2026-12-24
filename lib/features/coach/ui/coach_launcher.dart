import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/intro/ev_intros.dart';
import '../../../evenly/widgets/evenly_widgets.dart' show EvPageRoute;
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
    await EvTabIntros.maybeShowCamera(context, e);
    if (!context.mounted) return;
    await Navigator.of(context)
        .push(EvPageRoute(builder: (_) => CoachSetupScreen(exercise: e, spec: spec, beta: beta, creditSessionId: newCoachSessionId())));
  }
}
