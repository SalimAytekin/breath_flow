import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/widgets/ev_coach.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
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
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Kural tabanlı koç mesajlarının arayüzü: metne çevirme, Bugün kartı, seans özeti satırı.

String _arg(BuildContext context, CoachArg a) => switch (a) {
  NumArg(:final value) => '$value',
  FocusArg(:final focus) => dayFocusNames[focus]!.of(evLang(context)).toLowerCase(),
  PhaseArg(:final phase) => phaseLabel(phase),
  PhaseDescArg(:final phase) => 'ev.journey.phaseDesc.${phase.name}'.tr(),
  TestArg(:final test) => checkName(test),
  TestValueArg(:final test, :final value) => checkValueLabel(test, value),
};

String coachMessageText(BuildContext context, CoachMessage m) {
  final args = [for (final a in m.args) _arg(context, a)];
  // Hafta özeti tek seansla da gelir: "1 seans" tekil yazılır.
  if (m.id == CoachMsg.sundaySummary) return countText('ev.coachMsg.sundaySummary', int.parse(args.first), args: args);
  return 'ev.coachMsg.${m.id.name}'.tr(args: args);
}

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

/// Bugün sekmesindeki koç mesajı: ilk cümle güçlü, devamı sakin. Mesaj bir
/// ölçüm artışıysa yanında aynı iki değer gerçek oranlarıyla sütun olur.
class CoachMessageCard extends StatelessWidget {
  const CoachMessageCard({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<BodyProgress>();
    context.watch<BodyProfile>();
    final msg = CoachMessages.today(coachStateOf(context));
    final text = coachMessageText(context, msg);
    // Cümle sonu: nokta + boşluk + büyük harf ("8 Wdh. → 12" kısaltması bölünmez).
    final end = RegExp(r'\.\s+(?=\p{Lu})', unicode: true).firstMatch(text);
    final head = end == null ? text : text.substring(0, end.start);
    final rest = end == null ? null : text.substring(end.end);
    final gain = msg.id == CoachMsg.improved || msg.id == CoachMsg.improvedNoPct ? msg.args.whereType<TestValueArg>().toList() : const <TestValueArg>[];
    return Semantics(
      container: true,
      label: '${'ev.coachMsg.label'.tr()}: $text',
      excludeSemantics: true,
      child: Row(
        children: [
          // Uygulamanın yüzü: koç görseli varsa o, yoksa Evenly işareti.
          EvCoachAvatar(
            size: 48,
            ring: GlassColors.mint.withValues(alpha: 0.5),
            fallback: Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: GlassColors.mint.withValues(alpha: 0.5), width: 2)),
              child: Image.asset('assets/evenly/brand/mark.png', excludeFromSemantics: true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            // Konuşma balonu: koça bakan köşe sivri.
            child: GlassPanel(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(5),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              shadow: false,
              child: AnimatedSwitcher(
                duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 300),
                child: Row(
                  key: ValueKey(text),
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text(head, style: GlassType.strong(15)), if (rest != null) Text(rest, style: GlassType.soft)],
                      ),
                    ),
                    if (gain.length == 2 && gain[1].value > gain[0].value) ...[const SizedBox(width: 12), _GainBars(gain[0].value / gain[1].value)],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// İlk ve son ölçüm; [ratio] ilk değerin son değere oranı.
class _GainBars extends StatelessWidget {
  final double ratio;
  const _GainBars(this.ratio);

  @override
  Widget build(BuildContext context) => GlassReveal(
    value: 1,
    from: ratio,
    builder: (context, v) {
      Widget bar(double h, Color c) => Container(width: 10, height: h, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)));
      return SizedBox(
        height: 36,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [bar(36 * ratio, GlassColors.trackNow), const SizedBox(width: 4), bar(36 * v, GlassColors.mint)]),
      );
    },
  );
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
    // Bu seans henüz yazılmadı; üstteki "bu hafta" sayısıyla aynı takvim haftası.
    final now = DateTime.now();
    final goal = context.read<BodyProfile>().daysPerWeek;
    return CoachMessages.afterSession(plan, sessionIndex - progress.journeyFrom + 1, weekLeft: goal - progress.inWeek(now).length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          message.celebrate ? Icons.emoji_events_outlined : Icons.chat_bubble_outline_rounded,
          color: message.celebrate ? GlassColors.amber : GlassColors.mintText,
          size: 22,
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(coachMessageText(context, message), style: message.celebrate ? GlassType.strong(17) : GlassType.body.copyWith(fontSize: 16))),
      ],
    );
  }
}

/// Antrenman günü hatırlatmalarını kurar ya da kapatır ve kaydeder. İzin
/// verilmezse ya da kurulamazsa kapalı olarak kaydedip öyle döndürür.
/// Haritadaki kart ve onboarding sonu aynı yolu kullanır.
///
/// Metinler çağrıdan önce çevrilir; [context] yalnızca o an okunur, böylece
/// ekran kapanırken de güvenle tamamlanır.
Future<JourneyReminderPrefs> applyJourneyReminder(BuildContext context, JourneyReminderPrefs next, {int? minutes}) async {
  final ns = NotificationService.instance;
  minutes ??= context.read<BodyProfile>().minutes;
  final title = 'ev.reminder.title'.tr();
  final body = 'ev.reminder.body'.tr(args: ['$minutes']);
  final channel = 'ev.reminder.channel'.tr();
  var p = next;
  await ns.cancelJourneyReminders();
  if (p.on) {
    var ok = await ns.requestPermissions();
    if (ok) {
      final days = p.days.toSet().toList()..sort();
      for (var i = 0; i < days.length && ok; i++) {
        ok = await ns.scheduleWeeklyJourneyReminder(
          id: NotificationService.journeyReminderIds[i],
          firstAt: JourneyReminderPrefs.nextFire(DateTime.now(), days[i], p.hour, p.minute),
          title: title,
          body: body,
          channelName: channel,
        );
      }
    }
    if (!ok) {
      await ns.cancelJourneyReminders();
      p = p.copyWith(on: false);
    }
  }
  await p.save();
  return p;
}

