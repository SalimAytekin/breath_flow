import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/domain/body_models.dart';
import '../../features/body/ui/body_common.dart';
import '../../features/body/ui/body_labels.dart';
import '../assets/evenly_assets.dart';
import '../glass/evenly_glass.dart';
import '../premium/premium_button.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

/// Bugün ekranının cam kartları. Hangi kartın gösterileceğine `today_state.dart`
/// karar verir; burada yalnız görünüm vardır.

class TodayHeader extends StatelessWidget {
  final String date;
  final String greeting;
  final VoidCallback? onProfile;
  const TodayHeader({super.key, required this.date, required this.greeting, this.onProfile});

  @override
  Widget build(BuildContext context) {
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(date, style: GlassType.soft), const SizedBox(height: 2), Text(greeting, style: GlassType.greeting)],
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const EvPremiumButton(glass: true),
        if (onProfile != null) ...[
          const SizedBox(width: 8),
          GlassIconButton(icon: Icons.person_outline_rounded, label: 'ev.nav.profile'.tr(), onTap: onProfile!),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(GlassSpace.page, 12, GlassSpace.page, 0),
      child: LayoutBuilder(
        builder:
            (context, c) =>
                glassRoomy(context, c.maxWidth, 330)
                    ? Row(children: [Expanded(child: titles), actions])
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Align(alignment: Alignment.centerRight, child: actions), const SizedBox(height: 8), titles],
                    ),
      ),
    );
  }
}

/// Hafta: tek satır. Dolu ve onaylı = yapıldı, halka = bugün, ince halka =
/// planlı gün, yalın = boş gün.
class TodayWeek extends StatelessWidget {
  final BodyProgress progress;
  final List<int> planned;
  final int goal;
  const TodayWeek({super.key, required this.progress, required this.planned, required this.goal});

  static const _dot = 30.0, _gap = 5.0;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final start = BodyProgress.weekStart(now);
    final days = progress.weekDays(now);
    final count = progress.inWeek(now).length;
    final locale = context.locale.toString();
    final met = count >= goal && goal > 0;
    final label = 'ev.today.weekGoal'.tr(args: ['$count', '$goal']);
    // Sayı ile birimi aynı satırda kalsın: "Bu hafta / 1 / 3 antrenman".
    final cut = label.startsWith(RegExp(r'\d')) ? 0 : label.indexOf(RegExp(r' \d'));
    TextSpan span(bool stacked) => TextSpan(
      style: EvenlyText.small.copyWith(color: GlassColors.textSoft),
      children: [
        if (cut > 0) TextSpan(text: '${label.substring(0, cut)}${stacked ? '\n' : ' '}'),
        TextSpan(text: cut > 0 ? label.substring(cut + 1) : label, style: GlassType.strong(12)),
      ],
    );
    return Semantics(
      container: true,
      label: met ? '$label. ${'ev.today.goalMet'.tr()}' : label,
      excludeSemantics: true,
      child: GlassPanel(
        radius: 26,
        padding: const EdgeInsets.fromLTRB(11, 11, 14, 11),
        shadow: false,
        child: LayoutBuilder(
          builder: (context, c) {
            final dots = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: _gap),
                  _WeekDot(
                    label: DateFormat('E', locale).format(start.add(Duration(days: i))).characters.take(2).toString(),
                    done: days[i],
                    today: i == now.weekday - 1,
                    planned: planned.contains(i + 1),
                  ),
                ],
              ],
            );
            final room = c.maxWidth - 7 * _dot - 6 * _gap - 10;
            final beside = room > 0 && _fits(context, span(true), room - 1);
            final tag = met ? _GoalMet() : null;
            if (beside) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [dots, const SizedBox(width: 10), Expanded(child: Text.rich(span(true), textAlign: TextAlign.right))]),
                  if (tag != null) Padding(padding: const EdgeInsets.only(left: 6, top: 8, bottom: 1), child: tag),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 320 dp'de yedi gün her zaman sığar.
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: dots),
                Padding(
                  padding: const EdgeInsets.only(left: 6, top: 8, bottom: 2),
                  child: Wrap(spacing: 12, runSpacing: 4, children: [Text.rich(span(false)), if (tag != null) tag]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static bool _fits(BuildContext context, TextSpan s, double width) {
    final p = TextPainter(
      text: s,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textAlign: TextAlign.right,
    );
    p.layout(maxWidth: width);
    final ok = p.computeLineMetrics().length <= 2 && p.minIntrinsicWidth <= width;
    p.dispose();
    return ok;
  }
}

class _GoalMet extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.check_circle_rounded, size: 15, color: GlassColors.mint),
      const SizedBox(width: 5),
      Flexible(child: Text('ev.today.goalMet'.tr(), style: GlassType.strong(12).copyWith(color: GlassColors.mintText))),
    ],
  );
}

