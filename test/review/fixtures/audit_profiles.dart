// Denetim profilleri ve tek değişken karşılaştırmaları (regresyon fikstürü).
//
// KURAL: P01–P23 ve 17 karşılaştırmanın DEĞERLERİ DEĞİŞTİRİLMEZ
// (docs/review/evenly_exercise_journey_audit.md bu değerlerle üretildi).
// Yeni durumlar yalnızca [edgeProfiles] listesine eklenir.
// `fixture_integrity_test.dart` sayıyı ve özeti kontrol eder.
import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';

class Profile {
  final String id, who;
  final int age;
  final List<Goal> goals;
  final Experience exp;
  final int activeDays, minutes, days;
  final Set<Equipment> eq;
  final Set<MovementPreference> prefs;
  final double? kg, target;
  const Profile(this.id, this.who, this.age, this.goals, this.exp, this.activeDays, this.minutes, this.days, this.eq, this.prefs,
      {this.kg, this.target});

  Profile copy({List<Goal>? goals, Experience? exp, int? activeDays, int? minutes, int? days, Set<Equipment>? eq, Set<MovementPreference>? prefs, String? id}) =>
      Profile(id ?? this.id, who, age, goals ?? this.goals, exp ?? this.exp, activeDays ?? this.activeDays, minutes ?? this.minutes, days ?? this.days,
          eq ?? this.eq, prefs ?? this.prefs,
          kg: kg, target: target);

  JourneyUser get user => JourneyUser(
        goals: goals,
        experience: exp,
        activeDays: activeDays,
        minutes: minutes,
        daysPerWeek: days,
        equipment: eq,
        preferences: prefs,
        weightKg: kg,
        targetWeightKg: target,
      );

  /// Özet (bütünlük testi için).
  String get signature =>
      '$id|$age|${goals.map((g) => g.name).join(">")}|${exp.name}|$activeDays|$minutes|$days|${(eq.map((e) => e.name).toList()..sort()).join(",")}|'
      '${(prefs.map((e) => e.name).toList()..sort()).join(",")}|$kg|$target';
}

const none = {Equipment.none};
const mat = {Equipment.mat};
const nj = MovementPreference.noJumping, nf = MovementPreference.noFloor, q = MovementPreference.quiet;
const kf = MovementPreference.kneeFriendly, bf = MovementPreference.backFriendly;

