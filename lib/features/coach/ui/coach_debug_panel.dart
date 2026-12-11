import 'package:flutter/material.dart';

import '../application/live_coach_controller.dart';
import '../engine/movement_analyzer.dart';
import '../engine/pose_frame.dart';

/// Geliştiriciye özel hata ayıklama paneli (Profil → Hakkında → sürüme 7
/// dokunuş). Kullanıcıya gösterilmez; metinler bilerek çevrilmemiştir.
///
/// Gösterir: FPS ve çıkarım süresi, model, gerekli noktaların görünürlüğü,
/// ham ve filtrelenmiş koordinatlar, metrikler (açılar), izlenen taraf,
/// kalibrasyon, tekrar fazı, tekrar/kısmi sayısı, form kuralları, son tekrar
/// kararı, takip kaybı nedeni ve son motor olayları.
class CoachDebugPanel extends StatelessWidget {
  final LiveCoachController c;
  const CoachDebugPanel({super.key, required this.c});

  static const _style = TextStyle(fontFamily: 'monospace', fontSize: 10.5, color: Colors.white, height: 1.25);

  static String _n(double? v, [int d = 1]) => v == null || v.isNaN ? '–' : v.toStringAsFixed(d);

  @override
  Widget build(BuildContext context) {
    final out = c.output;
    final dbg = out?.debug;
    final lines = <String>[
      'model ${c.activeModel?.id ?? c.model.id}${c.activeModel != null && c.activeModel != c.model ? ' (istenen ${c.model.id})' : ''} · engine $coachEngineVersion',
      'fps ${_n(c.fps)} · inference ${_n(c.inferenceMs)} ms · frames ${c.framesWithPose}/${c.framesReceived}',
      'state ${out?.state.name ?? '–'} · phase ${out?.phase ?? '–'} · reps ${out?.reps ?? 0} · partial ${out?.partials ?? 0}',
      'side ${out?.side.name ?? '–'}${dbg?.sideLocked == true ? ' (locked)' : ''} · ${c.spec.id} · view ${c.spec.view.name}',
      if (c.cameraInterrupted) 'CAMERA INTERRUPTED ${c.interruptionReason ?? ''}',
      if (c.suspended) 'SUSPENDED (background)',
      if (out?.issue != null || dbg?.lostReason != null) 'loss/issue: ${out?.issue?.name ?? ''} ${dbg?.lostReason ?? ''}',
      if (dbg?.lastRepDecision != null) 'last rep: ${dbg!.lastRepDecision}',
      if (dbg?.guard != null)
        'guard: swap ${dbg!.guard!.swapped} · held ${dbg.guard!.heldPoints} · inconsistent ${dbg.guard!.inconsistent.map((l) => l.name).join(',')} · person? ${dbg.guard!.personSuspect}',
      if (dbg != null && dbg.baseline.isNotEmpty) 'calib: ${dbg.baseline.entries.map((e) => '${e.key}=${_n(e.value)}').join(' ')}',
      if (out != null && out.metrics.isNotEmpty) 'metrics: ${out.metrics.entries.map((e) => '${e.key}=${_n(e.value)}${dbg?.metricVisibility[e.key] != null ? '(v${_n(dbg!.metricVisibility[e.key], 2)})' : ''}').join(' ')}',
      if (dbg != null)
        for (final f in dbg.faults) 'rule ${f.id}: ${f.status} ${f.metric}=${_n(f.value)} ${f.above ? '>' : '<'} ${_n(f.threshold)}',
      if (dbg != null) ..._landmarks(dbg, c.spec.requiredFor(out!.side)),
      if (dbg != null && dbg.recentEvents.isNotEmpty) 'events: ${dbg.recentEvents.map((e) => '${e.type}${e.data.isEmpty ? '' : e.data}').join(' | ')}',
      if (out?.debug == null) '(motor ayrıntısı bekleniyor)',
    ];
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(10)),
        child: Text(lines.join('\n'), style: _style),
      ),
    );
  }

  /// Gerekli noktalar: görünürlük, ham → filtrelenmiş koordinat.
  static List<String> _landmarks(AnalyzerDebug d, List<Lm> req) {
    final raw = d.raw, f = d.filtered;
    if (f == null) return const [];
    return [
      for (final l in req)
        '${l.name.padRight(14)} v${_n(f.vis(l), 2)} raw ${raw == null ? '–' : '${_n(raw.p(l).x, 3)},${_n(raw.p(l).y, 3)}'} → ${_n(f.p(l).x, 3)},${_n(f.p(l).y, 3)}',
    ];
  }
}