/// Açık hatırlatmayı güncel plana göre yeniden kurar: günler, süre, dil ve yaz
/// saati değişince eski bildirim kalmasın. İzin sormaz; kapalıysa bir şey yapmaz.
Future<void> refreshJourneyReminder(BuildContext context) async {
  final p = await JourneyReminderPrefs.load();
  if (!p.on || !await NotificationService.instance.checkNotificationsEnabled() || !context.mounted) return;
  await applyJourneyReminder(context, p.copyWith(weekdays: context.read<BodyProfile>().weekdays));
}

/// Haritada: antrenman günü hatırlatması (yerel bildirim, isteğe bağlı).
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

  Future<void> _apply(JourneyReminderPrefs next) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    // Hatırlatma günleri her zaman planın antrenman günleridir.
    final withDays = next.copyWith(weekdays: context.read<BodyProfile>().weekdays);
    final p = await applyJourneyReminder(context, withDays);
    AnalyticsService.instance.logEvent('reminder_set', {'on': p.on ? 1 : 0});
    if (next.on && !p.on) messenger?.showSnackBar(SnackBar(content: Text('ev.reminder.failed'.tr())));
    if (mounted) {
      setState(() {
        _prefs = p;
        _busy = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final p = _prefs!;
    final t = await showEvTimePicker(
      context,
      title: 'ev.reminder.tile'.tr(),
      initial: TimeOfDay(hour: p.hour, minute: p.minute),
      action: 'ev.sleep.pick'.tr(),
    );
    if (t == null || !mounted) return;
    await _apply(p.copyWith(hour: t.hour, minute: t.minute, on: true));
  }

  @override
  Widget build(BuildContext context) {
    final p = _prefs;
    if (p == null) return const SizedBox.shrink();
    final time = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: p.hour, minute: p.minute), alwaysUse24HourFormat: true);
    final day = p.days.map((d) => weekdayShort(context, d)).join(', ');
    return GlassTouch(
      borderRadius: BorderRadius.circular(18),
      onTap: _busy || !p.on ? null : _pickTime,
      child: Row(
        children: [
          const Icon(Icons.notifications_none_rounded, color: EvenlyColors.move),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WordText('ev.reminder.tile'.tr(), style: GlassType.strong(16)),
                Text(p.on ? 'ev.reminder.when'.tr(args: [day, time]) : 'ev.reminder.off'.tr(), style: GlassType.soft),
              ],
            ),
          ),
          Switch(value: p.on, activeColor: EvenlyColors.move, onChanged: _busy ? null : (v) => _apply(p.copyWith(on: v))),
        ],
      ),
    );
  }
}

/// İlk antrenmanın sonucunda, bir kez: antrenman günlerinde hatırlatma.
/// Bildirim izni yalnız "Hatırlat"a basınca istenir. Ayrı ekran ya da pencere
/// değildir; cevaplanmadan da geçilebilir, bir sonraki sonuçta yeniden sorulur.
class ReminderOffer extends StatefulWidget {
  const ReminderOffer({super.key});

  @override
  State<ReminderOffer> createState() => _ReminderOfferState();
}

class _ReminderOfferState extends State<ReminderOffer> {
  bool _show = false;
  bool _busy = false;
  String? _result;
  TimeOfDay _at = const TimeOfDay(hour: 19, minute: 0);

  @override
  void initState() {
    super.initState();
    if (context.read<BodyProfile>().onboardingDone) {
      JourneyReminderPrefs.asked().then((asked) {
        if (mounted && !asked) setState(() => _show = true);
      });
    }
  }

  Future<void> _yes() async {
    setState(() => _busy = true);
    final next = JourneyReminderPrefs(on: true, weekdays: context.read<BodyProfile>().weekdays, hour: _at.hour, minute: _at.minute);
    final p = await applyJourneyReminder(context, next);
    AnalyticsService.instance.logEvent('reminder_set', {'on': p.on ? 1 : 0});
    if (mounted) setState(() => _result = (p.on ? 'ev.reminder.set' : 'ev.reminder.failed').tr());
  }

  Future<void> _no() async {
    await const JourneyReminderPrefs().save();
    if (mounted) setState(() => _show = false);
  }

  Future<void> _pick() async {
    final t = await showEvTimePicker(context, title: 'ev.reminder.tile'.tr(), initial: _at, action: 'ev.sleep.pick'.tr());
    if (t != null && mounted) setState(() => _at = t);
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    final days = context.read<BodyProfile>().weekdays.map((d) => weekdayShort(context, d)).join(', ');
    final time = MaterialLocalizations.of(context).formatTimeOfDay(_at, alwaysUse24HourFormat: true);
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.notifications_none_rounded, color: GlassColors.mint, size: 24)),
          const SizedBox(width: 14),
          Expanded(
            child:
                _result != null
                    ? Semantics(liveRegion: true, child: Text(_result!, style: GlassType.strong(16)))
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WordText('ev.reminder.ask'.tr(), style: GlassType.strong(16.5)),
                        GlassTouch(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _busy ? null : _pick,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text('ev.reminder.askSub'.tr(args: [days, time]), style: GlassType.body),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            EvChip('ev.reminder.yes'.tr(), selected: true, onTap: _busy ? () {} : _yes),
                            EvChip('ev.reminder.later'.tr(), selected: false, onTap: _busy ? () {} : _no),
                          ],
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}
