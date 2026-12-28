import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/access/body_v2_access.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import '../domain/goal_programs.dart';
import '../domain/session_maker.dart' show MakerMode;
import 'body_common.dart';
import 'body_labels.dart';
import 'make_session_data.dart' show MakerModeUi;

/// Hazır antrenman programları: hedefe göre süzülür, kullanıcının ekipmanıyla
/// yapılabilenler önce. Body sekmesinin kaydırma konumundan bağımsız, doğrudan
/// açılır (Progress boş durumu ve diğer bağlantılar için).
class ProgramsScreen extends StatefulWidget {
  final Goal? initialGoal;
  const ProgramsScreen({super.key, this.initialGoal});

  static Future<void> open(BuildContext context) {
    final goals = context.read<BodyProfile>().goals;
    return Navigator.of(context).push(EvPageRoute(builder: (_) => ProgramsScreen(initialGoal: goals.isEmpty ? null : goals.first)));
  }

  @override
  State<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends State<ProgramsScreen> {
  late Goal? _goal = widget.initialGoal;

  @override
  Widget build(BuildContext context) {
    if (BodyV2Access.on) return const _GoalProgramList();
    final profile = context.watch<BodyProfile>();
    final goalOrder = [...profile.goals, ...Goal.values.where((g) => !profile.goals.contains(g))];
    return EvPage(
      title: 'ev.body.morePrograms'.tr(),
      child: ContentGate(
        builder: (content) {
          final plans =
              (_goal == null ? content.plans : content.programsFor(_goal!).where((p) => p.isPlan).toList())..sort((a, b) {
                final ga = content.gearOk(a, profile.equipment) ? 0 : 1;
                final gb = content.gearOk(b, profile.equipment) ? 0 : 1;
                return ga != gb ? ga.compareTo(gb) : a.level.compareTo(b.level);
              });
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              SizedBox(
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
              const SizedBox(height: 14),
              if (plans.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('ev.body.noPrograms'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center),
                ),
              for (final p in plans)
                Padding(padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 0, EvenlySpace.page, 26), child: _ProgramRow(program: p)),
            ],
          );
        },
      ),
    );
  }
}

/// Üç hedef kartı ve kişinin kendi başlattığı programlar (K-53).
class _GoalProgramList extends StatelessWidget {
  const _GoalProgramList();

  @override
  Widget build(BuildContext context) => EvPage(
    title: 'ev.make.programs'.tr(),
    child: ContentGate(
      builder: (content) {
        final progress = context.watch<BodyProgress>(), experience = context.watch<BodyProfile>().experience;
        final own = GoalPrograms.own(content.plans, active: progress.activeProgramId, done: progress.completedFor);
        Widget row(Widget child) => Padding(padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 0, EvenlySpace.page, 28), child: child);
        return ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 32),
          children: [
            if (own.isNotEmpty) ...[
              row(Text('ev.make.own'.tr(), style: GlassType.section)),
              for (final p in own) row(_ProgramRow(program: p)),
            ],
            for (final card in GoalPrograms.cards)
              if ([for (final id in card) content.program(id)].nonNulls.toList() case final list when list.isNotEmpty)
                row(
                  _GoalCard(
                    programs: list,
                    first: GoalPrograms.pick(list, active: progress.activeProgramId, done: progress.completedFor, experience: experience),
                  ),
                ),
          ],
        );
      },
    ),
  );
}

/// Aynı amacın seviyeleri tek kartta; seçilen seviye kartın açtığı programı belirler.
class _GoalCard extends StatefulWidget {
  final List<Program> programs;
  final Program first;
  const _GoalCard({required this.programs, required this.first});

  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard> {
  late Program _p = widget.first;

  @override
  Widget build(BuildContext context) {
    if (widget.programs.length == 1) return _ProgramRow(program: widget.programs.single);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProgramRow(program: _p, title: MakerMode.cardio.label),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final p in widget.programs) EvChip(levelLabel(p.level), selected: p.id == _p.id, onTap: () => setState(() => _p = p))],
        ),
      ],
    );
  }
}

/// Programın kendi fotoğrafı, altında adı, ne işe yaradığı ve süresi.
class _ProgramRow extends StatelessWidget {
  final Program program;

  /// Birkaç seviyeyi taşıyan kartın ortak adı.
  final String? title;
  const _ProgramRow({required this.program, this.title});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final p = program;
    final premium = context.watch<EvenlyAccess>().isPremium;
    final progress = context.watch<BodyProgress>();
    final done = progress.completedFor(p.id);
    final minutes = buildFor(context, p, done.clamp(0, p.totalSessions - 1)).totalMinutes;
    final slot = EvenlyAssets.program(p.id);
    final name = title ?? p.name.of(lang);
    final meta = [
      minutesLabel(minutes),
      if (p.isPlan) 'ev.unit.weeks'.tr(args: ['${p.weeks}']),
      if (p.isPlan) 'ev.plan.perWeekN'.tr(args: ['${p.sessionsPerWeek}']),
      levelLabel(p.level),
    ].join(' · ');
    // Kilit yalnız ilk (ücretsiz) seans yapıldıktan sonra görünür.
    final locked = p.premium && !premium && done > 0;
    return Semantics(
      button: true,
      label: '$name. $meta',
      child: GlassTouch(
        borderRadius: BorderRadius.circular(24),
        onTap: () => openProgram(context, p),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(aspectRatio: 1.9, child: SizedAssetImage(slot.path, alignment: slot.focal)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text(name, style: GlassType.cardTitle)),
                  if (!p.premium)
                    Text('ev.tag.free'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText))
                  else if (locked)
                    Icon(Icons.lock_outline_rounded, color: GlassColors.amber, size: 20, semanticLabel: 'ev.tag.premium'.tr()),
                ],
              ),
              const SizedBox(height: 2),
              Text(p.tagline.of(lang), style: GlassType.body),
              const SizedBox(height: 4),
              Text(meta, style: GlassType.soft),
              if (p.isPlan && done > 0) ...[const SizedBox(height: 10), EvProgressBar(done / p.totalSessions)],
            ],
          ),
        ),
      ),
    );
  }
}
