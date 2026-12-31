import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';

/// Vücut bilgilerinin taslağı: yalnız kullanıcının dokunduğu alan kaydedilir;
/// kaydırıcının başladığı yer hiçbir zaman ölçü sayılmaz.
class BodyMetricsDraft {
  Sex? sex;
  int? age, height, weight, target;
  final Set<String> touched = {};

  BodyMetricsDraft.of(BodyProfile p)
    : sex = p.sex,
      age = p.age?.clamp(16, 100),
      height = p.heightCm,
      weight = p.weightKg?.round(),
      target = p.targetWeightKg?.round();

  Future<void> save(BodyProfile p) async {
    if (touched.isEmpty) return;
    bool t(String f) => touched.contains(f);
    await p.setMetrics(
      sex: t('sex') ? sex : null,
      age: t('age') ? age : null,
      heightCm: t('height') ? height : null,
      weightKg: t('weight') ? weight?.toDouble() : null,
      // Kilo değişince hedef yeniden yazılır; verilmezse silinirdi.
      targetWeightKg: t('target') || t('weight') ? target?.toDouble() : null,
    );
  }
}

/// Vücut bilgileri (isteğe bağlı, Profil). Aynı alanlar tanışmada da sorulur.
class BodyInfoScreen extends StatefulWidget {
  const BodyInfoScreen({super.key});

  @override
  State<BodyInfoScreen> createState() => _BodyInfoScreenState();
}

class _BodyInfoScreenState extends State<BodyInfoScreen> {
  late final BodyProfile _p = context.read<BodyProfile>();
  late final _draft = BodyMetricsDraft.of(_p);

  Future<void> _save() async {
    final nav = Navigator.of(context);
    await _draft.save(_p);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) => EvPage(
    title: 'ev.bodyInfo.title'.tr(),
    bottom: EvButton('ev.common.save'.tr(), onPressed: _draft.touched.isEmpty ? null : _save),
    child: ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
      children: [
        Text('ev.bodyInfo.sub'.tr(), style: GlassType.body),
        const SizedBox(height: 22),
        BodyMetricsFields(draft: _draft, losing: _p.goals.contains(Goal.loseWeight), onChanged: () => setState(() {})),
      ],
    ),
  );
}

/// Cinsiyet, yaş, boy, kilo ve kilo verme hedefinde hedef kilo.
class BodyMetricsFields extends StatelessWidget {
  final BodyMetricsDraft draft;
  final bool losing;

  /// Cinsiyet başka adımda sorulduysa burada görünmez.
  final bool askSex;
  final VoidCallback onChanged;
  const BodyMetricsFields({super.key, required this.draft, required this.losing, this.askSex = true, required this.onChanged});

  void _set(String field, VoidCallback f) {
    draft.touched.add(field);
    f();
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final d = draft, w = d.weight;
    final targetMin = w == null ? 35 : (w * 0.7).round().clamp(35, w);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (askSex) ...[
          Text('ev.onb.sex'.tr(), style: GlassType.strong(16.5)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final x in Sex.values) EvChip('ev.sex.${x.name}'.tr(), selected: d.sex == x, onTap: () => _set('sex', () => d.sex = x))],
          ),
          const SizedBox(height: 22),
        ],
        _MetricField(
          label: 'ev.onb.age'.tr(),
          value: d.age,
          start: 30,
          unit: 'ev.onb.ageUnit'.tr(),
          min: 16,
          max: 100,
          onChanged: (v) => _set('age', () => d.age = v),
        ),
        _MetricField(
          label: 'ev.onb.height'.tr(),
          value: d.height,
          start: 168,
          unit: 'cm',
          min: 120,
          max: 230,
          onChanged: (v) => _set('height', () => d.height = v),
        ),
        _MetricField(
          label: 'ev.onb.weight'.tr(),
          value: w,
          start: 70,
          unit: 'kg',
          min: 35,
          max: 180,
          onChanged:
              (v) => _set('weight', () {
                d.weight = v;
                if (d.target != null && d.target! > v) d.target = v;
              }),
        ),
        // Hedef kilo ancak gerçek bir kilo varken anlamlı.
        if (losing && w != null)
          _MetricField(
            label: 'ev.onb.targetWeight'.tr(),
            value: d.target?.clamp(targetMin, w),
            start: (w * 0.95).round().clamp(targetMin, w),
            unit: 'kg',
            min: targetMin,
            max: w,
            onChanged: (v) => _set('target', () => d.target = v),
          ),
      ],
    );
  }
}

/// Bir ölçü: +/− ve kaydırıcı. [value] boşken "Girilmedi" yazar.
class _MetricField extends StatelessWidget {
  final String label;
  final int? value;

  /// Boşken kaydırıcının durduğu yer (kaydedilmez).
  final int start;
  final String unit;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  const _MetricField({
    required this.label,
    required this.value,
    required this.start,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final v = (value ?? start).clamp(min, max);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: WordText(label, style: GlassType.strong(16.5))),
              IconButton(
                onPressed: v > min ? () => onChanged(value == null ? v : v - 1) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
                color: GlassColors.mint,
                tooltip: '-1',
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 72),
                child: Text(
                  value == null ? 'ev.bodyInfo.empty'.tr() : '$v $unit',
                  textAlign: TextAlign.center,
                  style: value == null ? GlassType.soft : GlassType.strong(19),
                ),
              ),
              IconButton(
                onPressed: v < max ? () => onChanged(value == null ? v : v + 1) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: GlassColors.mint,
                tooltip: '+1',
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
            child: Slider(
              value: v.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max > min ? max - min : null,
              activeColor: value == null ? EvenlyColors.textMuted : EvenlyColors.move,
              inactiveColor: EvenlyColors.line,
              label: '$v $unit',
              semanticFormatterCallback: (x) => '${x.round()} $unit',
              onChanged: (x) => onChanged(x.round()),
            ),
          ),
        ],
      ),
    );
  }
}
