import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../application/body_state.dart';
import 'journey_widgets.dart';

/// Plan haftada 2–6 günle kurulur.
bool trainingDaysOk(int n) => n >= 2 && n <= 6;

/// Haftanın günleri ve altında seçimin durumu: plan düzenlemede ve Bugün'de aynı.
class TrainingDaysPicker extends StatelessWidget {
  final List<int> days;
  final ValueChanged<int> onToggle;
  const TrainingDaysPicker({super.key, required this.days, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final n = days.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var d = 1; d <= 7; d++)
              Expanded(child: Center(child: _DayToggle(label: weekdayShort(context, d), selected: days.contains(d), onTap: () => onToggle(d)))),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          n < 2
              ? 'ev.onb.daysMin'.tr()
              : n > 6
              ? 'ev.onb.daysMax'.tr()
              : countText('ev.onb.daysPicked', n),
          style: GlassType.strong(16).copyWith(color: trainingDaysOk(n) ? GlassColors.mintText : GlassColors.amber),
        ),
      ],
    );
  }
}

/// Bugün'deki haftaya dokununca: antrenman günlerini değiştirir. Plan, kayıtlar ve sıradaki
/// antrenman yerinde kalır.
Future<void> showTrainingDays(BuildContext context) =>
    showEvSheet<void>(context, title: 'ev.days.title'.tr(), subtitle: 'ev.days.sub'.tr(), builder: (_) => const _DaysSheet());

/// Günleri kaydeder. Gün sayısı değiştiyse yolculuk kaldığı haftadan sürer.
/// Hatırlatmanın takvimi kendiliğinden yenilenir (ReminderKeeper).
Future<void> saveTrainingDays(BodyProfile profile, BodyProgress progress, List<int> days) async {
  final before = profile.daysPerWeek.clamp(2, 6);
  profile
    ..trainingDays = List.of(days)
    ..daysPerWeek = days.length;
  if (days.length != before && progress.onJourney) await progress.continueJourney(oldDays: before, newDays: days.length);
  await profile.save();
}

class _DaysSheet extends StatefulWidget {
  const _DaysSheet();

  @override
  State<_DaysSheet> createState() => _DaysSheetState();
}

class _DaysSheetState extends State<_DaysSheet> {
  late final _before = List.of(context.read<BodyProfile>().weekdays);
  late final _days = List.of(_before);

  void _toggle(int d) => setState(() {
    if (!_days.remove(d)) _days.add(d);
    _days.sort();
  });

  Future<void> _save() async {
    final nav = Navigator.of(context);
    final profile = context.read<BodyProfile>(), progress = context.read<BodyProgress>();
    final same = _days.length == _before.length && _days.every(_before.contains);
    nav.pop();
    if (same) return;
    AnalyticsService.instance.logEvent('training_days_set', {'days': _days.length});
    await saveTrainingDays(profile, progress, _days);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 8),
      TrainingDaysPicker(days: _days, onToggle: _toggle),
      if (_days.length != _before.length && trainingDaysOk(_days.length)) ...[
        const SizedBox(height: 6),
        Text('ev.days.count'.tr(), style: GlassType.body),
      ],
      const SizedBox(height: 18),
      GlassButton('ev.days.save'.tr(), onPressed: trainingDaysOk(_days.length) ? _save : null),
    ],
  );
}

/// Hafta günü düğmesi: yuvarlak, seçilince dolar ve hafifçe büyür.
class _DayToggle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _DayToggle({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedScale(
          scale: selected ? 1.03 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(maxWidth: 42),
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? GlassColors.mint : const Color(0x12EDF5EF),
              border: Border.all(color: selected ? GlassColors.mint : const Color(0x1FEDF5EF)),
            ),
            child: Text(
              label,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15), // sabit 42 dp daire
              style: GlassType.strong(13).copyWith(color: selected ? GlassColors.onMint : EvenlyColors.text),
            ),
          ),
        ),
      ),
    );
  }
}
