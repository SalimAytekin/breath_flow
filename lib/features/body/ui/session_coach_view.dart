import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../coach/application/coach_guide.dart';
import '../../coach/application/live_coach_controller.dart';
import '../../coach/engine/cue_manager.dart';
import '../../coach/engine/movement_analyzer.dart';
import '../../coach/engine/movement_spec.dart';
import '../../coach/ui/coach_debug_panel.dart';
import '../../coach/ui/coach_stage.dart';
import '../../coach/ui/live_coach_screen.dart';
import '../application/session_player_controller.dart';
import 'how_to.dart' show PlayerChip;
import 'player_picture.dart';
import 'player_picture_reps.dart';
import 'session_player_view.dart';

/// Seansın kamera koçlu oynatıcısı; telefon yerde, kişi yaklaşık 2 metre uzakta.
///
/// Üstte koyu şerit: sayaç, hareket ve tek komut. Form uyarısında komut satırı boydan boya
/// amber olur. Altta kamerasız oynatıcının kontrol paneli. Kamera ikisinin arasındadır:
/// üstüne şerit binmez, baş ve ayaklar kapanmaz. Çevresindeki ışık takip durumudur
/// (nane: izleniyor, amber: yerini ayarla, kırmızı: kayıp).
///
/// Dinlenmede ve kamerasız harekette kamerasız oynatıcının görünümü öne gelir. Kamera
/// arkada açık kalır; dinlenmenin son saniyelerinde yer almak için yeniden görünür.
class SessionCoachView extends StatelessWidget {
  final SessionPlayerController player;
  final LiveCoachController coach;

  /// Bu hareket kamerayla izleniyor mu (nefes vb. hareketlerde hayır).
  final bool tracked;
  final String lang;
  final bool voiceOn;
  final VoidCallback onCameraCreated;
  final VoidCallback onSwitchCamera;
  final VoidCallback onPause;
  final VoidCallback onVoice;
  final VoidCallback onCoachOff;
  final OpenLoad? onLoad;
  final VoidCallback? onSkipBlock;
  final VoidCallback? onHowTo;

  const SessionCoachView({
    super.key,
    required this.player,
    required this.coach,
    required this.tracked,
    required this.lang,
    required this.voiceOn,
    required this.onCameraCreated,
    required this.onSwitchCamera,
    required this.onPause,
    required this.onVoice,
    required this.onCoachOff,
    this.onLoad,
    this.onSkipBlock,
    this.onHowTo,
  });

  /// Dinlenmenin son saniyeleri: kişi kendini görüp yerini alır.
  static const placeSeconds = 5;

  bool get _isWork => player.phase == PlayerPhase.work;
  bool get _resting =>
      player.phase == PlayerPhase.rest &&
      !player.restIsSideSwitch &&
      !player.waitingForCoach &&
      player.remaining > placeSeconds;
  CoachState get _state => coach.paused || player.paused ? CoachState.paused : (coach.output?.state ?? CoachState.searching);

