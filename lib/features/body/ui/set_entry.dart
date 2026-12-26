import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../domain/body_models.dart';
import '../domain/journey_v2/performance.dart';
import '../domain/set_tracking.dart';
import '../domain/strength.dart';

/// Yapılan setin gösterimi ve düzeltilmesi: oynatıcının dinlenme ekranı, seans özeti
/// ve ağırlık penceresi aynı parçaları kullanır.

/// "10 kg", "7,5 kg": ondalık yalnız gerektiğinde yazılır.
String kgLabel(double kg, String lang) => '${kgNumber(kg, lang)} kg';
String kgNumber(double kg, String lang) => NumberFormat('0.##', lang).format(kg);

String _bare(String key) => key.tr(args: ['']).trim();

/// Tek set: "10 kg × 9", "9 tekrar", "30 sn".
String setLabel(SetResult s, String lang, {bool timed = false}) {
  final amount = timed ? 'ev.unit.sec'.tr(args: ['${s.amount}']) : countText('ev.unit.reps', s.amount);
  if (s.kg == null) return amount;
  return '${kgLabel(s.kg!, lang)} × ${timed ? amount : s.amount}';
}

/// Bütün setler: "12 · 12 · 9 tekrar", "10 kg × 12 · 12 · 9"; ağırlık değiştiyse set set.
/// Gerçek sonucu olmayan eski kayıtta yalnız ağırlık yazılır; o da yoksa null.
String? resultsLabel(ExerciseLog l, String lang) {
  if (l.sets.isEmpty) return l.loadKg == null ? null : kgLabel(l.loadKg!, lang);
  final kg = l.sets.first.kg;
  if (l.sets.any((s) => s.kg != kg)) return [for (final s in l.sets) setLabel(s, lang, timed: l.timed)].join(' · ');
  final amounts = l.sets.map((s) => s.amount).join(' · ');
  final unit =
      l.timed ? 'ev.unit.sec'.tr(args: [amounts]) : countText('ev.unit.reps', l.sets.length == 1 ? l.sets.single.amount : 2, args: [amounts]);
  return kg == null ? unit : '${kgLabel(kg, lang)} × ${l.timed ? unit : amounts}';
}

/// Aynı setin geçen seferki sonucu; o kadar set yoksa sonuncusu.
String? lastSetLabel(ExerciseLog? l, int set, String lang) {
  if (l == null) return null;
  if (l.sets.isEmpty) return resultsLabel(l, lang);
  return setLabel(l.sets[set.clamp(0, l.sets.length - 1)], lang, timed: l.timed);
}

/// "Dünkü sen", "3 gün önceki sen", "2 hafta önceki sen"; aynı gün ya da tarihsizse "Geçen sefer".
String pastYouLabel(String result, DateTime? at, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final days = at == null ? 0 : DateTime.utc(today.year, today.month, today.day).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  if (days <= 0) return 'ev.player.lastTime'.tr(args: [result]);
  if (days == 1) return 'ev.player.youYesterday'.tr(args: [result]);
  return days < 14 ? 'ev.player.youDays'.tr(args: ['$days', result]) : 'ev.player.youWeeks'.tr(args: ['${days ~/ 7}', result]);
}

/// "+6 kg", "+4 tekrar", "−1 tekrar", "aynı".
String changeText(SetChange c, String lang, {bool timed = false}) {
  if (c.value == 0) return 'ev.progress.same'.tr();
  final sign = c.value > 0 ? '+' : '−', v = c.value.abs();
  if (c.isKg) return '$sign${kgLabel(v, lang)}';
  return '$sign${timed ? 'ev.unit.sec'.tr(args: ['${v.round()}']) : countText('ev.unit.reps', v.round())}';
}

/// "8 → 14 kg", "10 kg × 8 → 12", "5 → 12 tekrar".
String fromToLabel(SetResult a, SetResult b, String lang, {bool timed = false}) {
  final n = '${a.amount} → ${b.amount}';
  if (a.kg != null && b.kg != null && a.kg != b.kg) return '${kgNumber(a.kg!, lang)} → ${kgLabel(b.kg!, lang)}';
  if (timed) return 'ev.unit.sec'.tr(args: [n]);
  return b.kg == null ? 'ev.unit.reps'.tr(args: [n]) : '${kgLabel(b.kg!, lang)} × $n';
}

