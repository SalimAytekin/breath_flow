import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/body_models.dart';
import '../../features/body/ui/body_common.dart';
import '../../features/body/ui/body_labels.dart';
import '../../features/body/ui/body_tab.dart' show ActivePlanCard, openBodyOnboarding;
import '../../features/coach/application/coach_catalog.dart';
import '../assets/evenly_assets.dart';
import '../shell/evenly_shell.dart';
import '../widgets/evenly_widgets.dart';

/// Bugün: kişinin bugün yapacağı tek şeyi öne çıkarır, sonra kısa molalar,
/// AI koç ve Mind kısayolu.
class TodayTab extends StatelessWidget {
  const TodayTab({super.key});

  static const quickIds = ['desk_break', 'neck_shoulder_break', 'low_back_hips_break', 'breath_break', 'morning_opener'];

  String _greeting() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'ev.today.morning'.tr();
    if (h >= 12 && h < 18) return 'ev.today.afternoon'.tr();
    if (h >= 18 && h < 23) return 'ev.today.evening'.tr();
    return 'ev.today.night'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final scope = EvenlyShellScope.maybeOf(context);
    final locale = context.locale.toString();
    final date = DateFormat('EEEE, d MMMM', locale).format(DateTime.now());
    return EvBackground(
      child: SafeArea(
        bottom: false,
        child: ContentGate(builder: (content) {
          final profile = context.watch<BodyProfile>();
          final progress = context.watch<BodyProgress>();
          final active = progress.activeProgramId == null ? null : content.program(progress.activeProgramId!);
          final rec = active ??
              (profile.onboardingDone
                  ? content.recommend(goals: profile.goals, experience: profile.experience, minutes: profile.minutes)
                  : null);
          final quick = [for (final id in quickIds) content.program(id)].whereType<Program>().toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              EvTopBar(overline: date, title: _greeting(), onProfile: scope?.openProfile),
              Padding(
                padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 0),
                child: WeekStrip(progress: progress, goal: profile.daysPerWeek),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                child: !profile.onboardingDone
                    ? _HeroOnboarding(onTap: () => openBodyOnboarding(context))
                    : active != null
                        ? ActivePlanCard(program: active)
                        : rec != null
                            ? _Suggested(program: rec)
                            : const SizedBox.shrink(),
              ),
              EvSectionHeader('ev.today.quick'.tr()),
              SizedBox(
                // görsel + iki satır ad + süre satırı (yazı ölçeğiyle büyür)
                height: _QuickTile.imageHeight + 18 + 62 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                  itemCount: quick.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => _QuickTile(program: quick[i]),
                ),
              ),
              EvSectionHeader('ev.today.coachTitle'.tr()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                child: _CoachTeaser(content: content, onTap: () => scope?.goTab(EvenlyTabs.coach)),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
                child: EvCard(
                  color: EvenlyColors.surfaceBreath,
                  borderColor: EvenlyColors.breath.withValues(alpha: 0.25),
                  padding: const EdgeInsets.all(12),
                  onTap: () => scope?.goTab(EvenlyTabs.mind),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 76,
                        height: 76,
                        child: EvArt(EvenlyAssets.mindCard,
                            fallback: EvenlyColors.breath, fallbackIcon: Icons.spa_rounded, radius: BorderRadius.circular(14)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ev.today.mindTitle'.tr(), style: EvenlyText.subheading),
                            const SizedBox(height: 2),
                            Text('ev.today.mindSub'.tr(), style: EvenlyText.small),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, color: EvenlyColors.breath),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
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
                        style: EvenlyText.small.copyWith(
                          color: i == now.weekday - 1 ? EvenlyColors.text : EvenlyColors.textFaint,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: days[i] ? EvenlyColors.move : Colors.transparent,
                          border: Border.all(
                            color: i == now.weekday - 1 ? EvenlyColors.move : EvenlyColors.line,
                            width: i == now.weekday - 1 ? 2 : 1,
                          ),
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
    return EvPhotoCard(
      slot: EvenlyAssets.todayHero,
      imageHeight: 200,
      color: EvenlyColors.surfaceMove,
      borderColor: EvenlyColors.move.withValues(alpha: 0.3),
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.brand.tagline'.tr().toUpperCase(), style: EvenlyText.overline),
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
    return EvPhotoCard(
      slot: EvenlyAssets.program(program.id),
      imageHeight: 140,
      onTap: () => openProgram(context, program),
      color: EvenlyColors.surfaceMove,
      borderColor: EvenlyColors.move.withValues(alpha: 0.25),
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.today.suggested'.tr().toUpperCase(), style: EvenlyText.overline),
          const SizedBox(height: 6),
          Text(program.name.of(lang), style: EvenlyText.heading),
          const SizedBox(height: 4),
          Text(program.tagline.of(lang), style: EvenlyText.caption),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: EvButton('ev.plan.startPlan'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => openProgram(context, program)),
              ),
              const SizedBox(width: 12),
              EvMeta(Icons.schedule_rounded, minutesLabel(s.totalMinutes), color: EvenlyColors.textBody),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  static const imageHeight = 84.0;
  final Program program;
  const _QuickTile({required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final minutes = buildFor(context, program, 0).totalMinutes;
    final g = program.goals.isEmpty ? Goal.posture : program.goals.first;
    return SizedBox(
      width: 160,
      child: EvPhotoCard(
        slot: EvenlyAssets.program(program.id),
        imageHeight: _QuickTile.imageHeight,
        fallbackIcon: g.icon,
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
        onTap: () => openSession(context, program, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(program.name.of(lang), style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            EvMeta(Icons.schedule_rounded, minutesLabel(minutes)),
          ],
        ),
      ),
    );
  }
}

class _CoachTeaser extends StatelessWidget {
  final BodyContent content;
  final VoidCallback onTap;
  const _CoachTeaser({required this.content, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final access = context.watch<CoachAccess>();
    final catalog = CoachCatalog(content);
    final beta = catalog.tryable.length;
    return EvPhotoCard(
      slot: EvenlyAssets.coachTeaser,
      imageHeight: 140,
      onTap: onTap,
      color: const Color(0xFF1C222B),
      borderColor: EvenlyColors.coach.withValues(alpha: 0.3),
      fallback: EvenlyColors.coach,
      fallbackIcon: Icons.center_focus_strong_rounded,
      padding: const EdgeInsets.fromLTRB(18, 2, 12, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text('ev.coach.name'.tr(), style: EvenlyText.subheading, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 8),
                    EvTag('ev.camera.betaShort'.tr(), color: EvenlyColors.coach),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  beta > 0 ? 'ev.today.coachSub'.tr(args: ['${access.remaining}']) : 'ev.today.coachSubNone'.tr(),
                  style: EvenlyText.small,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: EvenlyColors.coach),
        ],
      ),
    );
  }
}

