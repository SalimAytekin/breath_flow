import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/ui/gains_widgets.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/body_models.dart' show Goal;
import '../../features/body/ui/body_common.dart' show EnergyNote, KcalLockedNote, openJourneySession;
import '../../features/body/ui/checkpoint_screen.dart' show dueCheckpointWeek, openCheckpoint;
import '../../features/body/ui/programs_screen.dart';
import '../../features/body/ui/body_tab.dart' show ActivePlanCard;
import '../../features/body/ui/journey_widgets.dart';
import '../../features/body/ui/progress_charts.dart';
import '../access/evenly_access.dart';
import '../glass/evenly_glass.dart';
import '../shell/evenly_shell.dart';
import '../today/today_tab.dart' show ResumeTodayCard, WeekStrip;
import '../../features/body/application/session_resume.dart';
import '../widgets/evenly_widgets.dart';
import 'history_screen.dart';

/// İlerleme. Yeni kullanıcıya sıfır dolu panolar yerine kısa açıklama, uygun
/// başlangıç testi, haftalık hedef, ilk ulaşılabilir rozet ve doğru seans
/// bağlantısı; düzenli kullanıcıya haftalık özet, türe göre (antrenman / nefes)
/// ayrı toplamlar, yolculuk, testler, rozet özeti ve son 3 seans. Takvim, filtreler
/// ve tüm geçmiş [HistoryScreen]'de (UX V2 §7 · D6).
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  /// Kilo kartı hedefe uygunsa (kilo/kas/kondisyon) ya da kullanıcı kilo girdiyse.
  static bool weightRelevant(BodyProfile p) =>
      p.weightLog.isNotEmpty || p.goals.any((g) => g == Goal.loseWeight || g == Goal.buildMuscle || g == Goal.conditioning);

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
    final hasBody = progress.bodySessions > 0;
    final hasMind = progress.mindSessions > 0;
    final hasKcal = progress.bodyHistory.any((r) => (r.kcal ?? 0) > 0);
    final pad = const EdgeInsets.symmetric(horizontal: EvenlySpace.page);
    return EvTabEntrance(
      tab: EvenlyTabs.progress,
      child: EvBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.only(bottom: 32 + glassBottomInset(context)),
            children: evStaggered([
              EvTopBar(overline: 'ev.nav.progress'.tr(), title: 'ev.progress.title'.tr(), onProfile: scope?.openProfile),
              if (!hasBody) ...[
                Padding(padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0), child: const ProgressGettingStarted()),
                if (hasMind) ...[
                  EvSectionHeader('ev.progress.breathTitle'.tr()),
                  Padding(
                    padding: pad,
                    child: Row(children: [
                      _StatCard(value: progress.mindSessions, label: 'ev.progress.breathSessions'.tr(), icon: Icons.spa_rounded, color: EvenlyColors.breath),
                      const SizedBox(width: 10),
                      _StatCard(value: progress.mindMinutes, label: 'ev.progress.breathMinutes'.tr(), icon: Icons.schedule_rounded, color: EvenlyColors.breath),
                    ]),
                  ),
                ],
              ] else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
                  child: WeekStrip(progress: progress, goal: profile.daysPerWeek),
                ),
                // Haftalık hedef yukarıdaki şeritte; burada yalnız nefes notu (hedefe sayılmaz).
                if (progress.mindInWeek(now).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
                    child: Text('ev.progress.weekBreaths'.tr(args: ['${progress.mindInWeek(now).length}']), style: EvenlyText.small),
                  ),
                // Yarım kalan seans: Bugün'deki aynı devam kartı.
                ListenableBuilder(
                  listenable: ResumeStore.instance,
                  builder: (context, _) {
                    if (!ResumeStore.instance.loaded) ResumeStore.instance.load();
                    final run = ResumeStore.instance.runFor(content.exercises, now);
                    if (run == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 0),
                      child: ResumeTodayCard(run: run),
                    );
                  },
                ),
                EvSectionHeader('ev.progress.workoutTitle'.tr()),
                Padding(
                  padding: pad,
                  child: Row(
                    children: [
                      _StatCard(value: progress.bodySessions, label: 'ev.progress.sessions'.tr(), icon: Icons.check_circle_outline_rounded),
                      const SizedBox(width: 10),
                      _StatCard(value: progress.bodyMinutes, label: 'ev.progress.minutes'.tr(), icon: Icons.schedule_rounded),
                      const SizedBox(width: 10),
                      _StatCard(value: progress.weeksStreak(profile.daysPerWeek, now), label: 'ev.progress.streak'.tr(), icon: Icons.event_repeat_rounded),
                    ],
                  ),
                ),
                if (hasMind) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: pad,
                    child: Row(children: [
                      _StatCard(value: progress.mindSessions, label: 'ev.progress.breathSessions'.tr(), icon: Icons.spa_rounded, color: EvenlyColors.breath),
                      const SizedBox(width: 10),
                      _StatCard(value: progress.mindMinutes, label: 'ev.progress.breathMinutes'.tr(), icon: Icons.schedule_rounded, color: EvenlyColors.breath),
                    ]),
                  ),
                ],
                if (hasKcal)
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
                  Padding(padding: pad, child: const JourneyProgressCard()),
                ],
                if (active != null) ...[
                  EvSectionHeader('ev.plan.active'.tr()),
                  Padding(padding: pad, child: ActivePlanCard(program: active)),
                ],
                EvSectionHeader('ev.progress.measures'.tr()),
                Padding(padding: pad, child: MeasuresSection(showWeight: weightRelevant(profile))),
                EvSectionHeader('ev.badge.title'.tr()),
                Padding(padding: pad, child: const BadgeSummaryCard()),
              ],
              if (progress.history.isNotEmpty) ...[
                EvSectionHeader(
                  'ev.progress.recent'.tr(),
                  action: 'ev.progress.allHistory'.tr(),
                  onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const HistoryScreen())),
                ),
                Padding(
                  padding: pad,
                  child: EvCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Column(children: [
                      for (final r in progress.history.take(recentCount))
                        HistoryRow(record: r, locale: locale, showKcal: premium || progress.kcalFreeFor(r)),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  /// Ana sayfadaki son seans sayısı (detay sayfasında sınır yok).
  static const recentCount = 3;
}

/// Yeni kullanıcı: kısa açıklama, başlangıç testi, haftalık hedef, ilk
/// ulaşılabilir rozet ve sıradaki seansa giden doğru bağlantı.
class ProgressGettingStarted extends StatelessWidget {
  const ProgressGettingStarted({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<BodyProgress>();
    final profile = context.watch<BodyProfile>();
    final due = progress.onJourney ? dueCheckpointWeek(context) : null;
    final (_, next) = badgeHighlights(milestonesOf(context));
    return EvCard(
      color: EvenlyColors.surfaceMove,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ev.progress.startTitle'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 6),
          Text('ev.progress.startBody'.tr(), style: EvenlyText.body),
          const SizedBox(height: 14),
          EvMeta(Icons.flag_outlined, 'ev.progress.weeklyGoal'.tr(args: ['${profile.daysPerWeek}'])),
          if (next != null) ...[
            const SizedBox(height: 8),
            EvMeta(Icons.emoji_events_outlined,
                'ev.progress.firstBadge'.tr(args: ['ev.badge.${next.m.name}'.tr(), 'ev.badge.${next.m.name}Sub'.tr()])),
          ],
          const SizedBox(height: 16),
          EvButton(
            progress.onJourney ? 'ev.progress.openNext'.tr() : 'ev.progress.pickProgram'.tr(),
            icon: Icons.arrow_forward_rounded,
            onPressed: () => progressEmptyAction(context),
          ),
          if (due != null) ...[
            const SizedBox(height: 8),
            EvButton(due == 0 ? 'ev.progress.baseline'.tr() : 'ev.check.begin'.tr(),
                kind: EvButtonKind.ghost, icon: Icons.straighten_rounded, onPressed: () => openCheckpoint(context, due)),
          ],
        ],
      ),
    );
  }
}

/// Boş durum eylemi: kişisel plan varsa sıradaki seansın önizlemesi, yoksa
/// hazır program seçimi (Body'nin eski kaydırma konumuna bırakmaz).
void progressEmptyAction(BuildContext context) {
  if (context.read<BodyProgress>().onJourney) {
    openJourneySession(context);
  } else {
    ProgramsScreen.open(context);
  }
}

class _StatCard extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.icon, this.color = EvenlyColors.move});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: EvCard(
        padding: const EdgeInsets.all(14),
        radius: EvenlySpace.radiusTile,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 10),
            FittedBox(fit: BoxFit.scaleDown, child: EvCountUp(value, style: EvenlyText.number)),
            Text(label, style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
