import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/mind/breath_visual.dart' show breathStepAt;
import '../../../evenly/mind/mind_catalog.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../models/breathing_exercise.dart';
import '../application/session_player_controller.dart';
import 'body_labels.dart';
import 'player_gauges.dart';
import 'player_picture.dart';

/// Kamerasız antrenman oynatıcısı (yalnız görünüm). Süre, tekrar, ses ve
/// duraklatma kuralları [SessionPlayerController] ile oynatıcı ekranındadır.
///
/// Dört görünüm: tekrarlı ve süreli hareket (hazırlık ve taraf değiştirme dahil),
/// dinlenme, nefes. Duraklatma hepsinde aynı yerdedir; içerik hiçbir ekranda kaymaz,
/// yer darsa önce görsel küçülür.
class SessionPlayerView extends StatefulWidget {
  final SessionPlayerController player;
  final String lang;
  final bool voiceOn;
  final bool coachAvailable;
  final VoidCallback onPause;
  final VoidCallback onVoice;
  final VoidCallback onCoach;
  const SessionPlayerView({
    super.key,
    required this.player,
    required this.lang,
    required this.voiceOn,
    required this.coachAvailable,
    required this.onPause,
    required this.onVoice,
    required this.onCoach,
  });

  static const barHeight = 52.0;
  static const panelHeight = 84.0;

  @override
  State<SessionPlayerView> createState() => _SessionPlayerViewState();
}

class _SessionPlayerViewState extends State<SessionPlayerView> {
  Object? _restKey;
  int _restTotal = 1;

  SessionPlayerController get c => widget.player;

  /// Halkanın tamı: dinlenmenin başladığı süre; +15 ile aşılırsa büyür.
  int get _total {
    final key = (c.itemIndex, c.setIndex, c.side, c.item.exercise.id);
    if (key != _restKey) {
      _restKey = key;
      _restTotal = 1;
    }
    return _restTotal = math.max(_restTotal, c.remaining);
  }

  @override
  Widget build(BuildContext context) {
    final work = c.phase == PlayerPhase.work;
    final rest = c.phase == PlayerPhase.rest && !c.restIsSideSwitch;
    if (!rest) _restKey = null;
    final steps = rest || !c.item.exercise.isBreathing ? null : MindCatalog.forBodyExercise(c.item.exercise.id)?.steps;
    final scene = rest ? 'rest' : (steps != null ? 'breath' : 'move');
    final bottom = math.max(MediaQuery.paddingOf(context).bottom, 6.0) + 6;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (steps != null) const _Forest() else CustomPaint(painter: _BackdropPainter(rest: rest)),
        Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + SessionPlayerView.barHeight,
            bottom: bottom + SessionPlayerView.panelHeight + 10,
          ),
          child: _Appear(
            key: ValueKey(scene),
            child: switch (scene) {
              'rest' => _Rest(c: c, lang: widget.lang, total: _total),
              'breath' => _Breath(c: c, lang: widget.lang, steps: steps!),
              _ => _Move(c: c, lang: widget.lang),
            },
          ),
        ),
        Positioned(top: MediaQuery.paddingOf(context).top, left: 6, right: 6, height: SessionPlayerView.barHeight, child: _topBar(context)),
        Positioned(
          left: 12,
          right: 12,
          bottom: bottom,
          height: SessionPlayerView.panelHeight,
          child: _Panel(
            onPause: widget.onPause,
            left: rest ? ('ev.player.plus15'.tr(), () => c.addRest(15)) : null,
            right: (work ? (c.isReps ? 'ev.player.doneSet'.tr() : 'ev.player.skip'.tr()) : 'ev.player.startNow'.tr(), c.skip),
          ),
        ),
      ],
    );
  }

  Widget _topBar(BuildContext context) {
    Widget icon(IconData i, String tip, VoidCallback onTap, {bool dim = false}) =>
        IconButton(tooltip: tip, onPressed: onTap, icon: Icon(i, size: 26, color: dim ? GlassColors.textSoft : EvenlyColors.text));
    // İki yanda eşit yer: adım sayısı hep ekranın ortasında kalır.
    final side = widget.coachAvailable ? 96.0 : 48.0;
    return Row(
      children: [
        SizedBox(
          width: side,
          child: Align(alignment: Alignment.centerLeft, child: icon(Icons.close_rounded, 'ev.player.pause'.tr(), widget.onPause)),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('ev.player.step'.tr(args: ['${c.itemIndex + 1}', '${c.items.length}']), style: GlassType.strong(16)),
                Text('ev.block.${c.item.block.name}'.tr(), style: EvenlyText.small.copyWith(color: GlassColors.textSoft)),
              ],
            ),
          ),
        ),
        SizedBox(
          width: side,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              icon(widget.voiceOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, 'ev.player.voice'.tr(), widget.onVoice, dim: !widget.voiceOn),
              if (widget.coachAvailable) icon(Icons.videocam_off_rounded, 'ev.player.coachToggle'.tr(), widget.onCoach, dim: true),
            ],
          ),
        ),
      ],
    );
  }
}

