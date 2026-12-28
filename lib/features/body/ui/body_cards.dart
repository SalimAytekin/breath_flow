import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/shell/evenly_shell.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/goal_programs.dart';
import '../domain/session_maker.dart' show MakerMode;
import 'body_common.dart';
import 'body_labels.dart';
import 'exercise_media.dart';
import 'library_screen.dart';
import 'make_session_data.dart' show MakerModeUi;
import 'programs_screen.dart';

/// Body'nin üstündeki arama girişi: kütüphaneyi arama odaklı açar.
class BodySearchEntry extends StatelessWidget {
  final VoidCallback onTap;
  const BodySearchEntry({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'ev.lib.search'.tr(),
    excludeSemantics: true,
    onTap: onTap,
    child: GlassPanel(
      radius: 26,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: GlassColors.mintText, size: 22),
            const SizedBox(width: 12),
            Expanded(child: Text('ev.lib.search'.tr(), style: GlassType.body.copyWith(color: GlassColors.textSoft))),
          ],
        ),
      ),
    ),
  );
}

/// Koçla tanışmamış kullanıcıya kısa davet.
class BodyMeetCard extends StatelessWidget {
  final VoidCallback onTap;
  const BodyMeetCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => GlassPanel(
    tone: GlassTone.mint,
    padding: EdgeInsets.zero,
    child: GlassRow(
      leading: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: GlassColors.mint.withValues(alpha: 0.16),
          border: Border.all(color: GlassColors.mint.withValues(alpha: 0.4)),
        ),
        child: const Icon(Icons.waving_hand_outlined, color: GlassColors.mintText, size: 24),
      ),
      title: 'ev.onb.meetTitle'.tr(),
      subtitle: 'ev.onb.meetSub'.tr(),
      trailing: const Icon(Icons.arrow_forward_rounded, color: GlassColors.mintText),
      onTap: onTap,
    ),
  );
}

/// Aktif program: tek cam yüzeyde küçük fotoğraf, yer ve sıradaki seans.
class BodyActiveProgram extends StatelessWidget {
  final Program program;
  const BodyActiveProgram({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final done = context.watch<BodyProgress>().completedFor(program.id);
    final finished = program.isPlan && done >= program.totalSessions;
    final next = finished ? program.totalSessions - 1 : done;
    final session = buildFor(context, program, next);
    final week = program.isPlan ? next ~/ program.sessionsPerWeek + 1 : 1;
    final name = program.name.of(lang);
    final where = finished ? 'ev.plan.finished'.tr() : 'ev.plan.weekSession'.tr(args: ['$week', '${program.weeks}', session.title.of(lang)]);
    final photo = SizedBox.square(dimension: 84, child: GlassThumb(radius: 18, child: EvArt(EvenlyAssets.program(program.id))));
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ev.plan.active'.tr(), style: GlassType.soft.copyWith(color: GlassColors.mintText)),
        const SizedBox(height: 1),
        Text(name, style: GlassType.cardTitle),
        const SizedBox(height: 2),
        Text(where, style: GlassType.soft),
        if (!finished) CoachAvailableTag(exercises: session.items.map((i) => i.exercise)),
      ],
    );
    return GlassPanel(
      tone: GlassTone.mint,
      padding: const EdgeInsets.all(18),
      onTap: () => openProgram(context, program),
      child: LayoutBuilder(
        builder:
            (context, c) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                glassRoomy(context, c.maxWidth, 290)
                    ? Row(children: [photo, const SizedBox(width: 16), Expanded(child: text)])
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [photo, const SizedBox(height: 12), text]),
                const SizedBox(height: 16),
                GlassTrack(value: program.totalSessions == 0 ? 0 : done / program.totalSessions),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text('ev.plan.sessionsDone'.tr(args: ['$done', '${program.totalSessions}']), style: GlassType.soft),
                    Text(minutesLabel(session.totalMinutes), style: GlassType.strong(13)),
                  ],
                ),
                const SizedBox(height: 16),
                GlassButton(
                  finished ? 'ev.plan.repeat'.tr() : 'ev.common.previewStart'.tr(),
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => openSession(context, program, next),
                ),
              ],
            ),
      ),
    );
  }
}

