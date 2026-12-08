import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../coach/application/live_coach_controller.dart';
import '../../coach/engine/cue_manager.dart';
import '../../coach/engine/movement_analyzer.dart';
import '../../coach/engine/movement_spec.dart';
import '../../coach/ui/live_coach_screen.dart';
import '../application/session_player_controller.dart';
import 'body_labels.dart';
import 'exercise_media.dart';

/// Seans oynatıcısının kamera koçlu düzeni: üstte kamera (seans boyunca açık
/// kalır), altta hareket adı, sayaç ve koçun yönergesi.
///
/// Dinlenmede ve hazırlıkta kameranın üstüne sıradaki hareketin görseli ve
/// pozisyon bilgisi (önden/yandan) biner; kişi yerini alırken kamera onu
/// görmeye devam eder.
class SessionCoachView extends StatelessWidget {
  final SessionPlayerController player;
  final LiveCoachController coach;

  /// Bu hareket kamerayla izleniyor mu (nefes vb. hareketlerde hayır).
  final bool tracked;
  final String lang;
  final VoidCallback onCameraCreated;
  final VoidCallback onSwitchCamera;
  final Widget controls;
  final Widget counter;

  const SessionCoachView({
    super.key,
    required this.player,
    required this.coach,
    required this.tracked,
    required this.lang,
    required this.onCameraCreated,
    required this.onSwitchCamera,
    required this.controls,
    required this.counter,
  });

  @override
  Widget build(BuildContext context) {
    final c = player;
    final ex = c.item.exercise;
    final isWork = c.phase == PlayerPhase.work;
    final cover = !isWork || !tracked;
    final state = coach.paused ? CoachState.paused : (coach.output?.state ?? CoachState.searching);
    final active = tracked && isWork && state == CoachState.active;
    final view = coach.spec.view == CameraView.side ? 'side' : 'front';

    const pad = EdgeInsets.symmetric(horizontal: EvenlySpace.page);
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: pad,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CoachCameraLayer(c: coach, native: true, onCreated: onCameraCreated),
                  if (cover)
                    ColoredBox(
                      color: EvenlyColors.background.withValues(alpha: 0.86),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(child: ExerciseMedia(exercise: ex, height: 220, animate: true)),
                            const SizedBox(height: 12),
                            if (tracked) ...[
                              Text('ev.player.coachNext'.tr().toUpperCase(), style: EvenlyText.overline.copyWith(color: EvenlyColors.coach)),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(view == 'side' ? Icons.switch_account_rounded : Icons.person_rounded, color: EvenlyColors.coach, size: 22),
                                  const SizedBox(width: 8),
                                  Flexible(child: Text('ev.view.$view'.tr(), style: EvenlyText.subheading, textAlign: TextAlign.center)),
                                ],
                              ),
                            ] else
                              Text('ev.player.coachNoCamera'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: const CircleBorder(),
                        child: IconButton(tooltip: 'ev.live.switchCamera'.tr(), onPressed: onSwitchCamera, icon: const Icon(Icons.cameraswitch_rounded, color: EvenlyColors.text)),
                      ),
                    ),
                  ),
                  if (tracked && isWork) Align(alignment: Alignment.bottomCenter, child: CoachWarningBadge(warning: coachWarningOf(coach))),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(ex.name.of(lang), style: EvenlyText.heading, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 8),
        Padding(padding: pad, child: counter),
        const SizedBox(height: 8),
        Padding(
          padding: pad,
          child: SizedBox(
            height: 110,
            child:
                active && coach.guide != null
                    ? CoachGuidePanel(step: coach.guide!, hint: coach.spec.hintKey != null ? 'ev.cue.${coach.spec.hintKey}'.tr() : ex.cue.of(lang))
                    : Center(child: Text(_message(c, state), style: EvenlyText.body.copyWith(color: EvenlyColors.text), textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis)),
          ),
        ),
        const SizedBox(height: 8),
        controls,
      ],
    );
  }

  String _message(SessionPlayerController c, CoachState state) {
    final ex = c.item.exercise;
    if (!tracked || c.phase != PlayerPhase.work) {
      return c.phase == PlayerPhase.rest && !c.restIsSideSwitch ? dosageLabel(c.dosage) : ex.cue.of(lang);
    }
    if (coach.stalled) return 'ev.live.cameraError'.tr();
    final show = coach.output?.show;
    if (show != null && show.kind != CueKind.rep) return cueText(show);
    if (state == CoachState.calibrating) return 'ev.cue.${coach.spec.startCue}'.tr();
    return 'ev.live.${state.name}'.tr();
  }
}
