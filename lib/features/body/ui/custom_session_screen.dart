import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/custom_session.dart';
import '../domain/exercise_goal.dart';
import '../domain/session_builder.dart' show BlockKind;
import '../domain/set_tracking.dart' show tracksLoad;
import 'body_common.dart' show ExerciseThumb;
import 'body_labels.dart';
import 'library_screen.dart';
import 'load_sheet.dart';
import 'session_player_screen.dart';
import 'set_entry.dart' show moveTipText;
import 'start_trial_card.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Kendi seansını oluştur ya da düzenle: hareketleri seç, sırala, set ve
/// tekrar/süre ayarla, kaydet.
class CustomSessionScreen extends StatefulWidget {
  final CustomSession? initial;

  /// Hareket detayından "Seansa ekle" ile açılınca ilk hareket.
  final String? firstExerciseId;
  const CustomSessionScreen({super.key, this.initial, this.firstExerciseId});

  @override
  State<CustomSessionScreen> createState() => _CustomSessionScreenState();
}

class _CustomSessionScreenState extends State<CustomSessionScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.initial?.name ?? '');
  late final List<CustomItem> _items = List.of(widget.initial?.items ?? const []);
  late int _rest = widget.initial?.restSeconds ?? 30;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final first = widget.firstExerciseId;
    if (first != null && _items.every((i) => i.exerciseId != first)) {
      final e = context.read<BodyContent>().exercise(first);
      if (e != null) _put(CustomItem.of(e));
    }
  }

  void _put(CustomItem v) => _set(CustomSession.added(_items, v));
  void _set(List<CustomItem> v) => _items
    ..clear()
    ..addAll(v);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _change(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  CustomSession _session() => CustomSession(
    id: widget.initial?.id ?? 'c${DateTime.now().millisecondsSinceEpoch}',
    name: _name.text.trim().isEmpty ? 'ev.custom.defaultName'.tr() : _name.text.trim(),
    items: List.of(_items),
    restSeconds: _rest,
    updatedAt: DateTime.now(),
    rules: widget.initial?.rules,
  );

  Future<void> _add() async {
    final content = context.read<BodyContent>();
    final ids = await LibraryScreen.pick(context, already: {for (final i in _items) i.exerciseId}, max: CustomSession.maxItems);
    if (ids == null || !mounted) return;
    _change(() {
      for (final id in ids) {
        final e = content.exercise(id);
        if (e != null && _items.length < CustomSession.maxItems) _put(CustomItem.of(e));
      }
    });
  }

  /// Seçilen dinlenme bütün ana hareketlere geçer; ısınma ve soğuma kendi kısa arasını korur.
  void _shareRest(int seconds) {
    _rest = seconds;
    _set([for (final i in _items) i.block == BlockKind.main ? i.copyWith(sharedRest: true) : i]);
  }

  /// Başlangıç ağırlığı bulunacak hareketler.
  final _trial = StartTrialPlan();

  Future<void> _addTrial(Exercise e) async {
    await _trial.add(context, [e]);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('ev.trial.added'.tr())));
  }

  Future<void> _save({bool play = false}) async {
    final s = _session();
    final progress = context.read<BodyProgress>();
    final content = context.read<BodyContent>();
    await progress.saveCustomSession(s);
    AnalyticsService.instance.logEvent('custom_session_saved', {'items': s.items.length, 'start': play ? 1 : 0});
    if (!mounted) return;
    final nav = Navigator.of(context);
    final built = s.build(content.exercise);
    if (play && !await SessionPlayerScreen.beforeStart(context, built)) return; // seans kaydedildi
    if (!mounted) return;
    final trials = play ? _trial.begin(context) : const <String>{};
    final coach = play && await SessionPlayerScreen.wantsCoach(context, built);
    nav.pop();
    if (play) nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: built, coach: coach, trials: trials, rules: s.rules)));
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty || _items.isEmpty) return true;
    final leave = await showEvConfirm(
      context,
      title: 'ev.custom.leaveTitle'.tr(),
      body: 'ev.custom.leaveBody'.tr(),
      action: 'ev.custom.discard'.tr(),
      cancel: 'ev.custom.keepEditing'.tr(),
      danger: true,
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final content = context.watch<BodyContent>();
    final built = _session().build(content.exercise);
    final can = _items.isNotEmpty, ownRest = _items.any((i) => i.block == BlockKind.main && i.rest != null);
    _trial.refresh(context, built);
    return PopScope(
      canPop: !_dirty || _items.isEmpty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmLeave() && mounted) nav.pop();
      },
      child: EvPage(
        title: widget.initial == null ? 'ev.custom.newTitle'.tr() : 'ev.custom.editTitle'.tr(),
        actions: [
          TextButton(
            onPressed: can ? () => _save() : null,
            child: Text('ev.custom.save'.tr(), style: GlassType.strong(16).copyWith(color: can ? GlassColors.mintText : EvenlyColors.textFaint)),
          ),
          const SizedBox(width: 8),
        ],
        // Hareket yokken tek ana düğme "Hareket ekle"dir.
        bottom: can ? EvButton('ev.custom.saveStart'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _save(play: true)) : null,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
              sliver: SliverList.list(
                children: [
                  TextField(
                    controller: _name,
                    onChanged: (_) => _dirty = true,
                    maxLength: CustomSession.maxName,
                    textCapitalization: TextCapitalization.sentences,
                    style: GlassType.strong(18),
                    cursorColor: EvenlyColors.move,
                    decoration: evFieldDecoration(hint: 'ev.custom.nameHint'.tr(), icon: Icons.edit_outlined),
                  ),
                  if (can)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
                      child: Text(
                        countText('ev.custom.summary', built.items.length, args: ['${built.items.length}', minutesLabel(built.totalMinutes)]),
                        style: GlassType.strong(16).copyWith(color: GlassColors.mintText),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 26, 4, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ev.custom.empty'.tr(), style: GlassType.section),
                          const SizedBox(height: 4),
                          Text('ev.custom.emptySub'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
                        ],
                      ),
                    ),
                  DumbbellAskCard(exercises: built.items.map((i) => i.exercise)),
                  StartTrialCard(plan: _trial, session: built, onChanged: () => setState(() {})),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
              sliver: SliverReorderableList(
                itemCount: _items.length,
                onReorder:
                    (from, to) => _change(() {
                      if (to > from) to--;
                      _set(CustomSession.moved(_items, from, to));
                    }),
                itemBuilder: (_, i) {
                  final it = _items[i];
                  final e = content.exercise(it.exerciseId);
                  return Padding(
                    key: ValueKey(it.exerciseId),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child:
                        e == null
                            ? const SizedBox.shrink()
                            : _ItemCard(
                              index: i,
                              exercise: e,
                              item: it,
                              onChanged: (v) => _change(() => _items[i] = v),
                              onRemove: () => _change(() => _items.removeAt(i)),
                              onTry: built.items.any((b) => b.exercise.id == e.id && _trial.canAdd(b)) ? () => _addTrial(e) : null,
                            ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 0),
              sliver: SliverList.list(
                children: [
                  if (_items.length < CustomSession.maxItems)
                    EvButton(
                      'ev.custom.addMoves'.tr(),
                      icon: Icons.add_rounded,
                      kind: can ? EvButtonKind.secondary : EvButtonKind.primary,
                      onPressed: _add,
                    ),
                  if (can) ...[
                    const SizedBox(height: 26),
                    Text('ev.custom.rest'.tr(), style: GlassType.section),
                    const SizedBox(height: 2),
                    Text((ownRest ? 'ev.make.restOwn' : 'ev.custom.restSub').tr(), style: GlassType.soft),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final r in CustomSession.restOptions)
                          EvChip('ev.custom.seconds'.tr(args: ['$r']), selected: !ownRest && _rest == r, onTap: () => _change(() => _shareRest(r))),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_items.every((i) => i.block == BlockKind.main)) Text('ev.custom.safety'.tr(), style: GlassType.soft),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seanstaki bir hareket: görsel ve ad, altında set ile tekrar/süre ayarı.
class _ItemCard extends StatelessWidget {
  final int index;
  final Exercise exercise;
  final CustomItem item;
  final ValueChanged<CustomItem> onChanged;
  final VoidCallback onRemove;
  final VoidCallback? onTry;
  const _ItemCard({required this.index, required this.exercise, required this.item, required this.onChanged, required this.onRemove, this.onTry});

  /// Geçmiş performansa göre isteğe bağlı öneri; seansı kendiliğinden değiştirmez.
  MoveTip? _tip(BuildContext context) {
    final profile = context.watch<BodyProfile>(), progress = context.watch<BodyProgress>();
    return ExerciseGoal.tip(
      exercise,
      progress.exerciseLog,
      reps: item.amount,
      kg: tracksLoad(exercise) ? profile.loadFor(exercise, last: progress.lastResult(exercise.id)).kg : null,
      goal: profile.goals.firstOrNull,
      dumbbells: profile.dumbbells ?? const [],
      now: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = exercise.dosage;
    final r = CustomItem.range(d);
    final timed = d.type == DosageType.time, main = item.block == BlockKind.main;
    // Hazırlanan seanstan gelen bölüm, tempo ve dinlenme.
    final own = [
      if (!main) 'ev.block.${item.block.name}'.tr(),
      if (styleCue(exercise, item.style) case final cue?) cue,
      if (main && item.rest != null) 'ev.make.rest'.tr(args: ['${item.rest}']),
    ];
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final title = exercise.name.of(evLang(context)), style = GlassType.strong(17).copyWith(height: 1.25);
            final name = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WordText(title, style: style),
                if (own.isNotEmpty) ...[const SizedBox(height: 2), WordText(own.join(' · '), style: GlassType.soft)],
              ],
            );
            // Çok uzun kelime (Almanca) düğmelerin yanına sığmıyorsa ad kendi satırına iner.
            final beside = WordText.fits(context, title, style, c.maxWidth - 92 - 14 - 48 - 28);
            final row = Row(
              children: [
                ExerciseThumb(exercise),
                const SizedBox(width: 14),
                Expanded(child: beside ? name : const SizedBox()),
                IconButton(tooltip: 'ev.custom.remove'.tr(), onPressed: onRemove, icon: const Icon(Icons.close_rounded, color: GlassColors.textSoft)),
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(4, 12, 0, 12),
                    child: Icon(Icons.drag_indicator_rounded, color: GlassColors.textSoft),
                  ),
                ),
              ],
            );
            return beside ? row : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [row, const SizedBox(height: 8), name]);
          },
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Stepper(
                  label: 'ev.custom.setsLabel'.tr(),
                  value: '${item.sets}',
                  spoken: countText('ev.custom.sets', item.sets),
                  onMinus: item.sets > CustomItem.minSets ? () => onChanged(item.copyWith(sets: item.sets - 1)) : null,
                  onPlus: item.sets < CustomItem.maxSets ? () => onChanged(item.copyWith(sets: item.sets + 1)) : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Stepper(
                  label: 'ev.custom.${timed ? 'time' : 'reps'}${d.perSide ? 'Side' : 'Label'}'.tr(),
                  value: timed ? 'ev.custom.secShort'.tr(args: ['${item.amount}']) : '${item.amount}',
                  spoken: timed ? 'ev.custom.secShort'.tr(args: ['${item.amount}']) : countText('ev.custom.reps', item.amount),
                  onMinus: item.amount > r.min ? () => onChanged(item.copyWith(amount: (item.amount - r.step).clamp(r.min, r.max))) : null,
                  onPlus: item.amount < r.max ? () => onChanged(item.copyWith(amount: (item.amount + r.step).clamp(r.min, r.max))) : null,
                ),
              ),
            ],
          ),
        ),
        // Ağırlık seansa değil harekete aittir: üç akışta da aynıdır.
        if (tracksLoad(exercise))
          Align(alignment: AlignmentDirectional.centerStart, child: Padding(padding: const EdgeInsets.only(top: 6), child: PlannedLoadChip(exercise: exercise, onTry: onTry))),
        if (_tip(context) case final tip?)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(padding: const EdgeInsets.only(top: 8), child: Text(moveTipText(tip, evLang(context)), style: GlassType.strong(15).copyWith(color: GlassColors.amber, height: 1.25))),
          ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final String value;

  /// Ekran okuyucunun okuduğu tam değer ("3 set").
  final String spoken;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  const _Stepper({required this.label, required this.value, required this.spoken, this.onMinus, this.onPlus});

  @override
  Widget build(BuildContext context) {
    VoidCallback? tick(VoidCallback? f) =>
        f == null
            ? null
            : () {
              HapticFeedback.selectionClick();
              f();
            };
    Widget btn(IconData icon, VoidCallback? f) => SizedBox(
      width: 44,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: tick(f),
        icon: Icon(icon, size: 22),
        color: GlassColors.mintText,
        disabledColor: EvenlyColors.textFaint,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: false,
      excludeSemantics: true,
      label: label,
      value: spoken,
      increasedValue: onPlus == null ? null : '+',
      decreasedValue: onMinus == null ? null : '-',
      onIncrease: tick(onPlus),
      onDecrease: tick(onMinus),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x3D0A1410),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0x1FEDF5EF)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              btn(Icons.remove_rounded, onMinus),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: GlassType.strong(19))),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: GlassType.soft)),
                  ],
                ),
              ),
              btn(Icons.add_rounded, onPlus),
            ],
          ),
        ),
      ),
    );
  }
}
