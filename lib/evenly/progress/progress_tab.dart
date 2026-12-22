import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/application/session_resume.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/body_models.dart' show Goal;
import '../../features/body/ui/body_cards.dart' show BodyActiveProgram;
import '../../features/body/ui/body_common.dart' show EnergyNote, KcalLockedNote, openJourneySession;
import '../../features/body/ui/checkpoint_screen.dart' show dueCheckpointWeek, openCheckpoint;
import '../../features/body/ui/gains_widgets.dart';
import '../../features/body/ui/programs_screen.dart';
import '../access/evenly_access.dart';
import '../glass/evenly_glass.dart';
import '../shell/evenly_shell.dart';
import '../today/today_cards.dart' show TodayWeek;
import '../widgets/evenly_widgets.dart';
import '../widgets/glass_header.dart';
import 'history_screen.dart';
import 'progress_growth.dart';
import 'progress_meadow.dart';

/// İlerleme: kullanıcının haftalarından büyüyen bir çayır, bu haftanın hedefi,
/// başlangıçtan bugüne kontrol testleri ve kazanılan rozetler. Yeni kullanıcı
/// boş panolar yerine henüz ekilmemiş çayırı ve ilk adımı görür. Takvim,
/// filtreler ve tüm geçmiş [HistoryScreen]'de (UX V2 §7 · D6).
/// (docs/design/EVENLY_GLASS.md)
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  /// Ana sayfadaki son seans sayısı (detay sayfasında sınır yok).
  static const recentCount = 3;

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
    final due = progress.onJourney ? dueCheckpointWeek(context) : null;
    final streak = progress.weeksStreak(profile.daysPerWeek, now);
    final breathsThisWeek = progress.mindInWeek(now).length;
    Widget page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
    final meadow = ProgressMeadow(weeks: MeadowWeek.of(progress, now), goal: profile.daysPerWeek);
    return EvTabEntrance(
      tab: EvenlyTabs.progress,
      child: GlassAtmosphere(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.only(bottom: 32 + glassBottomInset(context)),
            children: evStaggered([
              GlassHeader(overline: 'ev.nav.progress'.tr(), title: 'ev.progress.title'.tr(), onProfile: scope?.openProfile),
              if (!hasBody) ...[
                const SizedBox(height: 8),
                meadow,
                page(MeadowLegend(goal: profile.daysPerWeek, light: false), top: 10),
                page(ProgressFirstStep(due: due), top: GlassSpace.section - 6),
                if (hasMind) ...[GlassSection('ev.progress.breathTitle'.tr()), page(ProgressTotals(progress: progress))],
              ] else ...[
                page(_Headline(streak: streak, sessions: progress.bodySessions), top: 18),
                meadow,
                page(MeadowLegend(goal: profile.daysPerWeek), top: 10),
                page(TodayWeek(progress: progress, planned: profile.weekdays, goal: profile.daysPerWeek), top: 18),
                // Nefes ayrı yazılır: haftalık antrenman hedefine sayılmaz.
                if (breathsThisWeek > 0) page(Text('ev.progress.weekBreaths'.tr(args: ['$breathsThisWeek']), style: GlassType.soft), top: 10),
                // Yarım kalan seans: Bugün'deki aynı devam kartı.
                ListenableBuilder(
                  listenable: ResumeStore.instance,
                  builder: (context, _) {
                    if (!ResumeStore.instance.loaded) ResumeStore.instance.load();
                    final run = ResumeStore.instance.runFor(content.exercises, now);
                    return run == null ? const SizedBox.shrink() : page(ResumeTodayCard(run: run), top: GlassSpace.block);
                  },
                ),
                page(ProgressTotals(progress: progress), top: GlassSpace.section - 8),
                GlassSection('ev.progress.tests'.tr(), subtitle: ProgressTests.summary(progress.checkpoints)),
                page(ProgressTests(results: progress.checkpoints, due: due)),
                ..._badges(context),
                if (progress.onJourney) ...[GlassSection('ev.journey.title'.tr()), page(const ProgressJourney())],
                if (active != null) ...[GlassSection('ev.plan.active'.tr()), page(BodyActiveProgram(program: active))],
                if (weightRelevant(profile)) ...[GlassSection('ev.progress.weight'.tr()), page(const ProgressWeight())],
                if (hasKcal) page(_Energy(kcal: premium ? progress.kcalInWeek(now) : null), top: GlassSpace.section),
              ],
              if (progress.history.isNotEmpty) ...[
                GlassSection(
                  'ev.progress.recent'.tr(),
                  action: 'ev.progress.allHistory'.tr(),
                  onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const HistoryScreen())),
                ),
                page(
                  GlassGroup(
                    dividerInset: 68,
                    children: [
                      for (final r in progress.history.take(recentCount))
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: HistoryRow(record: r, locale: locale, showKcal: premium || progress.kcalFreeFor(r)),
                        ),
                    ],
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  static List<Widget> _badges(BuildContext context) {
    final all = milestonesOf(context);
    final done = all.where((m) => m.done).length;
    return [
      GlassSection(
        'ev.badge.title'.tr(),
        action: 'ev.badge.seeAll'.tr(args: ['$done', '${all.length}']),
        onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const BadgesScreen())),
      ),
      Padding(padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page), child: ProgressBadges(all: all)),
    ];
  }
}

