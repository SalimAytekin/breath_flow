import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../domain/home_weights.dart';
import '../domain/set_tracking.dart';
import 'load_ask_view.dart' show RoundStep;
import 'set_entry.dart';

/// Evdeki dambılın cevapları: tanışmada ya da pencerede burada tutulur, kaydedilince profile
/// yazılır. Kilolar tek tek işaretlenmez: ayarlanabilirde en ağırı ve kaçar arttığı, sabitte
/// kilosu sorulur.
class HomeDumbbells {
  /// null: daha seçilmedi.
  bool? adjustable;

  /// Ayarlanabilirin en ağırı ya da sabit dambılın kilosu.
  double kg;

  /// Söylenen en hafif kilo ve artış; söylenmediyse null.
  double? from, step;

  /// Sabit dambılda [kg] dışındaki kilolar.
  final Set<double> others;

  /// Tek (1) ya da çift (2); null: söylenmedi.
  int? count;

  HomeDumbbells._({this.adjustable, required this.kg, this.from, this.step, this.count, Iterable<double> others = const []}) : others = {...others};

  factory HomeDumbbells({List<double> owned = const [], DumbbellRange? range, int? count}) {
    if (range != null) return HomeDumbbells._(adjustable: true, kg: range.to, from: range.from, step: range.step, count: count);
    if (owned.isEmpty) return HomeDumbbells._(kg: adjustStart, count: count);
    return HomeDumbbells._(adjustable: false, kg: owned.last, others: owned.take(owned.length - 1), count: count);
  }

  static const adjustStart = 20.0, fixedStart = 5.0;

  /// Sorulan artışlar.
  static const steps = <double>[0.5, 1, 2, 2.5];

  bool get valid => adjustable != null && kg >= minLoadKg && kg <= maxLoadKg;

  /// En hafifi söylenmediyse boş çubuğun yaygın kilosu.
  double get lightest => from ?? (step == 2.5 ? 2.5 : 2.0);

  /// Kaçar arttığı bilinmiyorsa birer kilo varsayılır: öneri küçük kalır, kişi − ve + ile
  /// elindekine göre düzeltir.
  DumbbellRange? get range {
    if (adjustable != true || !valid) return null;
    final low = lightest > kg ? kg : lightest;
    return DumbbellRange(low, kg, step ?? 1);
  }

  /// Kurulabilen bütün kilolar, küçükten büyüğe.
  List<double> get loads => !valid ? const [] : (adjustable! ? range!.loads : ({...others, kg}.toList()..sort()));
}

/// "Dambılın nasıl?": iki kutu, altında büyük sayıyla kilosu. [asksCount]: tek mi çift mi
/// olduğu da sorulur (tanışmada sorulmaz).
class HomeDumbbellForm extends StatefulWidget {
  final HomeDumbbells value;
  final String lang;
  final bool asksCount;
  final VoidCallback onChanged;
  const HomeDumbbellForm({super.key, required this.value, required this.lang, this.asksCount = false, required this.onChanged});

  @override
  State<HomeDumbbellForm> createState() => _HomeDumbbellFormState();
}

class _HomeDumbbellFormState extends State<HomeDumbbellForm> {
  HomeDumbbells get v => widget.value;
  late final _text = TextEditingController(text: kgNumber(v.kg, widget.lang));
  bool _editFrom = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _change(VoidCallback f, {bool rewrite = true}) {
    setState(f);
    if (rewrite) _text.text = kgNumber(v.kg, widget.lang);
    widget.onChanged();
  }

  void _pickKind(bool adjustable) {
    HapticFeedback.selectionClick();
    if (v.adjustable == adjustable) return;
    _change(() {
      v
        ..adjustable = adjustable
        ..kg = adjustable ? HomeDumbbells.adjustStart : HomeDumbbells.fixedStart
        ..from = null
        ..step = null
        ..others.clear();
      _editFrom = false;
    });
  }

  void _by(int n) {
    final kg = v.kg + n;
    if (kg >= 1 && kg <= maxLoadKg) _change(() => v.kg = kg.floorToDouble());
  }

  void _typed(String t) {
    final kg = double.tryParse(t.trim().replaceAll(',', '.'));
    _change(() => v.kg = kg == null ? 0 : (kg * 100).round() / 100, rewrite: false);
  }