/// Gün dairesi. Gün tamamlanınca (ekran görünür olduğunda) içten dolar,
/// ardından köşesinde onay işareti çizilir ve bir kez hafif titrer.
class _WeekDot extends StatelessWidget {
  final String label;
  final bool done;
  final bool today;
  final bool planned;
  const _WeekDot({required this.label, required this.done, required this.today, required this.planned});

  @override
  Widget build(BuildContext context) => GlassReveal(
    value: done ? 1 : 0,
    duration: GlassMotion.check,
    curve: Curves.linear,
    onRise: GlassHaptics.done,
    builder: (context, t) {
      final fill = Curves.easeOutCubic.transform((t / 0.55).clamp(0, 1));
      final badge = Curves.easeOutBack.transform(((t - 0.45) / 0.35).clamp(0, 1));
      final tick = Curves.easeOut.transform(((t - 0.65) / 0.35).clamp(0, 1));
      return SizedBox.square(
        dimension: TodayWeek._dot,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    today
                        ? Border.all(color: GlassColors.mint, width: 2)
                        : planned && !done
                        ? Border.all(color: GlassColors.mint.withValues(alpha: 0.42), width: 1.5)
                        : null,
              ),
              child: const SizedBox.expand(),
            ),
            if (fill > 0)
              Transform.scale(
                scale: 0.3 + 0.7 * fill,
                child: Opacity(
                  opacity: fill,
                  child: const DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: GlassColors.mint), child: SizedBox.expand()),
                ),
              ),
            // Onay rozeti harfin üstüne binmesin.
            Transform.translate(
              offset: Offset(-1.5, -1.5) * badge.clamp(0, 1),
              child: Text(
                label,
                textScaler: TextScaler.noScaling,
                style: (done || today ? GlassType.strong(12) : EvenlyText.small).copyWith(
                  height: 1,
                  color: Color.lerp(today ? EvenlyColors.text : GlassColors.textSoft, GlassColors.onMint, fill),
                ),
              ),
            ),
            if (badge > 0)
              Positioned(
                right: -4,
                bottom: -4,
                child: Transform.scale(
                  scale: badge,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF14231C),
                      border: Border.all(color: GlassColors.mint, width: 1),
                    ),
                    child: CustomPaint(painter: GlassCheckPainter(tick, color: GlassColors.mintText, stroke: 1.7)),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

/// İlk açılış: koçla tanışma.
class TodayMeetCard extends StatelessWidget {
  final VoidCallback onTap;
  const TodayMeetCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => GlassPhotoCard(
    slot: EvenlyAssets.todayHero,
    alignment: Alignment.topCenter,
    photoAspect: 0.98,
    textFrom: 0.86,
    fadeFrom: 0.64,
    onTap: onTap,
    semanticsLabel: 'ev.onb.meetTitle'.tr(),
    text: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text('ev.onb.meetTitle'.tr(), style: GlassType.hero)),
        const SizedBox(height: 6),
        Text('ev.today.meetBody'.tr(), style: GlassType.body),
        const SizedBox(height: 18),
      ],
    ),
    actions: Padding(
      padding: const EdgeInsets.only(bottom: GlassSpace.inset),
      child: GlassButton('ev.onb.start'.tr(), icon: Icons.arrow_forward_rounded, onPressed: onTap),
    ),
  );
}

