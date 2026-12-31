import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/word_text.dart';
import '../../coach/application/coach_support.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import '../domain/journey.dart';
import '../domain/journey_v2/engine.dart' show JourneyHistory, JourneyUser;
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/screening.dart';
import '../domain/plan_reasons.dart';
import 'focus/focus_step.dart' show focusLabel;
import '../domain/session_builder.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'exercise_media.dart';
import 'gains_widgets.dart';
import 'journey_widgets.dart';

/// "Planın hazır" ekranının verisi: hepsi plan motorundan gelir. İlk seans,
/// "Başla"ya basınca açılacak seansın aynısıdır (test: plan_ready_test.dart).
class PlanReadyData {
  final JourneyUser user;
  final JourneyPlan plan;
  final BuiltSession first;
  final ScreeningResult screening;
  final List<int> weekdays;
  final List<PlanReason> reasons;

  /// Seansın yolculuktaki sırası: yeni planda 0, düzenlenen planda kaldığı yer.
  final int index;

  /// Düzenlemede ana hedef değişti: yolculuk 1. haftadan başlayacak.
  final bool restarts;
  const PlanReadyData({
    required this.user,
    required this.plan,
    required this.first,
    required this.screening,
    required this.weekdays,
    required this.reasons,
    this.index = 0,
    this.restarts = false,
  });

  int get day => index % plan.week.length;
  int get week => index ~/ plan.week.length;

  bool get blocked => screening.blocksSessions;

  /// Seansın bütün hareketleri bir kez: önce ana bölüm, sonra ısınma ve soğuma.
  /// Sayı, görseller ve kamera sayısı aynı listeye bakar.
  List<Exercise> get moves {
    final seen = <String>{};
    return [
      for (final main in const [true, false])
        for (final i in first.items)
          if ((i.block == BlockKind.main) == main && seen.add(i.exercise.id)) i.exercise,
    ];
  }

  int get cameraMoves => coachMovesIn(moves);

  /// Yolculuk içindeki ilk ölçüm (kontrol haftası).
  int get firstCheckWeek {
    for (var w = 1; w <= plan.totalWeeks; w++) {
      if (plan.isCheckpointWeek(w)) return w;
    }
    return plan.totalWeeks;
  }

  static PlanReadyData of(
    BuildContext context, {
    required JourneyUser user,
    required ScreeningResult screening,
    required List<int> weekdays,
    int index = 0,
    bool restarts = false,
  }) {
    final engine = journeyEngineV2(context);
    final now = DateTime.now();
    final progress = context.read<BodyProgress>();
    // Yeni yolculuk: geçmiş yok; yalnız hareket tercihleri (hariç tutulanlar) taşınır.
    final history = index > 0
        ? progress.journeyHistory(shift: index - progress.journeyIndex).copyWith(screening: screening.name)
        : JourneyHistory(prefs: progress.exercisePrefs, startedAt: now, screening: screening.name, v1IntensityStep: 0);
    BuiltSession build(JourneyUser u) => engine.session(u, history, index, today: Readiness(minutes: u.minutes), now: now).built;
    final plan = engine.planView(user, screening: screening.name);
    final first = build(user);
    final foundation = plan.phases.where((p) => p.phase == JourneyPhase.foundation).fold(0, (s, p) => s + p.weeks);
    return PlanReadyData(
      user: user,
      plan: plan,
      first: first,
      screening: screening,
      weekdays: weekdays,
      index: index,
      restarts: restarts,
      reasons:
          // Gerekçeler ilk antrenmanı anlatır; süren planda gösterilmez.
          screening.blocksSessions || index > 0
              ? const []
              : planReasons(
                user: user,
                first: first,
                build: build,
                foundationWeeks: foundation,
                careful: screening == ScreeningResult.conservative || screening == ScreeningResult.cleared,
              ),
    );
  }
}

/// "Üst vücut (göğüs, sırt ve kollar)" → ("Üst vücut", "göğüs, sırt ve kollar").
(String, String?) _split(String title) {
  final m = RegExp(r'^(.*?)\s*\((.*)\)$').firstMatch(title);
  return (m?.group(1) ?? title, m?.group(2));
}

/// Tanışmanın sonucu: ilk antrenman, gerçek hareket görselleri ve cevapların
/// plandaki karşılığı. Düğmeler sayfanın altında ([EvPage.bottom]).
class PlanReadyView extends StatelessWidget {
  final PlanReadyData data;

