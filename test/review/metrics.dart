// Motor bağımsız program kalitesi metrikleri (plan §7.4).
//
// Güvenlik kontrolleri içerikteki alanlara değil, burada yazılı BAĞIMSIZ
// kurallara da dayanır: içerik yanlış etiketlense bile test yakalar.
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/day_types.dart' show Role;
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';

import 'fixtures/audit_profiles.dart';
import 'sim/virtual_user.dart';

/// Diz hassasiyetinde başlangıçta (ilk 4 hafta) verilmeyecek hareketler
/// (kullanıcı kararı: derin squat, sumo squat, lunge, skater step, yüksek darbe).
const kneeStartBanned = {
  'squat', 'sumo_squat', 'tempo_squat', 'goblet_squat', 'dumbbell_sumo_squat', 'wall_sit', 'jump_squat',
  'split_squat', 'reverse_lunge', 'side_lunge', 'bulgarian_split_squat', 'dumbbell_reverse_lunge', 'dumbbell_split_squat',
  'skater_step', 'skater_jump', 'dumbbell_thruster', 'floor_to_stand',
};

/// Bel hassasiyetinde hiç verilmeyecek ağır/zorlayıcı hareketler.
const backBanned = {
  'barbell_deadlift', 'barbell_row', 'barbell_rdl', 'dumbbell_rdl', 'dumbbell_single_leg_rdl', 'superman', 'bicycle_crunch', 'leg_raise',
};

const _compound = {MovementPattern.squat, MovementPattern.hinge, MovementPattern.lunge, MovementPattern.pushH, MovementPattern.pushV, MovementPattern.pullH};
const loaded = {Equipment.dumbbell, Equipment.barbell, Equipment.band};

List<BuiltItem> mainOf(JourneySession s) => s.built.block(BlockKind.main);

String familyOf(Exercise e, Map<String, Exercise> ex) {
  if (e.family != null) return e.family!;
  // Aile alanı yoksa easier/harder zincirinin kökü.
  var cur = e;
  final seen = <String>{};
  while (cur.easier != null && ex[cur.easier!] != null && seen.add(cur.id)) {
    cur = ex[cur.easier!]!;
  }
  return 'chain:${cur.id}';
}

/// Güvenlik ihlalleri: ekipman, tercih, darbe, zemin, seviye tavanı, diz/bel kuralları.
List<String> safetyViolations(Profile p, SimStep st, {required bool firstWeeks}) {
  final v = <String>[];
  final gear = {...p.eq}..removeAll(st.today.missing);
  for (final it in st.session.built.items) {
    final e = it.exercise;
    final tag = '${p.id} #${st.index} ${e.id}';
    if (!SessionBuilder.hasEquipment(e, gear)) v.add('ekipman: $tag');
    if (e.avoidFor.any(p.prefs.contains)) v.add('tercih: $tag');
    if (e.highImpact && (p.prefs.contains(nj) || p.prefs.contains(q))) v.add('zıplama: $tag');
    if (e.position == Position.floor && p.prefs.contains(nf)) v.add('zemin: $tag');
    if (firstWeeks && e.highImpact && p.exp != Experience.regular) v.add('temel fazda zıplama: $tag');
    if (firstWeeks && p.prefs.contains(kf) && kneeStartBanned.contains(e.id)) v.add('diz başlangıç: $tag');
    if (p.prefs.contains(bf) && backBanned.contains(e.id)) v.add('bel: $tag');
    if (firstWeeks && p.exp == Experience.newcomer && it.block == BlockKind.main && e.level > 1) v.add('seviye: $tag');
  }
  return v;
}

/// Ana blokta aynı aileden iki hareket.
int duplicateFamilies(JourneySession s, Map<String, Exercise> ex) {
  final seen = <String>{};
  var d = 0;
  for (final it in mainOf(s)) {
    if (!seen.add(familyOf(it.exercise, ex))) d++;
  }
  return d;
}

