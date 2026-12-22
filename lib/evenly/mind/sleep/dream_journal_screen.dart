import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../features/body/ui/body_common.dart' show showEvenlyPremium;
import '../../access/evenly_access.dart';
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/ev_sheet.dart';
import '../../widgets/evenly_widgets.dart';
import '../../../models/journal_entry.dart';
import '../mind_scene.dart' show MindScenes;
import 'sleep_common.dart';
import 'sleep_logic.dart';

/// Rüya günlüğü: nasıl uyandın, rüya, not. Eski `sleep_journal_screen.dart` yerine.
/// Kayıtlar JournalProvider'da (`journal_entries` + hesapta Firestore); eski
/// ekranın ayrı yerel kopyası sağlayıcıya bir kez taşındı. Ücretsiz sürümde ayda
/// 5 yeni kayıt (`PremiumProvider.featureSleepJournal`, eski kuralla aynı).
class DreamJournalScreen extends StatefulWidget {
  const DreamJournalScreen({super.key});

  @override
  State<DreamJournalScreen> createState() => _DreamJournalScreenState();
}

class _DreamJournalScreenState extends State<DreamJournalScreen> {
  @override
  void initState() {
    super.initState();
    // Açılışta hesapla birleştir (diğer cihazdaki kayıtlar ve silmeler gelsin).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) maybeJournal(context)?.performFullSync().catchError((_) {});
    });
  }

  Future<void> _open([JournalEntry? entry]) async {
    // Hak dolduysa yazıldıktan sonra değil, yazmadan önce söylenir (kural aynı).
    if (JournalLimit.blocks(
      premium: context.read<EvenlyAccess>().isPremium,
      isNew: entry == null,
      entries: watchJournalEntries(context, listen: false),
      now: DateTime.now(),
    )) {
      return showEvenlyPremium(context, source: 'journal');
    }
    final saved = await Navigator.of(context).push<bool>(EvPageRoute(builder: (_) => DreamEntryScreen(existing: entry)));
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ev.journal.saved'.tr()), behavior: SnackBarBehavior.floating));
    }
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<EvenlyAccess>().isPremium;
    final items = [...watchJournalEntries(context)]..sort((a, b) => b.date.compareTo(a.date));
    final used = JournalLimit.thisMonth(items, DateTime.now());
    return EvPage(
      title: 'ev.sleep.journal'.tr(),
      mood: EvMood.night,
      behindBar: true,
      bottom: EvButton('ev.journal.add'.tr(), icon: Icons.add_rounded, kind: EvButtonKind.breath, onPressed: _open),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          EvSceneHeader(
            MindScenes.ocean,
            height: EvSceneHeader.fit(context, share: 0.3, max: 280),
            textFrom: 0.62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(items.isEmpty ? 'ev.journal.empty'.tr() : 'ev.journal.past'.tr(), style: GlassType.hero.copyWith(fontSize: 26)),
                if (items.isEmpty) ...[const SizedBox(height: 6), Text('ev.journal.emptySub'.tr(), style: GlassType.body.copyWith(fontSize: 16))],
                if (!premium) ...[
                  const SizedBox(height: 4),
                  Text(
                    'ev.journal.freeLimit'.tr(args: ['${JournalLimit.freePerMonth}', '$used/${JournalLimit.freePerMonth}']),
                    style: GlassType.soft,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final r in items) _EntryRow(record: r, onTap: () => _open(r)),
        ],
      ),
    );
  }
}

