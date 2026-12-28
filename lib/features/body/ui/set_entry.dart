import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../domain/body_models.dart';
import '../domain/exercise_goal.dart' show MoveTip;
import '../domain/journey_v2/performance.dart';
import '../domain/set_tracking.dart';
import '../domain/strength.dart';
import 'load_sheet.dart';

/// Yapılan setin gösterimi ve düzeltilmesi: oynatıcının dinlenme ekranı, seans özeti
/// ve ağırlık penceresi ([showLoadSheet]) aynı parçaları kullanır.

/// "10 kg", "7,5 kg": ondalık yalnız gerektiğinde yazılır.
String kgLabel(double kg, String lang) => '${kgNumber(kg, lang)} kg';
String kgNumber(double kg, String lang) => NumberFormat('0.##', lang).format(kg);

/// Tek satırlık tavsiye: "Bugün 12 kg ile dene", "İstersen 11 tekrar dene".
String moveTipText(MoveTip t, String lang) => 'ev.load.${t.key}'.tr(args: [if (t.kg != null) kgLabel(t.kg!, lang), if (t.reps != null) '${t.reps}']);

String _bare(String key) => key.tr(args: ['']).trim();

/// Yazılan kilonun ne olduğu: "her dambıl", "tek dambıl" ya da "bar dahil".
String loadKindLabel(Exercise e, int? dumbbells) =>
    (usesBarbell(e) ? 'ev.load.withBar' : ((dumbbells ?? e.dumbbells) == 1 ? 'ev.load.one' : 'ev.load.each')).tr();

/// Tekrar sayısı; kameranın saymadığı ve kişinin yazmadığı sette "?".
String _amount(SetResult s) => s.verified ? '${s.amount}' : '?';

/// Tek set: "10 kg × 9", "9 tekrar", "30 sn".
String setLabel(SetResult s, String lang, {bool timed = false}) {
  final amount = timed ? 'ev.unit.sec'.tr(args: ['${s.amount}']) : countText('ev.unit.reps', s.amount, args: [_amount(s)]);
  if (s.kg == null) return amount;
  return '${kgLabel(s.kg!, lang)} × ${timed ? amount : _amount(s)}';
}

/// Bütün setler: "12 · 12 · 9 tekrar", "10 kg × 12 · 12 · 9"; ağırlık değiştiyse set set.
/// Gerçek sonucu olmayan eski kayıtta yalnız ağırlık yazılır; o da yoksa null.
String? resultsLabel(ExerciseLog l, String lang) {
  if (l.sets.isEmpty) return l.loadKg == null ? null : kgLabel(l.loadKg!, lang);
  final kg = l.sets.first.kg;
  if (l.sets.any((s) => s.kg != kg)) return [for (final s in l.sets) setLabel(s, lang, timed: l.timed)].join(' · ');
  final amounts = l.sets.map(_amount).join(' · ');
  final unit =
      l.timed ? 'ev.unit.sec'.tr(args: [amounts]) : countText('ev.unit.reps', l.sets.length == 1 ? l.sets.single.amount : 2, args: [amounts]);
  return kg == null ? unit : '${kgLabel(kg, lang)} × ${l.timed ? unit : amounts}';
}

/// Aynı setin geçen seferki sonucu; o kadar set yoksa sonuncusu. Tekrarı bilinmeyen
/// setler atlanır; hiçbiri bilinmiyorsa yalnız ağırlık yazılır.
String? lastSetLabel(ExerciseLog? l, int set, String lang) {
  if (l == null) return null;
  if (l.sets.isEmpty) return resultsLabel(l, lang);
  final same = l.sets[set.clamp(0, l.sets.length - 1)];
  final s = same.verified ? same : l.sets.where((s) => s.verified).lastOrNull;
  if (s == null) return l.loadKg == null ? null : kgLabel(l.loadKg!, lang);
  return setLabel(s, lang, timed: l.timed);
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

  /// Birimin solundaki küçük simge ve ekran okuyucuda karşılığı (tekrarı kim saydı).
  final IconData? icon;
  final String? iconLabel;
  final VoidCallback? onMinus, onPlus, onValue;
  const SetStepper({super.key, required this.value, required this.unit, this.icon, this.iconLabel, this.onMinus, this.onPlus, this.onValue});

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
      label: iconLabel == null ? unit : '$unit, $iconLabel',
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
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: GlassType.strong(24).copyWith(height: 1.1))),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (icon != null) ...[Icon(icon, size: 14, color: GlassColors.mintText), const SizedBox(width: 4)],
                              Text(unit, style: GlassType.soft.copyWith(height: 1.15)),
                            ],
                          ),
                        ),
                      ],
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

/// Tekrarı kim saydı: "Kamera saydı", "Elle girildi"… Eski kayıtta ve süreli sette null.
String? repSourceLabel(SetResult s) => switch (s.source) {
  PerfSource.camera => 'ev.player.srcCamera'.tr(),
  PerfSource.corrected => 'ev.player.srcCorrected'.tr(),
  PerfSource.self => 'ev.player.srcSelf'.tr(),
  PerfSource.unverified => 'ev.player.uncounted'.tr(),
  PerfSource.tempo || null => null,
};

/// Yapılan setin tekrarı ve (varsa) ağırlığı, yan yana. Kamera sayamadıysa tekrar "?"
/// gelir; tek dokunuşla onaylanır ya da düğmelerle yazılır, istenmezse öyle kalır.
class SetEntry extends StatelessWidget {
  final Exercise exercise;

