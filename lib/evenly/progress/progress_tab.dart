import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/body_models.dart' show Goal;
import '../../features/body/domain/journey_v2/volume.dart' show volumeGroups;
import '../../features/body/domain/session_builder.dart' show BlockKind;
import '../../features/body/domain/strength.dart' show weeklyMuscleSets;
import '../../features/body/ui/body_common.dart' show buildJourneySession, openJourneySession, showWeightSheet;
import '../../features/body/ui/checkpoint_screen.dart' show dueCheckpointWeek, openCheckpoint;
import '../../features/body/ui/gains_widgets.dart';
import '../../features/body/ui/programs_screen.dart';
import '../access/evenly_access.dart';
import '../glass/evenly_glass.dart';
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/glass_header.dart';
import '../widgets/word_text.dart';
import 'history_screen.dart';
import 'meadow_guide.dart';
import 'move_progress.dart';
import 'muscle_grid.dart';
import 'muscle_map.dart';
import 'muscle_sheet.dart';
import 'photos/photos_screen.dart';
import 'progress_growth.dart';
import 'progress_meadow.dart';
import 'progress_preview.dart';
import 'session_detail.dart';
import 'weight_card.dart';

/// İlerleme, sırasıyla dört soruya cevap verir: güçleniyor muyum (en çok gelişen
/// hareket ve hareketler), düzenli miyim (çayır), bütün vücudum çalışıyor mu
/// (kaslar), kilom nereye gidiyor. Yeni kullanıcı boş panolar yerine ilk
/// antrenmanında çalışacak kasları beden üstünde ([ProgressFirstStep]) ve birkaç
/// hafta sonra göreceklerini ([ProgressPreview]) görür. Takvim, filtreler, haftalık enerji ve tüm
/// geçmiş [HistoryScreen]'de. (docs/design/EVENLY_GLASS.md)
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  /// Ana sayfadaki son seans sayısı (detay sayfasında sınır yok).
  static const recentCount = 3;

  /// Ana sayfadaki hareket satırı; hepsi [AllMovesScreen]'de.
  static const moveCount = 4;

  /// Kilo kartı hedefe uygunsa (kilo/kas/kondisyon) ya da kullanıcı kilo girdiyse.
  static bool weightRelevant(BodyProfile p) =>
      p.weightLog.isNotEmpty || p.goals.any((g) => g == Goal.loseWeight || g == Goal.buildMuscle || g == Goal.conditioning);

  @override
  Widget build(BuildContext context) {
    final scope = EvenlyShellScope.maybeOf(context);
    final progress = context.watch<BodyProgress>();
    final profile = context.watch<BodyProfile>();
    final content = context.watch<BodyContent>();
    final now = DateTime.now();
    final premium = context.watch<EvenlyAccess>().isPremium;
    final hasBody = progress.bodySessions > 0;
    final due = progress.onJourney ? dueCheckpointWeek(context) : null;
    Widget page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
    void push(Widget screen) => Navigator.of(context).push(EvPageRoute(builder: (_) => screen));
    final header = GlassHeader(overline: 'ev.nav.progress'.tr(), title: 'ev.progress.title'.tr(), onProfile: scope?.openProfile);
    final book = MoveBook.of(progress, content.exercises);
    List<Widget> recent() => [
      if (progress.history.isNotEmpty) ...[
        GlassSection('ev.progress.recent'.tr(), action: 'ev.progress.allHistory'.tr(), onAction: () => push(const HistoryScreen())),
        page(
          GlassGroup(
            dividerInset: 18,
            children: [for (final r in progress.history.take(recentCount)) SessionRow(record: r, book: book, showKcal: premium || progress.kcalFreeFor(r))],
          ),
        ),
      ],
    ];
    List<Widget> body() {
      final hero = HeroGain.pick(book.moves, now);
      final rows = book.moves.where((m) => m != hero?.$1 && m.isCurrent(now)).take(moveCount).toList();
      final streak = progress.weeksStreak(profile.daysPerWeek, now), muscles = weeklyMuscleSets(progress.exerciseLog, content.exercises, now);
      final milestones = milestonesOf(context), better = ProgressTests.better(progress.checkpoints);
      final total = '${progress.bodySessions} ${countText('ev.progress.sessions', progress.bodySessions)} · ${progress.bodyMinutes} ${'ev.progress.minutes'.tr()}';
      return [
        // Kişi başlığın arkasındadır: önce o, sonra başlık çizilir.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          verticalDirection: VerticalDirection.up,
          children: [
            if (hero != null)
              HeroGain(move: hero.$1, improved: hero.$2, now: now)
            else
              page(_Headline(streak: streak, sessions: progress.bodySessions), top: 18),
            header,
          ],
        ),
        if (rows.isNotEmpty || book.moves.length > 1) ...[
          GlassSection('ev.progress.moves'.tr()),
          page(
            GlassGroup(
              dividerInset: 96,
              children: [
                for (final m in rows) MoveRow(key: ValueKey(m.exercise.id), move: m),
                ProgressRow('ev.progress.allMoves'.tr(), value: '${book.moves.length}', onTap: () => push(const AllMovesScreen())),
              ],
            ),
          ),
        ],
        if (hero != null)
          GlassSection(streak > 0 ? '$streak ${countText('ev.progress.streak', streak)}' : countText('ev.progress.weeklyGoal', profile.daysPerWeek), subtitle: total)
        else
          page(Text(total, style: GlassType.soft), top: 6),
        const SizedBox(height: 6),
        MeadowExplorer(progress: progress, goal: profile.daysPerWeek, now: now),
        if (muscles != null) ...[
          GlassSection('ev.progress.muscles'.tr(), subtitle: countText('ev.progress.musclesSub', muscles.weeks)),
          page(MuscleOverview(sets: muscles.sets)),
        ],
        if (weightRelevant(profile)) ...[
          GlassSection(
            'ev.energy.sheetTitle'.tr(),
            action: profile.weightLog.isEmpty ? null : 'ev.progress.addWeight'.tr(),
            onAction: () => showWeightSheet(context),
          ),
          page(const WeightCard()),
        ],
        ...recent(),
        page(
          GlassGroup(
            dividerInset: 18,
            children: [
              const PhotosRow(),
              ProgressRow(
                'ev.progress.tests'.tr(),
                value: due != null ? 'ev.progress.testsDue'.tr() : (better > 0 ? countText('ev.progress.testsBetter', better) : null),
                hot: due != null,
                onTap: () => push(const TestsScreen()),
              ),
              ProgressRow('ev.badge.title'.tr(), value: '${milestones.where((m) => m.done).length} / ${milestones.length}', onTap: () => push(const BadgesScreen())),
            ],
          ),
          top: GlassSpace.section,
        ),
      ];
    }

    return EvTabEntrance(
      tab: EvenlyTabs.progress,
      child: GlassAtmosphere(
        child: MeadowGuide(
          shown: hasBody,
          child: SafeArea(
            top: false,
            bottom: false,
            child: ListView(
              // Güvenli alan listenin içindedir: ilk fotoğrafın duvarı durum çubuğunda kesilmez.
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, bottom: 32 + glassBottomInset(context)),
              children: evStaggered(
                hasBody
                    ? body()
                    : [
                      header,
                      page(ProgressFirstStep(due: due), top: 18),
                      if (progress.mindSessions > 0) ...[GlassSection('ev.progress.breathTitle'.tr()), page(ProgressTotals(progress: progress))],
                      ...recent(),
                      GlassSection('ev.progress.peekTitle'.tr(), subtitle: 'ev.progress.peekSub'.tr()),
                      page(const ProgressPreview()),
                    ],
              ),
            ),
          ),
        ),
      ),
    );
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
          child: Text(streak > 0 ? countText('ev.progress.streak', streak) : countText('ev.progress.sessions', sessions), style: GlassType.cardTitle),
        ),
      ],
    ),
  );
}

