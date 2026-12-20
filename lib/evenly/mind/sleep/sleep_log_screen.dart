import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/sleep_entry.dart';
import '../../../providers/user_preferences_provider.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'sleep_common.dart';
import 'sleep_logic.dart';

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
  late TimeOfDay _bed = widget.existing == null ? const TimeOfDay(hour: 23, minute: 0) : TimeOfDay.fromDateTime(widget.existing!.bedTime);
  late TimeOfDay _wake = widget.existing == null ? const TimeOfDay(hour: 7, minute: 0) : TimeOfDay.fromDateTime(widget.existing!.wakeTime);
  bool _saving = false;

  bool get _editing => widget.existing != null;
  Duration get _span => SleepInput.span(_date, _bed, _wake);

  Widget _themed(BuildContext _, Widget? child) => Theme(
    data: EvenlyTheme.dark.copyWith(
      colorScheme: EvenlyTheme.dark.colorScheme.copyWith(primary: EvenlyColors.breath, onPrimary: EvenlyColors.background),
    ),
    child: child!,
  );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now,
      locale: context.locale,
      builder: _themed,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime(bool bed) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: bed ? _bed : _wake,
      builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: _themed(c, child)),
    );
    if (picked == null || !mounted) return;
    setState(() => bed ? _bed = picked : _wake = picked);
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
  }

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

  Future<void> _save() async {
    final span = _span;
    final error = SleepInput.validate(span);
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
    final ok = await _confirm('ev.sleep.deleteConfirm'.tr(), dayLabel(context, _date), 'ev.sleep.delete'.tr());
    if (!ok || !mounted) return;
    await maybeSleep(context)?.deleteSleepEntry(_date);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final span = _span;
    final error = SleepInput.validate(span);
    return EvPage(
      title: 'ev.sleep.logTitle'.tr(),
      glow: EvenlyColors.breath,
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
          _PickRow(
            icon: Icons.calendar_today_rounded,
            label: 'ev.sleep.date'.tr(),
            value: dayLabel(context, _date),
            onTap: _editing ? null : _pickDate,
          ),
          const SizedBox(height: 12),
          _PickRow(icon: Icons.bedtime_outlined, label: 'ev.sleep.bed'.tr(), value: _bed.format24(), onTap: () => _pickTime(true)),
          const SizedBox(height: 12),
          _PickRow(icon: Icons.wb_sunny_outlined, label: 'ev.sleep.wake'.tr(), value: _wake.format24(), onTap: () => _pickTime(false)),
          if (crossesMidnight(_bed, _wake)) ...[
            const SizedBox(height: 8),
            Text(
              'ev.sleep.midnightNote'.tr(args: [dayLabel(context, _date), dayLabel(context, _date.add(const Duration(days: 1)))]),
              style: EvenlyText.small,
            ),
          ],
          const SizedBox(height: 20),
          EvCard(
            color: EvenlyColors.surfaceBreath,
            borderColor: EvenlyColors.breath.withValues(alpha: 0.22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.sleep.duration'.tr(), style: EvenlyText.caption),
                const SizedBox(height: 4),
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(formatHm(span), style: EvenlyText.display)),
                const SizedBox(height: 4),
                Text(
                  '${'ev.sleep.target'.tr()} · ${balanceText(span - const Duration(hours: SleepEntry.standardTargetHours))}',
                  style: EvenlyText.small,
                ),
                const SizedBox(height: 10),
                Text(
                  error?.tr() ?? SleepInput.verdictKey(span).tr(),
                  style: EvenlyText.body.copyWith(color: error == null ? null : EvenlyColors.danger),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on TimeOfDay {
  String format24() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

class _PickRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  const _PickRow({required this.icon, required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) => EvCard(
    onTap: onTap,
    radius: EvenlySpace.radiusTile,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Icon(icon, color: EvenlyColors.breath, size: 22),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: Text(value, style: EvenlyText.heading))),
        if (onTap != null) ...[const SizedBox(width: 4), const Icon(Icons.chevron_right_rounded, color: EvenlyColors.textMuted)],
      ],
    ),
  );
}
