import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/shell/evenly_shell.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'body_onboarding_screen.dart';
import 'custom_session_widgets.dart';
import 'exercise_media.dart';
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
    final cardH = programCardHeight(context);
    return EvTabEntrance(
      tab: EvenlyTabs.body,
      child: EvBackground(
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
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: EvFadeIn(child: EvTopBar(overline: 'ev.nav.body'.tr(), title: 'ev.body.title'.tr())),
                  ),
                  // 1) Arama
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 0),
                      child: _SearchEntry(onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const LibraryScreen(autofocusSearch: true)))),
                    ),
                  ),
                  if (!profile.onboardingDone && profile.loaded) SliverToBoxAdapter(child: _MeetCoachCard(onTap: () => openBodyOnboarding(context))),
                  // 2) Seans oluştur  3) Kayıtlı seanslar
                  SliverToBoxAdapter(child: EvSectionHeader('ev.custom.section'.tr())),
                  const SliverToBoxAdapter(child: CustomSessionRow()),
                  // 4) Hazır programlar (aktif program burada yönetilir; günün ana kartı kopyalanmaz)
                  SliverToBoxAdapter(
                    child: EvFadeIn(
                      delay: 120,
                      child: EvSectionHeader('ev.body.morePrograms'.tr(), subtitle: progress.onJourney ? 'ev.body.moreSub'.tr() : null),
                    ),
                  ),
                  if (active != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 0, EvenlySpace.page, 14),
                        child: ActivePlanCard(program: active),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                        children: [
                          EvChip('ev.common.all'.tr(), selected: _goal == null, onTap: () => setState(() => _goal = null)),
                          for (final g in goalOrder) ...[
                            const SizedBox(width: 8),
                            EvChip(g.label, icon: g.icon, selected: _goal == g, onTap: () => setState(() => _goal = g)),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: const SizedBox(height: 14)),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: cardH,
                      child:
                          plans.isEmpty
                              ? Center(child: Text('ev.body.noPrograms'.tr(), style: EvenlyText.caption))
                              : ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                                itemCount: plans.length,
                                separatorBuilder: (_, __) => const SizedBox(width: 12),
                                itemBuilder: (_, i) => ProgramCard(program: plans[i]),
                              ),
                    ),
                  ),
                  // 5) Favoriler
                  if (favs.isNotEmpty) ...[
                    SliverToBoxAdapter(child: EvSectionHeader('ev.body.favorites'.tr())),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 150,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                          itemCount: favs.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (_, i) => _FavoriteMove(exercise: favs[i]),
                        ),
                      ),
                    ),
                  ],
                  // 6) Kütüphane
                  SliverToBoxAdapter(
                    child: EvSectionHeader(
                      'ev.body.categories'.tr(),
                      subtitle: 'ev.body.librarySub'.tr(),
                      // Nefes egzersizleri Mind'da: kütüphane listesiyle aynı sayı.
                      action: 'ev.body.allExercises'.tr(args: ['${content.exerciseList.where((e) => !e.isBreathing).length}']),
                      onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const LibraryScreen())),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        // Kategori fotoğrafları 3:2; kart biraz daha uzun ki iki satır metin rahat sığsın.
                        childAspectRatio: 1.35,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      // Nefes kategorisi kartı kaldırıldı (Mind'a yönlendiriyordu); nefes
                      // içerikleri programların içinde kalır.
                      delegate: SliverChildBuilderDelegate((context, i) {
                        final c = bodyCategories[i];
                        return _CategoryTile(category: c, count: content.byCategory(c).length);
                      }, childCount: bodyCategories.length),
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 32 + glassBottomInset(context))),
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

/// Body'nin üstündeki arama girişi: kütüphaneyi arama odaklı açar.
class _SearchEntry extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchEntry({required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'ev.lib.search'.tr(),
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: EvenlyColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: EvenlyColors.line),
            ),
            child: Row(children: [
              const Icon(Icons.search_rounded, color: EvenlyColors.textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text('ev.lib.search'.tr(), style: EvenlyText.body.copyWith(color: EvenlyColors.textFaint))),
            ]),
          ),
        ),
      );
}

void openBodyOnboarding(BuildContext context) => Navigator.of(context).push(EvPageRoute(builder: (_) => const BodyOnboardingScreen()));

class _MeetCoachCard extends StatelessWidget {
  final VoidCallback onTap;
  const _MeetCoachCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
      child: EvCard(
        color: EvenlyColors.surfaceMove,
        borderColor: EvenlyColors.move.withValues(alpha: 0.35),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: EvenlyColors.move.withValues(alpha: 0.18), shape: BoxShape.circle),
              child: const Icon(Icons.waving_hand_outlined, color: EvenlyColors.move),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ev.onb.meetTitle'.tr(), style: EvenlyText.subheading),
                  const SizedBox(height: 3),
                  Text('ev.onb.meetSub'.tr(), style: EvenlyText.small),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: EvenlyColors.move),
          ],
        ),
      ),
    );
  }
}

/// Aktif plan kartı: ilerleme ve sıradaki seans.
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

class _CategoryTile extends StatelessWidget {
  final ExerciseCategory category;
  final int count;
  const _CategoryTile({required this.category, required this.count});

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(EvenlySpace.radiusTile);
    return Semantics(
      button: true,
      label: '${category.label}, ${category == ExerciseCategory.breathing ? 'ev.body.breathInMind'.tr() : 'ev.unit.moves'.tr(args: ['$count'])}',
      excludeSemantics: true,
      child: Material(
        color: EvenlyColors.surface,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Nefes egzersizleri Mind'da: Body'de ayrı bir nefes kütüphanesi yok.
          onTap: () => category == ExerciseCategory.breathing
              ? EvenlyShellScope.maybeOf(context)?.goTab(EvenlyTabs.mind)
              : Navigator.of(context).push(EvPageRoute(builder: (_) => LibraryScreen(category: category))),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Fotoğraf: kişi genelde ortada/sağda; alttan karartma metni okunur kılar.
              EvArt(EvenlyAssets.category(category.name), fallback: category.color, fallbackIcon: category.icon, scrim: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.label, style: EvenlyText.bodyStrong.copyWith(shadows: _shadow), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(category == ExerciseCategory.breathing ? 'ev.body.breathInMind'.tr() : 'ev.unit.moves'.tr(args: ['$count']),
                        style: EvenlyText.small.copyWith(color: EvenlyColors.textBody, shadows: _shadow), maxLines: 1),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _shadow = [Shadow(color: Color(0xAA000000), blurRadius: 6)];
}

/// Favori hareket kartı: görsel ve ad; dokununca hareket detayı.
class _FavoriteMove extends StatelessWidget {
  final Exercise exercise;
  const _FavoriteMove({required this.exercise});

  @override
  Widget build(BuildContext context) {
    final name = exercise.name.of(evLang(context));
    return SizedBox(
      width: 140,
      child: Semantics(
        button: true,
        label: name,
        excludeSemantics: true,
        child: EvCard(
          padding: const EdgeInsets.all(8),
          radius: EvenlySpace.radiusTile,
          onTap: () => openExercise(context, exercise),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExerciseMedia(exercise: exercise, height: 90, radius: 12, showLabel: false),
              const SizedBox(height: 8),
              Text(name, style: EvenlyText.small.copyWith(color: EvenlyColors.text, fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