/// Hedef programları tek satırda: etkin program varsa adı ve yeri; dokununca program listesi (K-53).
class BodyProgramsRow extends StatelessWidget {
  final Program? active;
  const BodyProgramsRow({super.key, this.active});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context), p = active, content = context.watch<BodyContent>();
    final done = p == null ? 0 : context.watch<BodyProgress>().completedFor(p.id);
    final names = [
      for (final card in GoalPrograms.cards) card.length > 1 ? MakerMode.cardio.label : content.program(card.single)?.name.of(lang),
    ];
    return GlassPanel(
      tone: p == null ? GlassTone.clear : GlassTone.mint,
      padding: EdgeInsets.zero,
      child: GlassRow(
        leading: GlassThumb(child: EvArt(EvenlyAssets.program(p?.id ?? GoalPrograms.conditioning.first))),
        title: p?.name.of(lang) ?? 'ev.make.programs'.tr(),
        subtitle: p == null ? names.nonNulls.join(' · ') : ['ev.plan.active'.tr(), 'ev.plan.sessionsDone'.tr(args: ['$done', '${p.totalSessions}'])].join(' · '),
        onTap: () => ProgramsScreen.open(context),
      ),
    );
  }
}

/// Programlar yatay şeritte: temiz fotoğraf, ad ve bilgi altında; kutu yok.
class BodyProgramStrip extends StatelessWidget {
  final List<Program> programs;
  const BodyProgramStrip({super.key, required this.programs});

  static const width = 264.0, photo = 160.0;

  static TextStyle get _name => GlassType.strong(17).copyWith(height: 1.25);

  static String _meta(BuildContext context, Program p, int done) => [
    minutesLabel(buildFor(context, p, done.clamp(0, p.totalSessions - 1)).totalMinutes),
    if (p.isPlan) 'ev.unit.weeks'.tr(args: ['${p.weeks}']),
    levelLabel(p.level),
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    if (programs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page, vertical: 24),
        child: Text('ev.body.noPrograms'.tr(), style: GlassType.soft, textAlign: TextAlign.center),
      );
    }
    final lang = evLang(context);
    final progress = context.watch<BodyProgress>();
    final metas = {for (final p in programs) p: _meta(context, p, progress.completedFor(p.id))};
    final anyStarted = programs.any((p) => p.isPlan && progress.completedFor(p.id) > 0);
    final h =
        photo +
        10 +
        glassTextHeight(context, [for (final p in programs) (p.name.of(lang), _name)], width) +
        2 +
        glassTextHeight(context, [for (final m in metas.values) (m, GlassType.soft)], width) +
        (anyStarted ? 15 : 0);
    return SizedBox(
      height: h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
        itemCount: programs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => _ProgramTile(program: programs[i], meta: metas[programs[i]]!, done: progress.completedFor(programs[i].id)),
      ),
    );
  }
}

class _ProgramTile extends StatelessWidget {
  final Program program;
  final String meta;
  final int done;
  const _ProgramTile({required this.program, required this.meta, required this.done});

  @override
  Widget build(BuildContext context) {
    final name = program.name.of(evLang(context));
    final premium = context.watch<EvenlyAccess>().isPremium;
    final goal = program.goals.isEmpty ? Goal.posture : program.goals.first;
    // Etiket kuralı [ProgramCard] ile aynı: premium programın ilk seansı
    // ücretsiz olduğundan kilit ancak denendikten sonra görünür.
    final locked = program.premium && !premium && done > 0;
    final tag = locked ? 'ev.tag.premium'.tr() : (!program.premium ? 'ev.tag.free'.tr() : null);
    return GlassPhotoTile(
      width: BodyProgramStrip.width,
      photoHeight: BodyProgramStrip.photo,
      radius: GlassSpace.radiusCard,
      semanticsLabel: [name, meta, if (tag != null) tag].join('. '),
      onTap: () => openProgram(context, program),
      photo: EvArt(EvenlyAssets.program(program.id), fallbackIcon: goal.icon),
      badge: tag == null ? null : _Tag(tag, locked: locked),
      caption: [
        Text(name, style: BodyProgramStrip._name, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(meta, style: GlassType.soft, maxLines: 2, overflow: TextOverflow.ellipsis),
        if (program.isPlan && done > 0) ...[const SizedBox(height: 10), GlassTrack(value: done / program.totalSessions)],
      ],
    );
  }
}

/// Fotoğraf üstünde koyu cam etiket.
class _Tag extends StatelessWidget {
  final String label;
  final bool locked;
  const _Tag(this.label, {required this.locked});

