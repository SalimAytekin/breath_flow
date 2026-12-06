import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../features/body/ui/body_common.dart' show showEvenlyPremium;
import '../../access/evenly_access.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'dream_journal_store.dart';
import 'sleep_common.dart';
import 'sleep_logic.dart';

/// Rüya günlüğü: nasıl uyandın, rüya, not. Eski `sleep_journal_screen.dart` yerine.
/// Saklama eskisiyle aynı: cihazda `sleep_journal_entries` ([DreamJournalStore]) ve
/// JournalProvider (`journal_entries` + Firestore). Ücretsiz sürümde ayda 5 yeni kayıt
/// (`PremiumProvider.featureSleepJournal`, eski kuralla aynı).
class DreamJournalScreen extends StatefulWidget {
  /// Testler/önizleme için; verilmezse cihazdaki depo kullanılır.
  final DreamJournalStore? store;
  const DreamJournalScreen({super.key, this.store});

  @override
  State<DreamJournalScreen> createState() => _DreamJournalScreenState();
}

class _DreamJournalScreenState extends State<DreamJournalScreen> {
  late final DreamJournalStore _store = widget.store ?? DreamJournalStore();
  final _dream = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  String _mood = 'neutral';
  DateTime? _editing; // düzenlenen kaydın günü
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _store.load();
    if (!mounted) return;
    setState(() {});
    // Eski ekran gibi: hesaptaki (Firestore) kayıtları çek, cihazda olmayanları ekle.
    final journal = maybeJournal(context);
    if (journal == null) return;
    try {
      await journal.performFullSync();
    } catch (_) {
      // çevrimdışı ya da oturum yok: yerel kayıtlarla devam
    }
    if (_store.mergeFrom(journal.entries)) {
      await _store.save();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _dream.dispose();
    _note.dispose();
    super.dispose();
  }

