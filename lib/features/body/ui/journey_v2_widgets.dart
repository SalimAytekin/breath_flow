// Exercise Journey V2 için küçük arayüz parçaları: "Bugün" satırı, dürüst notlar
// ve hareket değiştirme sayfası. Mevcut bileşenler ve stil kullanılır.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../domain/body_models.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/screening.dart';
import '../domain/journey_v2/swap.dart';
import '../domain/journey_v2/volume.dart' show volumeGroups;
import 'body_common.dart';
import 'body_labels.dart';
import 'player_picture.dart';
import 'session_player_view.dart' show playerStudio;
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Günün uyarlaması: enerji ve bugün eksik ekipman (K-34). Varsayılan seansı değiştirmez.
class ReadinessRow extends StatefulWidget {
  final Readiness today;
  final Set<Equipment> gear;
  final ValueChanged<Readiness> onChanged;
  const ReadinessRow({super.key, required this.today, required this.gear, required this.onChanged});

  @override
  State<ReadinessRow> createState() => _ReadinessRowState();
}

class _ReadinessRowState extends State<ReadinessRow> {
  /// Ekipmanlar yalnız istenince açılır; biri eksikse açık kalır.
  bool _gear = false;

  @override
  Widget build(BuildContext context) {
    final today = widget.today, gear = widget.gear, onChanged = widget.onChanged;
    final optional = gear.where((e) => e != Equipment.none && e != Equipment.wall).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ev.today.title'.tr(), style: GlassType.strong(15)),
        const SizedBox(height: 10),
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
            if (optional.length > 1 && today.missing.isEmpty && !_gear)
              EvChip('ev.today.gear'.tr(), icon: Icons.fitness_center_rounded, onTap: () => setState(() => _gear = true))
            else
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
      for (final a in n.args) Goal.values.any((g) => g.name == a) ? 'ev.goal.$a'.tr() : (volumeGroups.contains(a) ? 'ev.muscleGroup.$a'.tr() : a),
    ];
    return 'ev.${n.key}'.tr(args: [args.join(', ')]);
  }

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return Column(children: [for (final n in notes) SessionNote(text(n))]);
  }
}

/// Seansın bir açıklaması: simge ve metin, kutusuz.
class SessionNote extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const SessionNote(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.color = GlassColors.mintText});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Icon(icon, color: color, size: 20), const SizedBox(width: 12), Expanded(child: Text(text, style: GlassType.body))],
    ),
  );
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
/// Seçilen hareket yerinde açılır: büyük görsel, çalışan kaslar ve ana ipucu.
/// [persist]: kalıcı tercihler sunulur. [canSkip]: hareket bugün atlanabilir.
Future<SwapChoice?> showSwapSheet(
  BuildContext context, {
  required Exercise from,
  required List<SwapOption> options,
  bool persist = true,
  bool canSkip = true,
  String? currentDose,
}) => showEvSheet<SwapChoice>(
  context,
  title: 'ev.swap.title'.tr(),
  padding: EdgeInsets.zero,
  builder: (_) => _SwapSheet(from: from, options: options, persist: persist, canSkip: canSkip, currentDose: currentDose),
);