String _setLine(SessionPlayerController c) {
  final it = c.item;
  final parts = [
    if (it.sets > 1) 'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']),
    if (it.dosage.perSide) 'ev.player.side'.tr(args: ['${c.side + 1}']),
  ];
  return parts.isEmpty ? dosageLabel(it.dosage) : parts.join(' · ');
}

String _clock(int s) => s < 60 ? '$s' : '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

/// "{} sn" biriminden yalnız birim.
String _unit() => 'ev.unit.sec'.tr(args: ['']).trim();

/// Uzun adlar küçülür, tek sözcüklü kısa adlar büyük kalır.
double _nameSize(String name, double height) {
  final base = name.length <= 14 ? 44.0 : (name.length <= 22 ? 33.0 : 28.0);
  return (base * (height / 640).clamp(0.64, 1.0)).roundToDouble();
}

/// Başlık en çok iki satırdır; sığmazsa kesilmez, küçülür.
class _Name extends StatelessWidget {
  final String text;
  final double size;
  const _Name(this.text, this.size);

  static TextStyle _style(double size) => EvenlyText.title.copyWith(fontSize: size, height: 1.12);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      var fit = size;
      final p = TextPainter(textDirection: Directionality.of(context), textScaler: scaler, maxLines: 2, textAlign: TextAlign.center);
      for (; fit > 14; fit -= 2) {
        p.text = TextSpan(text: text, style: _style(fit));
        p.layout(maxWidth: box.maxWidth);
        // Uzun bir sözcük ortasından bölünmesin.
        if (!p.didExceedMaxLines && p.minIntrinsicWidth <= box.maxWidth) break;
      }
      p.dispose();
      return Text(text, style: _style(fit), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis);
    },
  );
}

/// Büyük sayı; değişince yeni değer kısaca belirir (eskisi üst üste binmez).
class _Number extends StatelessWidget {
  final String text;
  final double size;
  final String? unit;
  final Color color;
  const _Number(this.text, this.size, {this.unit, this.color = EvenlyColors.text});