  void _snack(String t) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t), behavior: SnackBarBehavior.floating));

  Future<bool> _confirm(String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (c) => Theme(
            data: EvenlyTheme.dark,
            child: AlertDialog(
              backgroundColor: EvenlyColors.surface,
              title: Text(title, style: EvenlyText.heading),
              content: Text(body, style: EvenlyText.body),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text('ev.sleep.cancel'.tr())),
                TextButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(action, style: const TextStyle(color: EvenlyColors.breath)),
                ),
              ],
            ),
          ),
    );
    return ok == true;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      locale: context.locale,
      builder:
          (_, child) => Theme(
            data: EvenlyTheme.dark.copyWith(
              colorScheme: EvenlyTheme.dark.colorScheme.copyWith(primary: EvenlyColors.breath, onPrimary: EvenlyColors.background),
            ),
            child: child!,
          ),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _edit(DreamRecord r) {
    setState(() {
      _editing = r.date;
      _date = r.date;
      _mood = r.mood;
      _dream.text = r.dream;
      _note.text = r.note;
    });
  }

  void _reset() {
    setState(() {
      _editing = null;
      _date = DateTime.now();
      _mood = 'neutral';
      _dream.clear();
      _note.clear();
    });
  }

  Future<void> _save() async {
    if (_dream.text.trim().isEmpty && _note.text.trim().isEmpty) return _snack('ev.journal.fillOne'.tr());
    final isNew = _editing == null;
    final premium = context.read<EvenlyAccess>().isPremium;
    if (JournalLimit.blocks(premium: premium, isNew: isNew, entries: _store.entries, now: DateTime.now())) {
      return showEvenlyPremium(context);
    }
    if (isNew && _store.on(_date) != null) {
      final ok = await _confirm('ev.sleep.overwriteTitle'.tr(), 'ev.sleep.overwriteBody'.tr(), 'ev.sleep.replace'.tr());
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    final r = DreamRecord(date: _date, mood: _mood, dream: _dream.text, note: _note.text, timestamp: DateTime.now());
    _store.upsert(r);
    await _store.save();
    if (!mounted) return;
    maybeJournal(context)?.addOrUpdateEntry(r.toEntry());
    _saving = false;
    _reset();
    _snack('ev.journal.saved'.tr());
  }

  Future<void> _delete(DreamRecord r) async {
    final ok = await _confirm('ev.sleep.deleteConfirm'.tr(), dayLabel(context, r.date), 'ev.sleep.delete'.tr());
    if (!ok || !mounted) return;
    setState(() => _store.remove(r.date));
    await _store.save();
    if (!mounted) return;
    maybeJournal(context)?.deleteEntry(r.date);
    if (_editing != null && SleepStats.sameDay(_editing!, r.date)) _reset();
  }

  InputDecoration _field(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: EvenlyText.body.copyWith(color: EvenlyColors.textFaint),
    filled: true,
    fillColor: EvenlyColors.surface,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(EvenlySpace.radiusTile), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
      borderSide: const BorderSide(color: EvenlyColors.breath),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<EvenlyAccess>().isPremium;
    final items = _store.items;
    final used = JournalLimit.thisMonth(_store.entries, DateTime.now());
    return EvPage(
      title: 'ev.sleep.journal'.tr(),
      glow: EvenlyColors.breath,
      bottom: EvButton('ev.sleep.save'.tr(), icon: Icons.check_rounded, kind: EvButtonKind.breath, onPressed: _saving ? null : _save),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          Row(
            children: [
              Expanded(child: Text(_editing == null ? 'ev.journal.new'.tr() : 'ev.journal.editing'.tr(), style: EvenlyText.heading)),
              if (_editing != null)
                IconButton(
                  tooltip: 'ev.sleep.cancel'.tr(),
                  onPressed: _reset,
                  icon: const Icon(Icons.close_rounded, color: EvenlyColors.textMuted),
                ),
            ],
          ),
          const SizedBox(height: 10),
          EvChip(
            dayLabel(context, _date),
            icon: Icons.calendar_today_rounded,
            selected: true,
            accent: EvenlyColors.breath,
            onTap: _editing == null ? _pickDate : null,
          ),
          const SizedBox(height: 18),
          Text('ev.journal.mood'.tr(), style: EvenlyText.bodyStrong),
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
          const SizedBox(height: 18),
          Text('ev.journal.dream'.tr(), style: EvenlyText.bodyStrong),
          const SizedBox(height: 8),
          TextField(
            controller: _dream,
            minLines: 3,
            maxLines: 8,
            style: EvenlyText.body.copyWith(color: EvenlyColors.text),
            decoration: _field('ev.journal.dreamHint'.tr()),
          ),
          const SizedBox(height: 16),
          Text('ev.journal.note'.tr(), style: EvenlyText.bodyStrong),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 6,
            style: EvenlyText.body.copyWith(color: EvenlyColors.text),
            decoration: _field('ev.journal.noteHint'.tr()),
          ),
          if (!premium) ...[
            const SizedBox(height: 10),
            Text(
              'ev.journal.freeLimit'.tr(args: ['${JournalLimit.freePerMonth}', '$used/${JournalLimit.freePerMonth}']),
              style: EvenlyText.small,
            ),
          ],
          const SizedBox(height: 28),
          Text('ev.journal.past'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 10),
          if (items.isEmpty)
            Text('ev.journal.empty'.tr(), style: EvenlyText.body)
          else
            for (final r in items) _EntryCard(record: r, onTap: () => _edit(r), onDelete: () => _delete(r)),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final DreamRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _EntryCard({required this.record, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final mood = JournalMood.of(record.mood);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EvCard(
        onTap: onTap,
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(mood.icon, color: EvenlyColors.breath, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${dayLabel(context, record.date)} · ${mood.labelKey.tr()}',
                    style: EvenlyText.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'ev.sleep.delete'.tr(),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, color: EvenlyColors.textMuted, size: 20),
                ),
              ],
            ),
            if (record.dream.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(record.dream, style: EvenlyText.body, maxLines: 3, overflow: TextOverflow.ellipsis),
              ),
            if (record.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 12),
                child: Text(record.note, style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
      ),
    );
  }
}
