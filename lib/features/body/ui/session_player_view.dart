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
import '../domain/body_models.dart' show DosageType, Exercise;
import '../domain/session_builder.dart' show BlockKind;
import '../domain/set_tracking.dart';
import '../domain/start_load.dart';
import '../domain/strength.dart';
import 'body_labels.dart';
import 'load_ask_view.dart';
import 'player_gauges.dart';
import 'player_picture.dart';
import 'player_picture_reps.dart';
import 'set_entry.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Ağırlık penceresini açar; `done`: az önce biten setin ağırlığı.
typedef OpenLoad = void Function({bool done});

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

  /// Kamera açık: simge dolu görünür ve kamerayı kapatır.
  final bool coachOn;
  final VoidCallback onPause;
  final VoidCallback onVoice;
  final VoidCallback onCoach;
  final OpenLoad? onLoad;

  /// Isınmanın ya da soğumanın kalanını atlar.
  final VoidCallback? onSkipBlock;

  /// "Nasıl yapılır?": sayaç durur, adımlar açılır.
  final VoidCallback? onHowTo;

  /// Üstteki "Adım x / y": oynatıcıdaki sıradan asıl seanstaki yere. Yarım
  /// seansa devamda numaralar asıl seansınkidir (ör. 3/8, 1/6 değil).
  final (int, int) Function(int index)? stepOf;
  const SessionPlayerView({
    super.key,
    required this.player,
    required this.lang,
    required this.voiceOn,
    required this.coachAvailable,
    this.coachOn = false,
    required this.onPause,
    required this.onVoice,
    required this.onCoach,
    this.onLoad,
    this.onSkipBlock,
    this.onHowTo,
    this.stepOf,
  });

  static const barHeight = 52.0;

  /// Kısa ekranda panel biraz incelir; yer görsele kalır.
  static double panelHeight(BuildContext context) => MediaQuery.sizeOf(context).height < 700 ? 76 : 84;

  /// Panelin ekranın altından yüksekliği.
  static double panelBottom(BuildContext context) => math.max(MediaQuery.paddingOf(context).bottom, 6.0) + 6;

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
    final panel = SessionPlayerView.panelHeight(context);
    final bottom = SessionPlayerView.panelBottom(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (steps != null) const _Forest() else PlayerBackdrop(rest: rest),
        Padding(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + SessionPlayerView.barHeight, bottom: bottom + panel + 10),
          child: PlayerAppear(
            key: ValueKey(scene),
            child: switch (scene) {
              'rest' => _Rest(c: c, lang: widget.lang, total: _total, onLoad: widget.onLoad, onHowTo: widget.onHowTo),
              'breath' => _Breath(c: c, lang: widget.lang, steps: steps!),
              _ => _Move(c: c, lang: widget.lang, onLoad: widget.onLoad),
            },
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top,
          left: 6,
          right: 6,
          height: SessionPlayerView.barHeight,
          child: _topBar(context, voice: rest || widget.onHowTo != null),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: bottom,
          height: panel,
          child: PlayerPanel(
            onPause: widget.onPause,
            // Solda dinlenmede +15, harekette "Nasıl yapılır?"; ses üst çubuktadır.
            left:
                rest
                    ? PlayerAction('ev.player.plus15'.tr(), () => c.addRest(15))
                    : widget.onHowTo != null
                    ? PlayerAction('ev.player.howTo'.tr(), widget.onHowTo!)
                    : PlayerAction.sound(on: widget.voiceOn, onTap: widget.onVoice),
            right: c.waitsReady
                ? PlayerAction('ev.player.ready'.tr(), c.confirmReady, primary: true)
                : PlayerAction(
              work ? (c.isReps ? 'ev.player.doneSet'.tr() : 'ev.player.skip'.tr()) : 'ev.player.startNow'.tr(),
              c.skip,
              primary: work && c.userEnds,
            ),
          ),
        ),
      ],
    );
  }

  Widget _topBar(BuildContext context, {required bool voice}) {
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
          child: PlayerStep(
            c,
            stepOf: widget.stepOf,
            onSkipBlock: widget.onSkipBlock,
            child: Text('ev.block.${c.item.block.name}'.tr(), style: EvenlyText.small.copyWith(color: GlassColors.textSoft)),
          ),
        ),
        SizedBox(
          width: side,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (voice)
                icon(
                  widget.voiceOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  'ev.player.voice'.tr(),
                  widget.onVoice,
                  dim: !widget.voiceOn,
                ),
              if (widget.coachAvailable)
                icon(
                  widget.coachOn ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                  'ev.player.coachToggle'.tr(),
                  widget.onCoach,
                  dim: !widget.coachOn,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Üst çubuğun ortası: adım sayısı ve altında [child]; ısınma, soğuma ve hazırlık setinde onun
/// yerine "Isınmayı atla".
class PlayerStep extends StatelessWidget {
  final SessionPlayerController c;
  final (int, int) Function(int index)? stepOf;
  final VoidCallback? onSkipBlock;
  final Widget? child;
  const PlayerStep(this.c, {super.key, this.stepOf, this.onSkipBlock, this.child});

  @override
  Widget build(BuildContext context) {
    final skips = onSkipBlock != null && (c.canSkipBlock || c.prep != null);
    final body = FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(playerStepLine(c, stepOf), style: GlassType.strong(16)),
          if (skips)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  switch (c.item.block) {
                    BlockKind.warmup => 'ev.player.skipWarmup',
                    BlockKind.main => 'ev.player.skipPrep',
                    _ => 'ev.player.skipCooldown',
                  }.tr(),
                  style: GlassType.strong(15).copyWith(color: GlassColors.mintText),
                ),
                const Icon(Icons.skip_next_rounded, size: 20, color: GlassColors.mintText),
              ],
            )
          else if (child != null)
            child!,
        ],
      ),
    );
    if (!skips) return body;
    return Semantics(
      button: true,
      child: GlassTouch(borderRadius: BorderRadius.circular(16), onTap: onSkipBlock, child: SizedBox(height: SessionPlayerView.barHeight, child: Center(child: body))),
    );
  }
}