/// Etkin hazır program (yolculuk yokken günün ana görevi).
class TodayProgramCard extends StatelessWidget {
  final Program program;
  const TodayProgramCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final done = context.watch<BodyProgress>().completedFor(program.id);
    final finished = program.isPlan && done >= program.totalSessions;
    final next = finished ? program.totalSessions - 1 : done;
    final session = buildFor(context, program, next);
    final week = program.isPlan ? next ~/ program.sessionsPerWeek + 1 : 1;
    final name = program.name.of(lang);
    return GlassPhotoCard(
      slot: EvenlyAssets.program(program.id),
      alignment: EvenlyAssets.program(program.id).focal,
      onTap: () => openProgram(context, program),
      semanticsLabel: '${'ev.plan.active'.tr()}: $name',
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.plan.active'.tr(), style: GlassType.soft.copyWith(color: GlassColors.mintText)),
          const SizedBox(height: 2),
          Text(name, style: GlassType.hero),
          const SizedBox(height: 4),
          Text(
            finished ? 'ev.plan.finished'.tr() : 'ev.plan.weekSession'.tr(args: ['$week', '${program.weeks}', session.title.of(lang)]),
            style: GlassType.body,
          ),
          if (!finished) CoachAvailableTag(exercises: session.items.map((i) => i.exercise)),
          const SizedBox(height: 16),
        ],
      ),
      actions: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassButton(
            finished ? 'ev.plan.repeat'.tr() : 'ev.common.previewStart'.tr(),
            icon: Icons.play_arrow_rounded,
            onPressed: () => openSession(context, program, next),
          ),
          const SizedBox(height: 18),
          IgnorePointer(
            child: Column(
              children: [
                GlassTrack(value: program.totalSessions == 0 ? 0 : done / program.totalSessions),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text('ev.plan.sessionsDone'.tr(args: ['$done', '${program.totalSessions}']), style: GlassType.soft),
                      Text(minutesLabel(session.totalMinutes), style: GlassType.strong(13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

/// Öneri: henüz program seçilmemişken.
class TodaySuggestedCard extends StatelessWidget {
  final Program program;
  const TodaySuggestedCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final name = program.name.of(evLang(context));
    final s = buildFor(context, program, 0);
    final rest = [
      if (program.isPlan) 'ev.unit.weeks'.tr(args: ['${program.weeks}']),
      levelLabel(program.level),
    ].join(' · ');
    return GlassPhotoCard(
      slot: EvenlyAssets.program(program.id),
      alignment: EvenlyAssets.program(program.id).focal,
      onTap: () => openProgram(context, program),
      semanticsLabel: '${'ev.today.suggested'.tr()}: $name',
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.today.suggested'.tr(), style: GlassType.soft.copyWith(color: GlassColors.mintText)),
          const SizedBox(height: 2),
          Text(name, style: GlassType.hero),
          const SizedBox(height: 6),
          GlassMeta(strong: minutesLabel(s.totalMinutes), rest: rest),
          CoachAvailableTag(exercises: s.items.map((i) => i.exercise)),
          const SizedBox(height: 16),
        ],
      ),
      actions: Padding(
        padding: const EdgeInsets.only(bottom: GlassSpace.inset),
        child: GlassButton('ev.plan.viewProgram'.tr(), icon: Icons.arrow_forward_rounded, onPressed: () => openProgram(context, program)),
      ),
    );
  }
}

/// Fotoğrafsız durumlar: dinlenme, yarım seans, tamamlanan gün, kontrol testi.
class TodayStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  /// true: kontrol testi (amber).
  final bool amber;

  /// true: simge yerine çizilerek gelen onay işareti.
  final bool done;
  final Widget? primary;
  final List<Widget> secondary;
  const TodayStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.amber = false,
    this.done = false,
    this.primary,
    this.secondary = const [],
  });

  @override
  Widget build(BuildContext context) {
    final accent = amber ? GlassColors.amber : GlassColors.mint;
    final medal = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? accent : accent.withValues(alpha: 0.16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child:
          done
              ? GlassReveal(
                value: 1,
                from: 0,
                duration: GlassMotion.check,
                builder: (_, t) => CustomPaint(painter: GlassCheckPainter(t, color: GlassColors.onMint, stroke: 3)),
              )
              : Icon(icon, color: accent, size: 24),
    );
    return GlassPanel(
      radius: GlassSpace.radiusHero,
      tone: amber ? GlassTone.amber : GlassTone.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final heading = Text(title, style: GlassType.cardTitle);
              // Dar ekranda büyük yazı: uzun kelimeler bölünmesin diye simge üstte.
              return glassRoomy(context, c.maxWidth, 230)
                  ? Row(children: [medal, const SizedBox(width: 12), Expanded(child: heading)])
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [medal, const SizedBox(height: 10), heading]);
            },
          ),
          const SizedBox(height: 12),
          Text(body, style: GlassType.body),
          if (primary != null) ...[const SizedBox(height: 18), primary!],
          if (secondary.isNotEmpty) ...[SizedBox(height: primary == null ? 16 : 10), _pair(context)],
        ],
      ),
    );
  }

  /// İki ikincil eylem yan yana; sığmazsa alt alta.
  Widget _pair(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (secondary.length < 2 || !glassRoomy(context, c.maxWidth, 300)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, b) in secondary.indexed) ...[if (i > 0) const SizedBox(height: 8), b],
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, b) in secondary.indexed) ...[if (i > 0) const SizedBox(width: 10), Expanded(child: b)],
          ],
        ),
      );
    },
  );
}

