import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/domain/body_models.dart';
import '../../features/body/ui/body_common.dart';
import '../../features/body/ui/body_labels.dart';
import '../../features/body/ui/body_tab.dart' show ActivePlanCard, openBodyOnboarding;
import '../../features/body/ui/checkpoint_screen.dart';
import '../../features/body/ui/coach_message_widgets.dart';
import '../../features/body/ui/journey_widgets.dart';
import '../assets/evenly_assets.dart';
import '../../features/body/domain/checkpoint.dart' show testsFor;
import '../../features/body/domain/coach_messages.dart' show CoachMessages;
import '../mind/mind_tab.dart' show MindSuggestionCard;
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';
import 'quick_breaks.dart';
import 'today_state.dart';
import '../../features/body/application/session_resume.dart';
import '../../features/body/ui/session_player_screen.dart' show SessionPlayerScreen;
import 'package:breathe_flow/utils/locale_case.dart';

/// Bugün: tarih, profil, kısa haftalık özet ve TEK ana görev ([resolveToday]);
/// sonra kısa molalar ve saate uygun tek bir Mind önerisi.
class TodayTab extends StatefulWidget {
  const TodayTab({super.key});

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {

  String _greeting() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'ev.today.morning'.tr();
    if (h >= 12 && h < 18) return 'ev.today.afternoon'.tr();
    if (h >= 18 && h < 23) return 'ev.today.evening'.tr();
    return 'ev.today.night'.tr();
  }

  @override
  void initState() {
    super.initState();
    if (!CheckpointPostpone.instance.loaded) CheckpointPostpone.instance.load();
    if (!ResumeStore.instance.loaded) ResumeStore.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toString();
    final date = DateFormat('EEEE, d MMMM', locale).format(DateTime.now());
    final scope = EvenlyShellScope.maybeOf(context);
    return EvTabEntrance(
      tab: EvenlyTabs.today,
      child: EvBackground(
        child: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: Listenable.merge([CheckpointPostpone.instance, ResumeStore.instance]),
            builder: (context, _) => ContentGate(
            builder: (content) {
              final profile = context.watch<BodyProfile>();
              final progress = context.watch<BodyProgress>();
              final active = progress.activeProgramId == null ? null : content.program(progress.activeProgramId!);
              final rec = profile.onboardingDone && active == null
                  ? content.recommend(goals: profile.goals, experience: profile.experience, minutes: profile.minutes, equipment: profile.equipment)
                  : null;
              final due = profile.onboardingDone && progress.onJourney ? dueCheckpointWeek(context) : null;
              final now = DateTime.now();
              final resume = profile.onboardingDone ? ResumeStore.instance.runFor(content.exercises, now) : null;
              final restDay = profile.onboardingDone && !profile.weekdays.contains(now.weekday);
              final main = resolveToday(TodayInputs(
                onboardingDone: profile.onboardingDone,
                onJourney: progress.onJourney,
                dueCheckpoint: due,
                checkpointPostponed: CheckpointPostpone.instance.postponed(due),
                fullToday: fullToday(progress, now),
                partialToday: partialToday(progress, now) || resume != null,
                restDay: restDay,
                missedThisWeek: missedThisWeek(progress, profile.weekdays, now),
                hasActiveProgram: active != null,
                hasSuggestion: rec != null,
              ));
              final pick = QuickBreaks.pick(
                hour: now.hour,
                posture: profile.goals.contains(Goal.posture),
                trainedToday: progress.weekDays(now)[now.weekday - 1],
                restDay: restDay,
              );
              final quick = [for (final id in pick.ids) content.program(id)].whereType<Program>().toList();
              return ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: evStaggered([
                  EvTopBar(overline: date, title: _greeting(), onProfile: scope?.openProfile),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
                    child: WeekStrip(progress: progress, goal: profile.daysPerWeek),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (progress.onJourney && main != TodayMain.onboarding) _CoachLine(main: main),
                        _mainCard(context, main, due: due, active: active, rec: rec, quick: quick, resume: resume),
                        // Ek program yolculukla birlikteyse ikinci büyük kart değil, kısa satır.
                        if (progress.onJourney && active != null) ...[const SizedBox(height: 10), _ActiveProgramLine(program: active)],
                      ],
                    ),
                  ),
                  EvSectionHeader('ev.today.quick'.tr(), subtitle: pick.reasonKey.tr()),
                  SizedBox(
                    height: programCardHeight(context, compact: true),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                      itemCount: quick.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => _QuickTile(program: quick[i]),
                    ),
                  ),
                  EvSectionHeader('ev.today.mindFor'.tr()),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: EvenlySpace.page), child: MindSuggestionCard()),
                ]),
              );
            },
          ),
          ),
        ),
      ),
    );
  }

  Widget _mainCard(BuildContext context, TodayMain main,
      {int? due, Program? active, Program? rec, List<Program> quick = const [], ResumeRun? resume}) {
    switch (main) {
      case TodayMain.onboarding:
        return _HeroOnboarding(onTap: () => openBodyOnboarding(context));
      case TodayMain.baseline:
        return _CheckpointMain(week: 0);
      case TodayMain.checkpoint:
        return _CheckpointMain(week: due!);
      case TodayMain.completed:
        return _CompletedToday(nextJourney: context.read<BodyProgress>().onJourney, program: active);
      case TodayMain.partial when resume != null:
        return ResumeTodayCard(run: resume);
      case TodayMain.partial:
        return _StateCard(
          icon: Icons.replay_rounded,
          title: 'ev.today.partialTitle'.tr(),
          body: 'ev.today.partialBody'.tr(),
          action: 'ev.today.restartPreview'.tr(),
          onAction: () => _openNext(context, active),
        );
      case TodayMain.rest:
        return _StateCard(
          icon: Icons.self_improvement_rounded,
          title: 'ev.today.restTitle'.tr(),
          body: 'ev.today.restBody'.tr(),
          action: quick.isEmpty ? null : 'ev.today.restBreak'.tr(),
          onAction: quick.isEmpty ? null : () => openSession(context, quick.first, 0),
          secondary: 'ev.today.restNext'.tr(),
          onSecondary: () => _openNext(context, active),
        );
      case TodayMain.missed:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('ev.today.missedNote'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
          ),
          if (context.read<BodyProgress>().onJourney) const JourneyNextCard() else ActivePlanCard(program: active!),
        ]);
      case TodayMain.planned:
        return const JourneyNextCard();
      case TodayMain.program:
        return ActivePlanCard(program: active!);
      case TodayMain.suggested:
        return _Suggested(program: rec!);
      case TodayMain.none:
        return const SizedBox.shrink();
    }
  }

  static void _openNext(BuildContext context, Program? active) {
    if (context.read<BodyProgress>().onJourney) {
      openJourneySession(context);
    } else if (active != null) {
      openSession(context, active, context.read<BodyProgress>().completedFor(active.id));
    }
  }
}

