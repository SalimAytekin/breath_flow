import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../coach/application/live_coach_controller.dart';
import '../../coach/engine/cue_manager.dart';
import '../../coach/engine/movement_analyzer.dart';
import '../../coach/engine/movement_spec.dart';
import '../../coach/ui/live_coach_screen.dart';
import '../application/session_player_controller.dart';
import 'body_labels.dart';
import 'exercise_media.dart';
import 'package:breathe_flow/utils/locale_case.dart';

/// Seansın kamera koçlu oynatıcısı. AI Koç'un canlı ekranıyla aynı tasarım:
/// tam ekran kamera, köşelerde küçük kontroller, altta sabit yükseklikte
/// yönerge paneli (hedef göstergesi) ve sayaç.
///
/// Seansa özel eklemeler: üstte seans ilerlemesi ve set/taraf etiketi.
/// Dinlenme/hazırlıkta kameranın üstüne sıradaki hareket ve pozisyonu biner;
/// kamera kapanmaz, kişi yerini alırken onu görmeye devam eder.
class SessionCoachView extends StatelessWidget {
  final SessionPlayerController player;
  final LiveCoachController coach;

  /// Bu hareket kamerayla izleniyor mu (nefes vb. hareketlerde hayır).
  final bool tracked;
  final String lang;
  final bool voiceOn;

  /// Nefes hareketinde kameranın yerine gösterilecek nefes görseli.
  final Widget? breath;
  final VoidCallback onCameraCreated;
  final VoidCallback onSwitchCamera;
  final VoidCallback onPause;
  final VoidCallback onVoice;
  final VoidCallback onCoachOff;

  const SessionCoachView({
    super.key,
    required this.player,
    required this.coach,
    required this.tracked,
    required this.lang,
    required this.voiceOn,
    this.breath,
    required this.onCameraCreated,
    required this.onSwitchCamera,
    required this.onPause,
    required this.onVoice,
    required this.onCoachOff,
  });

  static const double guideH = 122;
  static const double controlsH = 60;

  CoachState get _state => coach.paused || player.paused ? CoachState.paused : (coach.output?.state ?? CoachState.searching);
  bool get _isWork => player.phase == PlayerPhase.work;

