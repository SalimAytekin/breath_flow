import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../application/session_player_controller.dart';
import '../domain/body_models.dart' show DosageType;
import '../domain/set_tracking.dart';
import '../domain/start_load.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'session_player_view.dart' show OpenLoad;
import 'set_entry.dart';

/// Yeni hareketin kilosu dinlenirken bulunur: tek soru, ardından sıradaki kilo ya da
/// "kilonu bulduk". Hepsi dinlenme ekranının kendi yerinde durur; ayrı pencere açılmaz.

TextStyle _big(double size, [Color color = EvenlyColors.text]) => EvenlyText.counter.copyWith(fontSize: size, color: color, height: 1);

/// "9 kg": sayı büyük, birim küçük.
class KgText extends StatelessWidget {
  final double kg, size;
  final String lang;
  final Color color;
  const KgText(this.kg, this.size, {super.key, required this.lang, this.color = EvenlyColors.text});

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(kgNumber(kg, lang), style: _big(size, color)),
        SizedBox(width: size < 40 ? 4 : 7),
        Text('kg', style: GlassType.soft.copyWith(fontSize: size < 40 ? 14 : size * 0.32, height: 1)),
      ],
    ),
  );
}

/// Yuvarlak, iri − ve + düğmesi.
class RoundStep extends StatelessWidget {
  final IconData icon;
  final String label;
  final double size;
  final VoidCallback? onTap;
  const RoundStep(this.icon, {super.key, required this.label, this.size = 56, this.onTap});

  @override
  Widget build(BuildContext context) => EvPressable(
    child: Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0x1FEDF5EF), border: Border.all(color: const Color(0x40EDF5EF))),
        child: GlassTouch(
          borderRadius: BorderRadius.circular(size / 2),
          onTap:
              onTap == null
                  ? () {}
                  : () {
                    HapticFeedback.selectionClick();
                    onTap!();
                  },
          child: Icon(icon, size: size / 2, color: onTap == null ? EvenlyColors.textFaint : EvenlyColors.text),
        ),
      ),
    ),
  );
}

class _Title extends StatelessWidget {
  final String text;
  final double size;
  final Color color;
  const _Title(this.text, {this.size = 28, this.color = EvenlyColors.text});

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    liveRegion: true,
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, style: GlassType.hero.copyWith(fontSize: size, color: color, height: 1.2), maxLines: 1)),
  );
}

/// "6 kg nasıl geldi?" ve dört cevap. Yazılan tekrar yanlışsa aynı yerde düzeltilir.
class LoadAsk extends StatefulWidget {
  final SessionPlayerController c;
  final String lang;
  final OpenLoad? onLoad;

  /// Kısa ekran: düğmeler incelir.
  final bool small;
  const LoadAsk({super.key, required this.c, required this.lang, this.onLoad, this.small = false});

  @override
  State<LoadAsk> createState() => _LoadAskState();
}

class _LoadAskState extends State<LoadAsk> {
  bool _fixing = false;

  SessionPlayerController get c => widget.c;