class _SwapSheet extends StatefulWidget {
  final Exercise from;
  final List<SwapOption> options;
  final bool persist, canSkip;
  final String? currentDose;
  const _SwapSheet({required this.from, required this.options, required this.persist, required this.canSkip, this.currentDose});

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
    final options = widget.options;
    final shown = _all ? options : options.take(swapTopCount).toList();
    const side = EdgeInsets.symmetric(horizontal: 20);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Karşılaştırma için şu anki hareket en üstte durur.
                Padding(
                  padding: side,
                  child: Row(
                    children: [
                      ExerciseThumb(widget.from, width: 76),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ev.swap.current'.tr(), style: GlassType.soft),
                            Text(widget.from.name.of(lang), style: GlassType.strong(16)),
                            if (widget.currentDose != null) Text(widget.currentDose!, style: GlassType.soft),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (options.isEmpty)
                  Padding(padding: side, child: Text('ev.swap.none'.tr(), style: GlassType.body.copyWith(fontSize: 16)))
                else
                  for (final o in shown)
                    _SwapRow(option: o, from: widget.from, picked: _picked == o, onTap: () => setState(() => _picked = _picked == o ? null : o)),
                if (!_all && options.length > swapTopCount)
                  Padding(
                    padding: side,
                    child: EvTextButton('ev.swap.seeAll'.tr(args: ['${options.length}']), onPressed: () => setState(() => _all = true)),
                  ),
                if (widget.persist)
                  // Kalıcı tercihleri silmek bugünkü seçimden ayrı durur.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ev.swap.prefs'.tr(), style: GlassType.strong(14)),
                        Text('ev.swap.resetNote'.tr(), style: GlassType.soft),
                        TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: GlassColors.mintText),
                          onPressed: () => Navigator.pop(context, const SwapChoice(reset: true)),
                          child: Text('ev.swap.reset'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_picked != null && widget.persist) ...[
                _ScopeRow(scope: _scope, onChanged: (v) => setState(() => _scope = v)),
                const SizedBox(height: 8),
              ],
              if (options.isNotEmpty)
                EvButton(
                  'ev.swap.apply'.tr(),
                  icon: Icons.swap_horiz_rounded,
                  onPressed: _picked == null ? null : () => Navigator.pop(context, SwapChoice(option: _picked, scope: _scope)),
                ),
              if (!widget.canSkip)
                const SizedBox.shrink()
              else if (options.isEmpty)
                EvButton(
                  'ev.swap.skipToday'.tr(),
                  icon: Icons.skip_next_rounded,
                  onPressed: () => Navigator.pop(context, const SwapChoice(skip: true)),
                )
              else
                EvTextButton('ev.swap.skipToday'.tr(), onPressed: () => Navigator.pop(context, const SwapChoice(skip: true))),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kapsam: "Yalnız bugün" seçili başlar; dokununca kalıcı seçenekler açılır.
class _ScopeRow extends StatelessWidget {
  final SwapScope scope;
  final ValueChanged<SwapScope> onChanged;
  const _ScopeRow({required this.scope, required this.onChanged});

  @override
  Widget build(BuildContext context) => EvSheetOption(
    icon: scope == SwapScope.today ? Icons.today_rounded : Icons.push_pin_outlined,
    title: 'ev.swap.scope.${scope.name}'.tr(),
    subtitle: 'ev.swap.scopeTitle'.tr(),
    trailing: const Icon(Icons.unfold_more_rounded, color: GlassColors.textSoft),
    onTap: () async {
      final v = await showEvSheet<SwapScope>(
        context,
        title: 'ev.swap.scopeTitle'.tr(),
        builder:
            (c) => SingleChildScrollView(
              child: Column(
                children: [
                  for (final s in SwapScope.values)
                    EvSheetOption(title: 'ev.swap.scope.${s.name}'.tr(), selected: s == scope, onTap: () => Navigator.pop(c, s)),
                ],
              ),
            ),
      );
      if (v != null) onChanged(v);
    },
  );
}

class _SwapRow extends StatelessWidget {
  final SwapOption option;
  final Exercise from;
  final bool picked;
  final VoidCallback onTap;
  const _SwapRow({required this.option, required this.from, required this.picked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final o = option, e = o.exercise;
    final why = o.reasons.contains('muscles') ? 'muscles' : (o.reasons.contains('pattern') ? 'pattern' : null);
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WordText(e.name.of(lang), style: GlassType.strong(17).copyWith(height: 1.25)),
        const SizedBox(height: 2),
        Text('${o.dose.sets} × ${dosageLabel(o.dose.dosageOf(e))}', style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
        WordText([levelLabel(e.level), if (why != null) 'ev.swap.why.$why'.tr()].join(' · '), style: GlassType.soft),
      ],
    );
    final mark = Icon(
      picked ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
      color: picked ? GlassColors.mint : GlassColors.textSoft,
      size: 26,
    );
    return Semantics(
      button: true,
      selected: picked,
      child: Material(
        color: picked ? const Color(0x1F9EE1B9) : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
            child: AnimatedSize(
              duration: evReduceMotion(context) ? const Duration(milliseconds: 1) : const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child:
                  picked
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LayoutBuilder(
                            builder:
                                (context, c) => ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: SizedBox(
                                    height: (PlayerPicture.fullHeight(e.id, c.maxWidth)).clamp(0.0, 230.0),
                                    child: PlayerPicture(exercise: e, tint: playerStudio),
                                  ),
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: info), const SizedBox(width: 10), mark]),
                          if (e.primaryMuscles.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            WordText('ev.swap.muscles'.tr(args: [muscleLabels(e.primaryMuscles)]), style: GlassType.body),
                          ],
                          const SizedBox(height: 4),
                          Text(e.cue.of(lang), style: GlassType.body),
                        ],
                      )
                      : Row(
                        children: [ExerciseThumb(e, width: 108), const SizedBox(width: 14), Expanded(child: info), const SizedBox(width: 10), mark],
                      ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kaydırılan içeriğin sonuna gelinince bir kez haber verir (içerik ekrana
/// sığıyorsa hemen). Görülmeden onaylanmaması gereken listeler için.
class SeenToEnd extends StatelessWidget {
  final VoidCallback onEnd;
  final Widget child;
  const SeenToEnd({super.key, required this.onEnd, required this.child});

  /// Son satırın altındaki boşluk kadar pay.
  static const _slack = 40.0;

  bool _check(ScrollMetrics m) {
    if (m.axis == Axis.vertical && m.hasContentDimensions && m.extentAfter <= _slack) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onEnd());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollMetricsNotification>(
    onNotification: (n) => _check(n.metrics),
    child: NotificationListener<ScrollNotification>(onNotification: (n) => _check(n.metrics), child: child),
  );
}

/// Taramayı onaylayan düğmenin yazısı: hiçbir şey seçilmediyse açık "Hiçbiri".
String screeningConfirmLabel(Set<ScreeningQ> yes) => (yes.isEmpty ? 'ev.screen.none' : 'ev.screen.done').tr();

/// Kısa sağlık kontrolü (onboarding ve cihazda sonuç yokken). Cevaplar saklanmaz;
/// yalnızca sonuç ([evaluateScreening]) cihazda tutulur. Görülmeyen soru "hayır"
/// sayılmaz: onay düğmesi liste sona gelmeden açılmaz ([SeenToEnd]) ve hiçbir
/// durum uymuyorsa bu açıkça onaylanır ([screeningConfirmLabel]).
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
        Semantics(header: true, child: WordText('ev.screen.title'.tr(), style: GlassType.section)),
        const SizedBox(height: 4),
        Text('ev.screen.sub'.tr(), style: GlassType.soft),
        const SizedBox(height: 8),
        for (final q in ScreeningQ.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Semantics(
              checked: yes.contains(q),
              child: GlassTouch(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onToggle(q),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(child: Text('ev.screen.q.${q.name}'.tr(), style: GlassType.body.copyWith(color: EvenlyColors.text))),
                      const SizedBox(width: 14),
                      Icon(
                        yes.contains(q) ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                        size: 26,
                        color: yes.contains(q) ? GlassColors.amber : GlassColors.textSoft.withValues(alpha: 0.6),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (r != ScreeningResult.clear) ...[
          const SizedBox(height: 10),
          GlassPanel(
            tone: GlassTone.amber,
            shadow: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r == ScreeningResult.needsClearance ? 'ev.screen.needsClearance'.tr() : 'ev.screen.conservative'.tr(),
                  style: GlassType.body.copyWith(color: EvenlyColors.text),
                ),
                if (r == ScreeningResult.needsClearance)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: cleared,
                    onChanged: (v) => onCleared(v ?? false),
                    title: Text('ev.screen.cleared'.tr(), style: GlassType.strong(14.5)),
                  ),
              ],
            ),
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
  var seen = false;
  return showEvSheet<ScreeningResult>(
    context,
    builder:
        (ctx) => StatefulBuilder(
          builder:
              (ctx, set) => SeenToEnd(
                onEnd: () {
                  if (!seen && ctx.mounted) set(() => seen = true);
                },
                child: SingleChildScrollView(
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
                    EvButton(
                      screeningConfirmLabel(yes),
                      onPressed: !seen ? null : () {
                        final r = evaluateScreening(yes);
                        Navigator.pop(ctx, r == ScreeningResult.needsClearance && cleared ? ScreeningResult.cleared : r);
                      },
                    ),
                  ],
                ),
              ),
              ),
        ),
  );
}