  /// Sağlık durumunu bildirmek isteyenin girişi (isteğe bağlı kısa kontrol).
  final VoidCallback? onHealth;
  const PlanReadyView({super.key, required this.data, this.onHealth});

  @override
  Widget build(BuildContext context) {
    final d = data;
    final (name, detail) = _split(d.plan.dayTitle(d.day).of(evLang(context)));
    final moves = d.moves;
    final slot = dayFocusImage(d.plan.week[d.day]);
    const page = EdgeInsets.symmetric(horizontal: EvenlySpace.page);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        EvSceneHeader(
          slot.path,
          alignment: Alignment(slot.focal.x, -1),
          height: EvSceneHeader.fit(context, share: 0.44, max: 420),
          textFrom: 0.52,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EvFadeIn(child: Semantics(header: true, child: Text((d.index > 0 ? 'ev.onb.updatedTitle' : 'ev.onb.readyTitle').tr(), style: GlassType.greeting))),
              if (d.index > 0 || d.restarts) ...[
                const SizedBox(height: 6),
                Text(d.restarts ? 'ev.plan.restarts'.tr() : 'ev.plan.keepsWeek'.tr(args: ['${d.week + 1}']), style: GlassType.body),
              ],
              const SizedBox(height: 18),
              if (d.blocked)
                _Blocked()
              else ...[
                EvFadeIn(delay: 120, child: Text((d.index > 0 ? 'ev.plan.nextUp' : 'ev.plan.first').tr(), style: GlassType.strong(15).copyWith(color: GlassColors.mintText))),
                const SizedBox(height: 2),
                EvFadeIn(delay: 160, child: Text(name, style: GlassType.hero)),
                if (detail != null)
                  EvFadeIn(delay: 180, child: Text('${detail.characters.first.toUpperCase()}${detail.characters.skip(1)}', style: GlassType.body)),
                const SizedBox(height: 18),
                EvFadeIn(
                  delay: 240,
                  child: _Facts(
                    items: [
                      (Icons.schedule_rounded, minutesLabel(d.first.totalMinutes)),
                      (Icons.fitness_center_rounded, 'ev.plan.movesN'.tr(args: ['${moves.length}'])),
                      if (d.cameraMoves > 0) (Icons.videocam_outlined, coachMovesLabel(d.cameraMoves)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!d.blocked) ...[
          const SizedBox(height: 28),
          Padding(padding: page, child: Text('ev.plan.moves'.tr(), style: GlassType.section)),
          const SizedBox(height: 12),
          EvFadeIn(delay: 320, child: _MoveStrip(moves: moves)),
          const SizedBox(height: 30),
          if (d.reasons.isNotEmpty) ...[Padding(padding: page, child: Text('ev.plan.why'.tr(), style: GlassType.section)), const SizedBox(height: 4)],
          for (final r in d.reasons) Padding(padding: page, child: _reason(context, r)),
        ],
        if (d.index == 0) ...[const SizedBox(height: 28), Padding(padding: page, child: _measure())],
        if (onHealth case final ask?) ...[const SizedBox(height: 22), Padding(padding: page, child: _HealthLink(onTap: ask))],
      ],
    );
  }

  Widget _measure() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.flag_outlined, color: GlassColors.amber, size: 24)),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ev.plan.measure'.tr(
                args: [
                  'ev.plan.measureIn'.tr(args: ['${data.firstCheckWeek}']),
                ],
              ),
              style: GlassType.strong(16.5),
            ),
            const SizedBox(height: 4),
            Text('ev.plan.measureBody'.tr(), style: GlassType.body),
          ],
        ),
      ),
    ],
  );

  Widget _reason(BuildContext context, PlanReason r) {
    final lang = evLang(context);
    final u = data.user;
    String focus() => {for (var i = 0; i < data.plan.week.length; i++) _split(data.plan.dayTitle(i).of(lang)).$1}.join(', ');
    final (IconData icon, String answer, String effect) = switch (r.why) {
      PlanWhy.goal => (Icons.track_changes_rounded, u.goals.map((g) => g.label).join(' + '), 'ev.plan.why_goal'.tr(args: [focus()])),
      PlanWhy.focus => (Icons.adjust_rounded, 'ev.focus.planTitle'.tr(args: [u.focus.map(focusLabel).join(', ')]), 'ev.focus.planBody'.tr()),
      PlanWhy.time => (
        Icons.schedule_rounded,
        'ev.plan.minutes'.tr(args: [minutesLabel(u.minutes)]),
        'ev.plan.why_time'.tr(args: [minutesLabel(r.count)]),
      ),
      PlanWhy.days => (
        Icons.calendar_today_rounded,
        countText('ev.onb.previewDays', r.count),
        data.weekdays.map((d) => weekdayShort(context, d)).join(', '),
      ),
      PlanWhy.experience => (Icons.trending_up_rounded, u.experience.label, 'ev.plan.why_exp'.tr(args: ['${r.count}'])),
      PlanWhy.careful => (Icons.health_and_safety_outlined, 'ev.plan.health'.tr(), 'ev.plan.why_careful'.tr()),
      PlanWhy.noGear => (Equipment.none.icon, Equipment.none.label, 'ev.plan.why_noGear'.tr()),
      PlanWhy.gear => (r.gear!.icon, r.gear!.label, r.count == 1 ? 'ev.plan.why_gear1'.tr() : 'ev.plan.why_gear'.tr(args: ['${r.count}'])),
      PlanWhy.preference => (
        Icons.tune_rounded,
        r.pref!.label,
        switch (r.count) {
          0 => 'ev.plan.why_prefOk'.tr(),
          1 => 'ev.plan.why_pref1'.tr(),
          _ => 'ev.plan.why_pref'.tr(args: ['${r.count}']),
        },
      ),
    };
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, color: GlassColors.mint, size: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(answer, style: GlassType.soft), const SizedBox(height: 1), Text(effect, style: GlassType.strong(16))],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sakin tek satır: soruları yalnız isteyen açar.
class _HealthLink extends StatelessWidget {
  final VoidCallback onTap;
  const _HealthLink({required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.favorite_border_rounded, color: GlassColors.textSoft, size: 22),
            const SizedBox(width: 14),
            Expanded(child: Text('ev.plan.healthLink'.tr(), style: GlassType.soft)),
            const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
          ],
        ),
      ),
    ),
  );
}

