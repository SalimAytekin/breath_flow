/// Ağırlık seçimi: antrenman öncesi ve sonrası aynı pencere, aynı ev dambılları.
/// Kişisel plan, hazır program ve kendi seansı bu parçaları birlikte kullanır.
library;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/home_weights.dart';
import '../domain/set_tracking.dart';
import '../domain/start_load.dart';
import 'dumbbell_sheet.dart';
import 'home_weights_form.dart';
import 'load_ask_view.dart' show KgText;
import 'set_entry.dart';

/// Penceredeki seçim: kilo ve dambıllı harekette kaç dambıl.
typedef LoadChoice = ({double kg, int? dumbbells});

/// Ağırlık penceresi: düğmelerle, yazarak ya da evdeki (yoksa daha önce kullanılan)
/// ağırlıklardan seçerek. Hareket ilk kez yapılıyorsa tek cümlelik ipucu gösterir.
/// Seçim yapılmadan kapatılırsa null döner.
Future<LoadChoice?> showLoadSheet(
  BuildContext context, {
  required Exercise exercise,
  required String lang,
  double? current,
  int? dumbbells,
}) =>
    showEvSheet<LoadChoice>(
      context,
      title: 'ev.load.sheetTitle'.tr(),
      subtitle: (usesBarbell(exercise) ? 'ev.load.barbell' : 'ev.load.dumbbell').tr(),
      builder: (_) => _LoadForm(exercise: exercise, lang: lang, current: current, dumbbells: dumbbells),
    );

class _LoadForm extends StatefulWidget {
  final Exercise exercise;
  final String lang;
  final double? current;
  final int? dumbbells;
  const _LoadForm({required this.exercise, required this.lang, this.current, this.dumbbells});

  @override
  State<_LoadForm> createState() => _LoadFormState();
}

class _LoadFormState extends State<_LoadForm> {
  late final _text = TextEditingController(text: widget.current == null ? '' : kgNumber(widget.current!, widget.lang));
  late int? _count = usesDumbbells(widget.exercise) ? widget.dumbbells ?? usualDumbbells(widget.exercise, context.read<BodyProfile>().dumbbellCount) : null;

  /// Bu hareketin gerçek sonucu hiç yok.
  late final _first = context.read<BodyProgress>().lastResult(widget.exercise.id) == null;

  bool get _barbell => usesBarbell(widget.exercise);

  double? get _kg {
    final v = double.tryParse(_text.text.trim().replaceAll(',', '.'));
    return v == null || v < minLoadKg || v > maxLoadKg ? null : (v * 100).round() / 100;
  }

  void _set(double kg) => setState(() => _text.text = kgNumber(kg.clamp(minLoadKg, maxLoadKg).toDouble(), widget.lang));

  void _step(int by, List<double> owned) {
    final kg = _kg;
    // Boş kutuda ilk dokunuş, evdeki en hafif dambıldan ya da hareketin deneme referansından başlar.
    final profile = context.read<BodyProfile>(), trained = profile.experience == Experience.regular;
    if (kg == null) return _set(_barbell ? profile.bar ?? 20 : owned.firstOrNull ?? StartRules.referenceKg(widget.exercise, trained: trained) ?? 2);
    _set(stepLoad(widget.exercise, kg, by, owned));
  }

  /// Hızlı seçim: evdeki dambıllar (çoksa seçili olanın yakınındakiler), yoksa son kullanılanlar.
  List<double> _quick(List<double> owned) {
    const most = 10;
    if (owned.isEmpty) {
      final library = context.read<BodyContent>().exercises;
      return context.read<BodyProgress>().recentLoads(where: (id) => library[id] != null && usesBarbell(library[id]!) == _barbell && tracksLoad(library[id]!));
    }
    if (owned.length <= most) return owned;
    final kg = _kg ?? owned.first;
    final near = List.of(owned)..sort((a, b) => (a - kg).abs().compareTo((b - kg).abs()));
    return near.take(most).toList()..sort();
  }

  Future<void> _editOwned() async {
    final profile = context.read<BodyProfile>();
    final v = await showDumbbellSheet(context, lang: widget.lang, selected: profile.dumbbells ?? usedDumbbells(context));
    if (v != null) await profile.setDumbbells(v);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final owned = _barbell ? const <double>[] : context.watch<BodyProfile>().dumbbells ?? const <double>[];
    final quick = _quick(owned);
    final form = SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_first) ...[
            Text('ev.start.guide'.tr(), style: GlassType.strong(15).copyWith(color: GlassColors.mintText, height: 1.35), textAlign: TextAlign.center),
            const SizedBox(height: 16),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GlassIconButton(icon: Icons.remove_rounded, label: '−', onTap: () => _step(-1, owned)),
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
              GlassIconButton(icon: Icons.add_rounded, label: '+', onTap: () => _step(1, owned)),
            ],
          ),
          const SizedBox(height: 6),
          Text(loadKindLabel(widget.exercise, _count), style: GlassType.soft, textAlign: TextAlign.center),
          // Tek dambılla yapılan harekette seçilecek bir şey yok.
          if (_count != null && widget.exercise.dumbbells == 2) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in const [1, 2])
                  EvChip((n == 1 ? 'ev.load.count1' : 'ev.load.count2').tr(), selected: _count == n, onTap: () => setState(() => _count = n)),
              ],
            ),
          ],
          if (quick.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [for (final kg in quick) EvChip(kgLabel(kg, widget.lang), selected: _kg == kg, onTap: () => _set(kg))],
            ),
          ],
          if (!_barbell) ...[
            const SizedBox(height: 4),
            EvTextButton('ev.load.ownTitle'.tr(), icon: Icons.fitness_center_rounded, onPressed: _editOwned),
          ],
        ],
      ),
    );
    // Küçük ekranda içerik kayar, "Kaydet" hep görünür.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: form),
        SizedBox(height: _barbell ? 18 : 6),
        EvButton(
          'ev.common.save'.tr(),
          onPressed: _kg == null ? null : () => Navigator.of(context).pop((kg: _kg!, dumbbells: _count)),
        ),
      ],
    );
  }
}

