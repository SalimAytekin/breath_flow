import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../evenly/glass/evenly_glass.dart';
import '../../../../evenly/widgets/evenly_widgets.dart';
import '../../application/body_state.dart';
import '../../domain/body_models.dart' show FigureKind;
import '../../domain/body_regions.dart';
import 'figure_pack.dart';
import 'figure_zone.dart';
import 'region_figure.dart';

typedef Worked = ({List<BodyRegion> direct, List<BodyRegion> helped});

/// Antrenman sonunda bugün çalışan bölgeler vücutta sırayla parlar: önce önü, varsa arkası,
/// sonra yeniden önü. Yardım edenler sönük kalır. Kişi dokununca kendiliğinden dönmez.
class WorkedFigure extends StatefulWidget {
  final Worked worked;
  final ValueChanged<BodyRegion> onTap;
  const WorkedFigure({super.key, required this.worked, required this.onTap});

  @override
  State<WorkedFigure> createState() => _WorkedFigureState();
}

class _WorkedFigureState extends State<WorkedFigure> {
  static const _helped = 0.4;

  final _lit = <BodyRegion, double>{};
  bool _back = false;
  Timer? _next;
  bool _started = false;

  static bool _behind(BodyRegion r) => FigureZone.of(r).behind;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final (:direct, :helped) = widget.worked;
    final front = direct.where((r) => !_behind(r)).toList(), back = direct.where(_behind).toList();
    if (evReduceMotion(context)) {
      _light(direct, helped);
      _back = front.isEmpty;
      return;
    }
    final steps = <(int, VoidCallback)>[
      for (final r in front) (r == front.first ? 700 : 520, () => _light([r])),
      if (back.isNotEmpty) (front.isEmpty ? 500 : 1000, () => _back = true),
      for (final r in back) (r == back.first ? 1150 : 520, () => _light([r])),
      (520, () => _light(const [], helped)),
      if (front.isNotEmpty && back.isNotEmpty) (1300, () => _back = false),
    ];
    void run(int i) {
      if (i >= steps.length) return;
      _next = Timer(Duration(milliseconds: steps[i].$1), () {
        setState(steps[i].$2);
        run(i + 1);
      });
    }

    FigurePack.of(FigureKind.of(context.read<BodyProfile>().sex)).then((_) => mounted ? run(0) : null, onError: (Object _) {});
  }

  void _light(List<BodyRegion> direct, [List<BodyRegion> helped = const []]) {
    if (direct.isNotEmpty && !evReduceMotion(context)) HapticFeedback.selectionClick();
    for (final r in direct) {
      _lit[r] = 1;
    }
    for (final r in helped) {
      _lit[r] = _helped;
    }
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RegionFigure(
    selected: const [],
    light: Map.of(_lit),
    regions: [for (final r in BodyRegion.values) if (_lit[r] == 1) r],
    back: _back,
    flare: true,
    tall: 0.54,
    onTap: widget.onTap,
    plain: (_) => const SizedBox.shrink(),
  );
}

/// "Bugün göğsün ve triceps'in çalıştı. Omuzların yardım etti."
class WorkedText extends StatelessWidget {
  final Worked worked;
  const WorkedText(this.worked, {super.key});

  static const _named = 4, _helpers = 3;

  static String _list(List<BodyRegion> r) {
    final n = [for (final x in r) 'ev.summary.workedRegion.${x.name}'.tr()];
    if (n.length == 1) return n.single;
    // İspanyolcada "i" ile başlayan addan önce "y" yerine "e" gelir.
    final and = 'ev.summary.workedAnd'.tr(), last = n.removeLast();
    return '${n.join(', ')}${and == ' y ' && last.startsWith('i') ? ' e ' : and}$last';
  }

  static List<String> lines(Worked w) {
    final names = _list(w.direct), few = w.direct.length <= _named;
    final help = few && w.helped.isNotEmpty && w.helped.length <= _helpers ? 'ev.summary.workedHelp'.tr(args: [_list(w.helped)]) : null;
    return [
      few ? 'ev.summary.worked'.tr(args: [names]) : 'ev.summary.workedMany'.tr(args: ['${w.direct.length}']),
      if (help != null) help[0].toUpperCase() + help.substring(1),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = lines(worked);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(l.first, style: GlassType.strong(18).copyWith(color: GlassColors.mintText, height: 1.3)), if (l.length > 1) Text(l[1], style: GlassType.body)],
      ),
    );
  }
}
