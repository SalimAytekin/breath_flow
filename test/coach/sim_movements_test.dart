import 'dart:math' as math;

import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/rep_patterns.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sim/body3d.dart';
import 'sim/motions.dart';
import 'sim/run_sim.dart';

/// Her kameralı hareket, üç boyutlu iskeletle uçtan uca denenir: doğru yapılan
/// tekrarlar tam sayılmalı, yarım yapılan ve duran kişi sayılmamalı, doğru
/// yapana form uyarısı verilmemeli, yanlış yapana doğru uyarı verilmeli.
///
/// Gerçek kişi verisi değildir; telefonla denemenin yerini tutmaz. Kapsamı:
/// kamera açısı, uzaklık, telefon yüksekliği, vücut ölçüsü, düşük ışık, hız.
double _near(MovementSpec s, Motion m) => simulate(s, m, reps: 1).cam.distance;

typedef _Run = SimResult Function(MovementSpec s, Motion m, double amp);
const _heavy = Build(trunk: .54, thigh: .40, shin: .39, upper: .28, fore: .245, shoulders: .42, hips: .26);
const _long = Build(trunk: .48, thigh: .48, shin: .46, upper: .32, fore: .28);

final _conditions = <String, _Run>{
  'en yakın': (s, m, a) => simulate(s, m, amp: a),
  'öbür tarafı dönük': (s, m, a) => simulate(s, m, amp: a, otherSide: true, azOff: m.az == 0 ? 5 : 0),
  '15° dönük': (s, m, a) => simulate(s, m, amp: a, azOff: 15),
  '-15° dönük': (s, m, a) => simulate(s, m, amp: a, azOff: -15),
  '1,2 m uzakta': (s, m, a) => simulate(s, m, amp: a, distance: _near(s, m) + 1.2),
  'telefon yüksekte': (s, m, a) => simulate(s, m, amp: a, height: m.height < .6 ? .6 : .9, distance: math.max(2, _near(s, m))),
  'telefon yerde': (s, m, a) => simulate(s, m, amp: a, height: .2),
  'geniş gövde': (s, m, a) => simulate(s, m, amp: a, build: _heavy),
  'uzun uzuv': (s, m, a) => simulate(s, m, amp: a, build: _long),
  'örtülen taraf + titreşim': (s, m, a) => simulate(s, m, amp: a, farVis: .42, noise: .006, seed: 3),
  '12 kare/sn, yavaş': (s, m, a) => simulate(s, m, amp: a, fps: 12, speed: .7),
  '30 kare/sn, hızlı': (s, m, a) => simulate(s, m, amp: a, fps: 30, speed: 1.3),
};

/// Yarım tekrarın bu koşulda ayırt edilemediği, kabul edilen durumlar: telefon
/// yerdeyken kameraya uzanan kollar olduğundan yüksek görünür.
const _partialBlind = {
  ('telefon yerde', 'ytw_raise'),
  ('telefon yerde', 'pallof_press'),
  ('uzun uzuv', 'band_pull_apart'),
};

/// Benzetimi olmayanlar: gözle görülmeyecek kadar küçük ya da rehberli hareketler.
const _notSimulated = {'chin_tuck', 'pelvic_tilt', 'standing_pelvic_tilt', 'ankle_circles'};

/// Yalnız kadrajda olduğu izlenen (bilerek ölçülmeyen) hareketler.
bool _presenceOnly(MovementSpec s) => s.pattern is HoldPattern && s.pattern.metric == 'tracked';

/// Hata sayılmalı ve (güvenilir kuralsa) sesle söylenmeli.
void _warned(SimResult r, String fault) {
  expect(r.summary.faultCounts.keys, contains(fault), reason: '${r.summary.faultCounts} ${r.issues} ${r.reps}');
  if (!r.summary.lowConfidenceFaults.contains(fault)) expect(r.spoken.map((c) => c.key), contains(fault), reason: '${r.spoken}');
}