/// Yarım kalan seansa devam kartı (Bugün ve Progress aynı kartı kullanır).
class ResumeTodayCard extends StatelessWidget {
  final ResumeRun run;
  const ResumeTodayCard({super.key, required this.run});

  /// "Baştan başla": devam kaydı silinir, AYNI seans ilk adımdan başlar.
  /// Yarım kayıt geçmişte yarım olarak kalır (gerçekten yapıldı).
  static Future<void> restart(BuildContext context, ResumePoint p) async {
    final nav = Navigator.of(context);
    await ResumeStore.instance.clear(key: p.key);
    if (!context.mounted) return;
    await SessionPlayerScreen.beforeStart(context);
    nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: p.session, lowEnergy: p.lowEnergy)));
  }

  @override
  Widget build(BuildContext context) {
    final p = run.point;
    return _StateCard(
      icon: Icons.replay_rounded,
      title: 'ev.today.partialTitle'.tr(),
      body: '${'ev.resume.where'.tr(args: [p.title.of(evLang(context)), '${p.itemIndex + 1}', '${p.total}'])} '
          '${(run.hasWarmup ? 'ev.resume.warmupNote' : 'ev.resume.directNote').tr()}',
      action: 'ev.resume.continue'.tr(args: ['${p.itemIndex + 1}', '${p.total}']),
      onAction: () => SessionPlayerScreen.openResume(context, run),
      secondary: 'ev.resume.restart'.tr(),
      onSecondary: () => restart(context, p),
    );
  }
}

