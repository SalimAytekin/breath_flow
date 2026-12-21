// Exercise Journey V2 için küçük arayüz parçaları: "Bugün" satırı, dürüst notlar
// ve hareket değiştirme sayfası. Mevcut bileşenler ve stil kullanılır.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../domain/body_models.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/screening.dart';
import '../domain/journey_v2/swap.dart';
import '../domain/journey_v2/volume.dart' show volumeGroups;
import 'body_common.dart';
import 'body_labels.dart';
import 'package:breathe_flow/utils/locale_case.dart';

/// Günün uyarlaması: enerji ve bugün eksik ekipman (K-34). Varsayılan seansı değiştirmez.
class ReadinessRow extends StatelessWidget {
  final Readiness today;
  final Set<Equipment> gear;
  final ValueChanged<Readiness> onChanged;
  const ReadinessRow({super.key, required this.today, required this.gear, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final optional = gear.where((e) => e != Equipment.none && e != Equipment.wall).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ev.today.title'.tr().upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.textFaint)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            EvChip(
              'ev.today.lowEnergy'.tr(),
              icon: Icons.battery_2_bar_rounded,
              selected: today.energy == Energy.low,
              onTap: () => onChanged(today.copyWith(energy: today.energy == Energy.low ? Energy.normal : Energy.low)),
            ),
            for (final e in optional)
              EvChip(
                'ev.today.noGear'.tr(args: [e.label]),
                icon: Icons.do_not_disturb_on_outlined,
                selected: today.missing.contains(e),
                onTap: () {
                  final m = {...today.missing};
                  m.contains(e) ? m.remove(e) : m.add(e);
                  onChanged(today.copyWith(missing: m));
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Motorun açıklama notları (neden kısa, neden hafif, hangi hedef sığmadı).
class JourneyNotesCard extends StatelessWidget {
  final List<JourneyNote> notes;
  const JourneyNotesCard({super.key, required this.notes});

  static String text(JourneyNote n) {
    final args = [
      for (final a in n.args)
        Goal.values.any((g) => g.name == a)
            ? 'ev.goal.$a'.tr()
            : (volumeGroups.contains(a) ? 'ev.muscleGroup.$a'.tr() : a),
    ];
    return 'ev.${n.key}'.tr(args: [args.join(', ')]);
  }

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return EvCard(
      color: EvenlyColors.surfaceMove,
      padding: const EdgeInsets.all(14),
      radius: EvenlySpace.radiusTile,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: EvenlyColors.move, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final n in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(text(n), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Değiştirme sayfasının sonucu.
class SwapChoice {
  final SwapOption? option;
  final SwapScope scope;

  /// Bugün atla (güvenli seçenek yoksa tek yol).
  final bool skip;

  /// Hareket tercihlerimi sıfırla.
  final bool reset;
  const SwapChoice({this.option, this.scope = SwapScope.today, this.skip = false, this.reset = false});
}

/// Hareket değiştirme: en uygun 3–5 seçenek, "Tüm uygun hareketleri gör", kapsam.
Future<SwapChoice?> showSwapSheet(BuildContext context, {required Exercise from, required List<SwapOption> options, bool persist = true}) {
  return showModalBottomSheet<SwapChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EvenlyColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => _SwapSheet(from: from, options: options, persist: persist),
  );
}

class _SwapSheet extends StatefulWidget {
  final Exercise from;
  final List<SwapOption> options;
  final bool persist;
  const _SwapSheet({required this.from, required this.options, required this.persist});

  @override
  State<_SwapSheet> createState() => _SwapSheetState();
}

class _SwapSheetState extends State<_SwapSheet> {
  bool _all = false;
  SwapOption? _picked;
  SwapScope _scope = SwapScope.today;

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final shown = _all ? widget.options : widget.options.take(swapTopCount).toList();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.86),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ev.swap.title'.tr(), style: EvenlyText.heading, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text('ev.swap.sub'.tr(args: [widget.from.name.of(lang)]), style: EvenlyText.small, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (widget.options.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('ev.swap.none'.tr(), style: EvenlyText.body, textAlign: TextAlign.center),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final o in shown)
                        ExerciseTile(
                          exercise: o.exercise,
                          note: [
                            '${o.dose.sets} × ${dosageLabel(o.dose.dosageOf(o.exercise))}',
                            if (o.reasons.contains('muscles')) 'ev.swap.why.muscles'.tr() else if (o.reasons.contains('pattern')) 'ev.swap.why.pattern'.tr(),
                          ].join(' · '),
                          onTap: () => setState(() => _picked = o),
                          trailing: Icon(
                            _picked == o ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                            color: _picked == o ? EvenlyColors.move : EvenlyColors.textFaint,
                          ),
                        ),
                      if (!_all && widget.options.length > swapTopCount)
                        TextButton(onPressed: () => setState(() => _all = true), child: Text('ev.swap.seeAll'.tr(args: ['${widget.options.length}']))),
                    ],
                  ),
                ),
              if (_picked != null && widget.persist) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final sc in SwapScope.values)
                      EvChip('ev.swap.scope.${sc.name}'.tr(), selected: _scope == sc, onTap: () => setState(() => _scope = sc)),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              EvButton(
                'ev.swap.apply'.tr(),
                icon: Icons.swap_horiz_rounded,
                onPressed: _picked == null ? null : () => Navigator.pop(context, SwapChoice(option: _picked, scope: _scope)),
              ),
              const SizedBox(height: 8),
              EvButton('ev.swap.skipToday'.tr(),
                  kind: EvButtonKind.secondary, icon: Icons.skip_next_rounded, onPressed: () => Navigator.pop(context, const SwapChoice(skip: true))),
              if (widget.persist)
                TextButton(
                  onPressed: () => Navigator.pop(context, const SwapChoice(reset: true)),
                  child: Text('ev.swap.reset'.tr(), style: EvenlyText.small),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kısa sağlık kontrolü (onboarding ve cihazda sonuç yokken). Cevaplar saklanmaz;
/// yalnızca sonuç ([evaluateScreening]) cihazda tutulur.
class ScreeningQuestions extends StatelessWidget {
  final Set<ScreeningQ> yes;
  final bool cleared;
  final ValueChanged<ScreeningQ> onToggle;
  final ValueChanged<bool> onCleared;
  const ScreeningQuestions({super.key, required this.yes, required this.cleared, required this.onToggle, required this.onCleared});

  @override
  Widget build(BuildContext context) {
    final r = evaluateScreening(yes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('ev.screen.title'.tr(), style: EvenlyText.subheading),
        const SizedBox(height: 4),
        Text('ev.screen.sub'.tr(), style: EvenlyText.small),
        const SizedBox(height: 8),
        for (final q in ScreeningQ.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Expanded(child: Text('ev.screen.q.${q.name}'.tr(), style: EvenlyText.body.copyWith(color: EvenlyColors.text))),
              const SizedBox(width: 8),
              EvChip('ev.screen.yes'.tr(), selected: yes.contains(q), onTap: () => onToggle(q)),
            ]),
          ),
        if (r != ScreeningResult.clear) ...[
          const SizedBox(height: 10),
          EvCard(
            color: EvenlyColors.surfaceBreath,
            borderColor: EvenlyColors.breath.withValues(alpha: 0.35),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r == ScreeningResult.needsClearance ? 'ev.screen.needsClearance'.tr() : 'ev.screen.conservative'.tr(),
                  style: EvenlyText.body.copyWith(color: EvenlyColors.text)),
              if (r == ScreeningResult.needsClearance)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: cleared,
                  onChanged: (v) => onCleared(v ?? false),
                  title: Text('ev.screen.cleared'.tr(), style: EvenlyText.small),
                ),
            ]),
          ),
        ],
      ],
    );
  }
}

/// Cihazda tarama sonucu yoksa (yeni cihaz, hesap değişikliği, yedekten geri yükleme)
/// kontrolü yeniden yaptırır; sonucu döndürür (kapatılırsa null).
Future<ScreeningResult?> showScreeningSheet(BuildContext context) {
  final yes = <ScreeningQ>{};
  var cleared = false;
  return showModalBottomSheet<ScreeningResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EvenlyColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ScreeningQuestions(
                  yes: yes,
                  cleared: cleared,
                  onToggle: (q) => set(() => yes.contains(q) ? yes.remove(q) : yes.add(q)),
                  onCleared: (v) => set(() => cleared = v),
                ),
                const SizedBox(height: 14),
                EvButton('ev.common.save'.tr(), onPressed: () {
                  final r = evaluateScreening(yes);
                  Navigator.pop(ctx, r == ScreeningResult.needsClearance && cleared ? ScreeningResult.cleared : r);
                }),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
