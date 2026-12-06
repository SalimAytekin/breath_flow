import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../evenly/theme/evenly_theme.dart';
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

  String _dur(int ms) {
    final s = (ms / 1000).round();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final lang = evLang(context);
    final enough = s.activeMs > 3000;
    final romKey = spec.romLabelKey;
    return EvPage(
      title: 'ev.result.title'.tr(),
      glow: EvenlyColors.coach,
      bottom: EvButton('ev.result.done'.tr(), onPressed: () => Navigator.maybePop(context)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 24),
        children: [
          Text(exercise.name.of(lang), style: EvenlyText.title),
          if (beta) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: EvTag('ev.live.betaBadge'.tr(), color: EvenlyColors.coach)),
          ],
          const SizedBox(height: 18),
          if (!enough)
            EvCard(child: Text('ev.result.notEnough'.tr(), style: EvenlyText.body))
          else ...[
            Row(children: [
              Expanded(child: _Stat(label: 'ev.result.reps'.tr(), value: '${s.reps}', color: EvenlyColors.move)),
              const SizedBox(width: EvenlySpace.gap),
              Expanded(child: _Stat(label: 'ev.result.duration'.tr(), value: _dur(s.durationMs))),
            ]),
            const SizedBox(height: EvenlySpace.gap),
            Row(children: [
              if (s.partialAttempts > 0) ...[
                Expanded(child: _Stat(label: 'ev.result.partials'.tr(), value: '${s.partialAttempts}', color: EvenlyColors.breath)),
                const SizedBox(width: EvenlySpace.gap),
              ],
              Expanded(child: _Stat(label: 'ev.result.tracking'.tr(), value: '${(s.trackingCoverage * 100).round()}%', note: 'ev.result.trackingNote'.tr())),
            ]),
            if (s.romMean != null) ...[
              const SizedBox(height: EvenlySpace.gap),
              EvCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ev.rom.$romKey'.tr(), style: EvenlyText.subheading),
                  const SizedBox(height: 8),
                  Text('${'ev.result.romMean'.tr()}: ${s.romMean!.round()}°   ·   ${'ev.result.romBest'.tr()}: ${s.romBest!.round()}°', style: EvenlyText.body),
                  if (s.leftPeakMean != null && s.rightPeakMean != null) ...[
                    const SizedBox(height: 6),
                    Text('${'ev.result.leftRight'.tr()}: ${s.leftPeakMean!.abs().round()}° / ${s.rightPeakMean!.abs().round()}°', style: EvenlyText.body),
                  ],
                  if (s.meanRepMs != null) ...[
                    const SizedBox(height: 6),
                    Text('${'ev.result.tempo'.tr()}: ${(s.meanRepMs! / 1000).toStringAsFixed(1)} s', style: EvenlyText.body),
                  ],
                ]),
              ),
            ],
            const SizedBox(height: EvenlySpace.section),
            EvSectionHeader('ev.result.faults'.tr()),
            const SizedBox(height: 8),
            if (s.faultCounts.isEmpty)
              Text('ev.result.noFaults'.tr(), style: EvenlyText.body)
            else
              for (final e in s.faultCounts.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: EvCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      Expanded(child: Text('ev.fault.${e.key}'.tr(), style: EvenlyText.bodyStrong)),
                      if (s.lowConfidenceFaults.contains(e.key)) ...[
                        EvTag('ev.result.lowConfidenceTag'.tr(), color: EvenlyColors.textMuted),
                        const SizedBox(width: 8),
                      ],
                      Text('×${e.value}', style: EvenlyText.number),
                    ]),
                  ),
                ),
          ],
          const SizedBox(height: 18),
          if (beta) Text('ev.result.betaNote'.tr(), style: EvenlyText.small),
          const SizedBox(height: 8),
          EvMeta(Icons.lock_outline_rounded, 'ev.coach.privacyShort'.tr()),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String? note;
  const _Stat({required this.label, required this.value, this.color = EvenlyColors.text, this.note});

  @override
  Widget build(BuildContext context) => EvCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: EvenlyText.title.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(label, style: EvenlyText.caption),
          if (note != null) ...[const SizedBox(height: 6), Text(note!, style: EvenlyText.small)],
        ]),
      );
}