/// Önizlemede ve kendi seansında hareketin bugünkü ağırlığı; dokununca değiştirilir.
/// Dokunmayan kişi aynı ağırlıkla sürer.
class PlannedLoadChip extends StatelessWidget {
  final Exercise exercise;

  /// Kişisel planın bugün için önerdiği kilo.
  final double? suggested;

  /// Seansı motor kurdu.
  final bool planned;

  /// Yalnız kilo, büyük ve çerçevesiz (önizleme listesi).
  final bool plain;
  const PlannedLoadChip({super.key, required this.exercise, this.suggested, this.planned = false, this.plain = false});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final load = context.watch<BodyProfile>().loadFor(exercise, last: context.watch<BodyProgress>().lastResult(exercise.id), suggested: suggested, planned: planned);
    Future<void> edit() async {
      final profile = context.read<BodyProfile>();
      final v = await showLoadSheet(context, exercise: exercise, lang: lang, current: load.kg, dumbbells: load.dumbbells);
      if (v != null) await profile.planLoad(exercise.id, v.kg, dumbbells: v.dumbbells);
    }

    if (plain) {
      return Semantics(
        button: true,
        child: GlassTouch(
          borderRadius: BorderRadius.circular(16),
          onTap: edit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child:
                load.kg == null
                    ? MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.2,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 84),
                        child: Text('ev.load.add'.tr(), style: GlassType.strong(14.5).copyWith(color: GlassColors.amber, height: 1.2), textAlign: TextAlign.end),
                      ),
                    )
                    : KgText(load.kg!, 30, lang: lang, color: GlassColors.mintText),
          ),
        ),
      );
    }
    return LoadChip(
      kg: load.kg,
      lang: lang,
      note: load.kg == null ? null : loadKindLabel(exercise, load.dumbbells),
      small: true,
      onTap: edit,
    );
  }
}

/// Evdeki dambıllar ya da boş barın kilosu bilinmiyorsa ve seansta kullanılacaksa bir kez
/// sorulur. Yanıtlanmadan da başlanır; dambıl sorusu çarpıyla kapanınca bir daha gelmez.
class HomeWeightsCard extends StatelessWidget {
  final Iterable<Exercise> exercises;
  const HomeWeightsCard({super.key, required this.exercises});

  static bool _dumbbells(BodyProfile p, Iterable<Exercise> exercises) => p.dumbbells == null && exercises.any(usesDumbbells);
  static bool _bar(BodyProfile p, Iterable<Exercise> exercises) => p.barKg == null && exercises.any(usesBarbell);

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<BodyProfile>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_dumbbells(profile, exercises))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: EvSheetOption(
              icon: Icons.fitness_center_rounded,
              title: 'ev.home.title'.tr(),
              subtitle: 'ev.home.sub'.tr(),
              trailing: IconButton(
                tooltip: 'ev.common.close'.tr(),
                icon: const Icon(Icons.close_rounded, color: GlassColors.textSoft, size: 22),
                onPressed: () => profile.setDumbbells(const []),
              ),
              onTap: () => _ask(context, closes: false),
            ),
          ),
        if (_bar(profile, exercises)) ...[
          const SizedBox(height: 18),
          Text('ev.home.bar'.tr(), style: GlassType.strong(17)),
          Text('ev.home.barSub'.tr(), style: GlassType.soft),
          const SizedBox(height: 10),
          BarChips(value: null, lang: evLang(context), onChanged: profile.setBar),
        ],
      ],
    );
  }

  static Future<void> _ask(BuildContext context, {required bool closes}) async {
    final profile = context.read<BodyProfile>();
    final v = await showDumbbellSheet(context, lang: evLang(context), selected: usedDumbbells(context));
    if (v != null || closes) await profile.setDumbbells(v ?? const []);
  }

  /// Önizlemesi olmayan seans (kayıtlı kendi seansı, tek hareket) başlarken: yalnız ilk
  /// seferinde bir pencere; kapatılırsa da antrenman başlar ve bir daha sorulmaz.
  static Future<void> beforeStart(BuildContext context, Iterable<Exercise> exercises) async {
    final profile = context.read<BodyProfile>();
    if (_dumbbells(profile, exercises)) await _ask(context, closes: true);
    if (context.mounted && _bar(profile, exercises)) await profile.setBar(await showBarSheet(context, lang: evLang(context)));
  }
}
