import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart' show evReduceMotion;
import '../../coach/application/coach_guide.dart';
import '../../coach/application/live_coach_controller.dart';
import '../../coach/engine/cue_manager.dart';
import '../../coach/engine/movement_analyzer.dart';
import '../../coach/engine/movement_spec.dart';
import '../../coach/ui/live_coach_screen.dart';
import '../application/session_player_controller.dart';
import 'player_picture.dart';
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
  });

  /// Dinlenmenin son saniyeleri: kişi kendini görüp yerini alır.
  static const placeSeconds = 5;

  bool get _isWork => player.phase == PlayerPhase.work;
  bool get _resting => player.phase == PlayerPhase.rest && !player.restIsSideSwitch && !player.waitingForCoach && player.remaining > placeSeconds;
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
    final strip = pad.top + bar + number + command + _Meter.height;
    final panel = SessionPlayerView.panelHeight(context);
    final bottom = SessionPlayerView.panelBottom(context);
    final under = bottom + panel + 8;
    final covered = _resting || !tracked;
    return ColoredBox(
      color: _dark,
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
                        _Light(
                          color: tracked && _watching ? _light(_state) : null,
                          child: ClipRect(child: CoachCameraLayer(c: coach, native: true, onCreated: onCameraCreated)),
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
                              child: _StatePill(text: 'ev.live.${_state.name}'.tr(), color: _light(_state) ?? GlassColors.textSoft),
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
                      _Meter(value: _meter, color: _meterColor),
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
                left: PlayerAction.sound(on: voiceOn, onTap: onVoice),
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
            ),
        ],
      ),
    );
  }

  static const _dark = Color(0xFF0A1410);

  static Color? _light(CoachState s) => switch (s) {
    CoachState.active => GlassColors.mint,
    CoachState.lost => const Color(0xFFE8705A),
    CoachState.paused => null,
    _ => GlassColors.amber,
  };

  Widget _bar() {
    Widget icon(IconData i, String tip, VoidCallback onTap) =>
        IconButton(tooltip: tip, onPressed: onTap, icon: Icon(i, size: 26, color: EvenlyColors.text));
    return Row(
      children: [
        SizedBox(width: 96, child: Align(alignment: Alignment.centerLeft, child: icon(Icons.close_rounded, 'ev.player.pause'.tr(), onPause))),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('ev.player.step'.tr(args: ['${player.itemIndex + 1}', '${player.items.length}']), style: GlassType.strong(16)),
          ),
        ),
        icon(Icons.cameraswitch_rounded, 'ev.live.switchCamera'.tr(), onSwitchCamera),
        icon(Icons.videocam_rounded, 'ev.player.coachToggle'.tr(), onCoachOff),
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

  /// Tamamı sesle söylenir; ekranda uzaktan okunacak yalnız yapılacak iş yazar.
  static String _said(Cue cue) => cue.key == 'personChanged' ? cueText(cue).split('. ').last : cueText(cue);

  /// Tek komut: şu an yapılacak şey. Konum sorunu her şeyin önündedir.
  String get _command {
    final guide = _guide;
    if (guide != null) return 'ev.cue.${guide.key}'.tr();
    if (_watching) {
      if (coach.stalled) return 'ev.live.cameraError'.tr();
      if (_state == CoachState.calibrating) return 'ev.cue.${coach.spec.startCue}'.tr();
      final show = coach.output?.show;
      if (show != null && show.kind == CueKind.positioning) return _said(show);
      if (_state == CoachState.lost || !_isWork) return 'ev.cue.issue.notVisible'.tr();
      if (show != null && show.kind != CueKind.rep) return _said(show);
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
            ? PlayerNumber('${c.reps}', number, unit: '/ ${c.dosage.amount}')
            : PlayerNumber(
              playerClock(c.remaining),
              number,
              unit: c.remaining < 60 ? playerSecondsUnit() : null,
              color: !_isWork ? GlassColors.amber : (c.workTimePaused ? GlassColors.textSoft : EvenlyColors.text),
            );
    final say = _Command(
      warning == null ? _command : _said(warning),
      guide: warning == null ? _guide : null,
      warning: warning != null,
      lines: tall ? 2 : 4,
    );
    final about = _About(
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
      set: _isWork && c.workTimePaused ? 'ev.player.timePaused'.tr() : playerSetLine(c),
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

/// Kameranın çevresindeki durum ışığı. Renk tek başına kalmaz: durum köşede de yazar.
class _Light extends StatelessWidget {
  final Color? color;
  final Widget child;
  const _Light({required this.color, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      IgnorePointer(
        child: AnimatedContainer(
          duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 260),
          decoration: BoxDecoration(border: Border.all(color: color ?? Colors.transparent, width: 6)),
        ),
      ),
    ],
  );
}

class _StatePill extends StatelessWidget {
  final String text;
  final Color color;
  const _StatePill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xC70A1410), borderRadius: BorderRadius.circular(17)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 9, height: 9, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
            const SizedBox(width: 8),
            Text(text, style: GlassType.strong(14)),
          ],
        ),
      ),
    ),
  );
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
    child: PlayerPicture(exercise: player.item.exercise, tint: const Color(0xFF7A9F8B), animate: !player.paused),
  );
}