  /// Takip durumunun söylendiği anlar.
  bool get _watching => _isWork || player.waitingForCoach;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context), pad = MediaQuery.paddingOf(context);
    final tall = size.height >= 760;
    final bar = tall ? SessionPlayerView.barHeight : 44.0;
    final number = tall ? (size.height * 0.125).clamp(92.0, 118.0) : 84.0;
    final command = tall ? (size.height * 0.085).clamp(62.0, 80.0) : 0.0;
    final strip = pad.top + bar + number + command + CoachMeter.height;
    final panel = SessionPlayerView.panelHeight(context);
    final bottom = SessionPlayerView.panelBottom(context);
    final under = bottom + panel + 8;
    final covered = _resting || !tracked;
    return ColoredBox(
      color: coachDark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            top: strip,
            bottom: under,
            // Görüntü 3:4'tür ve alanı doldurur: kısa ekranda alan daralır ki baş ve ayaklar kesilmesin.
            child: LayoutBuilder(
              builder: (context, box) {
                final width = math.min(box.maxWidth, box.maxHeight * 0.75 * 1.12);
                final pose = !covered && !_isWork ? (tall ? 148.0 : math.min(116.0, width * 0.36)) : 0.0;
                return Center(
                  child: SizedBox(
                    width: width,
                    height: box.maxHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CoachLight(
                          color: tracked && _watching ? coachLightOf(_state) : null,
                          child: ClipRect(child: CoachCameraLayer(c: coach, native: true, onCreated: onCameraCreated)),
                        ),
                        Positioned(left: 14, top: 14, child: CoachModelBadge(c: coach)),
                        // Kameradan çıkış yazılıdır: küçük simgeyi ilk kez gelen kişi bulamadı.
                        if (!covered)
                          Positioned(
                            right: 10,
                            top: 8,
                            child: MediaQuery.withClampedTextScaling(
                              maxScaleFactor: 1.3,
                              child: PlayerChip('ev.live.noCamera'.tr(), icon: Icons.videocam_off_rounded, onTap: onCoachOff),
                            ),
                          ),
                        if (pose > 0) Positioned(left: 14, bottom: 14, child: _PoseCard(player: player, width: pose)),
                        if (!covered && _watching)
                          Positioned(
                            left: 14 + pose + 8,
                            right: 14,
                            bottom: 14,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.bottomRight,
                              child: CoachStatePill(text: 'ev.live.${_state.name}'.tr(), color: coachLightOf(_state) ?? GlassColors.textSoft),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (!covered) ...[
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: strip,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.15,
                child: Padding(
                  padding: EdgeInsets.only(top: pad.top),
                  child: Column(
                    children: [
                      SizedBox(height: bar, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: _bar())),
                      Expanded(child: _strip(tall: tall, number: number, command: command)),
                      CoachMeter(value: _meter, color: _meterColor),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: bottom,
              height: panel,
              child: PlayerPanel(
                onPause: onPause,
                left: onHowTo != null ? PlayerAction('ev.player.howTo'.tr(), onHowTo!) : PlayerAction.sound(on: voiceOn, onTap: onVoice),
                right: PlayerAction(
                  _isWork ? (player.isReps ? 'ev.player.doneSet'.tr() : 'ev.player.skip'.tr()) : 'ev.player.startNow'.tr(),
                  player.skip,
                ),
              ),
            ),
          ],
          if (covered)
            SessionPlayerView(
              player: player,
              lang: lang,
              voiceOn: voiceOn,
              coachAvailable: true,
              coachOn: true,
              onPause: onPause,
              onVoice: onVoice,
              onCoach: onCoachOff,
              onLoad: onLoad,
              onSkipBlock: onSkipBlock,
              onHowTo: onHowTo,
            ),
        ],
      ),
    );
  }

  Widget _bar() {
    Widget icon(IconData i, String tip, VoidCallback onTap, {bool dim = false}) =>
        IconButton(tooltip: tip, onPressed: onTap, icon: Icon(i, size: 26, color: dim ? GlassColors.textSoft : EvenlyColors.text));
    return Row(
      children: [
        SizedBox(width: 96, child: Align(alignment: Alignment.centerLeft, child: icon(Icons.close_rounded, 'ev.player.pause'.tr(), onPause))),
        Expanded(
          child: PlayerStep(player, onSkipBlock: onSkipBlock),
        ),
        SizedBox(
          width: 96,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onHowTo != null) icon(voiceOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, 'ev.player.voice'.tr(), onVoice, dim: !voiceOn),
              icon(Icons.cameraswitch_rounded, 'ev.live.switchCamera'.tr(), onSwitchCamera),
            ],
          ),
        ),
      ],
    );
  }

  GuideStep? get _guide => _isWork && _state == CoachState.active ? coach.guide : null;

  double get _meter {
    if (_watching && _state == CoachState.calibrating) return coach.output?.calibrationProgress ?? 0;
    return _guide?.progress ?? 0;
  }

  Color get _meterColor {
    if (_state == CoachState.calibrating) return GlassColors.amber;
    return GlassColors.mint;
  }

  /// Tek komut: şu an yapılacak şey. Konum sorunu her şeyin önündedir.
  String get _command {
    final guide = _guide;
    if (guide != null) return 'ev.cue.${guide.key}'.tr();
    if (_watching) {
      if (coach.stalled) return 'ev.live.cameraError'.tr();
      if (_state == CoachState.calibrating) return 'ev.cue.${coach.spec.startCue}'.tr();
      final show = coach.output?.show;
      if (show != null && show.kind == CueKind.positioning) return cueAction(show);
      if (_state == CoachState.lost || !_isWork) return 'ev.cue.issue.notVisible'.tr();
      if (show != null && show.kind != CueKind.rep) return cueAction(show);
      return 'ev.live.${_state.name}'.tr();
    }
    return coach.spec.view == CameraView.side ? 'ev.view.side'.tr() : 'ev.view.front'.tr();
  }

  Widget _strip({required bool tall, required double number, required double command}) {
    final c = player;
    final reps = _isWork && c.isReps;
    final warning = _isWork ? coachWarningOf(coach) : null;
    final count =
        c.waitingForCoach
            ? ExcludeSemantics(child: Icon(Icons.accessibility_new_rounded, size: number * 0.82, color: GlassColors.amber))
            : reps
            ? PlayerNumber('${c.reps}', number, unit: '/ ${c.target}')
            : PlayerNumber(
              playerClock(c.remaining),
              number,
              unit: c.remaining < 60 ? playerSecondsUnit() : null,
              color: !_isWork ? GlassColors.amber : (c.workTimePaused ? GlassColors.textSoft : EvenlyColors.text),
            );
    final say = CoachCommand(
      warning == null ? _command : cueAction(warning),
      guide: warning == null ? _guide : null,
      warning: warning != null,
      lines: tall ? 2 : 4,
    );
    final about = CoachAbout(
      status:
          _isWork
              ? null
              : (c.restIsSideSwitch && c.phase == PlayerPhase.rest
                      ? 'ev.player.switchSide'
                      : c.phase == PlayerPhase.rest
                      ? 'ev.player.next'
                      : 'ev.player.getReady')
                  .tr(),
      name: c.item.exercise.name.of(lang),
      set: _isWork && c.workTimePaused ? 'ev.player.timePaused'.tr() : playerSetLine(c, lang),
      sides: _guide?.sides,
    );
    if (tall) {
      return Column(
        children: [
          SizedBox(
            height: number,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Flexible(flex: 6, child: Align(alignment: Alignment.centerLeft, child: count)),
                  const SizedBox(width: 14),
                  Expanded(flex: 5, child: about),
                ],
              ),
            ),
          ),
          Expanded(child: say),
        ],
      );
    }
    // Kısa ekran: komut sayacın yanında; yer kameraya kalır. Hareketin adı hazırlıkta söylenir.
    return Row(
      children: [
        const SizedBox(width: 14),
        Flexible(flex: 4, child: Align(alignment: Alignment.centerLeft, child: count)),
        const SizedBox(width: 8),
        Expanded(flex: 6, child: _isWork || c.waitingForCoach ? say : Padding(padding: const EdgeInsets.only(right: 14), child: about)),
      ],
    );
  }
}

/// Yer alırken sıradaki poz, kameranın köşesinde.
class _PoseCard extends StatelessWidget {
  final SessionPlayerController player;
  final double width;
  const _PoseCard({required this.player, required this.width});

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: width / PlayerPicture.aspect,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xFF364E43),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x66FFFFFF)),
    ),
    child: PlayerPicture(exercise: player.item.exercise, tint: const Color(0xFF7A9F8B), animate: !player.paused, pace: picturePace(player)),
  );
}
