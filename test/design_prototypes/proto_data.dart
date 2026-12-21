import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/premium/evenly_paywall.dart';
import 'package:breathe_flow/evenly/today/quick_breaks.dart';
import 'package:breathe_flow/evenly/today/today_state.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/coach_messages.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/journey.dart';
import 'package:breathe_flow/features/body/domain/session_options.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/body_tab.dart' show bodyCategories;
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/coach_message_widgets.dart';
import 'package:breathe_flow/features/body/ui/custom_session_widgets.dart';
import 'package:breathe_flow/features/body/ui/journey_widgets.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/coach/application/coach_support.dart';
import 'package:breathe_flow/evenly/mind/mind_need_card.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Prototiplerin ortak verisi. Üç alternatif ve mevcut ekran AYNI kaynaktan
/// okur: aynı ana görev ([resolveToday]), aynı kısa molalar, aynı Mind önerisi,
/// aynı program/ücretsiz/Premium kuralları. Eylemler uygulamanın gerçek
/// fonksiyonlarına bağlıdır (prototip yalnız görünümü değiştirir).

class QuickItem {
  final Program program;
  final String name;
  final int minutes;
  final AssetSlot slot;
  const QuickItem(this.program, this.name, this.minutes, this.slot);
}

class JourneyNext {
  final int week; // 1 tabanlı
  final int totalWeeks;
  final int day; // 0 tabanlı
  final int daysPerWeek;
  final int index; // toplam sıra (0 tabanlı)
  final String phase;
  final Color phaseColor;
  final bool recovery;
  final String title;
  final int minutes;
  final String counts;
  final int coachMoves;
  final AssetSlot slot;

  /// Haftaların faz adları (yolculuk şeridi için).
  final List<JourneyPhase> phases;
  const JourneyNext({
    required this.week,
    required this.totalWeeks,
    required this.day,
    required this.daysPerWeek,
    required this.index,
    required this.phase,
    required this.phaseColor,
    required this.recovery,
    required this.title,
    required this.minutes,
    required this.counts,
    required this.coachMoves,
    required this.slot,
    required this.phases,
  });
  double get fraction => index / (totalWeeks * daysPerWeek);
}

/// Kontrol testi: ilk ve son ölçüm (Evenly'ye özgü veri).
class Measure {
  final String label;
  final int from;
  final int to;
  final String toLabel;
  const Measure(this.label, this.from, this.to, this.toLabel);
}

class MindPick {
  final String title;
  final String detail;
  final IconData icon;
  final Color tint;
  final MindMood need;
  const MindPick(this.title, this.detail, this.icon, this.tint, this.need);
}

class TodayModel {
  final String date;
  final String greeting;
  final bool premium;
  final bool onboarded;
  final int weekCount;
  final int weekGoal;
  final List<bool> weekDays;
  final List<String> dayLetters;
  final int todayIndex;
  final TodayMain main;
  final JourneyNext? journey;
  final String? coachText;
  final List<Measure> measures;
  final List<QuickItem> quick;
  final String quickReason;
  final MindPick mind;
  const TodayModel({
    required this.date,
    required this.greeting,
    required this.premium,
    required this.onboarded,
    required this.weekCount,
    required this.weekGoal,
    required this.weekDays,
    required this.dayLetters,
    required this.todayIndex,
    required this.main,
    required this.journey,
    required this.coachText,
    required this.measures,
    required this.quick,
    required this.quickReason,
    required this.mind,
  });
}

String _greeting(int h) {
  if (h >= 5 && h < 12) return 'ev.today.morning'.tr();
  if (h >= 12 && h < 18) return 'ev.today.afternoon'.tr();
  if (h >= 18 && h < 23) return 'ev.today.evening'.tr();
  return 'ev.today.night'.tr();
}