/// "Yeni rekor: +2 tekrar" ya da "Geçen sefere göre +2 tekrar".
String winLabel(SetWin w, String lang, {bool timed = false}) {
  final c = w.change;
  if (c == null) return 'ev.player.recordOnly'.tr();
  return (w.record ? 'ev.player.record' : 'ev.player.better').tr(args: [changeText(c, lang, timed: timed)]);
}

/// − değer + : iri düğmeler, terli elle de tutulur.
class SetStepper extends StatelessWidget {
  final String value, unit;
  final VoidCallback? onMinus, onPlus, onValue;
  const SetStepper({super.key, required this.value, required this.unit, this.onMinus, this.onPlus, this.onValue});

  @override
  Widget build(BuildContext context) {
    VoidCallback? tick(VoidCallback? f) =>
        f == null
            ? null
            : () {
              HapticFeedback.selectionClick();
              f();
            };
    Widget button(IconData icon, VoidCallback? f) => SizedBox(
      width: 48,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: tick(f),
        icon: Icon(icon, size: 26),
        color: GlassColors.mintText,
        disabledColor: EvenlyColors.textFaint,
      ),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: unit,
      value: value,
      increasedValue: onPlus == null ? null : '+',
      decreasedValue: onMinus == null ? null : '-',
      onIncrease: tick(onPlus),
      onDecrease: tick(onMinus),
      onTap: onValue,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x4D0A1410),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x29EDF5EF)),
        ),
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              button(Icons.remove_rounded, onMinus),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onValue,
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.15,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(value, style: GlassType.strong(24).copyWith(height: 1.1)),
                          Text(unit, style: GlassType.soft.copyWith(height: 1.15)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              button(Icons.add_rounded, onPlus),
            ],
          ),
        ),
      ),
    );
  }
}

/// Yapılan setin tekrarı ve (varsa) ağırlığı, yan yana.
class SetEntry extends StatelessWidget {
  final Exercise exercise;
  final Dosage dosage;
  final SetResult result;
  final String lang;
  final ValueChanged<SetResult> onChanged;

  /// Ağırlık penceresini açar (oynatıcı önce sayacı durdurur); yoksa pencere burada açılır.
  final VoidCallback? onTypeKg;
  const SetEntry({
    super.key,
    required this.exercise,
    required this.dosage,
    required this.result,
    required this.lang,
    required this.onChanged,
    this.onTypeKg,
  });

  Future<void> _type(BuildContext context) async {
    if (onTypeKg != null) return onTypeKg!();
    final kg = await showLoadSheet(context, exercise: exercise, lang: lang, current: result.kg);
    if (kg != null) onChanged(result.copyWith(kg: kg));
  }

  @override
  Widget build(BuildContext context) {
    final r = result, kg = r.kg;
    return Row(
      children: [
        if (dosage.type == DosageType.reps)
          Expanded(
            child: SetStepper(
              value: '${r.amount}',
              unit: _bare(dosage.perSide ? 'ev.unit.perSide' : 'ev.unit.reps'),
              onMinus: r.amount > 0 ? () => onChanged(r.copyWith(amount: r.amount - 1)) : null,
              onPlus: r.amount < maxSetReps ? () => onChanged(r.copyWith(amount: r.amount + 1)) : null,
            ),
          ),
        if (tracksLoad(exercise)) ...[
          if (dosage.type == DosageType.reps) const SizedBox(width: 8),
          Expanded(
            child: SetStepper(
              value: kg == null ? '–' : kgNumber(kg, lang),
              unit: 'kg',
              onMinus:
                  kg == null || kg <= minLoadKg
                      ? null
                      : () => onChanged(r.copyWith(kg: (kg - loadStep(exercise, kg - 0.01)).clamp(minLoadKg, maxLoadKg).toDouble())),
              // Ağırlık hiç yazılmadıysa ilk değer pencerede seçilir.
              onPlus:
                  kg == null
                      ? () => _type(context)
                      : () => onChanged(r.copyWith(kg: (kg + loadStep(exercise, kg)).clamp(minLoadKg, maxLoadKg).toDouble())),
              onValue: () => _type(context),
            ),
          ),
        ],
      ],
    );
  }
}

