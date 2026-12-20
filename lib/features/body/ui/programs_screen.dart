import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';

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
    final profile = context.watch<BodyProfile>();
    final goalOrder = [...profile.goals, ...Goal.values.where((g) => !profile.goals.contains(g))];
    return EvPage(
      title: 'ev.body.morePrograms'.tr(),
      child: ContentGate(builder: (content) {
        final plans = (_goal == null ? content.plans : content.programsFor(_goal!).where((p) => p.isPlan).toList())
          ..sort((a, b) {
            final ga = content.gearOk(a, profile.equipment) ? 0 : 1;
            final gb = content.gearOk(b, profile.equipment) ? 0 : 1;
            return ga != gb ? ga.compareTo(gb) : a.level.compareTo(b.level);
          });
        final cardH = programCardHeight(context);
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
              Padding(padding: const EdgeInsets.all(32), child: Text('ev.body.noPrograms'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center)),
            for (final p in plans)
              Padding(
                padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 0, EvenlySpace.page, 12),
                child: LayoutBuilder(
                  builder: (context, c) => SizedBox(height: cardH, child: ProgramCard(program: p, width: c.maxWidth)),
                ),
              ),
          ],
        );
      }),
    );
  }
}
