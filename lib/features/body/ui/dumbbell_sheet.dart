/// Evdeki dambıllar: "Bugün 12 kg ile dene" diyebilmek için bir kez sorulur.
library;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/set_tracking.dart';
import 'dumbbell_kind_form.dart';
import 'set_entry.dart';

/// Sık bulunan dambıllar (tek dambıl, kg); diğerleri yazılarak eklenir.
const commonDumbbells = <double>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 14, 15, 16, 18, 20, 22, 24, 25, 30];

/// "6 · 8 · 10 kg".
String dumbbellsLabel(List<double> v, String lang) => '${v.map((x) => kgNumber(x, lang)).join(' · ')} kg';

/// Antrenmanlarda daha önce kullanılan dambıllar: soruda seçili gelir.
List<double> usedDumbbells(BuildContext context) {
  final library = context.read<BodyContent>().exercises;
  return context.read<BodyProgress>().recentLoads(where: (id) => library[id]?.equipment.contains(Equipment.dumbbell) ?? false);
}

/// Seçilen kilolar; kaydetmeden kapatılırsa null. Tek, çift ya da ayarlanabilir oluşu
/// profile burada yazılır, kiloları çağıran yazar.
Future<List<double>?> showDumbbellSheet(BuildContext context, {required String lang, List<double> selected = const []}) async {
  final profile = context.read<BodyProfile>();
  final kind = DumbbellKind(count: profile.dumbbellCount, range: profile.dumbbellRange);
  // Ayarlanabilir dambılın kiloları tek tek seçilmiş sayılmaz.
  final list = kind.adjustable ? const <double>[] : selected;
  final v = await showEvSheet<List<double>>(
    context,
    title: 'ev.load.ownTitle'.tr(),
    subtitle: 'ev.load.ownSub'.tr(),
    builder: (_) => DumbbellKindForm(kind: kind, lang: lang, fixed: _DumbbellForm(lang: lang, selected: list)),
  );
  if (v != null) {
    await profile.setDumbbellKind(count: v.isEmpty ? null : kind.count, range: v.isNotEmpty && kind.adjustable ? kind.range : null);
  }
  return v;
}

class _DumbbellForm extends StatefulWidget {
  final String lang;
  final List<double> selected;
  const _DumbbellForm({required this.lang, required this.selected});

  @override
  State<_DumbbellForm> createState() => _DumbbellFormState();
}

class _DumbbellFormState extends State<_DumbbellForm> {
  late final Set<double> _on = {...widget.selected};
  late final Set<double> _all = {...commonDumbbells, ...widget.selected};
  final _other = TextEditingController();

  double? get _typed {
    final v = double.tryParse(_other.text.trim().replaceAll(',', '.'));
    return v == null || v < minLoadKg || v > maxLoadKg ? null : (v * 100).round() / 100;
  }

  void _add() {
    final kg = _typed;
    if (kg == null) return;
    setState(() {
      _all.add(kg);
      _on.add(kg);
      _other.clear();
    });
  }

  /// Tek dokunuşla çok kilo: hepsi seçiliyse geri kaldırır.
  void _toggleAll(Iterable<double> v) {
    HapticFeedback.selectionClick();
    setState(() => _on.containsAll(v) ? _on.removeAll(v.toList()) : _on.addAll(v));
  }

  Widget _quick(String label, List<double> v) => EvChip(label, icon: Icons.done_all_rounded, selected: _on.containsAll(v), onTap: () => _toggleAll(v));

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _quick('ev.common.all'.tr(), _all.toList()),
            for (final top in const [5.0, 10.0])
              _quick('1–${kgLabel(top, widget.lang)}', [for (final kg in commonDumbbells) if (kg <= top) kg]),
          ],
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Divider(height: 1, color: EvenlyColors.line)),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kg in _all.toList()..sort())
              EvChip(
                kgLabel(kg, widget.lang),
                selected: _on.contains(kg),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _on.contains(kg) ? _on.remove(kg) : _on.add(kg));
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _other,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')), LengthLimitingTextInputFormatter(6)],
                style: GlassType.strong(17),
                decoration: InputDecoration(hintText: 'ev.load.ownOther'.tr(), suffixText: 'kg'),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: 12),
            GlassIconButton(icon: Icons.add_rounded, label: 'ev.load.ownAdd'.tr(), onTap: _add),
          ],
        ),
        const SizedBox(height: 18),
        EvButton(
          'ev.common.save'.tr(),
          onPressed: () {
            // Yazılıp eklenmeden bırakılan kilo da sayılır.
            final typed = _typed;
            Navigator.of(context).pop([..._on, if (typed != null) typed]..sort());
          },
        ),
        if (_on.isEmpty && _typed == null) EvTextButton('ev.load.ownSkip'.tr(), onPressed: () => Navigator.of(context).pop(<double>[])),
      ],
    ),
  );
}