  @override
  Widget build(BuildContext context) {
    final color = locked ? GlassColors.amber : GlassColors.mintText;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xC7151B17),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0x29EDF7F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (locked) ...[Icon(Icons.lock_rounded, size: 12, color: color), const SizedBox(width: 4)],
            Text(label, maxLines: 1, style: GlassType.strong(12).copyWith(color: color, height: 1.3)),
          ],
        ),
      ),
    );
  }
}

/// Favori hareketler: fotoğraf ve ad; dokununca hareket detayı.
class BodyFavoriteStrip extends StatelessWidget {
  final List<Exercise> exercises;
  const BodyFavoriteStrip({super.key, required this.exercises});

  static const _w = 136.0, _photo = 104.0;
  static TextStyle get _style => GlassType.strong(14).copyWith(height: 1.3);

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    return SizedBox(
      height: _photo + 10 + glassTextHeight(context, [for (final e in exercises) (e.name.of(lang), _style)], _w),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
        itemCount: exercises.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final e = exercises[i], name = e.name.of(lang);
          return GlassPhotoTile(
            width: _w,
            photoHeight: _photo,
            radius: GlassSpace.radiusTile,
            semanticsLabel: name,
            onTap: () => openExercise(context, e),
            photo: ExerciseMedia(exercise: e, height: _photo, radius: 0, showLabel: false),
            caption: [Text(name, style: _style, maxLines: 2, overflow: TextOverflow.ellipsis)],
          );
        },
      ),
    );
  }
}

/// Kütüphane: bütün kategoriler tek cam yüzeyde, iki sütun; dar ekranda ya da
/// büyük yazıda tek sütun.
class BodyCategories extends StatelessWidget {
  final List<(ExerciseCategory, int)> categories;

  /// Favori hareket sayısı: varsa ilk satır kütüphaneyi favorilerle açar.
  final int favorites;
  const BodyCategories({super.key, required this.categories, this.favorites = 0});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final two = glassRoomy(context, c.maxWidth, 345);
      Widget cell(int i) => BodyCategoryRow(category: categories[i].$1, count: categories[i].$2, chevron: !two);
      final favs = [
        if (favorites > 0)
          GlassRow(
            leading: DecoratedBox(
              decoration: BoxDecoration(color: GlassColors.mint.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.favorite_rounded, color: GlassColors.mintText, size: 24),
            ),
            title: 'ev.make.favorites'.tr(),
            subtitle: countText('ev.unit.moves', favorites),
            onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const LibraryScreen(favorites: true))),
          ),
      ];
      if (!two) return GlassGroup(children: [...favs, for (var i = 0; i < categories.length; i++) cell(i)]);
      return GlassGroup(
        dividerInset: 18,
        children: [
          ...favs,
          for (var i = 0; i < categories.length; i += 2)
            Row(children: [Expanded(child: cell(i)), Expanded(child: i + 1 < categories.length ? cell(i + 1) : const SizedBox())]),
        ],
      );
    },
  );
}

/// Kütüphane kategorisi: ortak cam yüzeyde bir satır.
class BodyCategoryRow extends StatelessWidget {
  final ExerciseCategory category;
  final int count;
  final bool chevron;
  const BodyCategoryRow({super.key, required this.category, required this.count, this.chevron = true});

  @override
  Widget build(BuildContext context) {
    // Nefes egzersizleri Mind'da: Body'de ayrı bir nefes kütüphanesi yok.
    final breath = category == ExerciseCategory.breathing;
    return GlassRow(
      leading: GlassThumb(child: EvArt(EvenlyAssets.category(category.name), fallback: category.color, fallbackIcon: category.icon)),
      title: category.label,
      subtitle: breath ? 'ev.body.breathInMind'.tr() : countText('ev.unit.moves', count),
      trailing: chevron ? const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22) : null,
      onTap:
          () =>
              breath
                  ? EvenlyShellScope.maybeOf(context)?.goTab(EvenlyTabs.mind)
                  : Navigator.of(context).push(EvPageRoute(builder: (_) => LibraryScreen(category: category))),
    );
  }
}