const profiles = <Profile>[
  // 18–24
  Profile('P01', 'Üniversiteli, hiç spor yapmamış, kilo vermek istiyor', 19, [Goal.loseWeight], Experience.newcomer, 0, 20, 3, none, {}, kg: 68, target: 60),
  Profile('P02', 'Düzenli spor yapan, kas hedefli, dambıllı', 22, [Goal.buildMuscle], Experience.regular, 3, 45, 4, {Equipment.dumbbell, Equipment.mat}, {}),
  Profile('P03', 'Esneklik + duruş, matı var, ara vermiş', 23, [Goal.flexibility, Goal.posture], Experience.returning, 1, 15, 3, mat, {}),
  Profile('P04', 'Kondisyon + kilo, deneyimli, ekipmansız, 5 gün', 24, [Goal.conditioning, Goal.loseWeight], Experience.regular, 3, 30, 5, none, {}, kg: 80, target: 74),
  Profile('P05', 'Yurtta kalan, sessiz olmalı, günde 10 dk', 21, [Goal.posture], Experience.newcomer, 0, 10, 2, none, {q}),
  // 25–34
  Profile('P06', 'Masa başı, duruş + esneklik, sandalye, 10 dk × 5 gün', 27, [Goal.posture, Goal.flexibility], Experience.newcomer, 0, 10, 5, {Equipment.chair}, {}),
  Profile('P07', 'Deneyimli, kas + kilo, dambıl + halter', 29, [Goal.buildMuscle, Goal.loseWeight], Experience.regular, 3, 30, 4, {Equipment.dumbbell, Equipment.barbell, Equipment.mat}, {}, kg: 72, target: 66),
  Profile('P08', 'Yeniden başlayan, fazla kilolu, diz hassas, zıplamasız', 31, [Goal.loseWeight], Experience.returning, 1, 20, 3, none, {nj, kf}, kg: 98, target: 85),
  Profile('P09', 'Yeni başlayan, denge hedefi, ekipmansız', 33, [Goal.balance], Experience.newcomer, 0, 15, 3, none, {}),
  Profile('P10', 'Koşucu, kondisyon, 45 dk × 6 gün, mat + bant', 34, [Goal.conditioning], Experience.regular, 3, 45, 6, {Equipment.mat, Equipment.band}, {}),
  // 35–44
  Profile('P11', 'Ara vermiş, kas hedefi, dambıl, bel hassas', 36, [Goal.buildMuscle], Experience.returning, 1, 20, 3, {Equipment.dumbbell}, {bf}),
  Profile('P12', 'Yeni başlayan, kilo + duruş, yere inmek istemiyor', 38, [Goal.loseWeight, Goal.posture], Experience.newcomer, 0, 10, 3, none, {nf}, kg: 82, target: 70),
  Profile('P13', 'Deneyimli, 3 hedef, dambıl + mat + bant', 40, [Goal.buildMuscle, Goal.conditioning, Goal.flexibility], Experience.regular, 3, 30, 4, {Equipment.dumbbell, Equipment.mat, Equipment.band}, {}),
  Profile('P14', 'Ara vermiş, esneklik, diz hassas, mat', 42, [Goal.flexibility], Experience.returning, 1, 15, 2, mat, {kf}),
  Profile('P15', 'Masa başı, duruş, bel hassas, sandalye + mat', 44, [Goal.posture], Experience.newcomer, 0, 20, 4, {Equipment.chair, Equipment.mat}, {bf}),
  // 45–50
  Profile('P16', 'Yeni başlayan, denge + esneklik, yere inmez, zıplamaz', 46, [Goal.balance, Goal.flexibility], Experience.newcomer, 0, 10, 3, {Equipment.chair}, {nf, nj}),
  Profile('P17', 'Yeniden başlayan, kilo + kas, diz ve bel hassas, dambıl', 48, [Goal.loseWeight, Goal.buildMuscle], Experience.returning, 1, 30, 4, {Equipment.dumbbell}, {kf, bf}, kg: 105, target: 90),
  Profile('P18', 'Yeni başlayan, duruş + denge, yer/diz/zıplama yok', 50, [Goal.posture, Goal.balance], Experience.newcomer, 0, 15, 3, none, {nf, kf, nj}),
  Profile('P19', 'Deneyimli, kondisyon, 10 dk × 6 gün, sessiz', 45, [Goal.conditioning], Experience.regular, 3, 10, 6, none, {q}),
  Profile('P20', 'Ara vermiş, kas, halter + mat, haftada 2 × 45 dk', 49, [Goal.buildMuscle], Experience.returning, 1, 45, 2, {Equipment.barbell, Equipment.mat}, {}),
  // Sınır / çelişkili
  Profile('P21', 'Yeni başlayan, 3 hedef, 10 dk × 6 gün, ekipmansız', 26, [Goal.loseWeight, Goal.conditioning, Goal.buildMuscle], Experience.newcomer, 0, 10, 6, none, {}, kg: 70, target: 65),
  Profile('P22', 'ÇELİŞKİ: "düzenli" ama hiç hareket etmiyor; tüm tercihler; kas; 10 dk × 2', 30, [Goal.buildMuscle], Experience.regular, 0, 10, 2, none, {nj, nf, q, kf, bf}),
  Profile('P23', 'ÇELİŞKİ: "yeni" ama haftada 3+ aktif; tüm ekipman; 45 dk × 6', 35, [Goal.conditioning], Experience.newcomer, 3, 45, 6,
      {Equipment.mat, Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell}, {}),
];

