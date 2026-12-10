/// Ara verme, uyarlanabilir toparlanma ve kontrol testi kapısı (plan §4.10; K-28–K-31).
library;

import '../checkpoint.dart';
import 'capacity.dart';
import 'clinical_rules.dart';
import 'engine.dart';
import 'performance.dart';

class RecoveryState {
  /// Faz takviminde geri gidilen hafta (14+ gün ara, kontrol testinde gerileme).
  final int weekOffset;

  /// Bu seansın tekrar/süre çarpanı (ara sonrası).
  final double volumeFactor;

  /// Aile basamaklarında geçici kayma (−1: bir basamak aşağı).
  final int levelShift;
  final bool deload;
  final bool adaptiveDeload;

  /// Ara sonrası seans: kaç günlük aradan sonra (0: yok).
  final int gapDays;
  const RecoveryState({this.weekOffset = 0, this.volumeFactor = 1, this.levelShift = 0, this.deload = false, this.adaptiveDeload = false, this.gapDays = 0});
}

int _days(DateTime a, DateTime b) => DateTime(b.year, b.month, b.day).difference(DateTime(a.year, a.month, a.day)).inDays;

/// [index] bu seansın yolculuk sırası, [perWeek] haftalık seans sayısı.
RecoveryState recoveryFor({
  required JourneyHistory h,
  required DateTime now,
  required int index,
  required int perWeek,
  required Capacity cap,
  required int Function(int week) phaseIndexAt,
}) {
  // ── Ara olayları (seanslar arası ve son seans → bugün)
  final dates = [for (final s in h.sessions) s.at, now];
  var offset = 0;
  var lastGap = 0;
  var lastGapAt = -1; // aradan sonraki ilk seansın sırası
  for (var i = 1; i < dates.length; i++) {
    final g = _days(dates[i - 1], dates[i]);
    if (g >= ClinicalRules.gapLong) {
      offset += 2;
    } else if (g >= ClinicalRules.gapMedium) {
      offset += 1;
    }
    if (g >= ClinicalRules.gapShort) {
      lastGap = g;
      lastGapAt = i; // i. seans (0'dan) aradan sonraki ilk seanstır
    }
  }
  final k = lastGapAt < 0 ? 99 : (h.sessions.length + 1) - lastGapAt - 1; // aradan sonra yapılan seans sayısı
  var factor = 1.0;
  var shift = 0;
  if (lastGap >= ClinicalRules.gapLong) {
    factor = k < 2 ? 0.6 : (k < 4 ? 0.8 : 1.0);
    if (k < 4) shift = -1;
  } else if (lastGap >= ClinicalRules.gapMedium) {
    factor = k < 2 ? 0.7 : 1.0;
    if (k < 2) shift = -1;
  } else if (lastGap >= ClinicalRules.gapShort) {
    factor = k < 2 ? 0.8 : 1.0;
  }

  // ── Kontrol testinde gerileme: faz 2 hafta uzar (K-28)
  if (h.checkpoints.length >= 2) {
    final sorted = [...h.checkpoints]..sort((a, b) => a.at.compareTo(b.at));
    final d = Checkpoints.compare(sorted[sorted.length - 2], sorted.last);
    if (d.any((x) => x.from > 0 && -x.change / x.from >= ClinicalRules.checkpointDropShare)) offset += 2;
  }

  final rawWeek = index ~/ perWeek;
  final week = (rawWeek - offset).clamp(0, 1 << 20);
  final phase = phaseIndexAt(week);

  // ── Planlı toparlanma yalnızca yüksek yük profillerinde (K-30, K-31)
  final highLoad = (cap.tier == Tier.c2 || cap.tier == Tier.c3) && (phase == 2 || perWeek >= 4);
  final planned = highLoad && phase < 3 && week > 0 && (week + 1) % ClinicalRules.plannedDeloadEvery == 0;

  // ── Uyarlanabilir: bu haftadan önceki son seanslar. Bir toparlanma haftasından
  // sonra pencere sıfırlanır ve en az 3 hafta yeni tetikleme olmaz (süreğen hafifletme yok).
  bool adaptiveAt(int w, int sinceWeek) {
    final from = sinceWeek * perWeek, to = w * perWeek;
    final before = h.sessions.where((s) => s.index >= from && s.index < to).toList();
    if (before.length < 4) return false;
    final win = before.length > ClinicalRules.adaptiveWindow ? before.sublist(before.length - ClinicalRules.adaptiveWindow) : before;
    final hard = win.where((s) => s.effort == ItemEffort.hard).length / win.length;
    final idx = {for (final s in win) s.index};
    final logs = h.log.where((l) => idx.contains(l.index) && !l.lowEnergy).toList();
    final completion = logs.isEmpty ? 1.0 : logs.fold(0.0, (a, l) => a + (l.skipped ? 0 : l.completion.clamp(0, 1))) / logs.length;
    return hard >= ClinicalRules.adaptiveHardShare || completion < ClinicalRules.adaptiveCompletion;
  }

  var lastDeload = -99;
  var adaptive = false;
  for (var w = 1; w <= rawWeek; w++) {
    final a = w - lastDeload > 3 && adaptiveAt(w, lastDeload < 0 ? 0 : lastDeload + 1);
    if (a) lastDeload = w;
    if (w == rawWeek) adaptive = a;
  }
  return RecoveryState(
    weekOffset: offset,
    volumeFactor: factor,
    levelShift: shift,
    deload: planned || adaptive,
    adaptiveDeload: adaptive && !planned,
    gapDays: factor < 1 ? lastGap : 0,
  );
}
