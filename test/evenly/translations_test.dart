import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/today/today_tour.dart' show TourSpot;
import 'package:breathe_flow/evenly/mind/sounds/ready_mixes.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/progress/photos/progress_photos.dart' show PhotoPose;
import 'package:breathe_flow/evenly/progress/history_screen.dart' show HistoryKind;
import 'package:breathe_flow/features/body/domain/journey_v2/focus.dart';
import 'package:breathe_flow/features/body/domain/start_load.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/rep_style.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/coach_messages.dart' show CoachMsg;
import 'package:breathe_flow/features/body/domain/journey.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/screening.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/swap.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/coach/application/coach_catalog.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_maker.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/body/application/gains.dart';
import 'package:breathe_flow/features/body/ui/reminder_widgets.dart' show ReminderText;
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String f) => jsonDecode(File('assets/translations/$f').readAsStringSync()) as Map<String, dynamic>;

Set<String> _flatten(Map<String, dynamic> m, [String prefix = '']) {
  final out = <String>{};
  m.forEach((k, v) {
    final key = prefix.isEmpty ? k : '$prefix.$k';
    if (v is Map<String, dynamic>) {
      out.addAll(_flatten(v, key));
    } else {
      out.add(key);
    }
  });
  return out;
}

/// Kodda geçen `'ev.…'.tr()` anahtarlarını toplar; enum ile kurulan
/// anahtarları (ör. `ev.goal.$name`) bilinen değerlerle genişletir.
Set<String> _usedKeys() {
  final keys = <String>{};
  final re = RegExp(r"'(ev\.[A-Za-z0-9_.\$\{\}]+)'");
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
    for (final m in re.allMatches(f.readAsStringSync())) {
      keys.add(m.group(1)!);
    }
  }
  final expanded = <String>{};
  final dyn = <String, List<String>>{
    'ev.goal.': Goal.values.map((e) => e.name).toList(),
    'ev.focus.region.': FocusRegion.values.map((e) => e.name).toList(),
    'ev.focus.to.': FocusRegion.values.map((e) => e.name).toList(),
    'ev.goalHint.': Goal.values.map((e) => e.name).toList(),
    'ev.pay.': ['p1', 'p2', 'p3', 'p4', 'p5'],
    'ev.pay.hero.': Goal.values.map((e) => e.name).toList(),
    'ev.cat.': ExerciseCategory.values.map((e) => e.name).toList(),
    'ev.eq.': Equipment.values.map((e) => e.name).toList(),
    'ev.pref.': MovementPreference.values.map((e) => e.name).toList(),
    'ev.prefHint.': MovementPreference.values.map((e) => e.name).toList(),
    'ev.exp.': Experience.values.map((e) => e.name).toList(),
    'ev.expHint.': Experience.values.map((e) => e.name).toList(),
    'ev.pos.': Position.values.map((e) => e.name).toList(),
    'ev.camera.': CameraStatus.values.map((e) => e.name).toList(),
    'ev.coach.measures.': const ['reps', 'range', 'hold', 'movement', 'formBeta'],
    'ev.block.': BlockKind.values.map((e) => e.name).toList(),
    for (final g in const ['mode', 'modeSub', 'head', 'sub']) 'ev.make.$g.': MakerMode.values.map((e) => e.name).toList(),
    for (final g in const ['region', 'muscles', 'remove']) 'ev.make.$g.': BodyRegion.values.map((e) => e.name).toList(),
    'ev.make.tempo.': Tempo.values.map((e) => e.name).toList(),
    'ev.make.area.': StretchArea.values.map((e) => e.name).toList(),
    'ev.make.support.': HomeSupport.values.map((e) => e.name).toList(),
    for (final g in const ['use', 'useSub']) 'ev.make.$g.': GearUse.values.map((e) => e.name).toList(),
    for (final g in const ['name', 'why', 'accept', 'note'])
      'ev.make.part.$g.': ['triceps', 'biceps', 'hamstrings', 'shoulders', if (g == 'why') 'tricepsPress', if (g == 'accept') 'pushUp'],
    'ev.plan.need.': const ['chair', 'door', 'wall', 'floor', 'towel'],
    'ev.make.none.': MakerReason.values.map((e) => e.name).toList(),
    // Bacak yoksa seans hiç kurulmaz; eksik not yalnız itiş ve çekiş içindir.
    'ev.make.missing.': [BodyPart.push.name, BodyPart.pull.name],
    'ev.length.': SessionLength.values.map((e) => e.name).toList(),
    'ev.effort.': Effort.values.map((e) => e.name).toList(),
    'ev.effortResult.': [...Effort.values.map((e) => e.name), 'program'],
    'ev.sex.': Sex.values.map((e) => e.name).toList(),
    'ev.journey.phase.': JourneyPhase.values.map((e) => e.name).toList(),
    'ev.journey.phaseDesc.': JourneyPhase.values.map((e) => e.name).toList(),
    'ev.check.name.': CheckTest.values.map((e) => e.name).toList(),
    'ev.check.how.': CheckTest.values.where((e) => e != CheckTest.pushUp).map((e) => e.name).toList(),
    'ev.check.how.pushUp.': PushUpVariant.values.map((e) => e.name).toList(),
    'ev.check.pushUpVariant.': PushUpVariant.values.map((e) => e.name).toList(),
    'ev.check.reach.': ['0', '1', '2', '3'],
    'ev.coachMsg.': CoachMsg.values.map((e) => e.name).toList(),
    'ev.cap.': CoachCapability.values.map((e) => e.name).toList(),
    'ev.capSub.': CoachCapability.values.map((e) => e.name).toList(),
    'ev.level.': ['1', '2', '3'],
    'ev.safety.': ['s1', 's2', 's3', 's4', 's5'],
    'ev.gain.': [for (final g in Goal.values) for (final st in GainStage.values) '${g.name}.${st.name}'],
    'ev.gain.stage.': GainStage.values.map((e) => e.name).toList(),
    'ev.badge.': [for (final m in Milestone.values) ...[m.name, '${m.name}Sub']],
    'ev.need.': [for (final m in MindCatalog.moods) ...[m.id, '${m.id}Sub']],
    'ev.onb.active': ['0', '1', '3'],
    'ev.coach.how': ['1', '2', '3', '1Sub', '2Sub', '3Sub'],
    'ev.coach.': ['c1', 'c2', 'c3', 'c4', 'c5'],
    'ev.view.': ['front', 'side'],
    'ev.swap.scope.': SwapScope.values.map((e) => e.name).toList(),
    'ev.screen.q.': ScreeningQ.values.map((e) => e.name).toList(),
    'ev.reminder.m.': [for (final id in ReminderText.ids) ...['$id.t', '$id.b']],
    'ev.load.': ['heavier', 'lighter', 'tryKg', 'tipKg', 'tipReps'],
    'ev.home.': ['adjust', 'adjustSub', 'fixed', 'fixedSub'],
    'ev.start.': [
      for (final f in LoadFeel.values) ...[f.name, '${f.name}Sub', '${f.name}Time'],
      for (final m in [StartMove.up, StartMove.down, StartMove.pickUp, StartMove.pickDown]) m.name,
    ],
    'ev.style.': [...SlowPhase.values.map((e) => e.name), ...PausePoint.values.map((e) => e.name)],
    'ev.swap.why.': ['muscles', 'pattern'],
    'ev.muscleGroup.': volumeGroups,
    'ev.progress.muscle.': volumeGroups,
    'ev.muscleInfo.': [...volumeGroups, 'sets', 'sets1'],
    'ev.readyMix.': ReadyMix.all.map((m) => m.id).toList(),
    'ev.photo.': PhotoPose.values.map((e) => e.name).toList(),
    'ev.muscle.': {
      for (final e in jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List)
        for (final v in ((e as Map)['muscles'] as Map? ?? const {}).values) ...(v as List).cast<String>(),
    }.toList(),
    // V2 motorunun not anahtarları (JourneyNote.key)
    'ev.': [
      for (final k in ['conservative', 'deload', 'adaptiveDeload', 'comeback', 'lowEnergy', 'slotSkipped', 'goalsTrimmed', 'shortened', 'limitedTime', 'short', 'screeningBlocked', 'volumeLimited', 'volumeLimitedGear', 'volumeLimitedDays', 'screeningMissing'])
        'v2.note.$k'
    ],
    // sekme ve kamera tanıtımları: ev_intros.dart içindeki _t('…') çağrıları
    'ev.intro.': RegExp(r"_t\('([A-Za-z0-9_.]+)'\)")
        .allMatches(File('lib/evenly/intro/ev_intros.dart').readAsStringSync())
        .map((m) => m.group(1)!)
        .toList(),
    'ev.history.': HistoryKind.values.map((e) => e.name).toList(),
    'ev.source.': RepSource.values.map((e) => e.name).toList(),
    'ev.tour.': [for (final s in TourSpot.values) ...['${s.name}.t', '${s.name}.b']],
    'ev.live.': [...CoachState.values.map((e) => e.name), 'setup1', 'setup2', 'setup3'],
    'ev.rom.': CoachSpecs.all.values.map((s) => s.romLabelKey).whereType<String>().toList(),
    'ev.fault.': {for (final s in CoachSpecs.all.values) ...s.faults.map((f) => f.id)}.toList(),
    // motorun ürettiği tüm ipucu anahtarları (movement_analyzer.dart) + spec'lerin
    // başlangıç ve hata ipuçları
    'ev.cue.': {
      'partial', 'hold', 'holdLost', 'otherSide', 'backToCenter', 'begin', 'backInView', 'holdStill',
      ...PositionIssue.values.map((e) => 'issue.${e.name}'),
      'issue.wrongViewFront', 'issue.wrongViewSide', 'corrected', 'reached', 'repTooSlow', 'repBodyMoved', 'personChanged',
      for (final s in CoachSpecs.all.values) ...[s.startCue, s.partialCue, ...s.faults.map((f) => f.id)],
      // adım adım yönlendirme (coach_guide.dart)
      'guide.tilt.right', 'guide.tilt.left', 'guide.other.right', 'guide.other.left',
      'guide.hold', 'guide.center', 'guide.centerDone', 'guide.down', 'guide.up',
      'keepMoving', 'guide.holdPos', 'guide.getInPos', 'guide.alternate', 'guide.keepGoing',
      for (final s in CoachSpecs.all.values) ...[s.guideGo, s.guideBack, if (s.hintKey != null) s.hintKey!],
    }.toList(),
  };
  for (final k in keys) {
    if (!k.contains(r'$')) {
      expanded.add(k);
      continue;
    }
    final prefix = k.substring(0, k.indexOf(r'$'));
    if (prefix == 'ev.area.') continue; // alanlar içerikten gelir, ayrı test
    final values = dyn[prefix];
    expect(values, isNotNull, reason: 'dinamik anahtar için genişletme tanımı yok: $k');
    for (final v in values!) {
      expanded.add('$prefix$v');
    }
  }
  return expanded;
}