/// V2 için eklenen sınır durumları (P01–P23'ten ayrı).
const edgeProfiles = <Profile>[
  Profile('E01', 'Yeni başlayan, kas, diz hassas, dambıl, 30 dk × 3', 28, [Goal.buildMuscle], Experience.newcomer, 0, 30, 3, {Equipment.dumbbell}, {kf}),
  Profile('E02', 'Deneyimli, kas, bel hassas, halter + dambıl + mat, 45 dk × 4', 37, [Goal.buildMuscle], Experience.regular, 3, 45, 4, {Equipment.barbell, Equipment.dumbbell, Equipment.mat}, {bf}),
  Profile('E03', 'Yeni başlayan, 3 hedef, 10 dk × 2 (hedeflerin hepsi sığmaz)', 41, [Goal.buildMuscle, Goal.flexibility, Goal.balance], Experience.newcomer, 0, 10, 2, none, {}),
  Profile('E04', 'Yalnızca bant, duruş + kas, 20 dk × 3', 33, [Goal.posture, Goal.buildMuscle], Experience.returning, 1, 20, 3, {Equipment.band}, {}),
  Profile('E05', 'Diz + bel hassas, zıplamasız, yere inmez, kilo, 20 dk × 4', 47, [Goal.loseWeight], Experience.newcomer, 0, 20, 4, {Equipment.chair}, {kf, bf, nj, nf}, kg: 92, target: 84),
  Profile('E06', 'Deneyimli koşucu, kondisyon + kas, sessiz, 30 dk × 5', 29, [Goal.conditioning, Goal.buildMuscle], Experience.regular, 3, 30, 5, {Equipment.dumbbell, Equipment.mat}, {q}),
  Profile('E07', 'Esneklik birincil, denge ikincil, 45 dk × 2', 50, [Goal.flexibility, Goal.balance], Experience.returning, 0, 45, 2, mat, {}),
  Profile('E08', 'Kas, ekipmansız, 6 gün × 15 dk', 19, [Goal.buildMuscle], Experience.returning, 3, 15, 6, none, {}),
];

/// 17 tek değişken karşılaştırması (denetimle aynı sıra ve değerler).
const base = Profile('B', 'taban', 30, [Goal.loseWeight], Experience.newcomer, 0, 20, 3, none, {}, kg: 80, target: 72);

List<(String, Profile, Profile)> get comparisons => [
      ('deneyim newcomer → returning', base, base.copy(exp: Experience.returning)),
      ('deneyim newcomer → regular', base, base.copy(exp: Experience.regular)),
      ('şu an aktif gün 0 → 3', base, base.copy(activeDays: 3)),
      ('hedef loseWeight → conditioning', base, base.copy(goals: [Goal.conditioning])),
      ('hedef loseWeight → buildMuscle', base, base.copy(goals: [Goal.buildMuscle])),
      ('ikinci hedef ekle: loseWeight → loseWeight+flexibility', base, base.copy(goals: [Goal.loseWeight, Goal.flexibility])),
      ('ikinci hedef ekle: loseWeight → loseWeight+posture', base, base.copy(goals: [Goal.loseWeight, Goal.posture])),
      ('hedef sırası: posture>flexibility → flexibility>posture', base.copy(goals: [Goal.posture, Goal.flexibility]), base.copy(goals: [Goal.flexibility, Goal.posture])),
      ('ekipman none → mat', base, base.copy(eq: mat)),
      ('ekipman none → dumbbell', base, base.copy(eq: {Equipment.dumbbell})),
      ('ekipman mat → mat+dumbbell', base.copy(eq: mat), base.copy(eq: {Equipment.mat, Equipment.dumbbell})),
      ('süre 20 → 10 dk', base, base.copy(minutes: 10)),
      ('süre 20 → 45 dk', base, base.copy(minutes: 45)),
      ('gün 3 → 4', base, base.copy(days: 4)),
      ('tercih yok → kneeFriendly', base, base.copy(prefs: {kf})),
      ('tercih yok → noFloor', base.copy(eq: mat), base.copy(eq: mat, prefs: {nf})),
      ('posture: newcomer → regular', base.copy(goals: [Goal.posture]), base.copy(goals: [Goal.posture], exp: Experience.regular)),
    ];

/// Bilinçli olarak etkisiz kabul edilen girdiler (V2'de program değiştirmesi beklenmez).
const intentionallyInert = <String>{};

Map<String, Exercise> loadExercises() {
  final p = BodyContent.parseContent(
    File('assets/content/body/exercises.json').readAsStringSync(),
    File('assets/content/body/programs.json').readAsStringSync(),
  );
  return BodyContent.fromData(p.$1, p.$2).exercises;
}
