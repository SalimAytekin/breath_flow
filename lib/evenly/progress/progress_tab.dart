import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/ui/gains_widgets.dart';
import '../../features/body/application/body_state.dart';
import '../../features/coach/application/coach_history.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/ui/body_common.dart' show EnergyNote, KcalLockedNote, journeyPlan, journeyPosition;
import '../../features/body/ui/body_labels.dart';
import '../../features/body/ui/body_tab.dart' show ActivePlanCard;
import '../../features/body/ui/journey_widgets.dart';
import '../../features/body/ui/progress_charts.dart';
import '../access/evenly_access.dart';
import '../assets/evenly_assets.dart';
import '../shell/evenly_shell.dart';
import '../today/today_tab.dart' show WeekStrip;
import '../widgets/evenly_widgets.dart';

/// İlerleme: haftalık hedef, toplamlar, ay takvimi ve geçmiş. Kalori ya da
/// kilo gibi ölçülmeyen değerler gösterilmez.
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = EvenlyShellScope.maybeOf(context);
    final progress = context.watch<BodyProgress>();
    final profile = context.watch<BodyProfile>();
    final content = context.watch<BodyContent>();
    final active = progress.activeProgramId == null ? null : content.program(progress.activeProgramId!);
    final now = DateTime.now();
    final locale = context.locale.toString();
    final premium = context.watch<EvenlyAccess>().isPremium;
    return EvTabEntrance(
      tab: EvenlyTabs.progress,
      child: EvBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: evStaggered([
              EvTopBar(overline: 'ev.nav.progress'.tr(), title: 'ev.progress.title'.tr(), onProfile: scope?.openProfile),
              Padding(
                padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
                child: WeekStrip(progress: progress, goal: profile.daysPerWeek),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                child: Row(
                  children: [
                    _StatCard(value: progress.totalSessions, label: 'ev.progress.sessions'.tr(), icon: Icons.check_circle_outline_rounded),
                    const SizedBox(width: 10),
                    _StatCard(value: progress.totalMinutes, label: 'ev.progress.minutes'.tr(), icon: Icons.schedule_rounded),
                    const SizedBox(width: 10),
                    _StatCard(value: progress.weeksStreak(profile.daysPerWeek, now), label: 'ev.progress.streak'.tr(), icon: Icons.event_repeat_rounded),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 10, EvenlySpace.page, 0),
                child: EvCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  radius: EvenlySpace.radiusTile,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Haftalık kalori analizi premium; değer ücretsiz kullanıcıya üretilmez.
                      if (premium) ...[
                        Text('ev.energy.week'.tr(args: ['${progress.kcalInWeek(now)}']), style: EvenlyText.subheading),
                        EnergyNote(kcal: 0, showValue: false),
                      ] else ...[
                        Text('ev.energy.weekTitle'.tr(), style: EvenlyText.subheading),
                        const KcalLockedNote(),
                      ],
                    ],
                  ),
                ),
              ),
              if (progress.onJourney) ...[
                EvSectionHeader('ev.journey.title'.tr()),
                const Padding(padding: EdgeInsets.symmetric(horizontal: EvenlySpace.page), child: JourneyProgressCard()),
              ],
              EvSectionHeader('ev.gain.title'.tr()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                child: GainsTimelineCard(goals: profile.goals, week: _gainWeek(context, progress, now)),
              ),
              EvSectionHeader('ev.badge.title'.tr()),
              const Padding(padding: EdgeInsets.symmetric(horizontal: EvenlySpace.page), child: BadgesGrid()),
              EvSectionHeader('ev.progress.measures'.tr()),
              const Padding(padding: EdgeInsets.symmetric(horizontal: EvenlySpace.page), child: MeasuresSection()),
              if (active != null) ...[
                EvSectionHeader('ev.plan.active'.tr()),
                Padding(padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page), child: ActivePlanCard(program: active)),
              ],
              EvSectionHeader(DateFormat('MMMM y', locale).format(now)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page), child: _MonthCalendar(progress: progress, month: now, locale: locale)),
              EvSectionHeader('ev.progress.history'.tr()),
              if (progress.history.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                  child: EvPhotoCard(
                    slot: EvenlyAssets.progressCard,
                    imageHeight: 150,
                    fallbackIcon: Icons.insights_outlined,
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                    child: Column(
                      children: [
                        Text('ev.progress.empty'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center),
                        const SizedBox(height: 14),
                        EvButton('ev.progress.goBody'.tr(), kind: EvButtonKind.secondary, onPressed: () => scope?.goTab(EvenlyTabs.body)),
                      ],
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                  child: EvCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Column(
                      children: [
                        for (final r in progress.history.take(30))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: EvenlyColors.surfaceHigh, borderRadius: BorderRadius.circular(12)),
                                  child: Text(DateFormat('d', locale).format(r.at), style: EvenlyText.bodyStrong),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.title, style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      Text(
                                        '${DateFormat('d MMM, HH:mm', locale).format(r.at)} · ${minutesLabel((r.seconds / 60).round().clamp(1, 999))}${r.kcal != null && r.kcal! > 0 && (premium || progress.kcalFreeFor(r)) ? ' · ${'ev.energy.kcal'.tr(args: ['${r.kcal}'])}' : ''}',
                                        style: EvenlyText.small,
                                      ),
                                    ],
                                  ),
                                ),
                                if (r.isMind) EvTag('ev.mind.tag'.tr(), color: EvenlyColors.breath),
                                if (r.effort != null) EvTag('ev.effort.${r.effort!.name}'.tr(), color: EvenlyColors.textBody),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              const _CoachHistorySection(),
            ]),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  const _StatCard({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: EvCard(
        padding: const EdgeInsets.all(14),
        radius: EvenlySpace.radiusTile,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: EvenlyColors.move, size: 20),
            const SizedBox(height: 10),
            FittedBox(fit: BoxFit.scaleDown, child: EvCountUp(value, style: EvenlyText.number)),
            Text(label, style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  final BodyProgress progress;
  final DateTime month;
  final String locale;
  const _MonthCalendar({required this.progress, required this.month, required this.locale});

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - 1;
    final doneDays = <int>{
      for (final r in progress.history)
        if (r.at.year == month.year && r.at.month == month.month) r.at.day,
    };
    final weekStart = BodyProgress.weekStart(first);
    return EvCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      DateFormat('E', locale).format(weekStart.add(Duration(days: i))).characters.take(2).toString(),
                      style: EvenlyText.small.copyWith(color: EvenlyColors.textFaint),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 6, crossAxisSpacing: 6),
            itemCount: offset + daysInMonth,
            itemBuilder: (_, i) {
              if (i < offset) return const SizedBox.shrink();
              final day = i - offset + 1;
              final done = doneDays.contains(day);
              final today = day == DateTime.now().day && month.month == DateTime.now().month;
              return Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? EvenlyColors.move : Colors.transparent,
                  border: today ? Border.all(color: EvenlyColors.move, width: 1.5) : null,
                ),
                child: Text('$day', style: EvenlyText.small.copyWith(color: done ? EvenlyColors.onMove : EvenlyColors.textBody)),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Kamera seansları: yalnızca kameranın saydığı tekrarlar ("kamera" kaynağı),
/// tempo ya da kullanıcı bildirimiyle karıştırılmaz.
class _CoachHistorySection extends StatelessWidget {
  const _CoachHistorySection();

  @override
  Widget build(BuildContext context) {
    final records = context.watch<CoachHistory>().records;
    if (records.isEmpty) return const SizedBox.shrink();
    final content = context.watch<BodyContent>();
    final locale = context.locale.toString();
    final lang = context.locale.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EvSectionHeader('ev.progress.coachHistory'.tr()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
          child: EvCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (final r in records.take(20))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.videocam_outlined, color: EvenlyColors.coach, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                content.exercise(r.exerciseId)?.name.of(lang) ?? r.exerciseId,
                                style: EvenlyText.bodyStrong,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${DateFormat('d MMM, HH:mm', locale).format(r.at)} · ${r.reps} ${'ev.live.reps'.tr().toLowerCase()} (${'ev.source.${r.source.name}'.tr()})',
                                style: EvenlyText.small,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Kazanım aşaması için hafta: yolculuktaysa yolculuk haftası, değilse ilk
/// seanstan bu yana geçen hafta.
int _gainWeek(BuildContext context, BodyProgress p, DateTime now) {
  if (p.onJourney) return journeyPosition(context, journeyPlan(context)).week;
  final body = p.history.where((r) => !r.isMind);
  if (body.isEmpty) return 0;
  final first = body.map((r) => r.at).reduce((a, b) => a.isBefore(b) ? a : b);
  return now.difference(first).inDays ~/ 7;
}