void main() {
  final tr = _flatten(_load('tr-TR.json'));
  final en = _flatten(_load('en-US.json'));
  final de = _flatten(_load('de-DE.json'));
  final es = _flatten(_load('es-ES.json'));

  test('kodda kullanılan her ev.* anahtarı TR ve EN dosyalarında var', () {
    final used = _usedKeys();
    expect(used.length, greaterThan(150));
    final missingTr = used.where((k) => !tr.contains(k)).toList()..sort();
    final missingEn = used.where((k) => !en.contains(k)).toList()..sort();
    expect(missingTr, isEmpty, reason: 'TR eksik: $missingTr');
    expect(missingEn, isEmpty, reason: 'EN eksik: $missingEn');
  });

  test('countText anahtarlarının tekil biçimi dört dilde var, aynı sayıda yer tutucuyla', () {
    final re = RegExp(r"countText\('(ev\.[A-Za-z0-9_.]+)'");
    final keys = {
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')))
        for (final m in re.allMatches(f.readAsStringSync())) m.group(1)!,
    };
    expect(keys.length, greaterThan(20));
    for (final f in ['tr-TR', 'en-US', 'de-DE', 'es-ES']) {
      final j = _load('$f.json');
      String? at(String k) => k.split('.').fold<dynamic>(j, (m, p) => m is Map ? m[p] : null) as String?;
      for (final k in keys) {
        final (many, one) = (at(k), at('${k}1'));
        expect(one, isNotNull, reason: '$f ${k}1');
        expect('{}'.allMatches(one!).length, '{}'.allMatches(many!).length, reason: '$f $k');
        if (f != 'tr-TR' && !RegExp(r'Wdh\.|rep\.').hasMatch(many)) expect(one, isNot(many), reason: '$f $k');
      }
    }
  });

  test('ev.* anahtar kümeleri dört dilde aynı (DE/ES yeni özelliklerde İngilizce)', () {
    Set<String> ev(Set<String> s) => s.where((k) => k.startsWith('ev.')).toSet();
    expect(ev(en), ev(tr));
    expect(ev(de), ev(tr));
    expect(ev(es), ev(tr));
  });

  test('içerikteki her bölge (area) çevrilmiş', () {
    final ex = jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List;
    final areas = {for (final e in ex) ...((e as Map)['areas'] as List).cast<String>()};
    for (final a in areas) {
      expect(tr.contains('ev.area.$a'), isTrue, reason: 'TR area $a');
      expect(en.contains('ev.area.$a'), isTrue, reason: 'EN area $a');
    }
  });

  test('yer tutucu sayıları TR ve EN arasında aynı', () {
    final trJ = _load('tr-TR.json')['ev'] as Map<String, dynamic>;
    final enJ = _load('en-US.json')['ev'] as Map<String, dynamic>;
    void walk(Map<String, dynamic> a, Map<String, dynamic> b, String p) {
      a.forEach((k, v) {
        if (v is Map<String, dynamic>) {
          walk(v, b[k] as Map<String, dynamic>, '$p.$k');
        } else {
          final ca = '{}'.allMatches(v as String).length;
          final cb = '{}'.allMatches(b[k] as String).length;
          expect(ca, cb, reason: '$p.$k');
        }
      });
    }

    walk(trJ, enJ, 'ev');
  });

  test('yasaklı iddialar ev.* metinlerinde yok', () {
    final banned = ['tedavi eder', 'bilimsel olarak kanıtlanmış', 'kalori yak', 'garanti kilo', 'cures', 'scientifically proven', 'burn calories'];
    final raw = '${jsonEncode(_load('tr-TR.json')['ev'])}${jsonEncode(_load('en-US.json')['ev'])}'.toLowerCase();
    for (final b in banned) {
      expect(raw.contains(b), isFalse, reason: b);
    }
  });
}