  Widget _tile(LoadFeel f) {
    final timed = c.asked!.dosage.type == DosageType.time;
    return Expanded(
      child: EvPressable(
        child: Semantics(
          button: true,
          child: Container(
            height: widget.small ? 58 : 80,
            decoration: BoxDecoration(
              color: const Color(0x4D0A1410),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0x4DEDF5EF)),
            ),
            child: GlassTouch(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                HapticFeedback.mediumImpact();
                c.feel(f);
              },
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('ev.start.${f.name}'.tr(), style: GlassType.strong(widget.small ? 17 : 20).copyWith(height: 1.2)),
                        const SizedBox(height: 2),
                        Text('ev.start.${f.name}${timed ? 'Time' : 'Sub'}'.tr(), style: GlassType.soft.copyWith(fontSize: widget.small ? 12.5 : 14, height: 1.2)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _entry() {
    final done = c.editable!, old = done.$3;
    return SetEntry(
      exercise: done.$1.exercise,
      dosage: done.$1.dosage,
      result: old,
      lang: widget.lang,
      owned: c.ownedLoads,
      onChanged:
          (r) => c.editLastSet(
            amount: r.amount == old.amount && r.source == old.source ? null : r.amount,
            kg: r.kg == old.kg ? null : r.kg,
            dumbbells: r.dumbbells == old.dumbbells ? null : r.dumbbells,
          ),
      onTypeKg: widget.onLoad == null ? null : () => widget.onLoad!(done: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final done = c.editable!, set = done.$3, kg = c.askedKg, size = widget.small ? 23.0 : 28.0;
    final gap = SizedBox(height: widget.small ? 8 : 10);
    if (kg == null) return _pick(size);
    final reps = done.$1.dosage.type == DosageType.reps;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Title('ev.start.ask'.tr(args: [kgLabel(kg, widget.lang)]), size: size),
        SizedBox(height: widget.small ? 8 : 14),
        if (_fixing) ...[
          _entry(),
          EvTextButton('ev.common.save'.tr(), icon: Icons.check_rounded, onPressed: () => setState(() => _fixing = false)),
        ] else ...[
          Row(children: [_tile(LoadFeel.veryLight), const SizedBox(width: 10), _tile(LoadFeel.light)]),
          gap,
          Row(children: [_tile(LoadFeel.right), const SizedBox(width: 10), _tile(LoadFeel.heavy)]),
          SizedBox(height: widget.small ? 0 : 4),
          EvTextButton(
            setLabel(set, widget.lang, timed: !reps),
            icon: Icons.edit_rounded,
            onPressed: () => setState(() => _fixing = true),
          ),
        ],
      ],
    );
  }

  /// Kilosu yazılmamış set: önce kaç kiloyla yapıldığı seçilir.
  Widget _pick(double size) {
    final e = c.editable!.$1.exercise, near = StartRules.referenceKg(e, trained: true) ?? 0;
    final owned =
        usesBarbell(e)
            ? const <double>[]
            : ((List.of(c.ownedLoads)..sort((a, b) => (a - near).abs().compareTo((b - near).abs()))).take(5).toList()..sort());
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Title('ev.start.askKg'.tr(), size: size),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kg in owned) EvChip(kgLabel(kg, widget.lang), onTap: () => c.editLastSet(kg: kg)),
            EvChip((owned.isEmpty ? 'ev.load.add' : 'ev.start.other').tr(), icon: Icons.edit_rounded, onTap: () => widget.onLoad?.call(done: true)),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// Cevaptan sonra, aynı hareketin sıradaki setinden önce: "Kiloyu artırıyoruz", 6 → 9 kg.
class LoadChange extends StatelessWidget {
  final SessionPlayerController c;
  final LoadStep step;
  final String lang;
  final bool small;
  const LoadChange({super.key, required this.c, required this.step, required this.lang, this.small = false});

  @override
  Widget build(BuildContext context) {
    final it = c.item, kg = c.load ?? step.to, big = small ? 58.0 : 82.0;
    void by(int n) => c.setLoad(stepLoad(it.exercise, kg, n, c.ownedLoads));
    // Yazı kişinin seçtiği kiloyla birlikte değişir.
    final heavy = step.start.sets.lastOrNull?.feel == LoadFeel.heavy;
    final move = kg > step.from ? StartMove.up : (kg < step.from ? StartMove.down : (heavy ? StartMove.pickDown : StartMove.pickUp));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Title('ev.start.${move.name}'.tr(), size: small ? 18 : 20, color: GlassColors.mintText),
        SizedBox(height: small ? 6 : 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Row(
            children: [
              RoundStep(Icons.remove_rounded, label: '−', size: small ? 48 : 56, onTap: kg <= minLoadKg ? null : () => by(-1)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        if (kg != step.from) ...[
                          KgText(step.from, big * 0.45, lang: lang, color: GlassColors.textSoft.withValues(alpha: 0.6)),
                          const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.arrow_forward_rounded, color: GlassColors.mintText, size: 30)),
                        ],
                        _Pop(key: ValueKey(kg), child: KgText(kg, big, lang: lang)),
                      ],
                    ),
                  ),
                ),
              ),
              RoundStep(Icons.add_rounded, label: '+', size: small ? 48 : 56, onTap: () => by(1)),
            ],
          ),
        ),
        SizedBox(height: small ? 6 : 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${'ev.player.next'.tr()}: ${[if (it.sets > 1) 'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']), dosageLabel(it.dosage)].join(' · ')}',
            style: GlassType.strong(small ? 16 : 17),
            maxLines: 1,
          ),
        ),
        _Undo(c),
      ],
    );
  }
}

