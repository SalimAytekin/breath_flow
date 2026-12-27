import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../application/session_player_controller.dart';
import '../domain/set_tracking.dart';
import '../domain/start_trial.dart';
import 'body_common.dart' show ExerciseThumb;
import 'body_labels.dart';
import 'player_picture.dart';
import 'session_pause.dart' show SafetyColors;
import 'session_player_view.dart';
import 'set_entry.dart';

/// Başlangıç ağırlığı denemesinin oynatıcı üstündeki ekranları: "Kaç tekrar daha
/// yapabilirdin?", sonucu ve antrenmandan önce bugünkü ağırlıklar. Evdeki dambılların hepsi
/// deneme için ağırsa önce o söylenir.
class TrialView extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final VoidCallback onPause;
  final VoidCallback onPain;

  /// Ağırlık penceresi: sıra verilmezse denenen hareketin sonucu değişir.
  final void Function([int? index]) onLoad;

  /// Evdeki dambıllara daha hafifini ekler.
  final VoidCallback onOwned;
  const TrialView({super.key, required this.c, required this.lang, required this.onPause, required this.onPain, required this.onLoad, required this.onOwned});

  @override
  Widget build(BuildContext context) {
    final advice = c.advice;
    final scene = c.phase == PlayerPhase.review ? 'review' : (c.trialTooHeavy ? 'heavy' : (advice == null ? 'ask' : 'result'));
    return BlockSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const PlayerBackdrop(rest: true),
          SafeArea(
            minimum: const EdgeInsets.only(bottom: 10),
            child: Column(
              children: [
                SizedBox(height: SessionPlayerView.barHeight, child: _bar(back: scene == 'result')),
                Expanded(
                  child: PlayerAppear(
                    key: ValueKey((scene, c.at, c.attempt)),
                    child: switch (scene) {
                      'review' => _Review(c: c, lang: lang, onLoad: onLoad),
                      'heavy' => _TooHeavy(c: c, lang: lang, onLoad: onLoad, onOwned: onOwned),
                      'result' => _Result(c: c, a: advice!, lang: lang, onLoad: onLoad),
                      _ => _Ask(c: c, lang: lang, onPain: onPain),
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Oynatıcının üst çubuğuyla aynı yer: solda kapat (sonuçta: cevabı değiştir), ortada adım.
  Widget _bar({required bool back}) => Row(
    children: [
      const SizedBox(width: 6),
      IconButton(
        tooltip: (back ? 'ev.common.back' : 'ev.player.pause').tr(),
        onPressed: back ? c.undoTrialAnswer : onPause,
        icon: Icon(back ? Icons.arrow_back_rounded : Icons.close_rounded, size: 26, color: EvenlyColors.text),
      ),
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(c.phase == PlayerPhase.review ? 'ev.trial.before'.tr() : playerStepLine(c), style: GlassType.strong(16)),
        ),
      ),
      const SizedBox(width: 54),
    ],
  );
}

/// Üstte hareketin görseli (yer kalırsa), ortada içerik, altta düğmeler. Sığmazsa içerik kayar.
class _Scene extends StatelessWidget {
  final SessionPlayerController c;
  final List<Widget> children;
  final List<Widget> actions;

  /// İçerik ile düğmelerin yaklaşık yüksekliği: görsele kalan yer bundan bulunur.
  final double need;
  const _Scene({required this.c, required this.children, required this.actions, required this.need});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final id = c.item.exercise.id, scale = MediaQuery.textScalerOf(context).scale(10) / 10;
      final free = box.maxHeight - need * math.max(1, scale);
      final picture = math.min(free, PlayerPicture.fullHeight(id, box.maxWidth));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder:
                  (context, inner) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: inner.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (picture >= 160) ...[
                            ExcludeSemantics(
                              child: SizedBox(height: picture, child: PlayerPicture(exercise: c.item.exercise, tint: const Color(0xFF496F5F), animate: false)),
                            ),
                            const SizedBox(height: 14),
                          ],
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                          ),
                        ],
                      ),
                    ),
                  ),
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(20, 10, 20, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: actions)),
        ],
      );
    },
  );
}

class _Title extends StatelessWidget {
  final String title;
  final String sub;
  const _Title(this.title, this.sub);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(header: true, liveRegion: true, child: WordText(title, style: GlassType.hero.copyWith(fontSize: 26, height: 1.2), textAlign: TextAlign.center)),
      const SizedBox(height: 6),
      Text(sub, style: GlassType.body.copyWith(fontSize: 16, height: 1.35), textAlign: TextAlign.center),
    ],
  );
}

