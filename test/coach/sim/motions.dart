import 'body3d.dart';

/// Her kameralı hareketin doğru yapılışı: başlangıç ve hedef pozisyonu, tempo,
/// telefonun yeri. Pozlar uygulamadaki anlatıma göre kuruldu.
class Motion {
  final P start, target;

  /// Başlangıçla hedef arasındaki ara pozlar (burpee gibi).
  final List<P> via;
  final Pin pin;
  final double az, height;

  /// Sağ-sol sırayla: her ikinci tekrarda hedef aynalanır.
  final bool alternate;
  final int go, hold, back, rest;

  /// Bir tekrar kaç kaldırmadan oluşur (Y-T-W: 3).
  final int cycles;

  /// Yarım tekrar oranı: sayılmamalı.
  final double partial;

  /// Tutuş: hedef pozisyonda beklenir, süre sayılır.
  final bool isHold;

  /// Hareket izleme (tekrar sayılmaz).
  final bool activity;

  /// Yerde/eğik pozisyonda yapılan hareket: ayakta duran kişi başlatamaz.
  final bool floor;

  const Motion(
    this.start,
    this.target, {
    this.via = const [],
    this.pin = Pin.ground,
    this.az = 90,
    this.height = .7,
    this.alternate = false,
    this.go = 1000,
    this.hold = 300,
    this.back = 1000,
    this.rest = 400,
    this.cycles = 1,
    this.partial = .45,
    this.isHold = false,
    this.activity = false,
    this.floor = false,
  });
}

const stand = <String, double>{'t': 2, 'th': 1, 'sn': -1, 'ua': 3, 'fa': 10, 'uaa': 6, 'faa': 3};

P squatPose(double flex, {double lean = 6, P? arms, double abd = 0}) {
  final tibia = flex * .38;
  return pose(stand, {'t': tibia + lean, 'th': flex - tibia, 'sn': -tibia, 'tha': abd, 'sna': -abd * .1, ...?arms});
}

const _armsFwd = <String, double>{'ua': 80, 'fa': 85, 'uaa': 5, 'faa': 0};
const _goblet = <String, double>{'ua': 25, 'fa': 140, 'uaa': 10, 'faa': -15};

P hinge(double hip, {double knee = 18, P? arms}) {
  final th = knee * .75;
  return pose(stand, {'t': hip, 'th': th, 'sn': th - knee, ...?arms});
}

P lunge(double depth, {double lean = 6, P? arms}) =>
    // sol önde: ön uyluk öne, baldır dik; arka uyluk geride, baldır geriye
    pose(stand, {
      't': lean,
      'lth': 20 + depth * .65,
      'lsn': 12 - depth * .16,
      'rth': -20 + depth * .15,
      'rsn': -28 - depth * .6,
      'rheel': 40,
      ...?arms,
    });

/// Yüksek plank: kollar düz, gövde [t] derece.
P highPlank({double t = 68, double bend = 0, double ua = 0}) =>
    pose({'t': t + bend * .2, 'th': -t - bend * .2, 'sn': -t - bend * .2, 'ua': ua - bend * .55, 'fa': ua + bend * .45, 'uaa': 6 + bend * .2, 'faa': -bend * .1, 'hp': -15, 'heel': 60});

const _supine = <String, double>{'t': -90, 'th': 135, 'sn': 40, 'ua': 88, 'fa': 88, 'uaa': 10};
const _supineStraight = <String, double>{'t': -90, 'th': 88, 'sn': 88, 'ua': 88, 'fa': 88, 'uaa': 10};
const _prone = <String, double>{'t': 90, 'th': -90, 'sn': -90, 'ua': 88, 'fa': 88, 'uaa': 15, 'hp': -5};
const _quad = <String, double>{'t': 80, 'th': 0, 'sn': -88, 'ua': 0, 'fa': 0, 'hp': -10};
const _sideLie = <String, double>{'t': -90, 'roll': 90, 'th': 90, 'ltha': 55, 'rtha': -55, 'sn': 90, 'lsna': -35, 'rsna': 35, 'luaa': 88, 'ruaa': -88, 'lfaa': 88, 'rfaa': -88};
const _seat = <String, double>{'t': 3, 'th': 88, 'sn': 0, 'ua': 25, 'fa': 70};
const _armsUp = <String, double>{'ua': 175, 'fa': 178, 'uaa': 12, 'faa': 5};
const _rack = <String, double>{'ua': 10, 'fa': 172, 'uaa': 35, 'faa': 0};

