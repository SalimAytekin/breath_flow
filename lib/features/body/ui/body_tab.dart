import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/access/body_v2_access.dart';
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
import 'make_session_widgets.dart';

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
              void search() => Navigator.of(context).push(EvPageRoute(builder: (_) => const LibraryScreen(autofocusSearch: true)));
              Widget page(Widget child, {double top = 0}) =>
                  Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
              return CustomScrollView(
                slivers: [
                  SliverList.list(
                    children: [
                      if (BodyV2Access.on) ...[
                        EvFadeIn(child: GlassHeader(title: 'ev.nav.body'.tr(), onSearch: search)),
                        // 1) Yarım kalan seans, 2) bugünün tek seansı (K-52)
                        const BodyResumeRow(),
                        GlassSection('ev.make.ask'.tr()),
                        page(const MakeEntries()),
                      ] else ...[
                        EvFadeIn(child: GlassHeader(overline: 'ev.nav.body'.tr(), title: 'ev.body.title'.tr())),
                        // 1) Arama
                        page(BodySearchEntry(onTap: search), top: 16),
                        if (!profile.onboardingDone && profile.loaded) page(BodyMeetCard(onTap: () => openBodyOnboarding(context)), top: GlassSpace.block),
                      ],
                      // 2) Kayıtlı seanslar ve seans oluştur
                      GlassSection('ev.custom.section'.tr()),
                      CustomSessionRow(latest: BodyV2Access.on),
                      // 3) Hazır programlar (aktif program burada yönetilir; günün ana kartı kopyalanmaz)
                      if (BodyV2Access.on)
                        page(BodyProgramsRow(active: active), top: GlassSpace.section)
                      else ...[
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
                      ],
                      // 5) Kütüphane
                      GlassSection(
                        'ev.body.categories'.tr(),
                        subtitle: 'ev.body.librarySub'.tr(),
                        // Nefes egzersizleri Mind'da: kütüphane listesiyle aynı sayı.
                        action: 'ev.body.allExercises'.tr(args: ['${content.exerciseList.where((e) => !e.isBreathing).length}']),
                        onAction: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const LibraryScreen())),
                      ),
                      // Nefes kategorisi yok: nefes içerikleri Mind'da ve programların içinde.
                      page(BodyCategories(categories: [for (final c in bodyCategories) (c, content.byCategory(c).length)], favorites: BodyV2Access.on ? favs.where((e) => !e.isBreathing).length : 0)),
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