/// Dokunulan koyu yüzey: cevaplar.
class _Tile extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  final double height;
  const _Tile({super.key, required this.onTap, required this.child, required this.height});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return EvPressable(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0x4D0A1410), borderRadius: radius, border: Border.all(color: const Color(0x4DEDF5EF))),
          child: GlassTouch(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), child: Center(child: child)),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ask extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final VoidCallback onPain;
  const _Ask({required this.c, required this.lang, required this.onPain});

  @override
  Widget build(BuildContext context) {
    void pick(TrialAnswer a) {
      HapticFeedback.selectionClick();
      c.answerTrial(a);
    }

    Widget count(String n, TrialAnswer a) => Expanded(
      child: MergeSemantics(
        child: _Tile(
          key: ValueKey('trial-${a.name}'),
          height: 88,
          onTap: () => pick(a),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(n, style: GlassType.strong(30).copyWith(color: GlassColors.mintText, height: 1.1)),
                const SizedBox(height: 2),
                Text('ev.trial.reps'.tr(), style: GlassType.soft.copyWith(fontSize: 14, height: 1.2)),
              ],
            ),
          ),
        ),
      ),
    );
    Widget word(String key, TrialAnswer a) => Expanded(
      child: _Tile(
        key: ValueKey('trial-${a.name}'),
        height: 56,
        onTap: () => pick(a),
        child: Text(key.tr(), style: GlassType.strong(16).copyWith(height: 1.2), textAlign: TextAlign.center),
      ),
    );
    return _Scene(
      c: c,
      need: 350,
      actions: [EvTextButton('ev.pain.button'.tr(), icon: Icons.healing_outlined, color: SafetyColors.accent, onPressed: onPain)],
      children: [
        _Title('ev.trial.ask'.tr(), '${c.item.exercise.name.of(lang)} · ${kgLabel(c.load!, lang)}'),
        const SizedBox(height: 20),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              count('5+', TrialAnswer.easy),
              const SizedBox(width: 10),
              count('2–4', TrialAnswer.right),
              const SizedBox(width: 10),
              count('0–1', TrialAnswer.hard),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [word('ev.trial.failed', TrialAnswer.failed), const SizedBox(width: 10), word('ev.trial.unsure', TrialAnswer.unsure)],
          ),
        ),
      ],
    );
  }
}