/// Sayacın yanında: hareket, set ve (iki yöne yapılan harekette) tamamlanan taraflar.
class _About extends StatelessWidget {
  final String? status;
  final String name;
  final String set;
  final Set<String>? sides;
  const _About({required this.status, required this.name, required this.set, this.sides});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder:
        (context, box) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (status != null) Text(status!, style: GlassType.strong(16).copyWith(color: GlassColors.amber), textAlign: TextAlign.end),
                Text(name, style: GlassType.strong(19).copyWith(height: 1.2), textAlign: TextAlign.end),
                if (set.isNotEmpty)
                  Text(set, style: EvenlyText.body.copyWith(fontSize: 17, height: 1.3, color: GlassColors.textSoft), textAlign: TextAlign.end),
                if (sides != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Side('ev.live.sideR'.tr(), sides!.contains('right')),
                      const SizedBox(width: 10),
                      _Side('ev.live.sideL'.tr(), sides!.contains('left')),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
  );
}

class _Side extends StatelessWidget {
  final String label;
  final bool done;
  const _Side(this.label, this.done);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(done ? Icons.check_circle_rounded : Icons.radio_button_off_rounded, size: 18, color: done ? GlassColors.mint : GlassColors.textSoft),
      const SizedBox(width: 4),
      Text(label, style: GlassType.strong(16)),
    ],
  );
}

/// Tek komut. Form uyarısında aynı yer boydan boya amber olur: beden kapanmaz, yazı kaymaz.
class _Command extends StatelessWidget {
  final String text;
  final GuideStep? guide;
  final bool warning;
  final int lines;
  const _Command(this.text, {required this.guide, required this.warning, required this.lines});

  @override
  Widget build(BuildContext context) {
    final color = warning ? GlassColors.onAmber : EvenlyColors.text;
    final narrow = lines > 2; // sayacın yanındaki dar yer
    final arrow = guide?.arrow, countdown = guide?.countdown;
    return AnimatedContainer(
      key: const ValueKey('coach-command'),
      duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 160),
      color: warning ? GlassColors.amber : GlassColors.amber.withValues(alpha: 0),
      padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 14, vertical: narrow ? 2 : 4),
      child: Row(
        children: [
          if (arrow == -1) Icon(Icons.arrow_back_rounded, size: narrow ? 28 : 40, color: color),
          Expanded(child: Center(child: _FitText(text, color: color, lines: lines))),
          if (countdown != null) ...[
            const SizedBox(width: 8),
            Text('$countdown', style: EvenlyText.counter.copyWith(fontSize: 46, color: GlassColors.mint)),
          ],
          if (arrow == 1) Icon(Icons.arrow_forward_rounded, size: narrow ? 28 : 40, color: color),
        ],
      ),
    );
  }
}

/// Sığan en büyük boyda yazar; hiçbir sözcük bölünmez, kesilmez.
class _FitText extends StatelessWidget {
  final String text;
  final Color color;
  final int lines;
  const _FitText(this.text, {required this.color, required this.lines});

  static const _max = 34.0, _min = 12.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      TextStyle style(double s) => EvenlyText.subheading.copyWith(fontSize: s, height: 1.12, color: color);
      final base = DefaultTextStyle.of(context).style;
      bool fits(double s) {
        TextPainter paint(String t, int max) => TextPainter(
          text: TextSpan(text: t, style: base.merge(style(s))),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: max,
        )..layout(maxWidth: box.maxWidth - 1);
        final all = paint(text, lines);
        var ok = !all.didExceedMaxLines && all.height <= box.maxHeight;
        all.dispose();
        for (final w in text.split(' ')) {
          if (!ok) break;
          final p = paint(w, 1);
          ok = !p.didExceedMaxLines;
          p.dispose();
        }
        return ok;
      }

      var s = _max;
      while (s > _min && !fits(s)) {
        s -= 1;
      }
      return Text(text, style: style(s), textAlign: TextAlign.center, maxLines: lines, overflow: TextOverflow.ellipsis);
    },
  );
}

/// Şeridin alt kenarı: hareketin hedefe ne kadar yaklaştığı ya da ölçümün ilerlemesi.
class _Meter extends StatelessWidget {
  final double value;
  final Color color;
  const _Meter({required this.value, required this.color});

  static const height = 8.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ColoredBox(
      color: const Color(0xFF22352B),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: math.min(1, math.max(0, value))),
          duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 140),
          builder: (context, v, _) => FractionallySizedBox(widthFactor: v, heightFactor: 1, child: ColoredBox(color: color)),
        ),
      ),
    ),
  );
}
