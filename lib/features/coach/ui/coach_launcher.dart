import 'dart:io' show Platform;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../providers/premium_provider.dart';
import '../../ai_fitness/models/exercise_config.dart';
import '../../ai_fitness/screens/positioning_guide_screen.dart';
import '../../body/application/body_state.dart';
import '../../body/domain/body_models.dart';
import '../../body/ui/body_common.dart';

/// Kamera koçunu başlatma kuralları tek yerde.
///
/// Şu an gerçek analizörü olan tek hareket boyun yana eğmedir (Android, native
/// ML Kit). O da doğruluk ölçütleri karşılanana kadar "Beta · doğrulanmadı"
/// olarak gösterilir. Diğer hareketler "Geliştiriliyor"dur ve başlatılamaz.
abstract final class CoachLauncher {
  static bool platformSupported(Exercise e) {
    if (kIsWeb) return false;
    final p = e.camera.platforms;
    if (p.isEmpty) return false;
    return (Platform.isAndroid && p.contains('android')) || (Platform.isIOS && p.contains('ios'));
  }

  static bool isAvailable(Exercise e) {
    final s = e.camera.status;
    return (s == CameraStatus.beta || s == CameraStatus.validated) && e.camera.analyzerKey != null && platformSupported(e);
  }

  static ExerciseConfig? _configFor(String analyzer) => switch (analyzer) {
        'neckmovement' || 'neck_side_bend' || 'neck_lateral_flexion' => ExerciseConfig.neckMovement(),
        _ => null,
      };

  static Future<void> start(BuildContext context, Exercise e) async {
    final config = _configFor(e.camera.analyzerKey ?? '');
    if (!isAvailable(e) || config == null) return;
    final access = context.read<CoachAccess>();
    final premium = context.read<PremiumProvider>().isPremiumUser;
    if (!access.canStart(premium)) {
      showEvenlyPremium(context);
      return;
    }
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: EvenlyColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => _BetaSheet(remaining: premium ? null : access.remaining),
    );
    if (ok != true || !context.mounted) return;
    await access.consume(premium);
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => PositioningGuideScreen(config: config)));
  }
}

class _BetaSheet extends StatelessWidget {
  final int? remaining;
  const _BetaSheet({this.remaining});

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