  Widget _kind(bool adjustable) {
    final on = v.adjustable == adjustable, key = adjustable ? 'adjust' : 'fixed';
    return Expanded(
      child: Semantics(
        button: true,
        selected: on,
        child: Container(
          constraints: const BoxConstraints(minHeight: 124),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: on ? const Color(0x3893D3A9) : const Color(0x12EDF5EF),
            border: Border.all(color: on ? GlassColors.mint : const Color(0x24EDF5EF), width: on ? 1.8 : 1),
          ),
          child: GlassTouch(
            borderRadius: BorderRadius.circular(24),
            onTap: () => _pickKind(adjustable),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(adjustable ? Icons.tune_rounded : Icons.fitness_center_rounded, size: 28, color: on ? GlassColors.mintText : GlassColors.textSoft),
                      const Spacer(),
                      if (on) const Icon(Icons.check_circle_rounded, color: GlassColors.mint, size: 22),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FittedBox(fit: BoxFit.scaleDown, child: Text('ev.home.$key'.tr(), style: GlassType.strong(18))),
                  const SizedBox(height: 2),
                  Text('ev.home.${key}Sub'.tr(), style: GlassType.soft.copyWith(height: 1.25)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _number() => Row(
    children: [
      RoundStep(Icons.remove_rounded, label: '−', size: 58, onTap: v.kg <= 1 ? null : () => _by(-1)),
      Expanded(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: IntrinsicWidth(
                  child: TextField(
                    controller: _text,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')), LengthLimitingTextInputFormatter(5)],
                    style: EvenlyText.counter.copyWith(fontSize: _text.text.length > 3 ? 56 : 76, height: 1.1),
                    cursorColor: EvenlyColors.move,
                    decoration: const InputDecoration(border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false, isDense: true, contentPadding: EdgeInsets.zero),
                    onChanged: _typed,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text('kg', style: EvenlyText.title.copyWith(fontSize: 24, color: GlassColors.textSoft)),
            ],
          ),
        ),
      ),
      RoundStep(Icons.add_rounded, label: '+', size: 58, onTap: () => _by(1)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang, adjustable = v.adjustable;
    Widget chips(List<Widget> c) => Wrap(spacing: 8, runSpacing: 8, children: c);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_kind(true), const SizedBox(width: 12), _kind(false)])),
        if (adjustable != null) ...[
          const SizedBox(height: 30),
          Text((adjustable ? 'ev.home.most' : 'ev.home.weigh').tr(), style: GlassType.strong(19)),
          const SizedBox(height: 10),
          _number(),
        ],
        if (adjustable == true) ...[
          const SizedBox(height: 26),
          Text('ev.load.adjStep'.tr(), style: GlassType.strong(17)),
          const SizedBox(height: 10),
          chips([
            for (final s in HomeDumbbells.steps) EvChip(kgLabel(s, lang), selected: v.step == s, onTap: () => _change(() => v.step = s)),
            EvChip('ev.home.unsure'.tr(), selected: v.step == null, onTap: () => _change(() => v.step = null)),
          ]),
          const SizedBox(height: 8),
          if (!_editFrom)
            Align(
              alignment: Alignment.centerLeft,
              child: EvTextButton('ev.home.least'.tr(args: [kgLabel(v.lightest, lang)]), icon: Icons.edit_rounded, onPressed: () => setState(() => _editFrom = true)),
            )
          else ...[
            const SizedBox(height: 8),
            SetStepper(
              value: kgLabel(v.lightest, lang),
              unit: 'ev.load.adjFrom'.tr(),
              onMinus: v.lightest <= 0.5 ? null : () => _change(() => v.from = v.lightest - 0.5),
              onPlus: v.lightest + 0.5 > v.kg ? null : () => _change(() => v.from = v.lightest + 0.5),
            ),
          ],
        ],
        if (adjustable == false) ...[
          const SizedBox(height: 14),
          if (v.others.isNotEmpty)
            chips([
              for (final kg in v.others.toList()..sort()) EvChip(kgLabel(kg, lang), icon: Icons.close_rounded, selected: true, onTap: () => _change(() => v.others.remove(kg))),
            ]),
          Align(
            alignment: Alignment.centerLeft,
            child: EvTextButton(
              'ev.home.more'.tr(),
              icon: Icons.add_rounded,
              onPressed:
                  !v.valid
                      ? null
                      : () => _change(() {
                        v.others.add(v.kg);
                        v.kg += 1;
                        while (v.others.contains(v.kg)) {
                          v.kg += 1;
                        }
                      }),
            ),
          ),
        ],
        if (widget.asksCount && adjustable != null) ...[
          const SizedBox(height: 14),
          chips([
            for (final n in const [1, 2])
              EvChip((n == 1 ? 'ev.load.kindOne' : 'ev.load.kindPair').tr(), selected: v.count == n, onTap: () => _change(() => v.count = v.count == n ? null : n)),
          ]),
        ],
      ],
    );
  }
}

/// "Boş barın kaç kilo?": halterle ilk set boş barla yapılır. 0: bilmiyor, null: seçilmedi.
class BarChips extends StatelessWidget {
  final double? value;
  final String lang;
  final ValueChanged<double> onChanged;
  const BarChips({super.key, required this.value, required this.lang, required this.onChanged});

  static const common = <double>[5, 10, 15, 20];

  @override
  Widget build(BuildContext context) {
    final own = value != null && value! > 0 && !common.contains(value) ? [value!] : const <double>[];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final kg in [...common, ...own]..sort()) EvChip(kgLabel(kg, lang), selected: value == kg, onTap: () => onChanged(kg)),
        EvChip('ev.home.unsure'.tr(), selected: value == 0, onTap: () => onChanged(0)),
      ],
    );
  }
}