TodayModel todayModel(BuildContext context) {
  final content = context.watch<BodyContent>();
  final profile = context.watch<BodyProfile>();
  final progress = context.watch<BodyProgress>();
  final premium = context.watch<EvenlyAccess>().isPremium;
  final lang = evLang(context);
  final now = DateTime.now();
  final locale = context.locale.toString();
  final active = progress.activeProgramId == null ? null : content.program(progress.activeProgramId!);
  final rec = profile.onboardingDone && active == null
      ? content.recommend(goals: profile.goals, experience: profile.experience, minutes: profile.minutes, equipment: profile.equipment)
      : null;
  final due = profile.onboardingDone && progress.onJourney ? dueCheckpointWeek(context) : null;
  final restDay = profile.onboardingDone && !profile.weekdays.contains(now.weekday);
  final main = resolveToday(TodayInputs(
    onboardingDone: profile.onboardingDone,
    onJourney: progress.onJourney,
    dueCheckpoint: due,
    checkpointPostponed: false,
    fullToday: fullToday(progress, now),
    partialToday: partialToday(progress, now),
    restDay: restDay,
    missedThisWeek: missedThisWeek(progress, profile.weekdays, now),
    hasActiveProgram: active != null,
    hasSuggestion: rec != null,
  ));
  JourneyNext? journey;
  String? coach;
  final measures = <Measure>[];
  if (progress.onJourney && profile.onboardingDone) {
    final plan = journeyPlan(context);
    final pos = journeyPosition(context, plan);
    final s = buildJourneySession(context);
    final phase = plan.phaseAt(pos.week).phase;
    journey = JourneyNext(
      week: pos.week + 1,
      totalWeeks: plan.totalWeeks,
      day: pos.day,
      daysPerWeek: plan.week.length,
      index: pos.index,
      phase: phaseLabel(phase),
      phaseColor: phaseColor(phase),
      recovery: plan.isRecoveryWeek(pos.week),
      title: plan.dayTitle(pos.day).of(lang),
      minutes: s.totalMinutes,
      counts: sessionCountsLabel(sessionCounts(s)),
      coachMoves: coachMovesIn(s.items.map((i) => i.exercise)),
      slot: dayFocusImage(plan.week[pos.day]),
      phases: [for (var w = 0; w < plan.totalWeeks; w++) plan.phaseAt(w).phase],
    );
    final msg = CoachMessages.today(coachStateOf(context));
    if (coachMessageAddsInfo(msg.id, main)) coach = coachMessageText(context, msg);
    final cps = [...progress.checkpoints]..sort((a, b) => a.at.compareTo(b.at));
    if (cps.length >= 2) {
      final first = cps.first, last = cps.last;
      for (final t in last.values.keys) {
        final a = first.values[t], b = last.values[t];
        if (a == null || b == null) continue;
        measures.add(Measure(checkName(t, variant: last.pushUpVariant), a, b, checkValueLabel(t, b)));
      }
    }
  }
  final pick = QuickBreaks.pick(
    hour: now.hour,
    posture: profile.goals.contains(Goal.posture),
    trainedToday: progress.weekDays(now)[now.weekday - 1],
    restDay: restDay,
  );
  final quick = [
    for (final id in pick.ids)
      if (content.program(id) case final p?) QuickItem(p, p.name.of(lang), buildFor(context, p, 0).totalMinutes, EvenlyAssets.program(p.id)),
  ];
  final need = MindCatalog.suggestionFor(now.hour, premium: premium);
  final e = need.exercise;
  final start = BodyProgress.weekStart(now);
  return TodayModel(
    date: DateFormat('EEEE, d MMMM', locale).format(now),
    greeting: _greeting(now.hour),
    premium: premium,
    onboarded: profile.onboardingDone,
    weekCount: progress.inWeek(now).length,
    weekGoal: profile.daysPerWeek,
    weekDays: progress.weekDays(now),
    dayLetters: [for (var i = 0; i < 7; i++) DateFormat('E', locale).format(start.add(Duration(days: i))).characters.take(2).toString()],
    todayIndex: now.weekday - 1,
    main: main,
    journey: journey,
    coachText: coach,
    measures: measures,
    quick: quick,
    quickReason: pick.reasonKey.tr(),
    mind: MindPick(
      need.labelKey.tr(),
      '${e == null ? '' : MindCatalog.shortName(e)} · ${'ev.mind.minutes'.tr(args: ['${MindCatalog.moodMinutes}'])}',
      need.icon,
      need.tint,
      need,
    ),
  );
}

// ── Body ──

class ProgramItem {
  final Program program;
  final String name;
  final String meta;
  final int minutes;
  final double progress; // 0..1, plan başladıysa
  /// "Ücretsiz" / "Premium" (kilit) / null: mevcut ProgramCard kuralının aynısı.
  final String? tag;
  final bool locked;
  final AssetSlot slot;
  const ProgramItem(this.program, this.name, this.meta, this.minutes, this.progress, this.tag, this.locked, this.slot);
}

class CategoryItem {
  final ExerciseCategory category;
  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final AssetSlot art;

  /// Kategorinin ilk hareketinin stüdyo fotoğrafı (tek görsel dil önerisi).
  final Exercise? sample;
  const CategoryItem(this.category, this.label, this.count, this.icon, this.color, this.art, this.sample);
}

class BodyModel {
  final bool premium;
  final bool onboarded;
  final bool onJourney;
  final Program? active;
  final List<Goal> goalOrder;
  final Goal? goal;
  final List<ProgramItem> programs;
  final List<CustomSession> sessions;
  final String? freeNote;
  final List<Exercise> favorites;
  final List<CategoryItem> categories;
  final int exerciseCount;
  const BodyModel({
    required this.premium,
    required this.onboarded,
    required this.onJourney,
    required this.active,
    required this.goalOrder,
    required this.goal,
    required this.programs,
    required this.sessions,
    required this.freeNote,
    required this.favorites,
    required this.categories,
    required this.exerciseCount,
  });
}

