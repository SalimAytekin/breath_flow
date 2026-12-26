import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/widgets/ev_coach.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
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
  final last = progress.history.where((r) => !r.isMind && !r.isBreak).firstOrNull;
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