void main() {
  test('kameralı her hareketin benzetimi var', () {
    expect(CoachSpecs.all.keys.toSet().difference(motions.keys.toSet()), _notSimulated);
    expect(motions.keys.toSet().difference(CoachSpecs.all.keys.toSet()), isEmpty);
  });

  group('doğru yapılan hareket sayılır, yarım yapılan sayılmaz, uyarı çıkmaz:', () {
    for (final c in _conditions.entries) {
      test(c.key, () {
        final wrong = <String>[];
        for (final e in motions.entries) {
          final s = CoachSpecs.all[e.key]!, m = e.value;
          final r = c.value(s, m, 1);
          final d = r.a.detector;
          switch (d) {
            case HoldDetector():
              if (d.heldMs < (m.isHold ? 6500 : 3000)) wrong.add('${e.key}: ${d.heldMs} ms tutuş, ${r.issues}');
            case ActivityDetector():
              final whole = (m.go + m.hold + m.back + m.rest) * 5 / (c.key.contains('hızlı') ? 1.3 : 1);
              if (d.movingMs < whole * .65) wrong.add('${e.key}: ${d.movingMs}/${whole.round()} ms hareket, ${r.issues}');
            default:
              // Boyun yana eğmede bir tekrar iki taraftır.
              final want = e.key == 'neck_side_bend' ? 2 : 5;
              if (d.reps != want) wrong.add('${e.key}: ${d.reps}/$want, ${r.issues} ${r.summary.rejectedReps}');
              if (m.partial > 0 && !_partialBlind.contains((c.key, e.key))) {
                final p = c.value(s, m, m.partial);
                if (p.reps > 0) wrong.add('${e.key}: yarım tekrar ${p.reps} kez sayıldı');
              }
          }
          if (r.summary.faultCounts.isNotEmpty) wrong.add('${e.key}: doğru yapana uyarı ${r.summary.faultCounts}');
        }
        expect(wrong, isEmpty);
      });
    }
  });

  test('başlangıçta duran kişiye tekrar ya da hareket yazılmaz', () {
    final wrong = <String>[];
    for (final e in motions.entries) {
      final s = CoachSpecs.all[e.key]!, m = e.value;
      final r = simulate(s, Motion(m.start, m.start, pin: m.pin, az: m.az, height: m.height, go: 2000, back: 2000), noise: .004, distance: _near(s, m));
      final d = r.a.detector;
      if (r.activeAt < 0) wrong.add('${e.key}: başlamadı ${r.issues}');
      if (d.reps > 0) wrong.add('${e.key}: ${d.reps}');
      if (d is ActivityDetector && d.movingMs > 0) wrong.add('${e.key}: ${d.movingMs} ms');
    }
    expect(wrong, isEmpty);
  });

  test('yerde yapılan hareket ayakta duran kişiyle ne başlar ne sayar', () {
    const standing = ['squat', 'pick_up_hinge', 'dumbbell_biceps_curl', 'march_in_place', 'dumbbell_shoulder_press'];
    final wrong = <String>[];
    for (final e in motions.entries.where((e) => e.value.floor)) {
      final s = CoachSpecs.all[e.key]!, m = e.value;
      for (final o in standing) {
        final x = motions[o]!;
        final r = simulate(s, Motion(x.start, x.target, pin: x.pin, az: m.az, height: m.height, alternate: x.alternate, go: x.go, hold: x.hold, back: x.back, rest: x.rest));
        final d = r.a.detector;
        if (d.reps > 0 || (d is HoldDetector && d.heldMs > 500 && !_presenceOnly(s))) wrong.add('${e.key} ← $o');
      }
    }
    expect(wrong, isEmpty);
  });

  test('yerde yatarak dinlenmek plank süresi sayılmaz', () {
    for (final id in ['plank', 'incline_plank']) {
      for (final lying in ['superman', 'leg_raise']) {
        final p = motions[lying]!.start;
        final r = simulate(CoachSpecs.all[id]!, Motion(p, p, height: .3, isHold: true));
        expect((r.a.detector as HoldDetector).heldMs, 0, reason: '$id ← $lying');
      }
    }
  });

  group('yanlış yapana doğru uyarı:', () {
    final arms = <String, double>{'ua': 80, 'fa': 85, 'uaa': 5};
    P plank(double t, double th) => pose({'t': t, 'th': th, 'sn': th, 'ua': 0, 'fa': 88});
    P high(double t, double th, double bend) =>
        pose({'t': t + bend * .2, 'th': th - bend * .2, 'sn': th - bend * .2, 'ua': -bend * .55, 'fa': bend * .45, 'uaa': 6 + bend * .2, 'faa': -bend * .1});
    final rows = <(String hareket, String uyari, String aciklama, P Function(P) bozuk)>[];
    void add(String id, String fault, String what, P Function(P p) f) => rows.add((id, fault, what, f));
    P Function(P) plus(P d) => (p) => {...pose(p), for (final e in pose(d).entries) e.key: (pose(p)[e.key] ?? 0) + e.value};

    add('squat', 'chestUp', 'gövde öne kapanıyor', (p) => {...pose(p), 't': pose(p)['t']! * 1.75});
    add('goblet_squat', 'chestUp', 'gövde öne kapanıyor', (p) => {...pose(p), 't': pose(p)['t']! * 1.9});
    add('barbell_curl', 'elbowsStill', 'dirsek öne kaçıyor', (p) => {...pose(p), 'lua': pose(p)['lfa']! * .35, 'rua': pose(p)['rfa']! * .35});
    add('dumbbell_biceps_curl', 'noSwing', 'bel savruluyor', (p) => {...pose(p), 't': 2 - pose(p)['lfa']! * .16});
    add('dumbbell_lateral_raise', 'noHigher', 'omuz hizasını aşıyor', (p) => {...pose(p), 'luaa': pose(p)['luaa']! * 1.45, 'ruaa': pose(p)['ruaa']! * 1.45, 'lfaa': pose(p)['lfaa']! * 1.45, 'rfaa': pose(p)['rfaa']! * 1.45});
    add('dumbbell_lateral_raise', 'shoulderHike', 'omuz kulağa kalkıyor', (p) => {...pose(p), 'lshr': pose(p)['luaa']! * .0009, 'rshr': pose(p)['ruaa']! * .0009});
    add('dumbbell_shoulder_press', 'noLean', 'yana yatıyor', plus({'ts': 15}));
    add('farmer_carry_march', 'noLean', 'yana yatıyor', plus({'ts': 14}));
    add('reverse_lunge', 'torsoUpright', 'gövde öne devriliyor', (p) => {...pose(p), 't': 2 + (pose(p)['lth']! - 1) * .55});
    for (final (id, fault, what, f) in rows) {
      test('$id · $what', () {
        final r = simulate(CoachSpecs.all[id]!, motions[id]!, tweak: f);
        _warned(r, fault);
      });
    }

    void poses(String id, String fault, String what, Motion m) {
      test('$id · $what', () {
        final r = simulate(CoachSpecs.all[id]!, m);
        _warned(r, fault);
      });
    }

    poses('squat', 'heelsDown', 'topuk kalkıyor', Motion(stand, pose(squatPose(100, arms: arms), {'heel': 35, 'dz': .06})));
    poses('dumbbell_rdl', 'hipsBack', 'dizden çömeliyor', Motion(stand, hinge(50, knee: 80)));
    poses('plank', 'hipsSag', 'kalça sarkıyor', Motion(plank(82, -82), plank(68, -97), height: .3, isHold: true));
    poses('plank', 'hipsPike', 'kalça havada', Motion(plank(82, -82), plank(100, -58), height: .3, isHold: true));
    poses('push_up', 'hipsSag', 'kalça sarkıyor', Motion(high(68, -68, 0), high(56, -82, 90), height: .3));
    poses('barbell_row', 'stayHinged', 'doğrularak çekiyor', Motion(pose(hinge(48), {'ua': 5, 'fa': 5}), pose(hinge(12), {'ua': -50, 'fa': 40}), hold: 900));
    poses('chair_dip', 'notDeeper', 'fazla iniyor', Motion(motions['chair_dip']!.start, pose({'t': 6, 'th': 100, 'sn': 0, 'ua': -100, 'fa': 20}), height: .5));
    poses('sit_to_stand', 'standTallHips', 'tam dikleşmiyor', Motion(motions['sit_to_stand']!.start, pose(stand, {'t': 38, 'th': 6}), hold: 900, go: 1100, back: 1300));
    poses('neck_side_bend', 'noTurn', 'başını çeviriyor', Motion(motions['neck_side_bend']!.start, pose(motions['neck_side_bend']!.start, {'hti': 26, 'hy': 40}), az: 0, alternate: true, hold: 2400));
  });
}