/// Koç satırı: yalnız kartta olmayan, veriye dayalı bilgi varsa.
class _CoachLine extends StatelessWidget {
  final TodayMain main;
  const _CoachLine({required this.main});

  @override
  Widget build(BuildContext context) {
    context.watch<BodyProgress>();
    final msg = CoachMessages.today(coachStateOf(context));
    if (!coachMessageAddsInfo(msg.id, main)) return const SizedBox.shrink();
    return const Padding(padding: EdgeInsets.only(bottom: 12), child: CoachMessageCard());
  }
}

/// Başlangıç / kontrol testi ana görev: test birincil; "sonra" ve doğrudan
/// antrenman ikincil. Ertelenince test erişimi Progress ve yolculuk haritasında kalır.
class _CheckpointMain extends StatelessWidget {
  final int week;
  const _CheckpointMain({required this.week});

  @override
  Widget build(BuildContext context) {
    final plan = journeyPlan(context);
    final n = testsFor(plan.primary).length;
    return EvCard(
      color: EvenlyColors.surfaceBreath,
      borderColor: EvenlyColors.breath.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.18), shape: BoxShape.circle),
              child: const Icon(Icons.flag_rounded, color: EvenlyColors.breath),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(week == 0 ? 'ev.check.baselineTitle'.tr() : 'ev.check.dueTitle'.tr(), style: EvenlyText.heading),
                const SizedBox(height: 2),
                Text('ev.check.dueBody'.tr(args: ['$n']), style: EvenlyText.small),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          EvButton('ev.check.begin'.tr(), kind: EvButtonKind.breath, icon: Icons.flag_rounded, onPressed: () => openCheckpoint(context, week)),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: EvButton('ev.today.testLater'.tr(), kind: EvButtonKind.ghost, onPressed: () => CheckpointPostpone.instance.postpone(week)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: EvButton('ev.today.workoutFirst'.tr(), kind: EvButtonKind.ghost, onPressed: () => openJourneySession(context)),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Bugün tamamlandı: önce özet; sıradaki seans isteğe bağlı.
class _CompletedToday extends StatelessWidget {
  final bool nextJourney;
  final Program? program;
  const _CompletedToday({required this.nextJourney, this.program});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<BodyProgress>();
    final today = bodyToday(progress, DateTime.now()).toList();
    final secs = today.fold<int>(0, (s, r) => s + r.seconds);
    return _StateCard(
      icon: Icons.check_circle_rounded,
      title: 'ev.today.doneTitle'.tr(),
      body: 'ev.today.doneBody'.tr(args: ['${today.length}', minutesLabel((secs / 60).round().clamp(1, 999))]),
      secondary: nextJourney || program != null ? 'ev.today.restNext'.tr() : null,
      onSecondary: () => _TodayTabState._openNext(context, program),
    );
  }
}

/// Basit durum kartı: simge, başlık, açıklama, birincil ve ikincil eylem.
class _StateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;
  final String? secondary;
  final VoidCallback? onSecondary;
  const _StateCard({required this.icon, required this.title, required this.body, this.action, this.onAction, this.secondary, this.onSecondary});

  @override
  Widget build(BuildContext context) => EvCard(
        color: EvenlyColors.surfaceMove,
        borderColor: EvenlyColors.move.withValues(alpha: 0.25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(icon, color: EvenlyColors.move, size: 30),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: EvenlyText.heading)),
            ]),
            const SizedBox(height: 8),
            Text(body, style: EvenlyText.body),
            if (action != null) ...[
              const SizedBox(height: 14),
              EvButton(action!, icon: Icons.play_arrow_rounded, onPressed: onAction),
            ],
            if (secondary != null) ...[
              const SizedBox(height: 6),
              EvButton(secondary!, kind: EvButtonKind.ghost, onPressed: onSecondary),
            ],
          ],
        ),
      );
}