/// "Adım 3 / 8".
String playerStepLine(SessionPlayerController c, [(int, int) Function(int index)? stepOf]) {
  final (n, of) = stepOf?.call(c.itemIndex) ?? (c.itemIndex + 1, c.items.length);
  return 'ev.player.step'.tr(args: ['$n', '$of']);
}

/// "Set 2 / 3 · 1. taraf · 10 kg". Tek setlik, tek taraflı harekette boştur: hedef zaten sayaçta.
/// [kg]: ağırlık ayrı düğmede yazmıyorsa.
String playerSetLine(SessionPlayerController c, String lang, {bool kg = true}) => [
  if (c.prep != null)
    'ev.player.prepSet'.tr()
  else if (c.item.sets > 1)
    'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${c.item.sets}']),
  if (c.sided) 'ev.player.side'.tr(args: ['${c.side + 1}']) else if (c.item.dosage.perSide) 'ev.player.alternating'.tr(),
  if (c.prep != null && c.load == null)
    'ev.player.noWeight'.tr()
  else if (kg && c.phase == PlayerPhase.work && c.load != null)
    kgLabel(c.load!, lang),
].join(' · ');

/// İkincil bilgi (set, taraf, birim).
TextStyle _info(double size) => EvenlyText.body.copyWith(fontSize: size, color: GlassColors.textSoft, height: 1.25);

/// Set ve taraf: uzaktan okunur, ama sayaçtan ve hareket adından küçük kalır.
TextStyle _setStyle(double height) => GlassType.strong(height < 520 ? 17 : (height < 660 ? 19 : 21)).copyWith(color: EvenlyColors.text, height: 1.2);

/// Tekrarın nasıl sayıldığı (tempo ya da kamera).
double _paceSize(double height) => height < 520 ? 15 : (height < 660 ? 17 : 18);

/// Hareketin başlangıç duruşu; yalnız uzun ekranda yazılır (kısada kısa ipucu kalır).
String? _startOf(Exercise e, String lang, double h) {
  final steps = e.steps.of(lang);
  return steps.isEmpty || h < 680 ? null : steps.first;
}

/// Hareket ipucu: uzaktan okunur, sayaçtan sonra ikinci sırada. En çok iki satırdır
/// (başlangıç duruşu üç); tek sözcük alta düşecekse ya da sığmayacaksa kesilmez, biraz küçülür.
class _Cue extends StatelessWidget {
  final String text;
  final double height;
  final int lines;
  const _Cue(this.text, this.height, {this.lines = 2});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final base = height < 520 ? 17.0 : (height < 660 ? 20.0 : 22.0);
      TextStyle style(double size) => EvenlyText.subheading.copyWith(fontSize: size, height: 1.25);
      bool fits(double size, int lines) {
        final p = TextPainter(
          text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style(size))),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: lines,
        )..layout(maxWidth: box.maxWidth - 1);
        final ok = !p.didExceedMaxLines;
        p.dispose();
        return ok;
      }

      var size = base;
      while (size > base * 0.9 && !fits(size, 1)) {
        size -= 0.5;
      }
      if (!fits(size, 1)) {
        size = base;
        while (size > 12 && !fits(size, lines)) {
          size -= 0.5;
        }
      }
      return Text(text, style: style(size), textAlign: TextAlign.center, maxLines: lines, overflow: TextOverflow.ellipsis);
    },
  );
}

