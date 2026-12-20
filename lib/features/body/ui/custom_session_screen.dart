import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/custom_session.dart';
import 'body_labels.dart';
import 'exercise_media.dart';
import 'library_screen.dart';
import 'session_player_screen.dart';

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
      if (e != null) _items.add(CustomItem.of(e));
    }
  }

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
      );

  Future<void> _add() async {
    final content = context.read<BodyContent>();
    final ids = await LibraryScreen.pick(context, already: {for (final i in _items) i.exerciseId}, max: CustomSession.maxItems);
    if (ids == null || !mounted) return;
    _change(() {
      for (final id in ids) {
        final e = content.exercise(id);
        if (e != null && _items.length < CustomSession.maxItems) _items.add(CustomItem.of(e));
      }
    });
  }

  Future<void> _save({bool play = false}) async {
    final s = _session();
    final progress = context.read<BodyProgress>();
    final content = context.read<BodyContent>();
    await progress.saveCustomSession(s);
    if (!mounted) return;
    final nav = Navigator.of(context);
    final built = s.build(content.exercise);
    if (play) await SessionPlayerScreen.beforeStart(context);
    if (!mounted) return;
    final coach = play && await SessionPlayerScreen.wantsCoach(context, built);
    nav.pop();
    if (play) nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: built, coach: coach)));
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty || _items.isEmpty) return true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: EvenlyColors.surfaceHigh,
        title: Text('ev.custom.leaveTitle'.tr(), style: EvenlyText.subheading),
        content: Text('ev.custom.leaveBody'.tr(), style: EvenlyText.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text('ev.custom.keepEditing'.tr())),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text('ev.custom.discard'.tr(), style: const TextStyle(color: EvenlyColors.danger))),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final content = context.watch<BodyContent>();
    final built = _session().build(content.exercise);
    final can = _items.isNotEmpty;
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
            style: TextButton.styleFrom(foregroundColor: EvenlyColors.move),
            child: Text('ev.custom.save'.tr(), style: EvenlyText.bodyStrong.copyWith(color: can ? EvenlyColors.move : EvenlyColors.textFaint)),
          ),
          const SizedBox(width: 8),
        ],
        bottom: EvButton('ev.custom.saveStart'.tr(), icon: Icons.play_arrow_rounded, onPressed: can ? () => _save(play: true) : null),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
              sliver: SliverList.list(children: [
                TextField(
                  controller: _name,
                  onChanged: (_) => _dirty = true,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.sentences,
                  style: EvenlyText.subheading,
                  cursorColor: EvenlyColors.move,
                  decoration: InputDecoration(
                    hintText: 'ev.custom.nameHint'.tr(),
                    hintStyle: EvenlyText.subheading.copyWith(color: EvenlyColors.textFaint),
                    counterText: '',
                    filled: true,
                    fillColor: EvenlyColors.surface,
                    prefixIcon: const Icon(Icons.edit_outlined, color: EvenlyColors.textMuted, size: 20),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: EvenlyColors.line)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: EvenlyColors.line)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: EvenlyColors.move)),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 18, color: EvenlyColors.move),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                      can ? 'ev.custom.summary'.tr(args: ['${built.items.length}', minutesLabel(built.totalMinutes)]) : 'ev.custom.empty'.tr(),
                      style: EvenlyText.bodyStrong.copyWith(color: can ? EvenlyColors.move : EvenlyColors.textMuted),
                    ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ]),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
              sliver: SliverReorderableList(
                itemCount: _items.length,
                onReorder: (from, to) => _change(() {
                  if (to > from) to--;
                  _items.insert(to, _items.removeAt(from));
                }),
                itemBuilder: (_, i) {
                  final it = _items[i];
                  final e = content.exercise(it.exerciseId);
                  return Padding(
                    key: ValueKey(it.exerciseId),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: e == null
                        ? const SizedBox.shrink()
                        : _ItemCard(
                            index: i,
                            exercise: e,
                            item: it,
                            onChanged: (v) => _change(() => _items[i] = v),
                            onRemove: () => _change(() => _items.removeAt(i)),
                          ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 0),
              sliver: SliverList.list(children: [
                if (_items.length < CustomSession.maxItems)
                  OutlinedButton.icon(
                    onPressed: _add,
                    icon: const Icon(Icons.add_rounded),
                    label: Text('ev.custom.addMoves'.tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: EvenlyColors.move,
                      side: BorderSide(color: EvenlyColors.move.withValues(alpha: 0.5)),
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EvenlySpace.radiusTile)),
                    ),
                  ),
                const SizedBox(height: 24),
                Text('ev.custom.rest'.tr(), style: EvenlyText.heading),
                const SizedBox(height: 4),
                Text('ev.custom.restSub'.tr(), style: EvenlyText.small),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in CustomSession.restOptions)
                      EvChip('ev.custom.seconds'.tr(args: ['$r']), selected: _rest == r, onTap: () => _change(() => _rest = r)),
                  ],
                ),
                const SizedBox(height: 20),
                Text('ev.custom.safety'.tr(), style: EvenlyText.small),
                const SizedBox(height: 32),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final int index;
  final Exercise exercise;
  final CustomItem item;
  final ValueChanged<CustomItem> onChanged;
  final VoidCallback onRemove;
  const _ItemCard({required this.index, required this.exercise, required this.item, required this.onChanged, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final d = exercise.dosage;
    final r = CustomItem.range(d);
    final timed = d.type == DosageType.time;
    final unit = timed ? 'ev.custom.secShort'.tr(args: ['${item.amount}']) : 'ev.custom.reps'.tr(args: ['${item.amount}']);
    return EvCard(
      padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
      radius: EvenlySpace.radiusTile,
      child: Column(
        children: [
          Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  child: Icon(Icons.drag_indicator_rounded, color: EvenlyColors.textFaint),
                ),
              ),
              SizedBox(width: 52, height: 52, child: ExerciseMedia(exercise: exercise, height: 52, radius: 12, showLabel: false)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.name.of(evLang(context)), style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (d.perSide) Text('ev.custom.perSide'.tr(), style: EvenlyText.small),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'ev.custom.remove'.tr(),
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, color: EvenlyColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _Stepper(
                  label: 'ev.custom.sets'.tr(args: ['${item.sets}']),
                  onMinus: item.sets > CustomItem.minSets ? () => onChanged(item.copyWith(sets: item.sets - 1)) : null,
                  onPlus: item.sets < CustomItem.maxSets ? () => onChanged(item.copyWith(sets: item.sets + 1)) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stepper(
                  label: unit,
                  onMinus: item.amount > r.min ? () => onChanged(item.copyWith(amount: (item.amount - r.step).clamp(r.min, r.max))) : null,
                  onPlus: item.amount < r.max ? () => onChanged(item.copyWith(amount: (item.amount + r.step).clamp(r.min, r.max))) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  const _Stepper({required this.label, this.onMinus, this.onPlus});

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, VoidCallback? f) => IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: f == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  f();
                },
          icon: Icon(icon, size: 20),
          color: EvenlyColors.move,
          disabledColor: EvenlyColors.textFaint,
        );
    return Container(
      decoration: BoxDecoration(color: EvenlyColors.surfaceHigh, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          btn(Icons.remove_rounded, onMinus),
          Expanded(child: Text(label, textAlign: TextAlign.center, style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis)),
          btn(Icons.add_rounded, onPlus),
        ],
      ),
    );
  }
}
