import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Exercise _ex(String id) => Exercise(
      id: id,
      name: LText({'tr': id, 'en': id}),
      category: ExerciseCategory.strength,
      goals: const [Goal.buildMuscle],
      areas: const [],
      position: Position.standing,
      equipment: const [Equipment.none],
      highImpact: false,
      level: 1,
      dosage: const Dosage(type: DosageType.time, amount: 10),
      steps: const LTextList({}),
      cue: const LText({}),
      feel: const LText({}),
      mistakes: const LTextList({}),
      physioNote: const LText({}),
    );

BuiltItem _it(String id, BlockKind b, {int sets = 2}) =>
    BuiltItem(exercise: _ex(id), block: b, sets: sets, dosage: _ex(id).dosage, restSeconds: 5);

/// 10 adım: 2 ısınma, 6 ana, 2 soğuma.
final _items = [
  _it('w1', BlockKind.warmup, sets: 1),
  _it('w2', BlockKind.warmup, sets: 1),
  for (var i = 1; i <= 6; i++) _it('m$i', BlockKind.main),
  _it('c1', BlockKind.cooldown, sets: 1),
  _it('c2', BlockKind.cooldown, sets: 1),
];
final _lib = {for (final it in _items) it.exercise.id: it.exercise};

// Sabit test zamanı: cihaz saati kullanılmaz.
final _at = DateTime(2026, 12, 16, 18, 0);