String playerClock(int s) => s < 60 ? '$s' : '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

/// "{} sn" biriminden yalnız birim.
String playerSecondsUnit() => 'ev.unit.sec'.tr(args: ['']).trim();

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
      return WordText(text, style: _style(fit), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis);
    },
  );
}

/// Büyük sayı; değişince yeni değer kısaca belirir (eskisi üst üste binmez).
class PlayerNumber extends StatelessWidget {
  final String text;
  final double size;
  final String? unit;
  final Color color;

  /// Birim yalın yazılır; nefeste sayıyla aynı ağırlıktadır.
  final bool quietUnit;
  const PlayerNumber(this.text, this.size, {super.key, this.unit, this.color = EvenlyColors.text, this.quietUnit = true});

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
              Text(
                unit!,
                style: (quietUnit ? EvenlyText.body : EvenlyText.title).copyWith(
                  fontSize: size * 0.36,
                  color: quietUnit ? GlassColors.textSoft : EvenlyColors.text,
                  height: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Slot { picture, text, gauge }

/// Yazı ne kadar yer isterse onu alır, kalan görselindir (en çok tam kare).
class _MoveLayout extends MultiChildLayoutDelegate {
  final String exercise;
  final double side;
  _MoveLayout(this.exercise, this.side);

  @override
  void performLayout(Size size) {
    final text = layoutChild(_Slot.text, BoxConstraints.tightFor(width: size.width - side * 2).copyWith(maxHeight: size.height));
    final pic = math.min(PlayerPicture.fullHeight(exercise, size.width), math.max(0.0, size.height - text.height - 4));
    layoutChild(_Slot.picture, BoxConstraints.tight(Size(size.width, pic)));
    positionChild(_Slot.picture, Offset.zero);
    final room = size.height - pic;
    positionChild(_Slot.text, Offset(side, pic + (room - text.height) / 2));
    if (!hasChild(_Slot.gauge)) return;
    final gauge = math.max(0.0, room - math.min(28, room * 0.1));
    layoutChild(_Slot.gauge, BoxConstraints.tight(Size(PlayerGauge.width, gauge)));
    positionChild(_Slot.gauge, Offset(16, pic + (room - gauge) / 2));
  }

  @override
  bool shouldRelayout(_MoveLayout old) => old.exercise != exercise || old.side != side;
}

const playerStudio = Color(0xFF7A9F8B); // stüdyonun gri zemini ve duvarı bununla çarpılır
const _studioRest = Color(0xFF496F5F);

/// "3 gün önceki sen: 10 kg × 9": yalnız gerçek sonucu yazılmış harekette.
class _LastTime extends StatelessWidget {
  final String? text;
  final DateTime? at;
  final double height;
  final bool passed;
  const _LastTime(this.text, this.height, {this.at, this.passed = false});

  @override
  Widget build(BuildContext context) =>
      text == null
          ? const SizedBox.shrink()
          : FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              passed ? 'ev.player.passed'.tr() : pastYouLabel(text!, at),
              style: GlassType.strong(_paceSize(height)).copyWith(color: passed ? GlassColors.amber : GlassColors.mintText, height: 1.3),
              maxLines: 1,
            ),
          );
}

/// Az önceki set geçen seferi ya da rekoru geçtiyse: "Yeni rekor: +2 tekrar". Geçmediyse
/// hiçbir şey yazmaz; kötü gün yüze vurulmaz.
class _Win extends StatelessWidget {
  final SetWin win;
  final bool timed;
  final String lang;
  const _Win(this.win, {required this.timed, required this.lang});

  @override
  Widget build(BuildContext context) {
    final color = win.record ? GlassColors.amber : GlassColors.mintText;
    return TweenAnimationBuilder<double>(
      key: ValueKey((win.record, win.to)),
      tween: Tween(begin: evReduceMotion(context) ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(opacity: v.clamp(0, 1), child: Transform.scale(scale: 0.8 + 0.2 * v, child: child)),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(win.record ? Icons.emoji_events_rounded : Icons.trending_up_rounded, size: 20, color: color),
            const SizedBox(width: 7),
            Semantics(liveRegion: true, child: Text(winLabel(win, lang, timed: timed), style: GlassType.strong(17).copyWith(color: color, height: 1.25), maxLines: 1)),
          ],
        ),
      ),
    );
  }
}