  /// [Dosage.amount]: setin hedefi (doğrulanmamış sette önerilen sayı).
  final Dosage dosage;
  final SetResult result;
  final String lang;
  final ValueChanged<SetResult> onChanged;

  /// Evdeki dambıllar: − ve + bunların arasında gezer.
  final List<double> owned;

  /// Tekrarın kaynağı yazıyla da gösterilsin (özet).
  final bool showSource;

  /// Ağırlık penceresini açar (oynatıcı önce sayacı durdurur); yoksa pencere burada açılır.
  final VoidCallback? onTypeKg;
  const SetEntry({
    super.key,
    required this.exercise,
    required this.dosage,
    required this.result,
    required this.lang,
    required this.onChanged,
    this.owned = const [],
    this.showSource = false,
    this.onTypeKg,
  });

  Future<void> _type(BuildContext context) async {
    if (onTypeKg != null) return onTypeKg!();
    final v = await showLoadSheet(context, exercise: exercise, lang: lang, current: result.kg, dumbbells: result.dumbbells);
    if (v != null) onChanged(result.copyWith(kg: v.kg, dumbbells: v.dumbbells));
  }

  @override
  Widget build(BuildContext context) {
    final r = result, kg = r.kg, known = r.verified, goal = dosage.amount;
    final reps = dosage.type == DosageType.reps, source = reps ? repSourceLabel(r) : null;
    void step(int by) => onChanged(r.copyWith(kg: stepLoad(exercise, kg!, by, owned)));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (reps)
              Expanded(
                child: SetStepper(
                  value: _amount(r),
                  unit: _bare(dosage.perSide ? 'ev.unit.perSide' : 'ev.unit.reps'),
                  icon: switch (r.source) {
                    PerfSource.camera => Icons.videocam_rounded,
                    PerfSource.corrected => Icons.edit_rounded,
                    _ => null,
                  },
                  iconLabel: source,
                  onMinus: known && r.amount <= 0 ? null : () => onChanged(r.entered((known ? r.amount : goal) - 1)),
                  onPlus: known && r.amount >= maxSetReps ? null : () => onChanged(r.entered(known ? r.amount + 1 : goal)),
                ),
              ),
            if (tracksLoad(exercise)) ...[
              if (reps) const SizedBox(width: 8),
              Expanded(
                child: SetStepper(
                  value: kg == null ? '–' : kgLabel(kg, lang),
                  unit: kg == null ? 'kg' : loadKindLabel(exercise, r.dumbbells),
                  onMinus: kg == null || kg <= minLoadKg ? null : () => step(-1),
                  // Ağırlık hiç yazılmadıysa ilk değer pencerede seçilir.
                  onPlus: kg == null ? () => _type(context) : () => step(1),
                  onValue: () => _type(context),
                ),
              ),
            ],
          ],
        ),
        if (reps && !known)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: Row(
                children: [
                  Expanded(child: Text(source!, style: GlassType.strong(14).copyWith(color: GlassColors.amber, height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  EvChip(countText('ev.player.didReps', goal), icon: Icons.check_rounded, selected: true, onTap: () => onChanged(r.entered(goal))),
                ],
              ),
            ),
          )
        else if (showSource && source != null)
          Padding(padding: const EdgeInsets.only(top: 4, left: 6), child: Text(source, style: GlassType.soft)),
      ],
    );
  }
}

/// Hareketten önce: seçili ağırlık ya da "Ağırlık seç". Dokununca pencere açılır.
class LoadChip extends StatelessWidget {
  final double? kg;
  final String lang;

  /// Kilonun ne olduğu ([loadKindLabel]); ağırlık yazılıysa yanında durur.
  final String? note;

  /// Liste ve dinlenme ekranı için ince görünüm; dokunma alanı aynıdır.
  final bool small;

  /// Dinlenmede "Sonraki set: 12 kg".
  final bool nextSet;
  final VoidCallback? onTap;
  const LoadChip({super.key, required this.kg, required this.lang, this.note, this.small = false, this.nextSet = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(small ? 18 : 22);
    final label = kg == null ? 'ev.load.add'.tr() : kgLabel(kg!, lang);
    return EvPressable(
      child: Semantics(
        button: true,
        child: GlassTouch(
          borderRadius: radius,
          onTap: onTap ?? () {},
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: small ? 4 : 0),
            child: Container(
              constraints: BoxConstraints(minHeight: small ? 36 : 44),
              padding: EdgeInsets.symmetric(horizontal: small ? 12 : 16, vertical: small ? 5 : 8),
              decoration: BoxDecoration(
                color: const Color(0x4D0A1410),
                borderRadius: radius,
                border: Border.all(color: const Color(0x4DEDF5EF)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fitness_center_rounded, size: small ? 16 : 20, color: GlassColors.mintText),
                  SizedBox(width: small ? 7 : 9),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(nextSet && kg != null ? 'ev.load.nextSet'.tr(args: [label]) : label, style: GlassType.strong(small ? 14.5 : 17).copyWith(height: 1.2)),
                          if (note != null && kg != null) ...[const SizedBox(width: 6), Text(note!, style: GlassType.soft.copyWith(height: 1.2))],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.edit_rounded, size: small ? 14 : 17, color: GlassColors.textSoft),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