/// Yanlara açık kol: [d] derece yana kalkmış.
P side(double d, {double? fore}) => {'ua': 0, 'uaa': d, 'fa': 0, 'faa': fore ?? d};

final motions = <String, Motion>{
  // squat
  'squat': Motion(stand, squatPose(100, arms: _armsFwd)),
  'box_squat': Motion(stand, squatPose(88, lean: 10, arms: _armsFwd)),
  'sumo_squat': Motion(pose(stand, {'tha': 22, 'sna': 14}), pose(stand, {'t': 18, 'th': 74, 'sn': -4, 'tha': 42, 'sna': 4})),
  'dumbbell_sumo_squat': Motion(pose(stand, {'tha': 22, 'sna': 14}), pose(stand, {'t': 18, 'th': 74, 'sn': -4, 'tha': 42, 'sna': 4})),
  'tempo_squat': Motion(stand, squatPose(95, arms: _armsFwd), go: 4000, hold: 1000, back: 1500),
  'goblet_squat': Motion(pose(stand, _goblet), squatPose(98, arms: _goblet)),
  'jump_squat': Motion(stand, squatPose(80, lean: 14), go: 500, hold: 0, back: 280, rest: 350),
  'wall_sit': Motion(stand, pose(stand, {'t': 0, 'th': 85, 'sn': 0}), isHold: true),
  // lunge
  'split_squat': Motion(lunge(0), lunge(90), pin: Pin.leftAnkle),
  'dumbbell_split_squat': Motion(lunge(0), lunge(90), pin: Pin.leftAnkle),
  'reverse_lunge': Motion(stand, lunge(88), pin: Pin.leftAnkle, go: 1300, back: 1300),
  'dumbbell_reverse_lunge': Motion(stand, lunge(88), pin: Pin.leftAnkle, go: 1300, back: 1300),
  'bulgarian_split_squat': Motion(pose(lunge(5), {'rth': -25, 'rsn': -75}), pose(lunge(90), {'rth': -12, 'rsn': -100}), pin: Pin.leftAnkle),
  'side_lunge': Motion(stand, pose(stand, {'t': 25, 'lth': 62, 'ltha': 38, 'lsn': -22, 'lsna': 0, 'rtha': 42, 'rsna': 42}), pin: Pin.rightAnkle, az: 0, go: 1200, back: 1200),
  // menteşe
  'dumbbell_rdl': Motion(stand, hinge(70)),
  'barbell_rdl': Motion(stand, hinge(70)),
  'barbell_deadlift': Motion(stand, hinge(62, knee: 60)),
  'pick_up_hinge': Motion(stand, hinge(68, knee: 70)),
  'hip_hinge_drill': Motion(stand, hinge(55), hold: 400),
  'single_leg_rdl': Motion(stand, pose(hinge(70), {'rth': -65, 'rsn': -70}), pin: Pin.leftAnkle, go: 1500, back: 1500),
  'dumbbell_single_leg_rdl': Motion(stand, pose(hinge(70), {'rth': -65, 'rsn': -70}), pin: Pin.leftAnkle, go: 1500, back: 1500),
  'standing_hip_extension': Motion(pose(stand, {'t': 12, 'ua': 70, 'fa': 80}), pose(stand, {'t': 14, 'ua': 70, 'fa': 80, 'rth': -28, 'rsn': -30}), pin: Pin.leftAnkle),
  // köprü
  'glute_bridge': Motion(_supine, pose(_supine, {'t': -115, 'th': 115, 'sn': 15}), height: .3, floor: true, hold: 800),
  'dumbbell_glute_bridge': Motion(_supine, pose(_supine, {'t': -115, 'th': 115, 'sn': 15}), height: .3, floor: true, hold: 800),
  'barbell_glute_bridge': Motion(_supine, pose(_supine, {'t': -115, 'th': 115, 'sn': 15}), height: .3, floor: true, hold: 800),
  'single_leg_glute_bridge':
      Motion(pose(_supine, {'rsn': 135}), pose(_supine, {'t': -113, 'th': 113, 'lsn': 15, 'rsn': 113}), height: .3, floor: true, hold: 500),
  'superman': Motion(_prone, pose(_prone, {'t': 78, 'th': -103, 'sn': -105, 'ua': 100, 'fa': 102, 'hp': -20}), height: .3, floor: true, hold: 1000),
  // itme
  'wall_push_up': Motion(pose(stand, {'t': 14, 'th': -14, 'sn': -14, 'ua': 90, 'fa': 92}), pose(stand, {'t': 25, 'th': -25, 'sn': -25, 'ua': 25, 'fa': 125, 'uaa': 25}), partial: .3),
  'incline_push_up': Motion(highPlank(t: 52, ua: 10), highPlank(t: 58, bend: 95, ua: 10), height: .5, floor: true),
  'knee_push_up': Motion(pose({'t': 66, 'th': -66, 'sn': -90, 'ua': 0, 'fa': 0}), pose({'t': 80, 'th': -80, 'sn': -90, 'ua': -48, 'fa': 42, 'uaa': 18}), height: .3, floor: true),
  'push_up': Motion(highPlank(), highPlank(bend: 90), height: .3, floor: true),
  'decline_push_up': Motion(highPlank(t: 92), highPlank(t: 98, bend: 85), height: .3, floor: true),
  'pike_push_up':
      Motion(pose({'t': 135, 'th': -45, 'sn': -45, 'ua': 45, 'fa': 45}), pose({'t': 142, 'th': -48, 'sn': -48, 'ua': 5, 'fa': 88, 'uaa': 15}), height: .4, floor: true),
  'plank_to_push_up': Motion(pose({'t': 80, 'th': -80, 'sn': -80, 'ua': 0, 'fa': 88}), highPlank(), height: .3, floor: true, go: 1500, back: 1500),
  'dumbbell_floor_press': Motion(pose(_supine, {'ua': 180, 'fa': 180, 'uaa': 5}), pose(_supine, {'ua': 95, 'fa': 180, 'uaa': 50, 'faa': 0}), height: .3, floor: true),
  'barbell_floor_press': Motion(pose(_supine, {'ua': 180, 'fa': 180, 'uaa': 5}), pose(_supine, {'ua': 95, 'fa': 180, 'uaa': 50, 'faa': 0}), height: .3, floor: true),
  'chair_dip': Motion(pose({'t': 4, 'th': 60, 'sn': 10, 'ua': -8, 'fa': 0}), pose({'t': 6, 'th': 88, 'sn': 0, 'ua': -68, 'fa': 12}), height: .5),
  'dumbbell_shoulder_press': Motion(pose(stand, _rack), pose(stand, _armsUp), az: 0, partial: .4),
  'dumbbell_thruster': Motion(pose(stand, _rack), pose(stand, _armsUp), via: [squatPose(90, arms: _rack)], az: 0, go: 1600, partial: .4),
  // çekiş
  'band_row': Motion(pose(stand, {'ua': 80, 'fa': 88}), pose(stand, {'ua': -22, 'fa': 85})),
  'seated_towel_row': Motion(pose({'t': 2, 'th': 85, 'sn': 80, 'ua': 60, 'fa': 72}), pose({'t': -2, 'th': 85, 'sn': 80, 'ua': -15, 'fa': 80}), height: .4, hold: 3000),
  'dumbbell_row': Motion(pose(hinge(55), {'ua': 0, 'fa': 0, 'rua': 30, 'rfa': 10}), pose(hinge(55), {'lua': -68, 'lfa': 6, 'rua': 30, 'rfa': 10})),
  'barbell_row': Motion(pose(hinge(48), {'ua': 5, 'fa': 5}), pose(hinge(48), {'ua': -65, 'fa': 8})),
  'prone_elbow_row':
      Motion(pose(_prone, {'ua': 60, 'uaa': 55, 'fa': 90, 'faa': 0}), pose(_prone, {'ua': -110, 'uaa': 35, 'fa': 70, 'faa': 0}), height: .3, floor: true, hold: 1000),
  'band_pull_apart': Motion(pose(stand, {'ua': 88, 'fa': 88, 'uaa': 0, 'faa': 0}), pose(stand, {'ua': 88, 'fa': 88, 'uaa': 72, 'faa': 75}), az: 0, partial: .35),
  'dumbbell_reverse_fly': Motion(pose(hinge(60), {'ua': 5, 'fa': 5, 'uaa': 0, 'faa': 0}), pose(hinge(60), {'ua': 5, 'fa': 5, 'uaa': 78, 'faa': 70}), az: 0),
  'towel_pull_apart': Motion(pose(stand, {'ua': 88, 'fa': 88}), pose(stand, {'ua': 88, 'fa': 88, 'uaa': 12, 'faa': 5}), az: 0, isHold: true),
  'ytw_raise': Motion(pose(hinge(60), {'ua': 5, 'fa': 5, 'uaa': 0, 'faa': 0}), pose(hinge(60), {'ua': 110, 'fa': 110, 'uaa': 45, 'faa': 40}), az: 0, cycles: 3),
  // kollar ve omuz
  'dumbbell_lateral_raise': Motion(stand, pose(stand, side(88, fore: 86)), az: 0),
  'dumbbell_biceps_curl': Motion(pose(stand, {'ua': 0, 'fa': 8}), pose(stand, {'ua': 6, 'fa': 140})),
  'barbell_curl': Motion(pose(stand, {'ua': 0, 'fa': 8}), pose(stand, {'ua': 6, 'fa': 140})),
  'dumbbell_lying_triceps_extension': Motion(pose(_supine, {'ua': 180, 'fa': 180}), pose(_supine, {'ua': 188, 'fa': 285}), height: .3, floor: true),
  'wall_angel': Motion(pose(stand, {'ua': 0, 'uaa': 70, 'fa': 180, 'faa': 10}), pose(stand, {'ua': 180, 'uaa': 25, 'fa': 180, 'faa': 5}), az: 0, partial: .4),
  // baldır
  'calf_raise': Motion(stand, pose(stand, {'heel': 38, 'dz': .075}), hold: 900, partial: .4),
  'dumbbell_calf_raise': Motion(stand, pose(stand, {'heel': 38, 'dz': .075}), hold: 500),
  // karın
  'plank': Motion(pose({'t': 82, 'th': -82, 'sn': -82, 'ua': 0, 'fa': 88}), pose({'t': 82, 'th': -82, 'sn': -82, 'ua': 0, 'fa': 88}), height: .3, floor: true, isHold: true),
  'incline_plank': Motion(highPlank(t: 52, ua: 10), highPlank(t: 52, ua: 10), height: .5, floor: true, isHold: true),
  'wall_plank': Motion(pose({'t': 16, 'th': -16, 'sn': -16, 'ua': 85, 'fa': 175}), pose({'t': 16, 'th': -16, 'sn': -16, 'ua': 85, 'fa': 175}), isHold: true),
  'side_plank': Motion(
      pose({'ts': 72, 'ltha': -72, 'rtha': 72, 'lth': 0, 'rth': 0, 'sn': -88, 'lsna': 0, 'rsna': 0, 'lua': 0, 'luaa': 0, 'lfa': 88, 'rua': 0, 'ruaa': 60, 'rfaa': 60}),
      pose({'ts': 72, 'ltha': -72, 'rtha': 72, 'lth': 0, 'rth': 0, 'sn': -88, 'lsna': 0, 'rsna': 0, 'lua': 0, 'luaa': 0, 'lfa': 88, 'rua': 0, 'ruaa': 60, 'rfaa': 60}),
      az: 0, height: .3, floor: true, isHold: true, pin: Pin.knees),
  'dead_bug': Motion(pose({'t': -90, 'th': 180, 'sn': 90, 'ua': 180, 'fa': 180}), pose({'t': -90, 'th': 180, 'sn': 90, 'ua': 180, 'fa': 180}, {'lth': 102, 'lsn': 98, 'rua': 255, 'rfa': 258}),
      pin: Pin.hips, height: .3, floor: true, alternate: true, go: 1500, back: 1500),
  'leg_raise': Motion(pose(_supineStraight, {'th': 96, 'sn': 96}), pose(_supineStraight, {'th': 172, 'sn': 168}), height: .3, floor: true, go: 1500, back: 2000),
  'bird_dog': Motion(_quad, pose(_quad, {'lth': -86, 'lsn': -88, 'rua': 85, 'rfa': 86}), pin: Pin.hips, height: .3, floor: true, alternate: true, hold: 2000, go: 1200, back: 1200),
  'standing_bird_dog': Motion(stand, pose(stand, {'t': 14, 'lth': -34, 'lsn': -38, 'rua': 95, 'rfa': 92}), pin: Pin.rightAnkle, alternate: true, hold: 1500),
  'shoulder_tap': Motion(highPlank(), pose(highPlank(), {'lua': 5, 'lfa': 165, 'lfaa': -55}), height: .3, floor: true, alternate: true, go: 500, hold: 200, back: 500, rest: 200),
  'pallof_press': Motion(pose(stand, {'ua': 10, 'uaa': 30, 'fa': 95, 'faa': -40}), pose(stand, {'ua': 85, 'uaa': -10, 'fa': 88, 'faa': -15}), az: 0),
  'bicycle_crunch': Motion(pose({'t': -72, 'lth': 135, 'lsn': 60, 'rth': 135, 'rsn': 60, 'ua': 175, 'fa': 300}), pose({'t': -68, 'lth': 160, 'lsn': 50, 'rth': 105, 'rsn': 100, 'ua': 175, 'fa': 300}),
      pin: Pin.hips, height: .3, floor: true, alternate: true, go: 700, hold: 200, back: 700, rest: 0),
  'standing_side_crunch': Motion(pose(stand, {'ua': 0, 'uaa': 110, 'fa': 180, 'faa': -35}), pose(stand, {'ts': 12, 'lth': 40, 'ltha': 62, 'lsn': -30, 'lsna': 0, 'luaa': 70, 'lua': 0, 'lfa': 180, 'lfaa': -25, 'ruaa': 110, 'rfa': 180, 'rfaa': -35}),
      pin: Pin.rightAnkle, az: 0),
  'seated_march': Motion(_seat, pose(_seat, {'lth': 115, 'lsn': 5}), az: 0, pin: Pin.rightAnkle, alternate: true, go: 450, hold: 100, back: 450, rest: 100, partial: .35),
  // kardiyo
  'march_in_place': Motion(stand, pose(stand, {'lth': 72, 'lsn': -8}), pin: Pin.rightAnkle, az: 0, alternate: true, go: 330, hold: 0, back: 330, rest: 0, partial: .4),
  'high_knees': Motion(stand, pose(stand, {'lth': 80, 'lsn': -15}), pin: Pin.rightAnkle, az: 0, alternate: true, go: 180, hold: 0, back: 180, rest: 0, partial: .35),
  'standing_knee_drive': Motion(pose(stand, {..._armsUp, 'lth': -20, 'lsn': -30}), pose(stand, {'lth': 82, 'lsn': -5, 'ua': 60, 'fa': 80}), pin: Pin.rightAnkle, az: 0, go: 600, hold: 100, back: 600, rest: 200),
  'butt_kicks': Motion(stand, pose(stand, {'lth': 5, 'lsn': -110}), pin: Pin.rightAnkle, alternate: true, go: 200, hold: 0, back: 200, rest: 0, partial: .3),
  'step_jack': Motion(stand, pose(stand, {'ua': 0, 'uaa': 165, 'fa': 0, 'faa': 172, 'ltha': 28, 'lsna': 26, 'rtha': 4, 'rsna': 2}), pin: Pin.rightAnkle, az: 0, go: 550, hold: 50, back: 550, rest: 100),
  'jumping_jack': Motion(stand, pose(stand, {'ua': 0, 'uaa': 165, 'fa': 0, 'faa': 172, 'tha': 20, 'sna': 18}), az: 0, go: 400, hold: 0, back: 400, rest: 100),
  'incline_mountain_climber': Motion(highPlank(t: 52, ua: 10), pose(highPlank(t: 52, ua: 10), {'lth': 45, 'lsn': -60}), pin: Pin.rightAnkle, height: .5, floor: true, alternate: true, go: 450, hold: 0, back: 450, rest: 0, partial: .4),
  'mountain_climber': Motion(highPlank(), pose(highPlank(), {'lth': 25, 'lsn': -75}), pin: Pin.rightAnkle, height: .3, floor: true, alternate: true, go: 280, hold: 0, back: 280, rest: 0, partial: .4),
  'skater_step': Motion(squatPose(15), pose(squatPose(35), {'dy': .45, 'rth': -25, 'rtha': -20}), az: 0, alternate: true, go: 500, hold: 100, back: 500, rest: 0, partial: .25),
  'skater_jump': Motion(squatPose(20), pose(squatPose(45), {'dy': .55, 'rth': -25, 'rsn': -60, 'rtha': -20}), az: 0, alternate: true, go: 380, hold: 300, back: 380, rest: 0, partial: .25),
  'plank_jack': Motion(highPlank(), pose(highPlank(), {'tha': 18, 'sna': 18}), height: .3, floor: true, activity: true, go: 350, hold: 0, back: 350, rest: 100),
  'shadow_boxing': Motion(pose(stand, {'ua': 35, 'fa': 150}), pose(stand, {'lua': 85, 'lfa': 88, 'rua': 35, 'rfa': 150, 'tw': -25}), az: 0, activity: true, alternate: true, go: 200, hold: 0, back: 250, rest: 100),
  'fast_feet': Motion(squatPose(30), pose(squatPose(30), {'lth': 45, 'lsn': -40}), pin: Pin.rightAnkle, az: 0, activity: true, alternate: true, go: 90, hold: 0, back: 90, rest: 0),
  'burpee': Motion(stand, stand, via: [pose({'t': 60, 'th': 95, 'sn': -30, 'ua': 25, 'fa': 15, 'heel': 25}), highPlank(), pose({'t': 60, 'th': 95, 'sn': -30, 'ua': 25, 'fa': 15, 'heel': 25})], go: 3200, back: 200, partial: 0),
  'step_back_burpee': Motion(stand, stand, via: [pose({'t': 60, 'th': 95, 'sn': -30, 'ua': 25, 'fa': 15, 'heel': 25}), highPlank(), pose({'t': 60, 'th': 95, 'sn': -30, 'ua': 25, 'fa': 15, 'heel': 25})], go: 4500, back: 200, partial: 0),
  // taşıma ve günlük
  'farmer_carry_march': Motion(stand, pose(stand, {'lth': 55, 'lsn': -10}), pin: Pin.rightAnkle, az: 0, alternate: true, go: 500, hold: 0, back: 500, rest: 50, partial: .3),
  'dumbbell_suitcase_carry': Motion(stand, pose(stand, {'lth': 50, 'lsn': -10}), pin: Pin.rightAnkle, az: 0, alternate: true, go: 500, hold: 0, back: 500, rest: 50, partial: .3),
  'floor_to_stand': Motion(pose({'t': -5, 'th': 88, 'sn': 80, 'ua': -20, 'fa': 0}), stand, via: [pose({'t': 5, 'th': 0, 'sn': -88}), pose({'t': 20, 'lth': 88, 'lsn': 0, 'rth': 0, 'rsn': -80})], go: 4000, back: 4000, rest: 800, partial: 0, height: .5),
  'sit_to_stand': Motion(pose(_seat, {'sn': -8}), stand, partial: .4, go: 1100, back: 1300),
  // denge
  'single_leg_stand': Motion(stand, pose(stand, {'lth': 25, 'lsn': -25}), pin: Pin.rightAnkle, az: 0, isHold: true),
  'tandem_stance': Motion(stand, pose(stand, {'lth': 14, 'lsn': 10, 'rth': -12, 'rsn': -14, 'ltha': -9, 'lsna': -4, 'rtha': -9, 'rsna': -4}), pin: Pin.leftAnkle, az: 0, isHold: true),
  'heel_toe_walk': Motion(stand, pose(stand, {'lth': 30, 'lsn': -25}), pin: Pin.rightAnkle, az: 0, activity: true, alternate: true, go: 500, hold: 0, back: 500, rest: 0),
  'clock_reach': Motion(stand, pose(stand, {'t': 10, 'lth': 30, 'lsn': 20, 'rth': 20, 'rsn': -30, 'ua': 40, 'fa': 60}), pin: Pin.rightAnkle, az: 0, activity: true),
  // hareketlilik
  'neck_side_bend': Motion(_seat, pose(_seat, {'hti': 32}), az: 0, alternate: true, hold: 2400, go: 900, back: 900, partial: .35),
  'neck_rotation': Motion(_seat, pose(_seat, {'hy': 60}), az: 0, alternate: true, hold: 1000, go: 1200, back: 1200, partial: .3),
  'scapular_retraction': Motion(stand, pose(stand, {'ret': .04}), az: 0, activity: true, hold: 2000),
  'seated_thoracic_rotation': Motion(pose(_seat, {'ua': 50, 'fa': 130, 'faa': -50}), pose(_seat, {'ua': 50, 'fa': 130, 'faa': -50, 'tw': 42, 'atw': 42}), az: 0, alternate: true, go: 1400, back: 1400, hold: 500, partial: .3),
  'standing_trunk_rotation': Motion(pose(stand, {'ua': 88, 'fa': 88, 'faa': -5}), pose(stand, {'ua': 88, 'fa': 88, 'faa': -5, 'tw': 45, 'atw': 45}), az: 0, alternate: true, go: 1400, back: 1400, hold: 300, partial: .35),
  'open_book': Motion(pose(_sideLie), pose(_sideLie, {'rua': 180, 'ruaa': 20, 'rfa': 180, 'rfaa': 30}), height: .3, floor: true, activity: true, go: 2000, back: 2000),
  'cat_cow': Motion(pose(_quad, {'hp': -35, 't': 77}), pose(_quad, {'hp': 45, 't': 84}), height: .3, floor: true, go: 2500, back: 2500, partial: .2),
  'seated_cat_cow': Motion(pose(_seat, {'hp': -20, 't': 4}), pose(_seat, {'hp': 45, 't': 12}), go: 2500, back: 2500, partial: .2),
  'thoracic_extension_chair': Motion(pose(_seat, {'ua': 150, 'fa': 290}), pose(_seat, {'t': -14, 'hp': -10, 'ua': 150, 'fa': 290}), activity: true, go: 1500, back: 1500),
  'hip_circles': Motion(pose(stand, {'lth': 70, 'lsn': -15}), pose(stand, {'lth': 30, 'ltha': 60, 'lsn': -40}), pin: Pin.rightAnkle, az: 0, activity: true, go: 900, back: 900, rest: 0),
  'shoulder_roll': Motion(stand, pose(stand, {'shr': .05, 'ret': .02}), az: 0, activity: true, go: 700, back: 700, rest: 0),
  'arm_circles': Motion(pose(stand, side(80)), pose(stand, side(100)), az: 0, activity: true, go: 350, back: 350, rest: 0, hold: 0),
  'wrist_mobility': Motion(pose(_seat, {'ua': 80, 'fa': 85}), pose(_seat, {'ua': 78, 'fa': 92}), az: 0, activity: true, go: 500, back: 500, rest: 0),
  // esneme
  'doorway_chest_stretch': Motion(stand, pose(stand, {'t': 6, 'ua': 0, 'uaa': 90, 'fa': 180}), isHold: true),
  'upper_trap_stretch': Motion(_seat, pose(_seat, {'hti': 32}), az: 0, isHold: true),
  'hamstring_stretch': Motion(_seat, pose(_seat, {'t': 40, 'lth': 78, 'lsn': 62}), isHold: true),
  'hip_flexor_stretch': Motion(pose({'t': 0, 'lth': 85, 'lsn': -5, 'rth': -8, 'rsn': -88}), pose({'t': 0, 'lth': 92, 'lsn': -20, 'rth': -25, 'rsn': -88}), isHold: true, height: .4),
  'figure_four_stretch': Motion(_seat, pose(_seat, {'t': 25, 'lth': 75, 'ltha': 40, 'lsn': 0, 'lsna': -85}), isHold: true),
  'childs_pose': Motion(_quad, pose({'t': 100, 'th': 70, 'sn': -88, 'ua': 110, 'fa': 95, 'hp': 10}), isHold: true, height: .3),
  'standing_quad_stretch': Motion(stand, pose(stand, {'rth': -3, 'rsn': -145, 'rua': -30, 'rfa': -10}), pin: Pin.leftAnkle, isHold: true),
  'calf_stretch': Motion(stand, pose(stand, {'t': 22, 'lth': 30, 'lsn': -30, 'rth': -30, 'rsn': -30, 'ua': 80, 'fa': 95}), pin: Pin.leftAnkle, isHold: true),
  'side_bend_stretch': Motion(stand, pose(stand, {'ts': 25, 'rua': 180, 'ruaa': -30, 'rfa': 180, 'rfaa': -45}), az: 0, isHold: true),
  'seated_forward_fold': Motion(_seat, pose(_seat, {'t': 75, 'ua': 10, 'fa': 10, 'hp': 20}), isHold: true),
};