ProgramItem programItem(BuildContext context, Program program) {
  final lang = evLang(context);
  final progress = context.watch<BodyProgress>();
  final premium = context.watch<EvenlyAccess>().isPremium;
  final done = progress.completedFor(program.id);
  final minutes = buildFor(context, program, done.clamp(0, program.totalSessions - 1)).totalMinutes;
  final meta = [
    minutesLabel(minutes),
    if (program.isPlan) 'ev.unit.weeks'.tr(args: ['${program.weeks}']),
    levelLabel(program.level),
  ].join(' · ');
  final tried = done > 0;
  final locked = program.premium && !premium && tried;
  final tag = program.premium && !premium ? (tried ? 'ev.tag.premium'.tr() : null) : (!program.premium ? 'ev.tag.free'.tr() : null);
  return ProgramItem(program, program.name.of(lang), meta, minutes, program.isPlan && done > 0 ? done / program.totalSessions : 0, tag, locked,
      EvenlyAssets.program(program.id));
}

BodyModel bodyModel(BuildContext context) {
  final content = context.watch<BodyContent>();
  final profile = context.watch<BodyProfile>();
  final progress = context.watch<BodyProgress>();
  final premium = context.watch<EvenlyAccess>().isPremium;
  final goal = profile.goals.isNotEmpty ? profile.goals.first : null;
  final plans = (goal == null ? content.plans : content.programsFor(goal).where((p) => p.isPlan).toList())
    ..sort((a, b) {
      final ga = content.gearOk(a, profile.equipment) ? 0 : 1;
      final gb = content.gearOk(b, profile.equipment) ? 0 : 1;
      return ga != gb ? ga.compareTo(gb) : a.level.compareTo(b.level);
    });
  final active = progress.activeProgramId == null ? null : content.program(progress.activeProgramId!);
  return BodyModel(
    premium: premium,
    onboarded: profile.onboardingDone,
    onJourney: progress.onJourney,
    active: active,
    goalOrder: [...profile.goals, ...Goal.values.where((g) => !profile.goals.contains(g))],
    goal: goal,
    programs: [for (final p in plans) programItem(context, p)],
    sessions: progress.customSessions,
    freeNote: premium ? null : (FreeTier.customSessions == 1 ? 'ev.custom.freeNote1'.tr() : 'ev.custom.freeNote'.tr(args: ['${FreeTier.customSessions}'])),
    favorites: [for (final id in progress.favorites.reversed) content.exercise(id)].whereType<Exercise>().toList(),
    categories: [
      for (final c in bodyCategories)
        CategoryItem(c, c.label, content.byCategory(c).length, c.icon, c.color, EvenlyAssets.category(c.name),
            content.byCategory(c).where((e) => EvenlyAssets.has(EvenlyAssets.exercise(e.id))).firstOrNull),
    ],
    exerciseCount: content.exerciseList.where((e) => !e.isBreathing).length,
  );
}

/// Özel seansın kısa bilgisi ve ilk hareketi (mevcut kartla aynı metin).
(String, Exercise?) customSummary(BuildContext context, CustomSession s) {
  final built = s.build(context.read<BodyContent>().exercise);
  return (
    'ev.custom.summary'.tr(args: ['${built.items.length}', minutesLabel(built.totalMinutes)]),
    built.items.isEmpty ? null : built.items.first.exercise,
  );
}

// ── Gerçek eylemler (prototip yalnız görünümü değiştirir) ──
abstract final class ProtoActions {
  static void premium(BuildContext c) => EvenlyPaywall.open(c, source: 'topbar');
  static void onboarding(BuildContext c) => Navigator.of(c).push(EvPageRoute(builder: (_) => const BodyOnboardingScreen()));
  static void journey(BuildContext c) => openJourneySession(c);
  static void journeyMap(BuildContext c) => Navigator.of(c).push(EvPageRoute(builder: (_) => const JourneyMapScreen()));
  static void quick(BuildContext c, Program p) => openSession(c, p, 0);
  static void program(BuildContext c, Program p) => openProgram(c, p);
  static void mind(BuildContext c, MindMood m) => openMindNeed(c, m);
  static void search(BuildContext c) => Navigator.of(c).push(EvPageRoute(builder: (_) => const LibraryScreen(autofocusSearch: true)));
  static void library(BuildContext c, [ExerciseCategory? cat]) => Navigator.of(c).push(EvPageRoute(builder: (_) => LibraryScreen(category: cat)));
  static void createSession(BuildContext c) => openCustomSessionEditor(c);
  static void session(BuildContext c, CustomSession s) => openCustomSessionEditor(c, session: s);
  static void exercise(BuildContext c, Exercise e) => openExercise(c, e);
}