/// Sayfanın ilk cümlesi: hedefin üst üste tutturulduğu haftalar; henüz yoksa
/// yapılan antrenmanlar. Sıfır asla başlık olmaz.
class _Headline extends StatelessWidget {
  final int streak;
  final int sessions;
  const _Headline({required this.streak, required this.sessions});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 10,
      children: [
        EvCountUp(streak > 0 ? streak : sessions, style: EvenlyText.display.copyWith(fontSize: 54, height: 1, color: GlassColors.mintText)),
        Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Text((streak > 0 ? 'ev.progress.streak' : 'ev.progress.sessions').tr(), style: GlassType.cardTitle),
        ),
      ],
    ),
  );
}

/// Yeni kullanıcı: çayırın altında kısa açıklama, ilk ulaşılabilir rozet ve
/// sıradaki seansa giden doğru bağlantı.
class ProgressFirstStep extends StatelessWidget {
  final int? due;
  const ProgressFirstStep({super.key, required this.due});

  @override
  Widget build(BuildContext context) {
    final journey = context.watch<BodyProgress>().onJourney;
    final (_, next) = badgeHighlights(milestonesOf(context));
    final week = due;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('ev.progress.startTitle'.tr(), style: GlassType.hero),
        const SizedBox(height: 8),
        Text('ev.progress.startBody'.tr(), style: GlassType.body),
        if (next != null) ...[
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.emoji_events_outlined, size: 20, color: GlassColors.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ev.progress.firstBadge'.tr(args: ['ev.badge.${next.m.name}'.tr(), 'ev.badge.${next.m.name}Sub'.tr()]),
                  style: GlassType.soft,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        GlassButton(
          (journey ? 'ev.progress.openNext' : 'ev.progress.pickProgram').tr(),
          icon: Icons.arrow_forward_rounded,
          // Kişisel plan varsa sıradaki seansın önizlemesi, yoksa hazır program seçimi.
          onPressed: () => journey ? openJourneySession(context) : ProgramsScreen.open(context),
        ),
        if (week != null) ...[
          const SizedBox(height: 10),
          GlassButton(
            (week == 0 ? 'ev.progress.baseline' : 'ev.check.begin').tr(),
            icon: Icons.straighten_rounded,
            kind: GlassButtonKind.quiet,
            onPressed: () => openCheckpoint(context, week),
          ),
        ],
      ],
    );
  }
}

/// Haftalık enerji. Analiz premium; değer ücretsiz kullanıcıya üretilmez
/// ([kcal] null).
class _Energy extends StatelessWidget {
  final int? kcal;
  const _Energy({required this.kcal});

  @override
  Widget build(BuildContext context) => GlassPanel(
    padding: const EdgeInsets.fromLTRB(GlassSpace.inset, 14, GlassSpace.inset, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kcal == null ? 'ev.energy.weekTitle'.tr() : 'ev.energy.week'.tr(args: ['$kcal']), style: GlassType.strong(15)),
        if (kcal == null) const KcalLockedNote() else const EnergyNote(kcal: 0, showValue: false),
      ],
    ),
  );
}