class _Undo extends StatelessWidget {
  final SessionPlayerController c;
  const _Undo(this.c);

  @override
  Widget build(BuildContext context) => EvTextButton('ev.start.undo'.tr(), icon: Icons.undo_rounded, onPressed: c.undoFeel);
}

/// Yeni değer kısaca büyüyüp yerine oturur.
class _Pop extends StatelessWidget {
  final Widget child;
  const _Pop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: evReduceMotion(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutBack,
    builder: (_, v, child) => Opacity(opacity: v.clamp(0, 1), child: Transform.scale(scale: 0.72 + 0.28 * v, child: child)),
    child: child,
  );
}

/// Kilo bulundu ya da hareket bitti: çıkılan kilolar ve sıradaki iş.
class LoadFound extends StatelessWidget {
  final SessionPlayerController c;
  final LoadStep step;
  final String lang;
  final OpenLoad? onLoad;

  /// Sütunların yüksekliği.
  final double bars;
  final bool small;
  const LoadFound({super.key, required this.c, required this.step, required this.lang, this.onLoad, required this.bars, this.small = false});

  /// Başlık ve altındaki cümle.
  static (String, String) texts(LoadStep s, String lang) {
    final kg = kgLabel(s.to, lang), next = 'ev.start.nextTime'.tr(args: [kg]);
    if (!s.found) return (next, (s.to < s.from || s.move == StartMove.pickDown ? 'ev.start.wasHeavy' : 'ev.start.wasLight').tr());
    return switch (s.move) {
      StartMove.bigStep => ('ev.start.bigStep'.tr(args: [kg]), 'ev.start.bigStepSub'.tr()),
      StartMove.heaviest => ('ev.start.heaviest'.tr(), 'ev.start.heaviestSub'.tr()),
      StartMove.lightest => ('ev.start.lightest'.tr(), 'ev.start.lightestSub'.tr()),
      _ => ('ev.start.found'.tr(), next),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (title, sub) = texts(step, lang);
    final same = c.itemIndex == step.index, easier = same && step.move == StartMove.lightest;
    // Bir üst ağırlık büyük bir adımsa kendiliğinden verilmez; isteyen dener.
    final next = same && step.move == StartMove.bigStep ? stepLoad(step.exercise, step.to, 1, c.ownedLoads) : null;
    final bars = this.bars - (easier ? 90 : (next == null ? 0 : 48));
    final done = [for (final s in step.start.sets) s.kg], all = [...done, if (done.last != step.to) step.to];
    final shown = all.length > 6 ? all.sublist(all.length - 6) : all;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Title(title, size: small ? 23 : 28),
        const SizedBox(height: 3),
        Text(sub, style: GlassType.body.copyWith(fontSize: small ? 15 : 16, height: 1.3), textAlign: TextAlign.center),
        SizedBox(height: small ? 8 : 14),
        if (bars > 60)
          shown.length < 2 || bars < 110
              ? SizedBox(height: bars, child: Center(child: FittedBox(child: _Pop(child: KgText(step.to, 96, lang: lang, color: GlassColors.amber)))))
              : _Bars(shown, height: bars, lang: lang),
        if (easier) _Easier(c),
        if (next != null) Padding(padding: const EdgeInsets.only(top: 8), child: EvChip('ev.load.tryKg'.tr(args: [kgLabel(next, lang)]), onTap: () => c.setLoad(next))),
        SizedBox(height: small ? 8 : 14),
        _NextCard(c: c, lang: lang, onLoad: onLoad, same: same),
        _Undo(c),
      ],
    );
  }
}