/// Evdeki dambılların hepsi deneme referansından ağır: hiçbiri önerilmez.
class _TooHeavy extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final void Function([int? index]) onLoad;
  final VoidCallback onOwned;
  const _TooHeavy({required this.c, required this.lang, required this.onLoad, required this.onOwned});

  @override
  Widget build(BuildContext context) {
    final e = c.item.exercise, easier = c.easierOption;
    final least = c.ownedLoads.reduce(math.min), reference = TrialRules.referenceKg(e, trained: c.trained);
    return _Scene(
      c: c,
      need: 400 + (easier == null ? 0 : 60),
      actions: [
        EvButton('ev.trial.addLighter'.tr(), onPressed: onOwned),
        const SizedBox(height: 8),
        EvButton('ev.trial.pickOwn'.tr(), kind: EvButtonKind.secondary, onPressed: onLoad),
        if (easier != null) ...[
          const SizedBox(height: 8),
          EvButton('ev.player.easeMove'.tr(args: [easier.name.of(lang)]), kind: EvButtonKind.secondary, onPressed: c.easierTrial),
        ],
        EvTextButton('ev.trial.skip'.tr(), onPressed: c.skipTrial),
      ],
      children: [
        _Title('ev.trial.tooHeavy'.tr(), e.name.of(lang)),
        const SizedBox(height: 12),
        if (reference != null)
          Text(
            'ev.trial.tooHeavySub'.tr(args: [for (final kg in [reference, least]) kgLabel(kg, lang).replaceAll(' ', '\u00A0')]),
            style: GlassType.body.copyWith(fontSize: 16, height: 1.4),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  final SessionPlayerController c;
  final TrialAdvice a;
  final String lang;
  final void Function([int? index]) onLoad;
  const _Result({required this.c, required this.a, required this.lang, required this.onLoad});

  @override
  Widget build(BuildContext context) {
    final kg = kgLabel(a.kg, lang), e = c.item.exercise;
    final (title, sub) = switch (a.verdict) {
      TrialVerdict.fits => ('ev.trial.fits', 'ev.trial.fitsSub'),
      TrialVerdict.unsure => ('ev.trial.unsureTitle', 'ev.trial.unsureSub'),
      TrialVerdict.light => ('ev.trial.light', a.retry != null ? 'ev.trial.lightTry' : (a.gap ? 'ev.trial.lightGap' : 'ev.trial.lightStay')),
      TrialVerdict.heavy => ('ev.trial.heavy', a.pick ? 'ev.trial.heavyPick' : 'ev.trial.heavySub'),
      TrialVerdict.lightest => ('ev.trial.lightest', 'ev.trial.lightestSub'),
    };
    final hard = a.verdict == TrialVerdict.lightest;
    final fewer = hard ? c.fewerOption : null, easier = hard ? c.easierOption : null;
    final go = 'ev.player.easeTo'.tr(args: [kg]);
    return _Scene(
      c: c,
      need: 330 + (a.retry == null ? 0 : 60) + (fewer == null ? 0 : 120),
      actions: [
        if (fewer != null) ...[
          EvButton('ev.player.easeReps'.tr(args: ['${c.dosage.amount} → $fewer']), onPressed: () => c.acceptTrial(fewer: true)),
          const SizedBox(height: 8),
          if (easier != null)
            EvButton('ev.player.easeMove'.tr(args: [easier.name.of(lang)]), kind: EvButtonKind.secondary, onPressed: c.easierTrial),
          EvTextButton(go, onPressed: c.acceptTrial),
        ] else ...[
          EvButton(go, onPressed: c.acceptTrial),
          if (a.retry != null) ...[
            const SizedBox(height: 8),
            EvButton('ev.trial.retry'.tr(args: [kgLabel(a.retry!, lang)]), kind: EvButtonKind.secondary, onPressed: c.retryTrial),
          ],
        ],
      ],
      children: [
        _Title(title.tr(), sub.tr()),
        const SizedBox(height: 22),
        Text('ev.trial.today'.tr(args: [e.name.of(lang)]), style: GlassType.soft.copyWith(fontSize: 15), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Center(
          child: EvPressable(
            child: Semantics(
              button: true,
              child: GlassTouch(
                borderRadius: BorderRadius.circular(22),
                onTap: onLoad,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PlayerNumber(kgNumber(a.kg, lang), 64, unit: 'kg'),
                        const SizedBox(width: 14),
                        const Icon(Icons.edit_rounded, size: 22, color: GlassColors.mintText),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(loadKindLabel(e, c.dumbbellsAt(c.at)), style: GlassType.soft, textAlign: TextAlign.center),
      ],
    );
  }
}

class _Review extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final void Function([int? index]) onLoad;
  const _Review({required this.c, required this.lang, required this.onLoad});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          children: [
            Semantics(header: true, child: WordText('ev.trial.review'.tr(), style: GlassType.hero.copyWith(fontSize: 26, height: 1.2))),
            const SizedBox(height: 4),
            Text('ev.trial.reviewSub'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
            const SizedBox(height: 14),
            GlassGroup(children: [for (final i in c.reviewItems) _row(i)]),
          ],
        ),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 0), child: EvButton('ev.trial.start'.tr(), icon: Icons.play_arrow_rounded, onPressed: c.startMain)),
    ],
  );

  Widget _row(int i) {
    final it = c.items[i], e = it.exercise, kg = c.loadAt(i), was = c.replacedSets[i];
    final found = c.trialResults[e.id]?.kg;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExerciseThumb(e, width: 76),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WordText(e.name.of(lang), style: GlassType.strong(17).copyWith(height: 1.25)),
                const SizedBox(height: 2),
                Text(it.sets > 1 ? '${it.sets} × ${dosageLabel(it.dosage)}' : dosageLabel(it.dosage), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                if (found != null && found == kg) Text('ev.trial.found'.tr(), style: GlassType.soft),
                const SizedBox(height: 4),
                LoadChip(kg: kg, lang: lang, note: kg == null || !usesDumbbells(e) ? null : loadKindLabel(e, c.dumbbellsAt(i)), small: true, onTap: () => onLoad(i)),
                if (was != null) ...[
                  const SizedBox(height: 8),
                  Text('ev.trial.replaced'.tr(args: ['$was', '${it.sets}']), style: GlassType.body.copyWith(height: 1.35)),
                  Semantics(
                    button: true,
                    child: GlassTouch(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => c.restoreSet(i),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: GlassSpace.touch),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.undo_rounded, size: 18, color: GlassColors.mintText),
                            const SizedBox(width: 6),
                            Flexible(child: Text('ev.trial.restore'.tr(args: ['$was']), style: GlassType.strong(14).copyWith(color: GlassColors.mintText))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