/// Yeni kullanıcı: ilk antrenmanında çalışacak kaslar beden üstünde parlar,
/// altında o antrenmana giden bağlantı ve ilk ulaşılabilir rozet. Kişisel plan yoksa
/// (ya da seans henüz açılmıyorsa) beden sönüktür; dokunulan kas yine anlatılır.
class ProgressFirstStep extends StatelessWidget {
  final int? due;
  const ProgressFirstStep({super.key, required this.due});

  @override
  Widget build(BuildContext context) {
    final journey = context.watch<BodyProgress>().onJourney;
    final work = [
      if (journey)
        for (final i in buildJourneySession(context).block(BlockKind.main)) (i.exercise, i.sets),
    ];
    final groups = MuscleMap.groupsOf(work);
    final (_, next) = badgeHighlights(milestonesOf(context));
    final week = due;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WordText((groups.isEmpty ? 'ev.progress.startPick' : 'ev.progress.startTitle').tr(), style: GlassType.hero),
        const SizedBox(height: 8),
        Text('ev.progress.startBody'.tr(), style: GlassType.body),
        const SizedBox(height: 18),
        MuscleMap(height: 360, glow: MuscleMap.ofExercises(work.map((w) => w.$1)), onGroup: (g) => showMuscleSheet(context, g)),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final g in groups.isEmpty ? volumeGroups : groups)
              EvChip('ev.progress.muscle.$g'.tr(), selected: false, onTap: () => showMuscleSheet(context, g)),
          ],
        ),
        const SizedBox(height: 22),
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
        if (next != null) ...[const SizedBox(height: 26), BadgeLight(title: 'ev.badge.next'.tr(), state: next)],
      ],
    );
  }
}