  @override
  Widget build(BuildContext context) {
    // Kamera hep görünür (kişi kendini görüp yerini alır); yalnız kamerasız
    // harekette (nefes vb.) görsel kameranın yerini alır.
    final cover = !tracked;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25);
    final k = scaler.scale(1);
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: scaler),
      child: ColoredBox(
        color: Colors.black,
        child: Column(children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              ClipRect(child: CoachCameraLayer(c: coach, native: true, onCreated: onCameraCreated)),
              if (cover) _Cover(player: player, coach: coach, tracked: tracked, lang: lang, breath: breath),
              if (tracked && !_isWork)
                Align(alignment: Alignment.bottomLeft, child: _NextCard(player: player, coach: coach)),
              Align(alignment: Alignment.topCenter, child: _top(context)),
              if (tracked && _isWork) Align(alignment: Alignment.bottomCenter, child: CoachWarningBadge(warning: coachWarningOf(coach))),
              if (player.phase == PlayerPhase.rest && !player.restIsSideSwitch)
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: ActionChip(
                      backgroundColor: Colors.black.withValues(alpha: 0.55),
                      label: Text('ev.player.plus15'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.text)),
                      onPressed: () => player.addRest(15),
                    ),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(height: guideH * k, child: _guide(context)),
              const SizedBox(height: 6),
              SizedBox(height: controlsH * k, child: _controls(context)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _top(BuildContext context) {
    final c = player;
    final state = _state;
    final stateColor = switch (state) {
      CoachState.active => EvenlyColors.move,
      CoachState.calibrating => EvenlyColors.coach,
      CoachState.lost || CoachState.searching => EvenlyColors.danger,
      _ => EvenlyColors.breath,
    };
    final setParts = <String>[
      if (c.item.sets > 1) 'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${c.item.sets}']),
      if (c.dosage.perSide) 'ev.player.side'.tr(args: ['${c.side + 1}']),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          CoachRound(icon: Icons.close_rounded, onTap: onPause, label: 'ev.player.pause'.tr()),
          const SizedBox(width: 10),
          Expanded(
            child: Row(children: [
              for (var i = 0; i < c.items.length; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: i < c.itemIndex
                          ? EvenlyColors.coach
                          : i == c.itemIndex
                              ? EvenlyColors.coach.withValues(alpha: 0.5)
                              : Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(width: 10),
          CoachRound(icon: voiceOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, onTap: onVoice, label: 'ev.player.voice'.tr()),
        ]),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              if (tracked && (_isWork || c.waitingForCoach)) CoachPill(text: 'ev.live.${state.name}'.tr(), color: stateColor),
              if (setParts.isNotEmpty) CoachPill(text: setParts.join(' · '), color: EvenlyColors.text),
            ]),
          ),
          CoachRound(icon: Icons.videocam_off_rounded, onTap: onCoachOff, label: 'ev.player.noCamera'.tr()),
          const SizedBox(width: 8),
          CoachRound(icon: Icons.cameraswitch_rounded, onTap: onSwitchCamera, label: 'ev.live.switchCamera'.tr()),
        ]),
      ]),
    );
  }

  Widget _guide(BuildContext context) {
    final c = player;
    final ex = c.item.exercise;
    final guide = tracked && _isWork && _state == CoachState.active ? coach.guide : null;
    if (guide != null) {
      return CoachGuidePanel(step: guide, hint: coach.spec.hintKey != null ? 'ev.cue.${coach.spec.hintKey}'.tr() : ex.cue.of(lang));
    }
    final String title;
    final String body;
    final calibrating = tracked && (_isWork || c.waitingForCoach) && _state == CoachState.calibrating;
    if (c.waitingForCoach) {
      final show = coach.output?.show;
      title = ex.name.of(lang);
      body = calibrating
          ? 'ev.cue.${coach.spec.startCue}'.tr()
          : (show != null && show.kind == CueKind.positioning ? cueText(show) : 'ev.player.waitingYou'.tr());
    } else if (c.phase == PlayerPhase.rest) {
      title = c.restIsSideSwitch ? 'ev.player.switchSide'.tr() : '${'ev.player.next'.tr()}: ${ex.name.of(lang)}';
      body = c.restIsSideSwitch ? ex.cue.of(lang) : dosageLabel(c.dosage);
    } else if (c.phase == PlayerPhase.ready) {
      title = ex.name.of(lang);
      body = 'ev.player.getReady'.tr();
    } else {
      title = ex.name.of(lang);
      body = _workMessage(ex.cue.of(lang));
    }
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(title, style: EvenlyText.subheading, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 6),
      Text(body, style: EvenlyText.body.copyWith(color: EvenlyColors.textBody), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
      if (calibrating) ...[
        const SizedBox(height: 10),
        EvProgressBar(coach.output?.calibrationProgress ?? 0, color: EvenlyColors.coach),
      ],
    ]);
  }

  String _workMessage(String cue) {
    if (!tracked) return cue;
    if (coach.stalled) return 'ev.live.cameraError'.tr();
    final show = coach.output?.show;
    if (show != null && show.kind != CueKind.rep) return cueText(show);
    if (_state == CoachState.calibrating) return 'ev.cue.${coach.spec.startCue}'.tr();
    return 'ev.live.${_state.name}'.tr();
  }

  Widget _controls(BuildContext context) {
    final c = player;
    final reps = _isWork && c.isReps;
    final value = reps ? '${c.reps}' : (c.waitingForCoach ? '…' : _fmt(c.remaining));
    final color = c.phase == PlayerPhase.rest ? EvenlyColors.breath : EvenlyColors.text;
    final label = reps
        ? 'ev.live.reps'.tr()
        : c.phase == PlayerPhase.rest
            ? 'ev.player.rest'.tr()
            : c.phase == PlayerPhase.ready
                ? 'ev.player.getReady'.tr()
                : 'ev.player.seconds'.tr();
    final sub = reps
        ? 'ev.live.target'.tr(args: ['${c.dosage.amount}'])
        : _isWork
            ? (c.workTimePaused && tracked ? 'ev.player.timePaused'.tr() : dosageLabel(c.dosage))
            : null;
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      // tekrar sayılınca sayı büyüyüp yerine oturur; süre her saniye yerinde
      // değişir. Yalnız yeni sayı çizilir: eskisi üstte kalıp karışmasın.
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        layoutBuilder: _onlyCurrent,
        transitionBuilder: (child, a) => ScaleTransition(scale: Tween(begin: 1.6, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)), child: child),
        child: Text(value, key: ValueKey(reps ? '${c.phase}$value' : '${c.phase}'), style: EvenlyText.counter.copyWith(fontSize: 44, height: 1, color: color)),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label, style: EvenlyText.overline.copyWith(color: EvenlyColors.text), maxLines: 1),
          if (sub != null) Text(sub, style: EvenlyText.caption.copyWith(color: EvenlyColors.text), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
      CoachRound(icon: Icons.pause_rounded, onTap: onPause, label: 'ev.player.pause'.tr()),
      const SizedBox(width: 10),
      SizedBox(
        width: 150,
        child: EvButton(
          _isWork ? (c.isReps ? 'ev.player.doneSet'.tr() : 'ev.player.skip'.tr()) : 'ev.player.startNow'.tr(),
          kind: EvButtonKind.coach,
          onPressed: c.skip,
        ),
      ),
    ]);
  }

  static Widget _onlyCurrent(Widget? current, List<Widget> previous) => current ?? const SizedBox.shrink();

  static String _fmt(int s) {
    if (s < 60) return '$s';
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

/// Dinlenme/hazırlıkta (ya da kamerasız harekette) kameranın üstüne binen
/// katman: sıradaki hareketin görseli ve kameraya göre pozisyonu.
class _Cover extends StatelessWidget {
  final SessionPlayerController player;
  final LiveCoachController coach;
  final bool tracked;
  final String lang;
  final Widget? breath;
  const _Cover({required this.player, required this.coach, required this.tracked, required this.lang, this.breath});

  @override
  Widget build(BuildContext context) {
    final ex = player.item.exercise;
    final view = coach.spec.view == CameraView.side ? 'side' : 'front';
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.82),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 110, 20, 16),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(child: breath ?? ExerciseMedia(exercise: ex, height: 260, animate: true)),
          const SizedBox(height: 14),
          if (tracked) ...[
            Text('ev.player.coachNext'.tr().upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.coach)),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(view == 'side' ? Icons.switch_account_rounded : Icons.person_rounded, color: EvenlyColors.coach, size: 24),
              const SizedBox(width: 8),
              Flexible(child: Text('ev.view.$view'.tr(), style: EvenlyText.subheading, textAlign: TextAlign.center)),
            ]),
          ] else if (breath == null)
            Text('ev.player.coachNoCamera'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

/// Hazırlık/dinlenmede kameranın köşesinde küçük kart: sıradaki hareketin
/// görseli ve kameraya göre duruş. Kamerayı kapatmaz.
class _NextCard extends StatelessWidget {
  final SessionPlayerController player;
  final LiveCoachController coach;
  const _NextCard({required this.player, required this.coach});

  @override
  Widget build(BuildContext context) {
    final view = coach.spec.view == CameraView.side ? 'side' : 'front';
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: EvenlyColors.coach.withValues(alpha: 0.6)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: ExerciseMedia(exercise: player.item.exercise, height: 100, animate: true)),
          const SizedBox(height: 6),
          Text('ev.player.coachNext'.tr().upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.coach, fontSize: 10)),
          const SizedBox(height: 2),
          Row(children: [
            Icon(view == 'side' ? Icons.switch_account_rounded : Icons.person_rounded, color: EvenlyColors.coach, size: 16),
            const SizedBox(width: 4),
            Expanded(child: Text('ev.view.$view'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.text), maxLines: 2)),
          ]),
        ]),
      ),
    );
  }
}
