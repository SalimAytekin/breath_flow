import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/shell/evenly_shell.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/widgets/glass_header.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import 'body_cards.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'body_onboarding_screen.dart';
import 'custom_session_widgets.dart';
import 'library_screen.dart';
import 'package:breathe_flow/utils/locale_case.dart';

/// Body sekmesi: yolculuk, yolculuğa ek programlar, favori hareketler ve
/// hareket kütüphanesi. Kısa molalar Bugün sekmesinde (saate göre).
class BodyTab extends StatefulWidget {
  const BodyTab({super.key});

  @override
  State<BodyTab> createState() => _BodyTabState();
}

class _BodyTabState extends State<BodyTab> {
  Goal? _goal;
  bool _goalFromProfile = false;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<BodyProfile>();
    if (!_goalFromProfile && profile.loaded) {
      _goalFromProfile = true;
      if (profile.goals.isNotEmpty) _goal = profile.goals.first;
    }
    return EvTabEntrance(
      tab: EvenlyTabs.body,
      child: GlassAtmosphere(
        child: SafeArea(
          bottom: false,
          child: ContentGate(
            builder: (content) {
              final progress = context.watch<BodyProgress>();
              final active = progress.activeProgramId == null ? null : content.program(progress.activeProgramId!);
              final plans =
                  (_goal == null ? content.plans : content.programsFor(_goal!).where((p) => p.isPlan).toList())..sort((a, b) {
                  // Kullanıcının ekipmanıyla yapılabilenler önce, sonra seviye.
                  final ga = content.gearOk(a, profile.equipment) ? 0 : 1;
                  final gb = content.gearOk(b, profile.equipment) ? 0 : 1;
                  return ga != gb ? ga.compareTo(gb) : a.level.compareTo(b.level);
                });
              final favs = [for (final id in progress.favorites.reversed) content.exercise(id)].whereType<Exercise>().toList();
              // Kullanıcının kendi hedefleri önce; yolculuktayken bu programlar "ek".
              final goalOrder = [...profile.goals, ...Goal.values.where((g) => !profile.goals.contains(g))];
              Widget page(Widget child, {double top = 0}) =>
                  Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
              return CustomScrollView(
                slivers: [
                  SliverList.list(
                    children: [
                      EvFadeIn(child: GlassHeader(overline: 'ev.nav.body'.tr(), title: 'ev.body.title'.tr())),
                      // 1) Arama
                      page(
                        BodySearchEntry(onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const LibraryScreen(autofocusSearch: true)))),
                        top: 16,
                      ),
                      if (!profile.onboardingDone && profile.loaded) page(BodyMeetCard(onTap: () => openBodyOnboarding(context)), top: GlassSpace.block),
                      // 2) Kayıtlı seanslar ve seans oluştur
                      GlassSection('ev.custom.section'.tr()),
                      const CustomSessionRow(),
                      // 3) Hazır programlar (aktif program burada yönetilir; günün ana kartı kopyalanmaz)
                      EvFadeIn(
                        delay: 120,
                        child: GlassSection('ev.body.morePrograms'.tr(), subtitle: progress.onJourney ? 'ev.body.moreSub'.tr() : null),
                      ),
                      if (active != null) ...[page(BodyActiveProgram(program: active)), const SizedBox(height: GlassSpace.block)],
                      GlassChoiceRail<Goal?>(
                        items: [(null, 'ev.common.all'.tr(), null), for (final g in goalOrder) (g, g.label, g.icon)],
                        selected: _goal,
                        onChanged: (g) => setState(() => _goal = g),
                      ),
                      const SizedBox(height: 16),
                      BodyProgramStrip(key: ValueKey(_goal), programs: plans),
                      // 4) Favoriler
                      if (favs.isNotEmpty) ...[GlassSection('ev.body.favorites'.tr()), BodyFavoriteStrip(exercises: favs)],
                      // 5) Kütüphane
                      GlassSection(
                        'ev.body.categories'.tr(),
                        subtitle: 'ev.body.librarySub'.tr(),
                        // Nefes egzersizleri Mind'da: kütüphane listesiyle aynı sayı.
                        action: 'ev.body.allExercises'.tr(args: ['${content.exerciseList.where((e) => !e.isBreathing).length}']),
                        onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const LibraryScreen())),
                      ),
                      // Nefes kategorisi yok: nefes içerikleri Mind'da ve programların içinde.
                      page(BodyCategories(categories: [for (final c in bodyCategories) (c, content.byCategory(c).length)])),
                      SizedBox(height: 32 + glassBottomInset(context)),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Body kütüphanesinde gösterilen kategoriler (nefes Mind'da).
final bodyCategories = ExerciseCategory.values.where((c) => c != ExerciseCategory.breathing).toList(growable: false);

void openBodyOnboarding(BuildContext context) => Navigator.of(context).push(EvPageRoute(builder: (_) => const BodyOnboardingScreen()));

/// Aktif plan kartı (Progress): ilerleme ve sıradaki seans. Body [BodyActiveProgram] kullanır.
class ActivePlanCard extends StatelessWidget {
  final Program program;
  const ActivePlanCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final progress = context.watch<BodyProgress>();
    final done = progress.completedFor(program.id);
    final finished = program.isPlan && done >= program.totalSessions;
    final next = finished ? program.totalSessions - 1 : done;
    final session = buildFor(context, program, next);
    final week = program.isPlan ? next ~/ program.sessionsPerWeek + 1 : 1;
    return EvPhotoCard(
      slot: EvenlyAssets.program(program.id),
      imageHeight: 140,
      color: EvenlyColors.surfaceMove,
      borderColor: EvenlyColors.move.withValues(alpha: 0.25),
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      onTap: () => openProgram(context, program),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.plan.active'.tr().upperIn(context), style: EvenlyText.overline),
          const SizedBox(height: 6),
          Text(program.name.of(lang), style: EvenlyText.heading),
          const SizedBox(height: 4),
          Text(
            finished ? 'ev.plan.finished'.tr() : 'ev.plan.weekSession'.tr(args: ['$week', '${program.weeks}', session.title.of(lang)]),
            style: EvenlyText.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (!finished) CoachAvailableTag(exercises: session.items.map((i) => i.exercise)),
          const SizedBox(height: 12),
          EvProgressBar(program.totalSessions == 0 ? 0 : done / program.totalSessions),
          const SizedBox(height: 6),
          Text('ev.plan.sessionsDone'.tr(args: ['$done', '${program.totalSessions}']), style: EvenlyText.small),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: EvButton(
                  finished ? 'ev.plan.repeat'.tr() : 'ev.common.previewStart'.tr(),
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => openSession(context, program, next),
                ),
              ),
              const SizedBox(width: 12),
              EvMeta(Icons.schedule_rounded, minutesLabel(session.totalMinutes), color: EvenlyColors.textBody),
            ],
          ),
        ],
      ),
    );
  }
}