  @override
  Widget build(BuildContext context) {
    final still = evReduceMotion(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey(text),
              tween: Tween(begin: still ? 1 : 0.6, end: 1),
              duration: still ? Duration.zero : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (v - 1) * 5), child: child)),
              child: Text(text, style: EvenlyText.counter.copyWith(fontSize: size, color: color)),
            ),
            if (unit != null) ...[
              SizedBox(width: size * 0.09),
              Text(unit!, style: EvenlyText.title.copyWith(fontSize: size * 0.36, color: EvenlyColors.text, height: 1)),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Slot { glow, picture, text, gauge }

/// Yazı ne kadar yer isterse onu alır, kalan görselindir (en çok tam genişlikte 4:3).
class _MoveLayout extends MultiChildLayoutDelegate {
  static const side = 38.0;

  @override
  void performLayout(Size size) {
    final text = layoutChild(_Slot.text, BoxConstraints.tightFor(width: size.width - side * 2).copyWith(maxHeight: size.height));
    final pic = math.min(size.width / PlayerPicture.aspect, math.max(0.0, size.height - text.height - 8));
    layoutChild(_Slot.picture, BoxConstraints.tight(Size(size.width, pic)));
    positionChild(_Slot.picture, Offset.zero);
    layoutChild(_Slot.glow, BoxConstraints.tight(Size(size.width, pic + 150)));
    positionChild(_Slot.glow, const Offset(0, -100));
    final room = size.height - pic;
    positionChild(_Slot.text, Offset(side, pic + (room - text.height) / 2));
    final gauge = math.max(0.0, room - math.min(28, room * 0.1));
    layoutChild(_Slot.gauge, BoxConstraints.tight(Size(PlayerGauge.width, gauge)));
    positionChild(_Slot.gauge, Offset(16, pic + (room - gauge) / 2));
  }

  @override
  bool shouldRelayout(_MoveLayout old) => false;
}

const _studio = Color(0xFF7A9F8B); // zeminin grisi bununla çarpılınca [_StudioGlow] rengine yakın çıkar
const _studioRest = Color(0xFF3C6655);

class _Move extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  const _Move({required this.c, required this.lang});

  @override
  Widget build(BuildContext context) {
    final it = c.item, ex = it.exercise;
    final work = c.phase == PlayerPhase.work;
    final reps = work && c.isReps;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final big = (h * 0.165).clamp(58.0, 118.0);
        final gap = (h * 0.014).clamp(4.0, 12.0);
        final name = ex.name.of(lang);
        return CustomMultiChildLayout(
          delegate: _MoveLayout(),
          children: [
            LayoutId(id: _Slot.glow, child: const CustomPaint(painter: _StudioGlow())),
            LayoutId(id: _Slot.picture, child: PlayerPicture(exercise: ex, tint: _studio, animate: !c.paused)),
            LayoutId(
              id: _Slot.gauge,
              child: LayoutBuilder(
                builder:
                    (context, g) =>
                        c.isReps
                            ? PlayerGauge(
                              value: work ? c.reps / math.max(1, c.dosage.amount) : 0,
                              segments: PlayerGauge.segmentsFor(c.dosage.amount, g.maxHeight),
                            )
                            : PlayerGauge(
                              value: work ? _ahead(c.workElapsed, c.dosage.amount, evReduceMotion(context) ? 0 : 1) : 0,
                              duration: Duration(milliseconds: work ? 1000 : 320),
                            ),
              ),
            ),
            LayoutId(
              id: _Slot.text,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!work) ...[
                    Text(
                      c.restIsSideSwitch && c.phase == PlayerPhase.rest ? 'ev.player.switchSide'.tr() : 'ev.player.getReady'.tr(),
                      style: GlassType.strong(17).copyWith(color: GlassColors.amber),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: gap * 0.5),
                  ],
                  _Name(name, _nameSize(name, h)),
                  SizedBox(height: gap * 0.5),
                  Text(
                    _setLine(c),
                    style: EvenlyText.body.copyWith(fontSize: 16, color: EvenlyColors.text, height: 1.3),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: gap),
                  if (reps)
                    _Number('${c.reps}', big, unit: '/ ${c.dosage.amount}')
                  else
                    _Number(_clock(c.remaining), big, unit: c.remaining < 60 ? _unit() : null, color: work ? EvenlyColors.text : GlassColors.amber),
                  SizedBox(height: gap),
                  Text(
                    ex.cue.of(lang),
                    style: EvenlyText.body.copyWith(fontSize: 16, color: EvenlyColors.text, height: 1.3),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (reps) ...[
                    SizedBox(height: gap * 0.6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ev.player.tempoNote'.tr(args: ['${c.dosage.secondsPerRep}']),
                        style: EvenlyText.small.copyWith(color: GlassColors.textSoft),
                      ),
                    ),
                  ],
                  if (it.adaptedFrom != null) ...[
                    SizedBox(height: gap * 0.4),
                    Text(
                      'ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)]),
                      style: EvenlyText.small.copyWith(color: GlassColors.textSoft),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static double _ahead(int done, int total, int by) => total <= 0 ? 0 : math.min(1, (done + by) / total);
}

class _Rest extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final int total;
  const _Rest({required this.c, required this.lang, required this.total});

  @override
  Widget build(BuildContext context) {
    final it = c.item;
    final soft = evReduceMotion(context) ? 0 : 1;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight, w = box.maxWidth;
        final ring = math.min(w * 0.46, h * (h < 520 ? 0.26 : 0.29)).clamp(100.0, 220.0);
        final name = '${'ev.player.next'.tr()}: ${it.exercise.name.of(lang)}';
        final picture = PlayerPicture(exercise: it.exercise, tint: _studioRest, animate: !c.paused);
        return Column(
          children: [
            SizedBox(height: h * 0.012),
            Text('ev.player.rest'.tr(), style: EvenlyText.display.copyWith(fontSize: (h * 0.056).clamp(24.0, 38.0)), textAlign: TextAlign.center),
            SizedBox(height: h * 0.02),
            RestRing(
              size: ring,
              value: (c.remaining - soft) / total,
              child: Padding(
                padding: EdgeInsets.all(ring * 0.13),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Number(_clock(c.remaining), ring * 0.44),
                      if (c.remaining < 60)
                        Text(_unit(), style: EvenlyText.body.copyWith(fontSize: ring * 0.12, color: EvenlyColors.text, height: 1.2)),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: h * 0.012),
                child: Center(
                  child: ConstrainedBox(constraints: BoxConstraints(maxHeight: w / PlayerPicture.aspect), child: SizedBox.expand(child: picture)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _Name(name, h < 520 ? 19 : (name.length <= 24 ? 24 : 20)),
                  const SizedBox(height: 4),
                  Text(
                    [
                      dosageLabel(it.dosage),
                      if (it.sets > 1) 'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']),
                    ].join(' · '),
                    style: EvenlyText.body.copyWith(fontSize: 16, color: EvenlyColors.text, height: 1.3),
                    textAlign: TextAlign.center,
                  ),
                  if (it.adaptedFrom != null)
                    Text(
                      'ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)]),
                      style: EvenlyText.small.copyWith(color: GlassColors.textSoft),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            SizedBox(height: h * 0.012),
          ],
        );
      },
    );
  }
}

class _Breath extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final List<BreathingStep> steps;
  const _Breath({required this.c, required this.lang, required this.steps});

  @override
  Widget build(BuildContext context) {
    final it = c.item, ex = it.exercise;
    final work = c.phase == PlayerPhase.work;
    final at = work ? breathStepAt(steps, c.workElapsed) : null;
    final name = ex.name.of(lang);
    final left = c.remaining < 60 ? 'ev.unit.sec'.tr(args: ['${c.remaining}']) : _clock(c.remaining);
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight, w = box.maxWidth;
        final big = (h * 0.15).clamp(56.0, 104.0);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(height: h * 0.012),
              _Name(name, math.min(34, _nameSize(name, h))),
              if (it.sets > 1 || it.dosage.perSide)
                Text(_setLine(c), style: EvenlyText.body.copyWith(fontSize: 16, color: EvenlyColors.text), textAlign: TextAlign.center),
              Expanded(
                child: LayoutBuilder(
                  builder:
                      (context, o) => Center(
                        child: WorkoutBreathOrb(
                          size: math.min(math.min(o.maxHeight, w * 0.84), 380),
                          steps: steps,
                          elapsed: at == null ? null : c.workElapsed,
                          running: !c.paused,
                        ),
                      ),
                ),
              ),
              Text(
                switch (at?.step.type) {
                  null => 'ev.player.getReady'.tr(),
                  BreathingStepType.inhale => 'ev.player.breatheIn'.tr(),
                  BreathingStepType.exhale => 'ev.player.breatheOut'.tr(),
                  final hold => MindCatalog.phaseLabel(hold, context.locale.toString()),
                },
                style: EvenlyText.display.copyWith(fontSize: (h * 0.062).clamp(26.0, 40.0)),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: h * 0.008),
              _Number('${at == null ? c.remaining : at.step.duration - at.intoStep}', big, unit: _unit()),
              SizedBox(height: h * 0.02),
              Text(
                at == null ? ex.cue.of(lang) : 'ev.player.timeLeft'.tr(args: [left]),
                style: EvenlyText.body.copyWith(fontSize: 16, color: EvenlyColors.text, height: 1.3),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: h * 0.015),
            ],
          ),
        );
      },
    );
  }
}