/// Hareketten önce ağırlık: seçili kilo ve (varsa) bugünkü tavsiye; hareket ilk kez
/// yapılıyorsa kısa ipucu. [nextSet]: aynı hareketin setleri arasında, sonraki setin kilosu.
class _Load extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final OpenLoad? onLoad;
  final bool nextSet;
  const _Load({required this.c, required this.lang, this.onLoad, this.nextSet = false});

  @override
  Widget build(BuildContext context) {
    final e = c.item.exercise, starts = c.setIndex == 0 && !nextSet;
    final advice = starts && c.prep == null ? c.loadAdvice?.call(e) : null, reference = StartRules.referenceKg(e, trained: c.trained);
    final hint =
        advice != null
            ? moveTipText(advice, lang)
            : c.changesUp
            ? 'ev.player.prepSwitch'.tr()
            : !starts || c.prep != null || !c.seeks(e)
            ? null
            : c.load == null
            ? (reference == null ? 'ev.start.pickLight'.tr() : 'ev.start.pickHint'.tr(args: [kgLabel(reference, lang)]))
            : c.mayBeHeavy
            ? 'ev.start.heavyHint'.tr()
            : c.warmUpSet
            ? 'ev.start.hint'.tr()
            : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LoadChip(
          kg: c.load,
          lang: lang,
          note: loadKindLabel(e, c.dumbbellsAt(c.itemIndex)),
          small: nextSet,
          nextSet: nextSet,
          onTap: onLoad == null ? null : () => onLoad!(),
        ),
        if (hint != null) ...[
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(hint, style: GlassType.strong(15).copyWith(color: GlassColors.amber, height: 1.25), maxLines: 1),
          ),
        ],
      ],
    );
  }
}