/// Yolculukla birlikte etkin ek program: kısa satır.
class TodayExtraProgram extends StatelessWidget {
  final Program program;
  const TodayExtraProgram({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final done = context.watch<BodyProgress>().completedFor(program.id);
    return Semantics(
      button: true,
      child: GlassPanel(
        radius: GlassSpace.radiusTile,
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        onTap: () => openProgram(context, program),
        child: Row(
          children: [
            const Icon(Icons.fitness_center_rounded, color: GlassColors.mint, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'ev.today.extraProgram'.tr(args: [program.name.of(evLang(context)), '$done', '${program.totalSessions}']),
                style: GlassType.soft,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft),
          ],
        ),
      ),
    );
  }
}

class TodaySection extends StatelessWidget {
  final String title;
  final String subtitle;
  const TodaySection(this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(GlassSpace.page, GlassSpace.section, GlassSpace.page, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Semantics(header: true, child: Text(title, style: GlassType.section)), Text(subtitle, style: GlassType.soft)],
    ),
  );
}

/// Kısa mola: hareket görünen temiz fotoğraf, adı ve süresi altında.
class TodayQuickTile extends StatelessWidget {
  final Program program;
  const TodayQuickTile({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final name = program.name.of(evLang(context));
    final minutes = minutesLabel(buildFor(context, program, 0).totalMinutes);
    final g = program.goals.isEmpty ? Goal.posture : program.goals.first;
    void open() => openSession(context, program, 0);
    final br = BorderRadius.circular(GlassSpace.radiusTile);
    return Semantics(
      button: true,
      label: '$name. $minutes',
      excludeSemantics: true,
      onTap: open,
      child: SizedBox(
        width: 172,
        child: EvPressable(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: open,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 112,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      EvArt(EvenlyAssets.program(program.id), fallbackIcon: g.icon, radius: br),
                      GlassPhotoEdge(radius: br),
                      const Positioned(top: 10, right: 10, child: GlassPlayBadge()),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                Text(name, style: GlassType.strong(15).copyWith(height: 1.25)),
                const SizedBox(height: 1),
                Text(minutes, style: GlassType.soft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