ResumePoint _point({int index = 3, DateTime? at, Set<String> discomfort = const {}, DateTime? recordAt}) => ResumePoint(
      key: 'journey|4|w1,w2',
      programId: BodyProgress.journeyId,
      sessionIndex: 4,
      title: const LText({'tr': 'Duruş', 'en': 'Posture'}),
      items: _items,
      itemIndex: index,
      seconds: 400,
      workSeconds: 200,
      completedItems: 3,
      discomfortIds: discomfort,
      savedAt: at ?? _at,
      recordAt: recordAt,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('kurallar: aradan geçen süre', () {
    test('20 dk içinde: kalınan hareketin başından, ısınmasız', () {
      final p = _point();
      expect(resumeModeFor(p, _at.add(const Duration(minutes: 5))), ResumeMode.direct);
      expect(resumeModeFor(p, _at.add(const Duration(minutes: 20))), ResumeMode.direct);
      final r = ResumeRun.build(p, _at.add(const Duration(minutes: 10)))!;
      expect(r.prefix, 0);
      expect(r.items.first.exercise.id, 'm2'); // 4. adım (index 3)
      expect(r.items.length, 7);
    });

    test('20 dk sonra aynı gün: önce kısa ısınma (en fazla 2, tek set), sonra kalınan hareket', () {
      final r = ResumeRun.build(_point(), _at.add(const Duration(minutes: 21)))!;
      expect(resumeModeFor(_point(), _at.add(const Duration(hours: 4))), ResumeMode.warmup);
      expect(r.prefix, 2);
      expect(r.items.take(2).map((i) => i.exercise.id), ['w1', 'w2']);
      expect(r.items.take(2).every((i) => i.sets == 1 && i.block == BlockKind.warmup), isTrue);
      expect(r.items[2].exercise.id, 'm2');
      expect(r.sourceItem(0), 3, reason: 'ısınmadaysa kalınan yer korunur');
      expect(r.sourceItem(2), 3);
      expect(r.sourceItem(3), 4);
    });

    test('kalınan yer ısınmanın içindeyse ayrıca ısınma eklenmez', () {
      final r = ResumeRun.build(_point(index: 1), _at.add(const Duration(hours: 1)))!;
      expect(r.prefix, 0);
      expect(r.items.first.exercise.id, 'w2');
    });

    test('ertesi gün ya da saat geri alınmışsa devam yok', () {
      expect(resumeModeFor(_point(), DateTime(2026, 12, 17, 0, 5)), ResumeMode.none);
      expect(ResumeRun.build(_point(), DateTime(2026, 12, 17, 9)), isNull);
      expect(resumeModeFor(_point(), _at.subtract(const Duration(minutes: 1))), ResumeMode.none);
    });

    test('ağrı işaretlenen hareket kalan listeden çıkar', () {
      final r = ResumeRun.build(_point(discomfort: {'m3', 'm5'}), _at.add(const Duration(minutes: 1)))!;
      final ids = r.items.map((i) => i.exercise.id).toList();
      expect(ids, isNot(contains('m3')));
      expect(ids, isNot(contains('m5')));
      expect(ids.first, 'm2');
    });
  });

  test('yalnız tamamlanan asıl adımlar sayılır (devamdaki ısınma sayılmaz)', () {
    final r = ResumeRun.build(_point(), _at.add(const Duration(hours: 1)))!;
    final c = SessionPlayerController(items: r.items);
    // ısınma ikisi ve ilk asıl hareket tamam
    c.setsDoneAt[0] = 1;
    c.setsDoneAt[1] = 1;
    c.setsDoneAt[2] = 2;
    c.setsDoneAt[3] = 1; // yarım
    expect(r.completedOfSession(c), 1);
  });

  test('kayıt cihazda saklanır, okunur; bilinmeyen hareket varsa devam yok', () {
    final p = _point(discomfort: {'m4'}, recordAt: _at.subtract(const Duration(minutes: 1)));
    final back = ResumePoint.fromJson(p.toJson(), _lib)!;
    expect(back.items.length, 10);
    expect(back.itemIndex, 3);
    expect(back.items[2].sets, 2);
    expect(back.discomfortIds, {'m4'});
    expect(back.recordAt, p.recordAt);
    expect(back.title.of('tr'), 'Duruş');
    expect(ResumePoint.fromJson(p.toJson(), {..._lib}..remove('m6')), isNull);
    expect(ResumePoint.fromJson({'bozuk': 1}, _lib), isNull);
  });

  test('ResumeStore: kaydet, aynı seansın geçmiş kaydını koru, anahtarla sil', () async {
    SharedPreferences.setMockInitialValues({});
    final s = ResumeStore();
    await s.load();
    expect(s.point(_lib), isNull);
    await s.save(_point());
    await s.attachRecord('journey|4|w1,w2', _at);
    // ikinci kesinti: recordAt korunur
    await s.save(_point(index: 5));
    final again = ResumeStore();
    await again.load();
    expect(again.point(_lib)!.itemIndex, 5);
    expect(again.point(_lib)!.recordAt, _at);
    await again.clear(key: 'başka');
    expect(again.point(_lib), isNotNull);
    await again.clear(key: 'journey|4|w1,w2');
    expect(again.point(_lib), isNull);
  });

  group('geçmiş: devam eden seans tek kayıt olur', () {
    SessionRecord rec(DateTime at, {bool full = false, int secs = 300, String pid = 'prog_a', int idx = 2}) =>
        SessionRecord(at: at, title: 'Seans', programId: pid, sessionIndex: idx, seconds: secs, exercises: 3, full: full);

    test('yarım kayıt güncellenir; program bir kez ilerler; iki seans görünmez', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(rec(_at));
      expect(p.completedFor('prog_a'), 0, reason: 'yarım seans hazır programı ilerletmez');
      await p.mergeSession(rec(_at.add(const Duration(hours: 1)), full: true, secs: 900), partialAt: _at);
      expect(p.history.where((h) => !h.isMind).length, 1);
      expect(p.history.first.at, _at, reason: 'aynı anahtar: yedekte eski yarım kaydın yerine geçer');
      expect(p.history.first.full, isTrue);
      expect(p.history.first.seconds, 900);
      expect(p.completedFor('prog_a'), 3);
    });

    test('yolculuk: birleştirme ücretsiz tam seans sayısını bir artırır, ilerlemeyi iki kez saymaz', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(rec(_at, pid: BodyProgress.journeyId, idx: 0));
      final before = p.completedFor(BodyProgress.journeyId);
      expect(p.journeyFullSessions, 0);
      await p.mergeSession(rec(_at, full: true, pid: BodyProgress.journeyId, idx: 0), partialAt: _at);
      expect(p.journeyFullSessions, 1);
      expect(p.completedFor(BodyProgress.journeyId), before);
    });

    test('ilk bölüm yazılmadıysa (uygulama kapandı) yeni kayıt eklenir', () async {
      final p = BodyProgress(persist: false);
      await p.mergeSession(rec(_at, full: true), partialAt: null);
      await p.mergeSession(rec(_at.add(const Duration(minutes: 1)), full: true), partialAt: DateTime(2020));
      expect(p.history.length, 2);
    });
  });
}
