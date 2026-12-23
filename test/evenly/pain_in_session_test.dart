// Bu seansta ağrı bildirilen hareket geri gelmez: sıradaki hareketlerde,
// ısınma ve soğumada, kolay sürümde, devamda ve başka kimlikle de.
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/same_movement.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

BuiltItem _it(String id, [BlockKind block = BlockKind.main]) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: block, sets: 1, dosage: e.dosage, restSeconds: 10);
}

SessionPlayerController _c(List<BuiltItem> items, {Set<String> reported = const {}}) =>
    SessionPlayerController(items: items, library: uxContent.exercises, reported: reported);

/// Kalan hareketleri atlayarak sırayla ne geldiğini toplar.
List<String> _rest(SessionPlayerController c) {
  final out = <String>[];
  while (c.phase != PlayerPhase.done) {
    out.add(c.item.exercise.id);
    c.skipItem();
  }
  return out;
}

void main() {
  setUpAll(uxSetUpAll);

  test('aynı hareket seansın ilerisinde (ısınma, ana bölüm, soğuma) yeniden gelmez', () {
    final c = _c([_it('cat_cow', BlockKind.warmup), _it('push_up'), _it('cat_cow'), _it('plank'), _it('cat_cow', BlockKind.cooldown)]);
    c.reportDiscomfort();
    expect(_rest(c), ['push_up', 'plank']);
    expect(c.removedAt, {0, 2, 4});
    expect(c.stoppedForDiscomfort, hasLength(1), reason: 'bildirim bir kez sayılır, sonrakiler için kayıt oluşmaz');
  });

  test('aynı hareketin başka kimliği de gelmez; ailenin öbür hareketleri yasaklanmaz', () {
    final c = _c([_it('squat'), _it('goblet_squat'), _it('sumo_squat'), _it('tempo_squat'), _it('box_squat')]);
    c.reportDiscomfort();
    expect(_rest(c), ['sumo_squat', 'box_squat']);
  });

  test('son hareketlerin hepsi ağrılıysa seans biter', () {
    final c = _c([_it('plank'), _it('squat'), _it('goblet_squat')]);
    c.skipItem();
    c.reportDiscomfort();
    expect(c.phase, PlayerPhase.done);
  });

  test('zorlanma ağrı değildir: kolaylaştırma ve atlama hiçbir hareketi çıkarmaz', () {
    final c = _c([_it('push_up'), _it('squat'), _it('push_up'), _it('squat')]);
    expect(c.makeEasier(), isTrue);
    expect(c.item.exercise.id, 'knee_push_up');
    c.skipItem();
    expect(_rest(c), ['squat', 'push_up', 'squat']);
    expect(c.reportedIds, isEmpty);
    expect(c.stoppedForDiscomfort, isEmpty);
  });

  test('kolay sürüm ağrı bildirilen hareketse "zor geldi" sunulmaz', () {
    final c = _c([_it('knee_push_up'), _it('push_up')]);
    c.reportDiscomfort();
    expect(c.item.exercise.id, 'push_up');
    expect(c.easierOption, isNull);
    expect(c.makeEasier(), isFalse);
  });

  test('kişiye uymayan kolay sürüm sunulmaz', () {
    final c = SessionPlayerController(items: [_it('push_up')], library: uxContent.exercises, fitEasier: (_) => null);
    expect(c.easierOption, isNull);
  });

  test('baştan başlatılan seansta önceki bölümde ağrı bildirilenler atlanır', () {
    final c = _c([_it('squat'), _it('push_up'), _it('goblet_squat'), _it('plank')], reported: {'squat'});
    expect(c.item.exercise.id, 'push_up');
    expect(_rest(c), ['push_up', 'plank']);
  });

  test('yarım seansa devamda başka kimlikle de gelmez', () {
    final now = DateTime(2026, 12, 23, 10);
    ResumeRun? run(int minutes) => ResumeRun.build(
      ResumePoint(
        key: 'k',
        title: const LText({'tr': 'Seans'}),
        items: [_it('hip_hinge_drill', BlockKind.warmup), _it('push_up'), _it('barbell_rdl'), _it('plank')],
        itemIndex: 1,
        seconds: 60,
        workSeconds: 60,
        completedItems: 1,
        discomfortIds: const {'dumbbell_rdl'},
        savedAt: now,
      ),
      now.add(Duration(minutes: minutes)),
    );
    expect(run(5)!.items.map((i) => i.exercise.id), ['push_up', 'plank']);
    expect(run(60)!.items.map((i) => i.exercise.id), ['push_up', 'plank'], reason: 'kısa ısınmada da yok');
  });

  test('aynı hareket grupları: kimlikler kütüphanede, tek grupta, aynı kalıp ve duruşta', () {
    final seen = <String>{};
    for (final g in SameMovement.groups) {
      final list = [for (final id in g) uxContent.exercise(id)!];
      expect(g.every(seen.add), isTrue, reason: '$g');
      expect({for (final e in list) e.position}, hasLength(1), reason: '$g');
      expect({for (final e in list) e.dosage.perSide}, hasLength(1), reason: '$g');
    }
  });
}
