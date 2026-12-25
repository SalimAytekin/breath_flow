import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/calendar.dart';
import '../../../models/sleep_entry.dart';
import '../../../providers/user_preferences_provider.dart';
import '../../glass/evenly_glass.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/ev_sheet.dart';
import '../../widgets/evenly_widgets.dart';
import 'sleep_common.dart';
import 'sleep_logic.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Uyku kaydı girişi/düzenleme: tarih, yatış ve kalkış saati, süre ve kısa yorum.
/// Eski `lib/screens/sleep_input_screen.dart` yerine; kayıt aynen
/// `SleepProvider.addSleepEntry` ile yazılır (biçim ve senkron değişmedi).
class SleepLogScreen extends StatefulWidget {
  final SleepEntry? existing;
  const SleepLogScreen({super.key, this.existing});

  @override
  State<SleepLogScreen> createState() => _SleepLogScreenState();
}

class _SleepLogScreenState extends State<SleepLogScreen> {
  late DateTime _date = widget.existing?.date ?? defaultSleepNight(DateTime.now());
  /// Yeni kayıt, son kaydın saatleriyle açılır: çoğu gece birbirine benzer.
  late final SleepEntry? _from = widget.existing ?? maybeSleep(context)?.sleepEntries.firstOrNull;
  late TimeOfDay _bed = _from == null ? const TimeOfDay(hour: 23, minute: 0) : TimeOfDay.fromDateTime(_from.bedTime);
  late TimeOfDay _wake = _from == null ? const TimeOfDay(hour: 7, minute: 0) : TimeOfDay.fromDateTime(_from.wakeTime);
  bool _saving = false;

  bool get _editing => widget.existing != null;
  Duration get _span => SleepInput.span(_date, _bed, _wake);
  String? get _error =>
      SleepInput.validate(_span) ?? (SleepInput.inFuture(_date, _bed, _wake, DateTime.now()) ? 'ev.sleep.notYet' : null);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showEvDatePicker(context, initial: _date, first: now.subtract(const Duration(days: 30)), last: now, locale: context.locale);
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime(bool bed) async {
    final picked = await showEvTimePicker(
      context,
      title: (bed ? 'ev.sleep.bedTitle' : 'ev.sleep.wakeTitle').tr(),
      initial: bed ? _bed : _wake,
      action: 'ev.sleep.pick'.tr(),
      kind: EvButtonKind.breath,
    );
    if (picked == null || !mounted) return;
    setState(() => bed ? _bed = picked : _wake = picked);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
  }

  Future<bool> _confirm(String title, String body, String action, {bool danger = false}) async =>
      await showEvConfirm(context, title: title, body: body, action: action, cancel: 'ev.sleep.cancel'.tr(), danger: danger) == true;

  Future<void> _save() async {
    final span = _span;
    final error = _error;
    if (error != null) return _snack(error.tr());
    final provider = maybeSleep(context);
    if (provider == null) return;
    if (!_editing && provider.getSleepEntryForDate(_date) != null) {
      final ok = await _confirm('ev.sleep.overwriteTitle'.tr(), 'ev.sleep.overwriteBody'.tr(), 'ev.sleep.replace'.tr());
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    await provider.addSleepEntry(SleepInput.entry(_date, _bed, _wake));
    // Eski girişteki gibi istatistiğe de yaz (Bugün'deki "son uyku" bilgisi).
    try {
      if (mounted) context.read<UserPreferencesProvider>().recordSleepSession(span.inMinutes / 60.0);
    } on ProviderNotFoundException {
      // önizleme/test
    }
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await _confirm('ev.sleep.deleteConfirm'.tr(), dayLabel(context, _date), 'ev.sleep.delete'.tr(), danger: true);
    if (!ok || !mounted) return;
    await maybeSleep(context)?.deleteSleepEntry(_date);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final span = _span;
    final error = _error;
    return EvPage(
      title: 'ev.sleep.logTitle'.tr(),
      mood: EvMood.night,
      actions: [
        if (_editing)
          IconButton(
            tooltip: 'ev.sleep.delete'.tr(),
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded, color: EvenlyColors.textMuted),
          ),
      ],
      bottom: EvButton('ev.sleep.save'.tr(), icon: Icons.check_rounded, kind: EvButtonKind.breath, onPressed: _saving ? null : _save),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Clock(icon: Icons.bedtime_outlined, label: 'ev.sleep.bed'.tr(), value: _bed.format24(), onTap: () => _pickTime(true)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Clock(icon: Icons.wb_sunny_outlined, label: 'ev.sleep.wake'.tr(), value: _wake.format24(), onTap: () => _pickTime(false)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          EvSheetOption(
            icon: Icons.calendar_today_rounded,
            title: dayLabel(context, _date),
            subtitle: 'ev.sleep.date'.tr(),
            trailing: _editing ? null : const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
            onTap: _editing ? null : _pickDate,
          ),
          if (crossesMidnight(_bed, _wake))
            Text(
              'ev.sleep.midnightNote'.tr(args: [dayLabel(context, _date), dayLabel(context, addDays(_date, 1))]),
              style: GlassType.soft,
            ),
          const SizedBox(height: 30),
          Text('ev.sleep.duration'.tr(), style: GlassType.soft),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(formatHm(span), style: GlassType.strong(42))),
          const SizedBox(height: 4),
          Text(
            '${'ev.sleep.target'.tr()} · ${balanceText(span - const Duration(hours: SleepEntry.standardTargetHours))}',
            style: GlassType.strong(15),
          ),
          const SizedBox(height: 4),
          Text(error?.tr() ?? SleepInput.verdictKey(span).tr(), style: GlassType.body.copyWith(color: error == null ? null : EvenlyColors.danger)),
        ],
      ),
    );
  }
}

extension on TimeOfDay {
  String format24() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Yatış ya da kalkış saati: büyük rakam, dokununca tekerlek açılır.
class _Clock extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  const _Clock({required this.icon, required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label $value',
    excludeSemantics: true,
    child: GlassPanel(
      onTap: onTap,
      shadow: false,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: GlassColors.amber, size: 24),
          const SizedBox(height: 14),
          WordText(label, style: GlassType.soft),
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: GlassType.strong(34))),
        ],
      ),
    ),
  );
}