class _Move extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final OpenLoad? onLoad;
  const _Move({required this.c, required this.lang, this.onLoad});

  @override
  Widget build(BuildContext context) {
    final it = c.item, ex = it.exercise;
    final work = c.phase == PlayerPhase.work && c.leadIn == 0, hold = c.waitsReady;
    final reps = work && c.isReps;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final big = (h * 0.165).clamp(56.0, 118.0);
        final gap = (h * 0.013).clamp(2.0, 12.0);
        // Hareket sürerken de ağırlık değiştirilebilir; dar ekranda set satırında yazar.
        final loadPill = work && c.showsLoad && onLoad != null && h >= 600 && MediaQuery.textScalerOf(context).scale(10) <= 12;
        final name = ex.name.of(lang), set = playerSetLine(c, lang, kg: !loadPill);
        // Aynı biçimde yapılmış son set; hiç yoksa son kayıt (eski kayıtta yalnız ağırlık olabilir).
        final rival = c.rival, log = c.userEnds && rival == null && c.prep == null ? c.lastTime?.call(ex) : null, mark = work ? c.rivalReps : null;
        final last = rival == null ? lastSetLabel(log, c.setIndex, lang) : setLabel(rival.last, lang);
        return CustomMultiChildLayout(
          delegate: _MoveLayout(ex.id, 36),
          children: [
            LayoutId(id: _Slot.picture, child: PlayerPicture(exercise: ex, tint: playerStudio, animate: !c.paused, pace: picturePace(c))),
            // Yalnız hareket sürerken: hazırlıkta ve taraf değiştirirken ilerleme yok.
            if (work)
              LayoutId(
                id: _Slot.gauge,
                child: LayoutBuilder(
                  builder:
                      (context, g) =>
                          reps
                              ? PlayerGauge(
                                value: c.reps / math.max(1, c.target),
                                segments: PlayerGauge.segmentsFor(c.target, g.maxHeight),
                                rival: mark == null ? null : mark / c.target,
                              )
                              : PlayerGauge(
                                value: _ahead(c.workElapsed, c.dosage.amount, evReduceMotion(context) ? 0 : 1),
                                duration: const Duration(seconds: 1),
                              ),
                ),
              ),
            LayoutId(
              id: _Slot.text,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!work || c.warmUpSet) ...[
                    Text(
                      (work
                              ? 'ev.start.warmUp'
                              : c.restIsSideSwitch && c.phase == PlayerPhase.rest
                              ? 'ev.player.switchSide'
                              : 'ev.player.position')
                          .tr(),
                      style: GlassType.strong(hold ? 22 : 18).copyWith(color: GlassColors.amber, height: 1.25),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: gap * 0.4),
                  ],
                  _Name(name, _nameSize(name, h)),
                  if (set.isNotEmpty) ...[
                    SizedBox(height: gap * 0.4),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(set, style: _setStyle(h), textAlign: TextAlign.center, maxLines: 1)),
                  ],
                  SizedBox(height: gap),
                  if (reps)
                    PlayerNumber('${c.reps}', big, unit: '/ ${c.target}')
                  else if (hold)
                    // Kişi "Hazırım" demeden sayaç yoktur: sayı yerine ne olacağı yazar.
                    FittedBox(fit: BoxFit.scaleDown, child: Text('ev.player.readyHint'.tr(), style: _info(_paceSize(h)).copyWith(height: 1.3), maxLines: 1))
                  else
                    PlayerNumber(
                      playerClock(c.leadIn > 0 ? c.leadIn : c.remaining),
                      big,
                      unit: c.remaining < 60 ? playerSecondsUnit() : null,
                      color: work ? EvenlyColors.text : GlassColors.amber,
                    ),
                  if (reps)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        (c.cameraReps
                                ? 'ev.player.coachCounting'
                                : c.targetMet
                                ? 'ev.player.targetMet'
                                : (c.userEnds ? 'ev.player.pacedUser' : 'ev.player.paced'))
                            .tr(),
                        style: c.targetMet ? _info(_paceSize(h)).copyWith(color: GlassColors.mintText) : _info(_paceSize(h)),
                        maxLines: 1,
                      ),
                    ),
                  // Geçtiği ancak kamera saydıysa söylenir; tempo sayacı kişiyi görmez.
                  _LastTime(last, h, at: rival?.at ?? log?.at, passed: c.cameraReps && mark != null && c.reps > mark),
                  if (!work && c.showsLoad) ...[SizedBox(height: gap * 0.6), _Load(c: c, lang: lang, onLoad: onLoad)],
                  if (loadPill) ...[SizedBox(height: gap * 0.6), LoadChip(kg: c.load, lang: lang, small: true, onTap: () => onLoad!())],
                  // Hazırlıkta ağırlık düğmesi varsa ve yer darsa ipucu hareket başlayınca görünür.
                  if (work || !c.showsLoad || (h >= 600 && MediaQuery.textScalerOf(context).scale(10) <= 12)) ...[
                    SizedBox(height: gap),
                    // Hareketi bilen kişiye bugünkü yenilik söylenir: yavaş iniş ya da bekleme.
                    // Beklerken başlangıç duruşu yazar: ilk adım hep odur.
                    if ((hold ? _startOf(ex, lang, h) : null) case final start?)
                      _Cue(start, h, lines: 3)
                    else
                      _Cue(styleCue(ex, it.dosage.style) ?? ex.cue.of(lang), h),
                  ],
                  // Uyarlama notu bir kez, hareket başlamadan görünür.
                  if (it.adaptedFrom != null && !work) ...[
                    SizedBox(height: gap * 0.4),
                    Text('ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)]), style: _info(13), textAlign: TextAlign.center),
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

enum _RestSlot { title, ring, entry, picture, info }

/// Dört öğe arasındaki boşluklar eşittir; görsel kişiyi tam genişlikte gösterecek kadar
/// yer alır, yer darsa en son o küçülür.
class _RestLayout extends MultiChildLayoutDelegate {
  final String exercise;
  final double ring;

  /// Alttaki bölüm kalan yere sığdırılır (ağırlık sorusu); görsel yer varsa çizilir.
  final bool fit;
  _RestLayout(this.exercise, this.ring, {this.fit = false});

  @override
  void performLayout(Size size) {
    final wide = BoxConstraints(maxWidth: size.width - 40, maxHeight: size.height);
    final title = layoutChild(_RestSlot.title, wide);
    final info = layoutChild(_RestSlot.info, fit ? wide.copyWith(maxHeight: math.max(0, size.height - title.height - ring - 24)) : wide);
    layoutChild(_RestSlot.ring, BoxConstraints.tight(Size.square(ring)));
    final entry = hasChild(_RestSlot.entry) ? layoutChild(_RestSlot.entry, wide.tighten(width: size.width - 40)).height : 0.0;
    final free = size.height - title.height - info.height - ring - entry;
    final least = math.min(12.0, size.height * 0.014);
    final figure = PlayerPicture.figureHeight(exercise, size.width);
    // Alçak pozlarda üstte biraz nefes payı, ayakta duranlarda yalnız kişi.
    final want = math.min(math.max(figure, math.min(figure * 1.2, size.width * 0.5)), PlayerPicture.fullHeight(exercise, size.width));
    var pic = math.max(0.0, math.min(want, free - least * (entry > 0 ? 5 : 4)));
    // Seçilemeyecek kadar küçük kalan görsel hiç çizilmez; yer boşluklara kalır.
    if (pic < 44) pic = 0;
    layoutChild(_RestSlot.picture, BoxConstraints.tight(Size(size.width, pic)));
    // Başlık halkaya, bilgi görsele aittir: o aralıklar daha dar.
    final gap = (free - pic) / (entry > 0 ? 5.4 : 4.4);
    var y = gap * 0.5;
    positionChild(_RestSlot.title, Offset((size.width - title.width) / 2, y));
    y += title.height + gap * 0.9;
    positionChild(_RestSlot.ring, Offset((size.width - ring) / 2, y));
    y += ring + gap * (entry > 0 ? 1 : 1.2);
    if (entry > 0) {
      positionChild(_RestSlot.entry, Offset(20, y));
      y += entry + gap * 1.2;
    }
    positionChild(_RestSlot.picture, Offset(0, y));
    y += pic + gap * 0.9;
    positionChild(_RestSlot.info, Offset((size.width - info.width) / 2, y));
  }

  @override
  bool shouldRelayout(_RestLayout old) => old.exercise != exercise || old.ring != ring || old.fit != fit;
}

/// Dinlenmede sıradaki hareket: adı ve dozu. Yeni harekette satırın sonunda "Nasıl yapılır?"
/// yazar, iki satırın tamamı dokunulur (ek yükseklik yok, görsel küçülmez).
class _NextMove extends StatelessWidget {
  final Widget name;
  final String line;
  final double size;
  final VoidCallback? onHowTo;
  const _NextMove({required this.name, required this.line, required this.size, this.onHowTo});

  @override
  Widget build(BuildContext context) {
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        name,
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(line, style: _info(size), maxLines: 1),
              if (onHowTo != null) ...[
                const SizedBox(width: 12),
                const Icon(Icons.help_outline_rounded, size: 20, color: GlassColors.mintText),
                const SizedBox(width: 5),
                Text('ev.player.howTo'.tr(), style: GlassType.strong(size).copyWith(color: GlassColors.mintText), maxLines: 1),
              ],
            ],
          ),
        ),
      ],
    );
    return onHowTo == null ? body : Semantics(button: true, child: GlassTouch(borderRadius: BorderRadius.circular(18), onTap: onHowTo!, child: body));
  }
}