/// Yüzen kontrol camı: ortada duraklatma, yanlarda ikincil eylemler.
class _Panel extends StatelessWidget {
  final VoidCallback onPause;
  final (String, VoidCallback)? left;
  final (String, VoidCallback) right;
  const _Panel({required this.onPause, required this.left, required this.right});

  static final _radius = BorderRadius.circular(SessionPlayerView.panelHeight / 2);

  Widget _side((String, VoidCallback)? a) {
    if (a == null) return const SizedBox.shrink();
    return EvPressable(
      child: Semantics(
        button: true,
        child: GlassTouch(
          borderRadius: BorderRadius.circular(30),
          onTap: a.$2,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(a.$1, style: GlassType.strong(17).copyWith(height: 1.2), textAlign: TextAlign.center, maxLines: 2),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: _radius,
      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xD9163226), Color(0xE60B1F18)]),
    ),
    child: GlassPanel(
      borderRadius: _radius,
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _side(left)),
          const SizedBox(width: 6),
          Center(
            child: EvPressable(
              scale: 0.94,
              child: Semantics(
                button: true,
                label: 'ev.player.pause'.tr(),
                child: Container(
                  key: const ValueKey('player-pause'),
                  width: 66,
                  height: 66,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [GlassColors.mintTop, GlassColors.mintBottom],
                    ),
                    boxShadow: [BoxShadow(color: Color(0x40040A07), blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: GlassTouch(
                    borderRadius: BorderRadius.circular(33),
                    onTap: onPause,
                    child: const Center(child: Icon(Icons.pause_rounded, size: 42, color: GlassColors.onMint)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(child: _side(right)),
        ],
      ),
    ),
  );
}

/// Görünüm değişince içerik bir kez yumuşakça belirir.
class _Appear extends StatelessWidget {
  final Widget child;
  const _Appear({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final still = evReduceMotion(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: still ? Duration.zero : const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: child,
    );
  }
}

/// Fotoğrafın eriyen kenarlarının arkasında aynı stüdyo ışığı sürer.
class _StudioGlow extends CustomPainter {
  const _StudioGlow();

  @override
  void paint(Canvas canvas, Size size) {
    const c = Color(0xFF364E43);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.22, 0.42, 0.72, 0.86, 1],
          colors: [c.withValues(alpha: 0), c.withValues(alpha: 0.5), c, c, c.withValues(alpha: 0.4), c.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_StudioGlow old) => false;
}

class _BackdropPainter extends CustomPainter {
  final bool rest;
  const _BackdropPainter({required this.rest});

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors:
              rest
                  ? const [Color(0xFF0C1E17), Color(0xFF102A20), Color(0xFF0A1712)]
                  : const [Color(0xFF0D1C16), Color(0xFF0B1813), Color(0xFF07110D)],
        ).createShader(r),
    );
    if (!rest) return;
    void light(Offset at, double w, double h, double turn, Color c) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(turn);
      canvas.scale(1, h / w);
      canvas.drawCircle(
        Offset.zero,
        w,
        Paint()
          ..shader = RadialGradient(
            colors: [c, c.withValues(alpha: c.a * 0.4), c.withValues(alpha: 0)],
            stops: const [0, 0.45, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: w)),
      );
      canvas.restore();
    }

    light(Offset(size.width * 0.80, size.height * 0.15), size.width * 0.62, size.width * 0.26, -1.0, const Color(0x8C3F6B58));
    light(Offset(size.width * 0.5, size.height * 0.62), size.width * 0.85, size.width * 0.5, 0, const Color(0x73264A3B));
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.rest != rest;
}

/// Mind'ın orman görseli; yazı ve küre okunsun diye yeşile çekilip koyulaştırılır.
class _Forest extends StatelessWidget {
  const _Forest();

  @override
  Widget build(BuildContext context) => const Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: Color(0xFF0A1712)),
      Image(
        image: AssetImage('assets/images/sounds/forest.jpg'),
        fit: BoxFit.cover,
        color: Color(0xFF6E9A86),
        colorBlendMode: BlendMode.modulate,
        excludeFromSemantics: true,
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0, 0.3, 0.55, 0.8, 1],
            colors: [Color(0xB3081510), Color(0x26081510), Color(0x73081510), Color(0xA6081510), Color(0xE6081510)],
          ),
        ),
      ),
    ],
  );
}