/// Bir gecenin kaydı: gün, nasıl uyandığı, rüya ve not.
class _EntryRow extends StatelessWidget {
  final JournalEntry record;
  final VoidCallback onTap;
  const _EntryRow({required this.record, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final mood = JournalMood.of(record.mood);
    return GlassTouch(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(mood.icon, color: GlassColors.amber, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${dayLabel(context, record.date)} · ${mood.labelKey.tr()}', style: GlassType.strong(16)),
                  if (record.dream.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(record.dream, style: GlassType.body, maxLines: 3, overflow: TextOverflow.ellipsis),
                  ],
                  if (record.note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(record.note, style: GlassType.soft, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rüya girişi ya da düzenleme.
class DreamEntryScreen extends StatefulWidget {
  final JournalEntry? existing;
  const DreamEntryScreen({super.key, this.existing});

  @override
  State<DreamEntryScreen> createState() => _DreamEntryScreenState();
}

class _DreamEntryScreenState extends State<DreamEntryScreen> {
  late final _dream = TextEditingController(text: widget.existing?.dream ?? '');
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late String _mood = widget.existing?.mood ?? 'neutral';
  bool _saving = false;
  bool _leaving = false;

  bool get _editing => widget.existing != null;

  /// Yazılmış ama kaydedilmemiş metin var mı (yanlışlıkla çıkınca kaybolmasın).
  bool get _dirty => !_leaving && (_dream.text != (widget.existing?.dream ?? '') || _note.text != (widget.existing?.note ?? ''));

  @override
  void initState() {
    super.initState();
    _dream.addListener(_changed);
    _note.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _dream.dispose();
    _note.dispose();
    super.dispose();
  }

  void _close([bool? saved]) {
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(saved);
    });
  }

  Future<bool> _confirm(String title, String body, String action, {bool danger = false}) async =>
      await showEvConfirm(context, title: title, body: body, action: action, cancel: 'ev.sleep.cancel'.tr(), danger: danger) == true;

  Future<void> _askLeave() async {
    final leave = await showEvConfirm(
      context,
      title: 'ev.custom.leaveTitle'.tr(),
      body: 'ev.journal.leaveBody'.tr(),
      action: 'ev.custom.discard'.tr(),
      cancel: 'ev.custom.keepEditing'.tr(),
      danger: true,
    );
    if (leave == true && mounted) _close();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showEvDatePicker(context, initial: _date, first: now.subtract(const Duration(days: 365)), last: now, locale: context.locale);
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_dream.text.trim().isEmpty && _note.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ev.journal.fillOne'.tr()), behavior: SnackBarBehavior.floating));
      return;
    }
    final entries = watchJournalEntries(context, listen: false);
    if (JournalLimit.blocks(premium: context.read<EvenlyAccess>().isPremium, isNew: !_editing, entries: entries, now: DateTime.now())) {
      return showEvenlyPremium(context, source: 'journal');
    }
    if (!_editing && entries.any((e) => SleepStats.sameDay(e.date, _date))) {
      final ok = await _confirm('ev.sleep.overwriteTitle'.tr(), 'ev.sleep.overwriteBody'.tr(), 'ev.sleep.replace'.tr());
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    await maybeJournal(context)?.addOrUpdateEntry(JournalEntry(date: _date, mood: _mood, note: _note.text, dream: _dream.text));
    if (mounted) _close(true);
  }

  Future<void> _delete() async {
    final ok = await _confirm('ev.sleep.deleteConfirm'.tr(), dayLabel(context, _date), 'ev.sleep.delete'.tr(), danger: true);
    if (!ok || !mounted) return;
    await maybeJournal(context)?.deleteEntry(_date);
    if (mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final input = GlassType.body.copyWith(fontSize: 16, color: EvenlyColors.text);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askLeave();
      },
      child: EvPage(
        title: _editing ? dayLabel(context, _date) : 'ev.journal.new'.tr(),
        mood: EvMood.night,
        actions: [
          if (_editing)
            IconButton(
              tooltip: 'ev.sleep.delete'.tr(),
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded, color: GlassColors.textSoft),
            ),
        ],
        bottom: EvButton('ev.sleep.save'.tr(), icon: Icons.check_rounded, kind: EvButtonKind.breath, onPressed: _saving ? null : _save),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 32),
          children: [
            if (!_editing) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: EvChip(dayLabel(context, _date), icon: Icons.calendar_today_rounded, accent: EvenlyColors.breath, onTap: _pickDate),
              ),
              const SizedBox(height: 20),
            ],
            Text('ev.journal.mood'.tr(), style: GlassType.section),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in JournalMood.all)
                  EvChip(
                    m.labelKey.tr(),
                    icon: m.icon,
                    selected: _mood == m.id,
                    accent: EvenlyColors.breath,
                    onTap: () => setState(() => _mood = m.id),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('ev.journal.dream'.tr(), style: GlassType.section),
            const SizedBox(height: 10),
            TextField(
              controller: _dream,
              minLines: 5,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              style: input,
              cursorColor: GlassColors.amber,
              decoration: evFieldDecoration(hint: 'ev.journal.dreamHint'.tr()),
            ),
            const SizedBox(height: 22),
            Text('ev.journal.note'.tr(), style: GlassType.section),
            const SizedBox(height: 10),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              style: input,
              cursorColor: GlassColors.amber,
              decoration: evFieldDecoration(hint: 'ev.journal.noteHint'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
