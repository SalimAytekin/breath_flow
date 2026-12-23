import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';

/// Vücut bilgileri (isteğe bağlı, Profil): cinsiyet, yaş, boy, kilo ve kilo
/// verme hedefinde hedef kilo. Yalnız kullanıcının dokunduğu alan kaydedilir;
/// kaydırıcının başladığı yer hiçbir zaman ölçü sayılmaz.
class BodyInfoScreen extends StatefulWidget {
  const BodyInfoScreen({super.key});

  @override
  State<BodyInfoScreen> createState() => _BodyInfoScreenState();
}

class _BodyInfoScreenState extends State<BodyInfoScreen> {
  late final BodyProfile _p = context.read<BodyProfile>();
  late Sex? _sex = _p.sex;
  late int? _age = _p.age?.clamp(16, 100);
  late int? _height = _p.heightCm;
  late int? _weight = _p.weightKg?.round();
  late int? _target = _p.targetWeightKg?.round();
  final Set<String> _touched = {};

  bool get _losing => _p.goals.contains(Goal.loseWeight);

  void _set(String field, VoidCallback f) => setState(() {
    _touched.add(field);
    f();
  });

  Future<void> _save() async {
    final nav = Navigator.of(context);
    bool t(String f) => _touched.contains(f);
    if (_touched.isNotEmpty) {
      await _p.setMetrics(
        sex: t('sex') ? _sex : null,
        age: t('age') ? _age : null,
        heightCm: t('height') ? _height : null,
        weightKg: t('weight') ? _weight?.toDouble() : null,
        // Kilo değişince hedef yeniden yazılır; verilmezse silinirdi.
        targetWeightKg: t('target') || t('weight') ? _target?.toDouble() : null,
      );
    }
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final w = _weight;
    final targetMin = w == null ? 35 : (w * 0.7).round().clamp(35, w);
    return EvPage(
      title: 'ev.bodyInfo.title'.tr(),
      bottom: EvButton('ev.common.save'.tr(), onPressed: _touched.isEmpty ? null : _save),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          Text('ev.bodyInfo.sub'.tr(), style: GlassType.body),
          const SizedBox(height: 22),
          Text('ev.onb.sex'.tr(), style: GlassType.strong(16.5)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final x in Sex.values) EvChip('ev.sex.${x.name}'.tr(), selected: _sex == x, onTap: () => _set('sex', () => _sex = x))],
          ),
          const SizedBox(height: 22),
          _MetricField(
            label: 'ev.onb.age'.tr(),
            value: _age,
            start: 30,
            unit: 'ev.onb.ageUnit'.tr(),
            min: 16,
            max: 100,
            onChanged: (v) => _set('age', () => _age = v),
          ),
          _MetricField(
            label: 'ev.onb.height'.tr(),
            value: _height,
            start: 168,
            unit: 'cm',
            min: 120,
            max: 230,
            onChanged: (v) => _set('height', () => _height = v),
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
                  _weight = v;
                  if (_target != null && _target! > v) _target = v;
                }),
          ),
          // Hedef kilo ancak gerçek bir kilo varken anlamlı.
          if (_losing && w != null)
            _MetricField(
              label: 'ev.onb.targetWeight'.tr(),
              value: _target?.clamp(targetMin, w),
              start: (w * 0.95).round().clamp(targetMin, w),
              unit: 'kg',
              min: targetMin,
              max: w,
              onChanged: (v) => _set('target', () => _target = v),
            ),
        ],
      ),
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
