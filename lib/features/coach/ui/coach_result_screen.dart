import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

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
          const SizedBox(height: 18),
          if (!enough)
            EvCard(child: Text('ev.result.notEnough'.tr(), style: EvenlyText.body))
          else ...[
            // Eşit yükseklikte iki sütunlu ızgara (F12); kutularda yalnız değer ve ad.
            _StatGrid(stats: [
              _Stat(label: 'ev.result.reps'.tr(), value: '${s.reps}', color: EvenlyColors.move),
              _Stat(label: 'ev.result.duration'.tr(), value: _dur(s.durationMs)),
              if (s.partialAttempts > 0) _Stat(label: 'ev.result.partials'.tr(), value: '${s.partialAttempts}', color: EvenlyColors.breath),
              _Stat(label: 'ev.result.tracking'.tr(), value: context.percent(s.trackingCoverage)),
            ]),
            const SizedBox(height: 8),
            Text('${'ev.result.tracking'.tr()}: ${'ev.result.trackingNote'.tr()}', style: EvenlyText.small),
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

/// İstatistik kutuları: iki sütun, TÜM kutular aynı yükseklikte (F12).
/// Her kutunun ad alanı, diğer adların görünmez kopyalarını da taşır; böylece
/// yükseklik en uzun ada göre belirlenir (dil ve yazı ölçeği değişse de).
/// Tek kalan kutu yarım genişlikte kalır (ızgara bozulmaz).
class _StatGrid extends StatelessWidget {
  final List<_Stat> stats;
  const _StatGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final labels = [for (final s in stats) s.label];
    Widget cell(int i) => i < stats.length ? _StatBox(stat: stats[i], allLabels: labels) : const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < stats.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: EvenlySpace.gap));
      rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: cell(i)),
        const SizedBox(width: EvenlySpace.gap),
        Expanded(child: cell(i + 1)),
      ]));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

class _Stat {
  final String label;
  final String value;
  final Color color;
  const _Stat({required this.label, required this.value, this.color = EvenlyColors.text});
}

class _StatBox extends StatelessWidget {
  final _Stat stat;
  final List<String> allLabels;
  const _StatBox({required this.stat, required this.allLabels});

  @override
  Widget build(BuildContext context) => EvCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(stat.value, style: EvenlyText.title.copyWith(color: stat.color), maxLines: 1),
          ),
          const SizedBox(height: 4),
          Stack(children: [
            for (final l in allLabels)
              if (l != stat.label) ExcludeSemantics(child: Opacity(opacity: 0, child: Text(l, style: EvenlyText.caption))),
            Text(stat.label, style: EvenlyText.caption),
          ]),
        ]),
      );
}