/// Dolgu: kuvvet seansında, seansın çok eklemli hareketlerinin bölgesiyle
/// ilgisiz yardımcı/mobilite hareketi.
int fillerCount(JourneySession s) {
  final main = mainOf(s);
  final region = <String>{for (final it in main) if (_compound.contains(it.exercise.pattern)) ...it.exercise.areas};
  if (region.length < 2) return 0;
  var n = 0;
  for (final it in main) {
    final pat = it.exercise.pattern;
    if (pat != MovementPattern.accessory && pat != MovementPattern.mobility) continue;
    if (it.exercise.areas.contains('full_body')) continue;
    if (!it.exercise.areas.any(region.contains)) n++;
  }
  return n;
}

bool isStrengthSession(JourneySession s) => mainOf(s).where((i) => _compound.contains(i.exercise.pattern)).length >= 2;
bool hasLoaded(JourneySession s) => mainOf(s).any((i) => i.exercise.equipment.any(loaded.contains));

/// Ana blok dozu: set × çalışma saniyesi toplamı (geri bildirim monotonluğu için).
/// Tekrar saniyeye çevrilir: 6 sn süren izometrik çekişle 3 sn süren squat aynı sayılmaz.
int mainVolume(JourneySession s) => mainOf(s).fold(0, (a, i) => a + workOf(i));
int workOf(BuiltItem i) => i.sets * i.dosage.amount * (i.dosage.type == DosageType.time ? 1 : i.dosage.secondsPerRep);

/// Haftalık çalışma seti (V2 hacim kuralı, `volume.dart`): birincil 1, sinerjist 0,5;
/// ısınma/soğuma, mobilite, esneme, kondisyon ve aktivasyon sayılmaz. V1 seansında
/// rol bilgisi yoktur: ana bloktaki çalışma kalıbı "accessory" rolüyle sayılır.
Map<String, double> weeklySets(Iterable<JourneySession> week) => volumeOf([
      for (final s in week)
        for (final it in mainOf(s)) (it.exercise, it.sets, s.infoFor(it.exercise.id)?.role ?? Role.accessory.name),
    ]);

/// Büyük kas grupları (hacim raporu).
String muscleGroup(String m) => switch (m) {
      'quads' => 'quads',
      'glutes' || 'glute_med' => 'glutes',
      'hamstrings' => 'hamstrings',
      'chest' => 'chest',
      'lats' || 'upper_back' || 'rear_delts' => 'back',
      'front_delts' || 'side_delts' || 'delts' => 'shoulders',
      'biceps' || 'triceps' || 'arms' || 'forearms' => 'arms',
      'abs' || 'obliques' || 'core' => 'core',
      _ => m,
    };

double jaccard(Set<String> a, Set<String> b) => a.isEmpty && b.isEmpty ? 1 : a.intersection(b).length / a.union(b).length;

String dose(BuiltItem i) {
  final d = i.dosage;
  return '${i.sets}x${d.amount}${d.type == DosageType.time ? "sn" : "tk"}${d.perSide ? "/t" : ""}';
}

String fmtSession(JourneySession s) {
  final b = StringBuffer();
  String blk(BlockKind k) => s.built.block(k).map((i) {
        final info = s.infoFor(i.exercise.id);
        final kg = info?.loadKg != null ? ' ${info!.loadKg}kg' : '';
        return '${i.exercise.id}(L${i.exercise.level} ${dose(i)} r${i.restSeconds}$kg${info != null ? " ${info.role}" : ""})';
      }).join(', ');
  b.writeln('    ${s.title.of("tr")} · hf ${s.week + 1} gün ${s.day + 1}${s.deload ? " · TOPARLANMA" : ""}${s.blockedReason != null ? " · ENGEL ${s.blockedReason}" : ""}');
  b.writeln('    ısınma: ${blk(BlockKind.warmup)}');
  b.writeln('    ana: ${blk(BlockKind.main)}');
  b.writeln('    soğuma: ${blk(BlockKind.cooldown)}');
  b.write('    süre ≈ ${(s.built.totalSeconds / 60).toStringAsFixed(1)} dk');
  if (s.notes.isNotEmpty) b.write(' · notlar: ${s.notes.join("; ")}');
  return b.toString();
}