/// Yolculukla birlikte aktif ek program: kısa satır.
class _ActiveProgramLine extends StatelessWidget {
  final Program program;
  const _ActiveProgramLine({required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final done = context.watch<BodyProgress>().completedFor(program.id);
    return EvCard(
      radius: EvenlySpace.radiusTile,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => openProgram(context, program),
      child: Row(children: [
        const Icon(Icons.fitness_center_rounded, color: EvenlyColors.move, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text('ev.today.extraProgram'.tr(args: [program.name.of(lang), '$done', '${program.totalSessions}']),
              style: EvenlyText.small.copyWith(color: EvenlyColors.textBody), maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        const Icon(Icons.chevron_right_rounded, color: EvenlyColors.textMuted),
      ]),
    );
  }
}

/// Haftanın günleri, seans yapılan günler işaretli.
class WeekStrip extends StatelessWidget {
  final BodyProgress progress;
  final int goal;
  const WeekStrip({super.key, required this.progress, required this.goal});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final start = BodyProgress.weekStart(now);
    final days = progress.weekDays(now);
    final count = progress.inWeek(now).length;
    final locale = context.locale.toString();
    return EvCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        DateFormat('E', locale).format(start.add(Duration(days: i))).characters.take(2).toString(),
                        style: EvenlyText.small.copyWith(color: i == now.weekday - 1 ? EvenlyColors.text : EvenlyColors.textFaint),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: days[i] ? EvenlyColors.move : Colors.transparent,
                          border: Border.all(color: i == now.weekday - 1 ? EvenlyColors.move : EvenlyColors.line, width: i == now.weekday - 1 ? 2 : 1),
                        ),
                        child: days[i] ? const Icon(Icons.check_rounded, size: 16, color: EvenlyColors.onMove) : null,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text('ev.today.weekGoal'.tr(args: ['$count', '$goal']), style: EvenlyText.caption)),
              if (count >= goal && goal > 0) EvTag('ev.today.goalMet'.tr()),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroOnboarding extends StatelessWidget {
  final VoidCallback onTap;
  const _HeroOnboarding({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return EvOverlayCard(
      slot: EvenlyAssets.todayHero,
      topSpace: 190,
      scrimColor: const Color(0xFF16201B),
      borderColor: EvenlyColors.move.withValues(alpha: 0.3),
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.brand.tagline'.tr().upperIn(context), style: EvenlyText.overline),
          const SizedBox(height: 10),
          Text('ev.onb.meetTitle'.tr(), style: EvenlyText.title),
          const SizedBox(height: 8),
          Text('ev.today.meetBody'.tr(), style: EvenlyText.body),
          const SizedBox(height: 18),
          EvButton('ev.onb.start'.tr(), icon: Icons.arrow_forward_rounded, onPressed: onTap),
        ],
      ),
    );
  }
}

class _Suggested extends StatelessWidget {
  final Program program;
  const _Suggested({required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final s = buildFor(context, program, 0);
    final meta = [
      minutesLabel(s.totalMinutes),
      if (program.isPlan) 'ev.unit.weeks'.tr(args: ['${program.weeks}']),
      levelLabel(program.level),
    ].join(' · ');
    return EvOverlayCard(
      slot: EvenlyAssets.program(program.id),
      topSpace: 150,
      onTap: () => openProgram(context, program),
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.today.suggested'.tr().upperIn(context), style: EvenlyText.overline),
          const SizedBox(height: 6),
          Text(program.name.of(lang), style: EvenlyText.title),
          const SizedBox(height: 4),
          Text(meta, style: EvenlyText.caption.copyWith(color: EvenlyColors.textBody)),
          CoachAvailableTag(exercises: s.items.map((i) => i.exercise)),
          const SizedBox(height: 16),
          EvButton('ev.plan.viewProgram'.tr(), icon: Icons.arrow_forward_rounded, onPressed: () => openProgram(context, program)),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final Program program;
  const _QuickTile({required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final minutes = buildFor(context, program, 0).totalMinutes;
    final g = program.goals.isEmpty ? Goal.posture : program.goals.first;
    final name = program.name.of(lang);
    return SizedBox(
      width: 168,
      child: EvOverlayCard(
        slot: EvenlyAssets.program(program.id),
        fallbackIcon: g.icon,
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        onTap: () => openSession(context, program, 0),
        semanticsLabel: '$name. ${minutesLabel(minutes)}',
        badge: Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(color: EvenlyColors.move, shape: BoxShape.circle),
          child: const Icon(Icons.play_arrow_rounded, size: 16, color: EvenlyColors.onMove),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: EvenlyText.subheading.copyWith(height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(minutesLabel(minutes), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
          ],
        ),
      ),
    );
  }
}
