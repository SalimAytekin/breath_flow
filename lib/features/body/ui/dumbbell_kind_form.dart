import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../domain/home_weights.dart';
import 'set_entry.dart';

/// Evdeki dambılın türü: pencere açıkken burada tutulur, kaydedilince profile yazılır.
class DumbbellKind {
  int? count;
  bool adjustable;
  DumbbellRange range;
  DumbbellKind({this.count, DumbbellRange? range}) : adjustable = range != null, range = range ?? DumbbellRange.initial;
}

/// Üstte tek, çift ve ayarlanabilir seçimi; altında kilolar. Sabit dambılda [fixed]
/// listesi, ayarlanabilirde en hafif, en ağır ve artış.
class DumbbellKindForm extends StatefulWidget {
  final DumbbellKind kind;
  final String lang;
  final Widget fixed;
  const DumbbellKindForm({super.key, required this.kind, required this.lang, required this.fixed});

  @override
  State<DumbbellKindForm> createState() => _DumbbellKindFormState();
}

class _DumbbellKindFormState extends State<DumbbellKindForm> {
  DumbbellKind get k => widget.kind;

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, bool on, VoidCallback f) => EvChip(
      label,
      selected: on,
      onTap: () {
        HapticFeedback.selectionClick();
        setState(f);
      },
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip('ev.load.kindOne'.tr(), k.count == 1, () => k.count = 1),
            chip('ev.load.kindPair'.tr(), k.count == 2, () => k.count = 2),
            chip('ev.load.kindAdjust'.tr(), k.adjustable, () => k.adjustable = !k.adjustable),
          ],
        ),
        const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: SizedBox(height: 1, child: ColoredBox(color: Color(0x24EDF5EF)))),
        Flexible(child: k.adjustable ? _Range(kind: k, lang: widget.lang) : widget.fixed),
      ],
    );
  }
}

class _Range extends StatefulWidget {
  final DumbbellKind kind;
  final String lang;
  const _Range({required this.kind, required this.lang});

  @override
  State<_Range> createState() => _RangeState();
}

class _RangeState extends State<_Range> {
  late final _from = TextEditingController(text: kgNumber(widget.kind.range.from, widget.lang));
  late final _to = TextEditingController(text: kgNumber(widget.kind.range.to, widget.lang));

  /// Yazılanlardan kurulan aralık; eksik ya da ters yazıldıysa null.
  DumbbellRange? get _range {
    double? read(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));
    final from = read(_from), to = read(_to);
    if (from == null || to == null) return null;
    final r = DumbbellRange((from * 100).round() / 100, (to * 100).round() / 100, widget.kind.range.step);
    return r.valid ? r : null;
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _range, all = r?.loads ?? const <double>[];
    String n(double kg) => kgNumber(kg, widget.lang);
    Widget field(String label, TextEditingController c) => Expanded(
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')), LengthLimitingTextInputFormatter(6)],
        style: GlassType.strong(17),
        decoration: InputDecoration(labelText: label, suffixText: 'kg'),
        onChanged: (_) => setState(() {}),
      ),
    );
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [field('ev.load.adjFrom'.tr(), _from), const SizedBox(width: 12), field('ev.load.adjTo'.tr(), _to)]),
          const SizedBox(height: 16),
          Text('ev.load.adjStep'.tr(), style: GlassType.body),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in DumbbellRange.steps)
                EvChip(kgLabel(s, widget.lang), selected: widget.kind.range.step == s, onTap: () => setState(() => widget.kind.range = widget.kind.range.copyWith(step: s))),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            all.isEmpty ? '–' : (all.length > 6 ? '${all.take(4).map(n).join(' · ')} … ${kgLabel(all.last, widget.lang)}' : '${all.map(n).join(' · ')} kg'),
            style: GlassType.soft,
          ),
          const SizedBox(height: 18),
          EvButton(
            'ev.common.save'.tr(),
            onPressed:
                r == null
                    ? null
                    : () {
                      widget.kind.range = r;
                      Navigator.of(context).pop(r.loads);
                    },
          ),
        ],
      ),
    );
  }
}