/// Hareketten önce: seçili ağırlık ya da "Kilonu yaz". Dokununca pencere açılır.
class LoadChip extends StatelessWidget {
  final double? kg;
  final String lang;
  final VoidCallback? onTap;
  const LoadChip({super.key, required this.kg, required this.lang, this.onTap});

  @override
  Widget build(BuildContext context) => EvPressable(
    child: Semantics(
      button: true,
      child: GlassTouch(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap ?? () {},
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0x4D0A1410),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0x4DEDF5EF)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fitness_center_rounded, size: 20, color: GlassColors.mintText),
              const SizedBox(width: 9),
              Flexible(child: Text(kg == null ? 'ev.load.add'.tr() : kgLabel(kg!, lang), style: GlassType.strong(17).copyWith(height: 1.2))),
              const SizedBox(width: 8),
              const Icon(Icons.edit_rounded, size: 17, color: GlassColors.textSoft),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Ağırlık penceresi: düğmelerle, yazarak ya da daha önce kullanılanlardan seçerek.
/// Seçim yapılmadan kapatılırsa null döner.
Future<double?> showLoadSheet(
  BuildContext context, {
  required Exercise exercise,
  required String lang,
  double? current,
  List<double> recent = const [],
}) => showEvSheet<double>(
  context,
  title: 'ev.load.sheetTitle'.tr(),
  subtitle: (exercise.equipment.contains(Equipment.barbell) ? 'ev.load.barbell' : 'ev.load.dumbbell').tr(),
  builder: (_) => _LoadForm(exercise: exercise, lang: lang, current: current, recent: recent),
);

class _LoadForm extends StatefulWidget {
  final Exercise exercise;
  final String lang;
  final double? current;
  final List<double> recent;
  const _LoadForm({required this.exercise, required this.lang, this.current, required this.recent});

  @override
  State<_LoadForm> createState() => _LoadFormState();
}

class _LoadFormState extends State<_LoadForm> {
  late final _text = TextEditingController(text: widget.current == null ? '' : kgNumber(widget.current!, widget.lang));

  double? get _kg {
    final v = double.tryParse(_text.text.trim().replaceAll(',', '.'));
    return v == null || v < minLoadKg || v > maxLoadKg ? null : (v * 100).round() / 100;
  }

  void _set(double kg) => setState(() => _text.text = kgNumber(kg.clamp(minLoadKg, maxLoadKg).toDouble(), widget.lang));

  void _step(int by) {
    final kg = _kg;
    // Boş kutuda ilk dokunuş, en hafif sık ağırlıktan başlar.
    if (kg == null) return _set(widget.exercise.equipment.contains(Equipment.barbell) ? 20 : 5);
    _set(kg + by * loadStep(widget.exercise, by > 0 ? kg : kg - 0.01));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlassIconButton(icon: Icons.remove_rounded, label: '−', onTap: () => _step(-1)),
            const SizedBox(width: 14),
            SizedBox(
              width: 132,
              child: TextField(
                controller: _text,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')), LengthLimitingTextInputFormatter(6)],
                style: GlassType.strong(32),
                decoration: const InputDecoration(hintText: '0', suffixText: 'kg'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 14),
            GlassIconButton(icon: Icons.add_rounded, label: '+', onTap: () => _step(1)),
          ],
        ),
        if (widget.recent.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [for (final kg in widget.recent) EvChip(kgLabel(kg, widget.lang), selected: _kg == kg, onTap: () => _set(kg))],
          ),
        ],
        const SizedBox(height: 18),
        EvButton('ev.common.save'.tr(), onPressed: _kg == null ? null : () => Navigator.of(context).pop(_kg)),
      ],
    ),
  );
}
