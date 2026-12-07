import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../services/notification_service.dart';
import '../application/body_state.dart';
import '../application/journey_reminder.dart';
import '../domain/checkpoint.dart';
import '../domain/coach_messages.dart';
import '../domain/journey.dart';
import 'body_common.dart';
import 'checkpoint_screen.dart';
import 'journey_widgets.dart';

/// Kural tabanlı koç mesajlarının arayüzü: metne çevirme, Bugün kartı, seans özeti satırı.

String _arg(BuildContext context, CoachArg a) => switch (a) {
  NumArg(:final value) => '$value',
  FocusArg(:final focus) => dayFocusNames[focus]!.of(evLang(context)).toLowerCase(),
  PhaseArg(:final phase) => phaseLabel(phase),
  PhaseDescArg(:final phase) => 'ev.journey.phaseDesc.${phase.name}'.tr(),
  TestArg(:final test) => checkName(test),
  TestValueArg(:final test, :final value) => checkValueLabel(test, value),
};

String coachMessageText(BuildContext context, CoachMessage m) =>
    'ev.coachMsg.${m.id.name}'.tr(args: [for (final a in m.args) _arg(context, a)]);

/// Profil ve ilerlemeden Bugün mesajının durumu.
JourneyCoachState coachStateOf(BuildContext context, {DateTime? now}) {
  final progress = context.read<BodyProgress>();
  final profile = context.read<BodyProfile>();
  final plan = journeyPlan(context);
  final pos = journeyPosition(context, plan);
  final t = now ?? DateTime.now();
  final last = progress.history.where((r) => !r.isMind).firstOrNull;
  final lastJ = lastJourneySession(progress);
  final week = progress.inWeek(t);
  final results = progress.journeyCheckpoints;
  return JourneyCoachState(
    now: t,
    plan: plan,
    week: pos.week,
    day: pos.day,
    index: pos.index,
    minutes: buildJourneySession(context).totalMinutes,
    lastSessionAt: last?.at,
    lastJourneyAt: lastJ?.at,
    lastJourneyEffort: lastJ?.effort?.name,
    sessionsThisWeek: week.length,
    minutesThisWeek: (week.fold<int>(0, (s, r) => s + r.seconds) / 60).round(),
    weekGoal: profile.daysPerWeek,
    streakWeeks: progress.weeksStreak(profile.daysPerWeek, t),
    checkpointDue: dueCheckpointWeek(context) != null,
    baseline: Checkpoints.baseline(results),
    latest: Checkpoints.latest(results),
  );
}

/// Bugün sekmesinin en üstündeki koç mesajı.
class CoachMessageCard extends StatelessWidget {
  const CoachMessageCard({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<BodyProgress>();
    context.watch<BodyProfile>();
    final msg = CoachMessages.today(coachStateOf(context));
    final text = coachMessageText(context, msg);
    return Semantics(
      container: true,
      label: '${'ev.coachMsg.label'.tr()}: $text',
      excludeSemantics: true,
      child: EvCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        color: EvenlyColors.surfaceMove,
        borderColor: EvenlyColors.move.withValues(alpha: 0.25),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: EvenlyColors.move.withValues(alpha: 0.18), shape: BoxShape.circle),
              child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: EvenlyColors.move),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ev.coachMsg.label'.tr().toUpperCase(), style: EvenlyText.overline.copyWith(color: EvenlyColors.move)),
                  const SizedBox(height: 4),
                  // Mesaj değişince yumuşak geçiş
                  AnimatedSwitcher(
                    duration: MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 300),
                    child: Text(text, key: ValueKey(text), style: EvenlyText.body.copyWith(color: EvenlyColors.text)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seans özeti: yolculuk seansından sonra koçun tek satırı.
class CoachAfterSessionLine extends StatelessWidget {
  final CoachMessage message;
  const CoachAfterSessionLine({super.key, required this.message});

  /// Yolculuk seansı için mesaj; değilse null.
  static CoachMessage? forSession(BuildContext context, String? programId, int? sessionIndex) {
    if (programId != BodyProgress.journeyId || sessionIndex == null) return null;
    final progress = context.read<BodyProgress>();
    if (!progress.onJourney) return null;
    final JourneyPlan plan = journeyPlan(context);
    return CoachMessages.afterSession(plan, sessionIndex - progress.journeyFrom + 1);
  }

  @override
  Widget build(BuildContext context) {
    return EvCard(
      padding: const EdgeInsets.all(14),
      color: EvenlyColors.surfaceMove,
      borderColor: EvenlyColors.move.withValues(alpha: 0.25),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(message.celebrate ? Icons.emoji_events_outlined : Icons.chat_bubble_outline_rounded, color: EvenlyColors.move, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(coachMessageText(context, message), style: EvenlyText.body.copyWith(color: EvenlyColors.text))),
        ],
      ),
    );
  }
}

/// Haritada: haftalık hatırlatma (yerel bildirim, isteğe bağlı).
class JourneyReminderTile extends StatefulWidget {
  const JourneyReminderTile({super.key});

  @override
  State<JourneyReminderTile> createState() => _JourneyReminderTileState();
}

class _JourneyReminderTileState extends State<JourneyReminderTile> {
  JourneyReminderPrefs? _prefs;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    JourneyReminderPrefs.load().then((p) {
      if (mounted) setState(() => _prefs = p);
    });
  }

  Future<bool> _schedule(JourneyReminderPrefs p) {
    final days = context.read<BodyProfile>().daysPerWeek;
    return NotificationService.instance.scheduleWeeklyJourneyReminder(
      firstAt: JourneyReminderPrefs.nextFire(DateTime.now(), p.weekday, p.hour, p.minute),
      title: 'ev.reminder.title'.tr(),
      body: 'ev.reminder.body'.tr(args: ['$days']),
      channelName: 'ev.reminder.channel'.tr(),
    );
  }

  Future<void> _apply(JourneyReminderPrefs next) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    var p = next;
    if (p.on) {
      final granted = await NotificationService.instance.requestPermissions();
      final ok = granted && mounted && await _schedule(p);
      if (!ok) {
        p = p.copyWith(on: false);
        messenger?.showSnackBar(SnackBar(content: Text('ev.reminder.failed'.tr())));
      }
    } else {
      await NotificationService.instance.cancelReminder(NotificationService.journeyReminderId);
    }
    await p.save();
    if (mounted) {
      setState(() {
        _prefs = p;
        _busy = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final p = _prefs!;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: p.hour, minute: p.minute));
    if (t == null || !mounted) return;
    await _apply(p.copyWith(hour: t.hour, minute: t.minute, on: true));
  }

  @override
  Widget build(BuildContext context) {
    final p = _prefs;
    if (p == null) return const SizedBox.shrink();
    final time = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: p.hour, minute: p.minute), alwaysUse24HourFormat: true);
    final day = DateFormat.EEEE(context.locale.toString()).format(DateTime(2024, 1, p.weekday)); // 1 Ocak 2024 Pazartesi
    return EvCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      onTap: _busy || !p.on ? null : _pickTime,
      child: Row(
        children: [
          const Icon(Icons.notifications_none_rounded, color: EvenlyColors.move),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.reminder.tile'.tr(), style: EvenlyText.bodyStrong),
                Text(p.on ? 'ev.reminder.when'.tr(args: [day, time]) : 'ev.reminder.off'.tr(), style: EvenlyText.small),
              ],
            ),
          ),
          Switch(value: p.on, activeColor: EvenlyColors.move, onChanged: _busy ? null : (v) => _apply(p.copyWith(on: v))),
        ],
      ),
    );
  }
}
