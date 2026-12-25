import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../utils/locale_format.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../body/domain/body_models.dart';
import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';

/// Kamera seansı sonucu. Yalnızca motorun gerçekten ölçtüğü değerler
/// gösterilir; ölçülmeyen şey için sayı uydurulmaz ve "doğruluk yüzdesi" yoktur.
class CoachResultScreen extends StatelessWidget {
  final Exercise exercise;
  final MovementSpec spec;
  final MovementSummary summary;
  final bool beta;
  const CoachResultScreen({super.key, required this.exercise, required this.spec, required this.summary, this.beta = true});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final hold = spec.pattern is HoldPattern;
    final main = hold ? s.heldMs ~/ 1000 : s.reps;
    // Yeterince izlenmediyse sayı öne çıkarılmaz ve "sorun görülmedi" denmez.
    final weak = s.activeMs <= 3000 || (main == 0 && s.trackingCoverage < 0.6);
    final seconds = (s.durationMs / 1000).round();
    final romKey = spec.romLabelKey;
    return EvPage(
      title: 'ev.result.title'.tr(),
      bottom: EvButton('ev.result.done'.tr(), onPressed: () => Navigator.maybePop(context)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(GlassSpace.page, 4, GlassSpace.page, 28),
        children: [
          Text(exercise.name.of(evLang(context)), style: GlassType.strong(17).copyWith(color: GlassColors.textSoft)),
          if (weak) ...[
            const SizedBox(height: 10),
            Text('ev.result.weak'.tr(), style: GlassType.hero),
            const SizedBox(height: 12),
            Text('ev.result.weakTip'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                EvCountUp(main, style: EvenlyText.counter.copyWith(fontSize: 96, color: GlassColors.mintText)),
                const SizedBox(width: 12),
                Flexible(child: Text(hold ? 'ev.result.bigHold'.tr() : countText('ev.result.bigReps', main), style: GlassType.strong(22))),
              ],
            ),
            const SizedBox(height: 14),
            _Line('ev.result.duration'.tr(), '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}'),
            _Line('ev.result.tracking'.tr(), context.percent(s.trackingCoverage)),
            if (s.partialAttempts > 0) _Line('ev.result.partials'.tr(), '${s.partialAttempts}'),
            if (s.meanRepMs != null) _Line('ev.result.tempo'.tr(), 'ev.unit.sec'.tr(args: [context.decimal(s.meanRepMs! / 1000)])),
            if (s.romMean != null) ...[
              const SizedBox(height: 26),
              Text('ev.rom.$romKey'.tr(), style: GlassType.section),
              const SizedBox(height: 6),
              _Line('ev.result.romMean'.tr(), '${s.romMean!.round()}°'),
              _Line('ev.result.romBest'.tr(), '${s.romBest!.round()}°'),
              if (s.leftPeakMean != null && s.rightPeakMean != null)
                _Line('ev.result.leftRight'.tr(), '${s.leftPeakMean!.abs().round()}° / ${s.rightPeakMean!.abs().round()}°'),
            ],
            const SizedBox(height: 26),
            Text('ev.result.faults'.tr(), style: GlassType.section),
            const SizedBox(height: 6),
            if (s.faultCounts.isEmpty)
              Text('ev.result.noFaults'.tr(), style: GlassType.body)
            else
              for (final e in s.faultCounts.entries)
                _Line('ev.fault.${e.key}'.tr(), '${e.value}×', note: s.lowConfidenceFaults.contains(e.key) ? 'ev.result.lowConfidenceTag'.tr() : null),
          ],
          const SizedBox(height: 22),
          if (beta) Text('ev.result.betaNote'.tr(), style: GlassType.soft),
        ],
      ),
    );
  }
}

/// Ölçülen tek değer: solda adı, sağda sayısı; kutu ve çizgi yok.
class _Line extends StatelessWidget {
  final String label;
  final String value;
  final String? note;
  const _Line(this.label, this.value, {this.note});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(children: [TextSpan(text: label), if (note != null) TextSpan(text: '  ·  $note', style: GlassType.soft)]),
            style: GlassType.body.copyWith(fontSize: 16),
          ),
        ),
        const SizedBox(width: 14),
        Text(value, style: GlassType.strong(18)),
      ],
    ),
  );
}