class _Rest extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final int total;
  final OpenLoad? onLoad;
  final VoidCallback? onHowTo;
  const _Rest({required this.c, required this.lang, required this.total, this.onLoad, this.onHowTo});

  @override
  Widget build(BuildContext context) {
    final it = c.item, asked = c.asked, step = c.step;
    final soft = evReduceMotion(context) ? 0 : 1;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight, w = box.maxWidth;
        final small = h < 520, asks = asked != null || step != null;
        final done = asks ? null : c.editable;
        // Kısa ekranda sonuç satırına yer açmak için "Dinlen" halkanın içine girer.
        final tight = small && (asks || done != null);
        // Az önceki setin sonucu da sığsın diye halka biraz küçülür.
        final ring = math.min(w * 0.47, h * (small ? 0.26 : 0.29) * (asks ? 0.74 : (done == null ? 1 : 0.82))).clamp(small && asks ? 76.0 : 88.0, asks ? 150.0 : 230.0);
        final next = done == null || !identical(done.$1, it);
        final last = userEndsSet(it) && c.prep == null ? (next ? c.lastTime?.call(it.exercise) : null) : null;
        final lastText = last == null ? null : resultsLabel(last, lang);
        final name = '${'ev.player.next'.tr()}: ${it.exercise.name.of(lang)}';
        final title =
            tight
                ? const SizedBox.shrink()
                : Text('ev.player.rest'.tr(), style: EvenlyText.display.copyWith(fontSize: (h * 0.056).clamp(24.0, 38.0)), textAlign: TextAlign.center);
        final clock = RestRing(
          size: ring,
          value: (c.remaining - soft) / total,
          child: Padding(
            padding: EdgeInsets.all(ring * 0.13),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlayerNumber(playerClock(c.remaining), ring * 0.44),
                  if (tight)
                    Text('ev.player.rest'.tr(), style: _info(ring * 0.15))
                  else if (c.remaining < 60)
                    Text(playerSecondsUnit(), style: _info(ring * 0.12)),
                ],
              ),
            ),
          ),
        );
        Widget fitted(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: math.min(w - 40, 460), child: child));
        // Kilo bulundu ya da hareket bitti: görselin yerinde çıkılan kilolar durur.
        if (step != null && (step.found || c.itemIndex != step.index)) {
          final room = h - ring - (tight ? 0 : 60) - 262 * MediaQuery.textScalerOf(context).scale(10) / 10;
          return Column(
            children: [
              SizedBox(height: h * 0.012),
              title,
              SizedBox(height: tight ? 0 : h * 0.014),
              clock,
              Expanded(child: Center(child: fitted(LoadFound(c: c, step: step, lang: lang, onLoad: onLoad, bars: room.clamp(0, 230), small: small)))),
            ],
          );
        }
        if (asks) {
          final e = asked?.exercise ?? it.exercise;
          return CustomMultiChildLayout(
            delegate: _RestLayout(e.id, ring, fit: true),
            children: [
              LayoutId(id: _RestSlot.picture, child: PlayerPicture(exercise: e, tint: _studioRest, animate: !c.paused)),
              LayoutId(id: _RestSlot.title, child: title),
              LayoutId(id: _RestSlot.ring, child: clock),
              LayoutId(
                id: _RestSlot.info,
                child: fitted(
                  asked != null
                      ? LoadAsk(key: ValueKey(c.lastSet), c: c, lang: lang, onLoad: onLoad, small: h < 560)
                      : LoadChange(c: c, step: step!, lang: lang, small: h < 560),
                ),
              ),
            ],
          );
        }
        return CustomMultiChildLayout(
          delegate: _RestLayout(it.exercise.id, ring),
          children: [
            LayoutId(id: _RestSlot.picture, child: PlayerPicture(exercise: it.exercise, tint: _studioRest, animate: !c.paused)),
            LayoutId(id: _RestSlot.title, child: title),
            LayoutId(id: _RestSlot.ring, child: clock),
            if (done != null)
              LayoutId(
                id: _RestSlot.entry,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ev.player.justDone'.tr(args: [done.$1.exercise.name.of(lang), '${done.$2 + 1}']),
                        style: GlassType.strong(small ? 15 : 17).copyWith(height: 1.25),
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SetEntry(
                      exercise: done.$1.exercise,
                      dosage: done.$1.dosage,
                      result: done.$3,
                      lang: lang,
                      owned: c.ownedLoads,
                      onChanged: (r) {
                        final old = done.$3;
                        c.editLastSet(
                          amount: r.amount == old.amount && r.source == old.source ? null : r.amount,
                          kg: r.kg == old.kg ? null : r.kg,
                          dumbbells: r.dumbbells == old.dumbbells ? null : r.dumbbells,
                        );
                      },
                      onTypeKg: onLoad == null ? null : () => onLoad!(done: true),
                    ),
                    if (c.win case final w?) ...[
                      SizedBox(height: small ? 4 : 8),
                      _Win(w, timed: done.$1.dosage.type == DosageType.time, lang: lang),
                    ],
                  ],
                ),
              ),
            LayoutId(
              id: _RestSlot.info,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NextMove(
                    name: _Name(name, small ? 20 : (name.length <= 24 ? 26 : 23)),
                    line: [
                      if (c.prep != null) 'ev.player.prepSet'.tr(),
                      dosageLabel(c.dosage),
                      if (c.prep != null) ...[
                        if (c.load == null) 'ev.player.noWeight'.tr(),
                      ] else if (it.sets > 1) 'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']),
                    ].join(' · '),
                    size: small ? 17 : 18,
                    onHowTo: next ? onHowTo : null,
                  ),
                  _LastTime(lastText, h, at: last?.at),
                  if (c.showsLoad) ...[SizedBox(height: next ? 6 : 2), _Load(c: c, lang: lang, onLoad: onLoad, nextSet: !next)],
                  if (it.adaptedFrom != null)
                    Text('ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)]), style: _info(13), textAlign: TextAlign.center),
                  // Sıradaki yeni hareketin nasıl yapıldığına dinlenirken bakılır.
                ],
              ),
            ),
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
    final work = c.phase == PlayerPhase.work && c.leadIn == 0;
    final at = work ? breathStepAt(steps, c.workElapsed) : null;
    final name = ex.name.of(lang);
    final left = c.remaining < 60 ? 'ev.unit.sec'.tr(args: ['${c.remaining}']) : playerClock(c.remaining);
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
                FittedBox(fit: BoxFit.scaleDown, child: Text(playerSetLine(c, lang), style: _setStyle(h), textAlign: TextAlign.center, maxLines: 1)),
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
                  null => 'ev.player.position'.tr(),
                  BreathingStepType.inhale => 'ev.player.breatheIn'.tr(),
                  BreathingStepType.exhale => 'ev.player.breatheOut'.tr(),
                  final hold => MindCatalog.phaseLabel(hold, context.locale.toString()),
                },
                style: EvenlyText.display.copyWith(fontSize: (h * 0.062).clamp(26.0, 40.0)),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: h * 0.008),
              if (c.waitsReady)
                FittedBox(fit: BoxFit.scaleDown, child: Text('ev.player.readyHint'.tr(), style: _info(_paceSize(h)).copyWith(height: 1.3), maxLines: 1))
              else
                PlayerNumber('${at == null ? (c.leadIn > 0 ? c.leadIn : c.remaining) : at.step.duration - at.intoStep}', big, unit: playerSecondsUnit(), quietUnit: false),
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