class _Blocked extends StatelessWidget {
  @override
  Widget build(BuildContext context) => GlassPanel(
    tone: GlassTone.amber,
    shadow: false,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.health_and_safety_outlined, color: GlassColors.amber, size: 24),
        const SizedBox(width: 12),
        Expanded(child: Text('ev.screen.blocked'.tr(), style: GlassType.body.copyWith(color: EvenlyColors.text))),
      ],
    ),
  );
}

/// Süre, hareket ve kamera: tek satır cam; dar ekranda alta iner.
class _Facts extends StatelessWidget {
  final List<(IconData, String)> items;
  const _Facts({required this.items});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 20,
    runSpacing: 10,
    children: [
      for (final (icon, text) in items)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: GlassColors.mint),
            const SizedBox(width: 8),
            Flexible(child: Text(text, style: GlassType.strong(16))),
          ],
        ),
    ],
  );
}

/// İlk antrenmanın gerçek hareket görselleri, yana kaydırılır.
class _MoveStrip extends StatelessWidget {
  final List<Exercise> moves;
  const _MoveStrip({required this.moves});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    const w = 176.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, e) in moves.indexed) ...[
            if (i > 0) const SizedBox(width: 12),
            MergeSemantics(
              child: SizedBox(
                width: w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ExerciseMedia(exercise: e, height: w * 3 / 4, radius: 18, showLabel: false),
                        if (coachMovesIn([e]) > 0)
                          const Positioned(
                            right: 8,
                            bottom: 8,
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: Color(0xB30A1410), shape: BoxShape.circle),
                              child: Padding(padding: EdgeInsets.all(6), child: Icon(Icons.videocam_rounded, size: 16, color: GlassColors.mint)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    WordText(e.name.of(lang), style: GlassType.strong(15), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Planımın tamamı": fazlar, haftalık düzen ve beklenen kazanımlar. Plan henüz
/// kaydedilmeden de açılabilir; veriyi dışarıdan alır.
class FullPlanScreen extends StatelessWidget {
  final PlanReadyData data;
  const FullPlanScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) => EvPage(
    title: 'ev.plan.full'.tr(),
    child: ListView(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 12, EvenlySpace.page, 40),
      children: [
        JourneyOverview(plan: data.plan, weekdays: data.weekdays),
        const SizedBox(height: 28),
        Text('ev.gain.titleAhead'.tr(), style: GlassType.section),
        const SizedBox(height: 10),
        GainsTimelineCard(goals: data.user.goals, showImprovement: false),
      ],
    ),
  );
}