/// En hafif ağırlık da zor: bugün daha az tekrar ya da daha kolay hareket.
class _Easier extends StatelessWidget {
  final SessionPlayerController c;
  const _Easier(this.c);

  @override
  Widget build(BuildContext context) {
    final fewer = c.fewerOption, easier = c.easierOption;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (fewer != null && c.isReps) EvChip('ev.unit.reps'.tr(args: ['${c.dosage.amount} → $fewer']), onTap: c.useFewer),
          if (easier != null) EvChip('ev.player.easeMove'.tr(args: [easier.name.of(evLang(context))]), onTap: c.makeEasier),
        ],
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  final List<double> kgs;
  final double height;
  final String lang;
  const _Bars(this.kgs, {required this.height, required this.lang});

  @override
  Widget build(BuildContext context) {
    final most = kgs.reduce((a, b) => a > b ? a : b), room = height - 46, still = evReduceMotion(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: (kgs.length * 92.0).clamp(0, 360),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, kg) in kgs.indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(kgNumber(kg, lang), style: _big(i == kgs.length - 1 ? 38 : 22, i == kgs.length - 1 ? GlassColors.amber : EvenlyColors.text)),
                        ),
                        const SizedBox(height: 7),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: still ? 1 : 0, end: 1),
                          duration: Duration(milliseconds: 380 + i * 160),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => Container(
                            height: (room * (0.18 + 0.82 * kg / most) * v).clamp(4, room),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors:
                                    i == kgs.length - 1
                                        ? const [GlassColors.amberTop, GlassColors.amberBottom]
                                        : [GlassColors.mint.withValues(alpha: 0.75), GlassColors.mint.withValues(alpha: 0.3)],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sıradaki set ya da hareket, kilosuyla.
class _NextCard extends StatelessWidget {
  final SessionPlayerController c;
  final String lang;
  final OpenLoad? onLoad;
  final bool same;
  const _NextCard({required this.c, required this.lang, this.onLoad, required this.same});

  @override
  Widget build(BuildContext context) {
    final it = c.item, e = it.exercise, kg = c.load, loaded = tracksLoad(e);
    final dose = [if (it.sets > 1) same ? 'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']) : '${it.sets} ×', dosageLabel(it.dosage)];
    final style = GlassType.strong(15.5).copyWith(height: 1.2);
    final roomy = MediaQuery.sizeOf(context).width / (MediaQuery.textScalerOf(context).scale(10) / 10) >= 350;
    return GlassTouch(
      borderRadius: BorderRadius.circular(22),
      onTap: loaded ? () => onLoad?.call() : () {},
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
        decoration: BoxDecoration(color: const Color(0x4D0A1410), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0x33EDF5EF))),
        child: Row(
          children: [
            // Dar ekran ya da büyük yazıda yer ada kalır.
            if (roomy) ...[ExerciseThumb(e, width: 72), const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('ev.player.next'.tr(), style: GlassType.soft.copyWith(color: GlassColors.mintText, height: 1.2)),
                  WordText(e.name.of(lang), style: style, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(dose.join(same ? ' · ' : ' '), style: GlassType.soft.copyWith(height: 1.25), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (loaded) ...[
              const SizedBox(width: 10),
              if (kg != null) KgText(kg, 30, lang: lang) else Text('ev.load.add'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
              const SizedBox(width: 6),
              const Icon(Icons.edit_rounded, size: 14, color: GlassColors.textSoft),
            ],
          ],
        ),
      ),
    );
  }
}