/// Panelin yan düğmesi. [on] verilirse açık/kapalı durumudur.
class PlayerAction {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final String? hint;
  final bool? on;

  /// Şu an beklenen asıl eylem ("Bitti"): dolu görünür.
  final bool primary;
  const PlayerAction(this.label, this.onTap, {this.icon, this.hint, this.on, this.primary = false});

  factory PlayerAction.sound({required bool on, required VoidCallback onTap}) => PlayerAction(
    'ev.player.sound'.tr(),
    onTap,
    icon: on ? Icons.volume_up_rounded : Icons.volume_off_rounded,
    hint: 'ev.player.voice'.tr(),
    on: on,
  );
}

/// Yüzen kontrol camı: ortada duraklatma, yanlarda ikincil eylemler. Yüzeyi ana
/// navigasyonla aynıdır ([GlassBar]).
class PlayerPanel extends StatelessWidget {
  final VoidCallback onPause;
  final PlayerAction left, right;

  /// Duraklatılınca aynı düğme sürdürür (duraklatma paneli olmayan tek hareket ekranı).
  final bool paused;
  const PlayerPanel({super.key, required this.onPause, required this.left, required this.right, this.paused = false});

  Widget _side(PlayerAction a) {
    final color = a.on == false ? GlassColors.textSoft : (a.primary ? GlassColors.onMint : EvenlyColors.text);
    final text = WordText(a.label, style: GlassType.strong(18).copyWith(height: 1.2, color: color), textAlign: TextAlign.center, maxLines: 2);
    return EvPressable(
      child: Semantics(
        button: true,
        toggled: a.on,
        label: a.hint,
        excludeSemantics: a.hint != null,
        onTap: a.hint != null ? a.onTap : null,
        child: DecoratedBox(
          decoration:
              a.primary
                  ? BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [GlassColors.mintTop, GlassColors.mintBottom],
                    ),
                  )
                  : const BoxDecoration(),
          child: GlassTouch(
            borderRadius: BorderRadius.circular(34),
            onTap: a.onTap,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child:
                    a.icon == null
                        ? text
                        : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [Icon(a.icon, size: 26, color: color), const SizedBox(width: 8), text],
                          ),
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => GlassBar(
    radius: BorderRadius.circular(SessionPlayerView.panelHeight(context) / 2),
    builder:
        (context, _) => Padding(
          padding: const EdgeInsets.all(5),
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
                    label: (paused ? 'ev.live.resume' : 'ev.player.pause').tr(),
                    child: Container(
                      key: const ValueKey('player-pause'),
                      width: 66,
                      height: 66,
                      // Asıl eylem sağdaysa ("Bitti") duraklatma geri çekilir: tek dolu düğme olur.
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: right.primary ? const Color(0x24EDF5EF) : null,
                        gradient:
                            right.primary
                                ? null
                                : const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [GlassColors.mintTop, GlassColors.mintBottom],
                                ),
                        border: Border.all(color: const Color(0x40FFFFFF)),
                        boxShadow: right.primary ? null : const [BoxShadow(color: Color(0x40040A07), blurRadius: 10, offset: Offset(0, 4))],
                      ),
                      child: GlassTouch(
                        borderRadius: BorderRadius.circular(33),
                        onTap: onPause,
                        child: Center(
                          child: Icon(
                            paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                            size: 42,
                            color: right.primary ? EvenlyColors.text : GlassColors.onMint,
                          ),
                        ),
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
class PlayerAppear extends StatelessWidget {
  final Widget child;
  const PlayerAppear({super.key, required this.child});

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

/// Oynatıcının zemini; dinlenmede daha yumuşak ışıklı.
class PlayerBackdrop extends StatelessWidget {
  final bool rest;
  const PlayerBackdrop({super.key, required this.rest});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _BackdropPainter(rest: rest));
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
