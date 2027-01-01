import 'dart:math' as math;

import 'body_models.dart';
import 'session_builder.dart';

/// Kart ve önizlemenin ortak sayım dili (UX V2 · D3).
///
/// [mainMoves]: ana bölümdeki farklı hareket sayısı (aynı hareket bir kez).
/// [totalItems]: ısınma ve soğuma dahil seanstaki adım sayısı.
class SessionCounts {
  final int mainMoves;
  final int totalItems;
  final int uniqueMoves;
  const SessionCounts({required this.mainMoves, required this.totalItems, required this.uniqueMoves});

  /// Ana bölüm toplamdan farklıysa ikisi ayrı gösterilir.
  bool get hasExtras => totalItems != mainMoves;
}

SessionCounts sessionCounts(BuiltSession s) {
  final main = s.items.where((i) => i.block == BlockKind.main).map((i) => i.exercise.id).toSet().length;
  return SessionCounts(
    mainMoves: main,
    totalItems: s.items.length,
    uniqueMoves: s.items.map((i) => i.exercise.id).toSet().length,
  );
}

/// Tanışmada hazır seçili gelen süre (K-60). Haftalık kas setleri 45 dakikaya rahat sığar;
/// hiç hareket etmeyenin ilk haftaları 30 dakikada dolar. İki hedef seçildiyse çok isteyeninki
/// gelir: önce "Daha dik dur", sonra "Kas geliştir" diyene 20 dakika yetmez (K-68).
int suggestedMinutes(Iterable<Goal> goals, int? activeDays) => goals.fold(20, (m, g) => math.max(m, switch (g) {
      Goal.buildMuscle => activeDays == 0 ? 30 : 45,
      Goal.loseWeight || Goal.conditioning => 30,
      _ => 20,
    }));

/// Seansın içerik ve doz imzası: aynı imzalı iki seçenek aynı seanstır.
String sessionSignature(BuiltSession s) =>
    s.items.map((i) => '${i.exercise.id}:${i.block.name}:${i.sets}x${i.dosage.type.name}${i.dosage.amount}${i.dosage.perSide ? 's' : ''}').join('|');

/// Uzunluk seçeneklerinden biri. [lengths] aynı seansı veren seçeneklerdir
/// (birleştirilmiş); [rep] seçimde kullanılan temsilcidir.
class LengthChoice {
  final SessionLength rep;
  final List<SessionLength> lengths;
  final BuiltSession session;

  /// Dakikası başka bir seçenekle aynı ama içeriği farklıysa farkın türü:
  /// 'sets' (daha çok set), 'moves' (daha çok hareket) ya da 'dosage'.
  final String? sameMinutesDiff;
  const LengthChoice({required this.rep, required this.lengths, required this.session, this.sameMinutesDiff});
}

/// Aynı içerik ve dozu veren seçenekleri birleştirir (D4). Sıra korunur;
/// temsilci, gruptaki ilk (en kısa) seçenektir — güvenlik sınırını aşmaz.
List<LengthChoice> distinctLengths(Map<SessionLength, BuiltSession> sessions) {
  final groups = <String, List<SessionLength>>{};
  for (final l in SessionLength.values) {
    final s = sessions[l];
    if (s == null) continue;
    groups.putIfAbsent(sessionSignature(s), () => []).add(l);
  }
  final reps = [for (final g in groups.values) g.first];
  return [
    for (final g in groups.values)
      LengthChoice(
        rep: g.first,
        lengths: g,
        session: sessions[g.first]!,
        sameMinutesDiff: _diffAgainstSameMinutes(g.first, reps, sessions),
      ),
  ];
}

String? _diffAgainstSameMinutes(SessionLength l, List<SessionLength> reps, Map<SessionLength, BuiltSession> sessions) {
  final s = sessions[l]!;
  // Yalnız daha kısa bir seçenekle aynı dakikadaysa, bu seçeneğin farkını söyle.
  for (final o in reps) {
    if (o.index >= l.index) continue;
    final other = sessions[o]!;
    if (other.totalMinutes != s.totalMinutes) continue;
    final a = sessionCounts(other), b = sessionCounts(s);
    if (b.uniqueMoves != a.uniqueMoves || b.totalItems != a.totalItems) return 'moves';
    final setsA = other.items.fold<int>(0, (t, i) => t + i.sets);
    final setsB = s.items.fold<int>(0, (t, i) => t + i.sets);
    if (setsA != setsB) return 'sets';
    return 'dosage';
  }
  return null;
}

/// Seçili uzunluk birleştirilmiş bir gruptaysa grubun temsilcisi.
SessionLength resolveLength(List<LengthChoice> choices, SessionLength selected) {
  for (final c in choices) {
    if (c.lengths.contains(selected)) return c.rep;
  }
  return choices.isEmpty ? selected : choices.first.rep;
}
