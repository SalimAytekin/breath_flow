import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/domain/body_models.dart';
import '../../features/body/ui/body_common.dart';
import '../../features/body/ui/body_labels.dart';
import '../../features/body/ui/body_tab.dart' show openBodyOnboarding;
import '../../features/body/ui/checkpoint_screen.dart';
import '../../features/body/ui/coach_message_widgets.dart';
import '../../features/body/ui/journey_widgets.dart';
import '../glass/evenly_glass.dart';
import '../../features/body/domain/checkpoint.dart' show testsFor;
import '../../features/body/domain/coach_messages.dart' show CoachMessages;
import '../mind/mind_tab.dart' show MindSuggestionCard;
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/glass_header.dart';
import 'quick_breaks.dart';
import 'today_cards.dart';
import 'today_state.dart';
import '../../features/body/application/session_resume.dart';
import '../../features/body/ui/session_player_screen.dart' show SessionPlayerScreen;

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
      child: GlassAtmosphere(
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
              Widget page(Widget child, {double top = 0}) =>
                  Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
              final onboarding = main == TodayMain.onboarding;
              return ListView(
                // Yüzen menünün altında kalan son öğe olmasın.
                padding: EdgeInsets.only(bottom: 24 + glassBottomInset(context)),
                children: evStaggered([
                  GlassHeader(overline: date, title: _greeting(), onProfile: scope?.openProfile),
                  // Plan yokken boş bir hafta yerine marka cümlesi.
                  if (onboarding)
                    page(Text('ev.brand.tagline'.tr(), style: GlassType.body), top: 8)
                  else
                    page(TodayWeek(progress: progress, planned: profile.weekdays, goal: profile.daysPerWeek), top: 16),
                  page(_mainCard(context, main, due: due, active: active, rec: rec, quick: quick, resume: resume), top: onboarding ? 18 : GlassSpace.block),
                  if (progress.onJourney && !onboarding) page(_CoachLine(main: main)),
                  // Ek program yolculukla birlikteyse ikinci büyük kart değil, kısa satır.
                  if (progress.onJourney && active != null) page(TodayExtraProgram(program: active), top: GlassSpace.block),
                  GlassSection('ev.today.quick'.tr(), subtitle: pick.reasonKey.tr()),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, q) in quick.indexed) ...[if (i > 0) const SizedBox(width: 12), TodayQuickTile(program: q)],
                      ],
                    ),
                  ),
                  GlassSection('ev.today.mindFor'.tr(), subtitle: 'ev.mind.suggestNow'.tr()),
                  page(const MindSuggestionCard(glass: true)),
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
        return TodayMeetCard(onTap: () => openBodyOnboarding(context));
      case TodayMain.baseline:
        return _CheckpointMain(week: 0);
      case TodayMain.checkpoint:
        return _CheckpointMain(week: due!);
      case TodayMain.completed:
        return _CompletedToday(nextJourney: context.read<BodyProgress>().onJourney, program: active);
      case TodayMain.partial when resume != null:
        return ResumeTodayCard(run: resume, glass: true);
      case TodayMain.partial:
        return TodayStateCard(
          icon: Icons.replay_rounded,
          title: 'ev.today.partialTitle'.tr(),
          body: 'ev.today.partialBody'.tr(),
          primary: GlassButton('ev.today.restartPreview'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => _openNext(context, active)),
        );
      case TodayMain.rest:
        return TodayStateCard(
          icon: Icons.self_improvement_rounded,
          title: 'ev.today.restTitle'.tr(),
          body: 'ev.today.restBody'.tr(),
          primary: quick.isEmpty
              ? null
              : GlassButton('ev.today.restBreak'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => openSession(context, quick.first, 0)),
          secondary: [GlassButton('ev.today.restNext'.tr(), kind: GlassButtonKind.quiet, onPressed: () => _openNext(context, active))],
        );
      case TodayMain.missed:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('ev.today.missedNote'.tr(), style: GlassType.soft),
          ),
          if (context.read<BodyProgress>().onJourney) const JourneyNextCard() else TodayProgramCard(program: active!),
        ]);
      case TodayMain.planned:
        return const JourneyNextCard();
      case TodayMain.program:
        return TodayProgramCard(program: active!);
      case TodayMain.suggested:
        return TodaySuggestedCard(program: rec!);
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
  /// Cam görünüm (Bugün). Progress kendi ekranı yenilenene kadar eski kartı kullanır.
  final bool glass;
  const ResumeTodayCard({super.key, required this.run, this.glass = false});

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
    final title = 'ev.today.partialTitle'.tr();
    final body = '${'ev.resume.where'.tr(args: [p.title.of(evLang(context)), '${p.itemIndex + 1}', '${p.total}'])} '
        '${(run.hasWarmup ? 'ev.resume.warmupNote' : 'ev.resume.directNote').tr()}';
    final go = 'ev.resume.continue'.tr(args: ['${p.itemIndex + 1}', '${p.total}']);
    final again = 'ev.resume.restart'.tr();
    if (glass) {
      return TodayStateCard(
        icon: Icons.replay_rounded,
        title: title,
        body: body,
        primary: GlassButton(go, icon: Icons.play_arrow_rounded, onPressed: () => SessionPlayerScreen.openResume(context, run)),
        secondary: [GlassButton(again, kind: GlassButtonKind.quiet, onPressed: () => restart(context, p))],
      );
    }
    return _StateCard(
      icon: Icons.replay_rounded,
      title: title,
      body: body,
      action: go,
      onAction: () => SessionPlayerScreen.openResume(context, run),
      secondary: again,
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
    return const Padding(padding: EdgeInsets.only(top: GlassSpace.block), child: CoachMessageCard());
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
    return TodayStateCard(
      icon: Icons.flag_rounded,
      amber: true,
      title: week == 0 ? 'ev.check.baselineTitle'.tr() : 'ev.check.dueTitle'.tr(),
      body: 'ev.check.dueBody'.tr(args: ['$n']),
      primary: GlassButton('ev.check.begin'.tr(), kind: GlassButtonKind.amber, icon: Icons.flag_rounded, onPressed: () => openCheckpoint(context, week)),
      secondary: [
        GlassButton('ev.today.testLater'.tr(), kind: GlassButtonKind.quiet, onPressed: () => CheckpointPostpone.instance.postpone(week)),
        GlassButton('ev.today.workoutFirst'.tr(), kind: GlassButtonKind.quiet, onPressed: () => openJourneySession(context)),
      ],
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
    return TodayStateCard(
      icon: Icons.check_rounded,
      done: true,
      title: 'ev.today.doneTitle'.tr(),
      body: 'ev.today.doneBody'.tr(args: ['${today.length}', minutesLabel((secs / 60).round().clamp(1, 999))]),
      secondary: [
        if (nextJourney || program != null)
          GlassButton('ev.today.restNext'.tr(), kind: GlassButtonKind.quiet, onPressed: () => _TodayTabState._openNext(context, program)),
      ],
    );
  }
}

/// Progress'teki devam kartı: simge, başlık, açıklama, birincil ve ikincil eylem.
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

/// Haftanın günleri, seans yapılan günler işaretli (Progress). Bugün [TodayWeek] kullanır.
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
