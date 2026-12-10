// V2 kayıtları: hassas veri hesap yedeğine gitmez, cihazda korunur; birleştirme
// kayıp yaratmaz. Hareket değiştirme kapsamları ve doz/süre uyumu.
import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/clinical_rules.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/swap.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../review/fixtures/audit_profiles.dart';

void main() {
  final ex = loadExercises();
  final eng = V2JourneyEngine(ex);
  final start = DateTime(2026, 1, 5);
  const user = JourneyUser(goals: [Goal.buildMuscle], experience: Experience.returning, minutes: 30, daysPerWeek: 3, equipment: {Equipment.none, Equipment.dumbbell});

  ExerciseLog log(String id, int i, {bool discomfort = false, ItemEffort? effort = ItemEffort.right}) => ExerciseLog(
        exerciseId: id,
        family: ex[id]!.family,
        at: start.add(Duration(days: i)),
        index: i,
        setsPlanned: 2,
        setsDone: 2,
        target: 10,
        done: 10,
        effort: effort,
        discomfort: discomfort,
      );

  group('kalıcılık', () {
    test('rahatsızlık işareti ve tarama hesap yedeğine yazılmaz, cihazda kalır', () async {
      final p = BodyProgress(persist: false);
      final id = ex.keys.first;
      await p.startJourney(at: start);
      await p.recordExerciseLogs([log(id, 0, discomfort: true)]);
      await p.setScreening('conservative');
      final backup = p.toBackup();
      expect(backup.containsKey('screening'), isFalse);
      expect((backup['xlog'] as List).single.toString().contains('disc'), isFalse);
      expect((backup['journey'] as Map)['engine'], BodyProgress.engineV2);
      final local = p.toLocal();
      expect(local['screening'], 'conservative');
      expect(ExerciseLog.fromJson((local['xlog'] as List).single as Map<String, dynamic>)!.discomfort, isTrue);

      // Hesaptan geri yükleme cihazdaki hassas alanları silmez.
      await p.applyBackup(backup);
      expect(p.screening, 'conservative');
      expect(p.exerciseLog.single.discomfort, isTrue);
      expect(p.journeyIsV2, isTrue);
    });

    test('birleştirme: hareket kayıtları birleşir, tercihlerde yenisi geçerli', () {
      final a = log(ex.keys.first, 0).toJson(withSensitive: false);
      final b = log(ex.keys.elementAt(1), 1).toJson(withSensitive: false);
      final old = ExercisePrefs(excluded: {'x'}, at: start).toJson();
      final newer = ExercisePrefs(excluded: {'y'}, at: start.add(const Duration(days: 1))).toJson();
      final m = mergeProgress({'xlog': [a], 'xprefs': newer}, {'xlog': [a, b], 'xprefs': old});
      expect((m['xlog'] as List).length, 2);
      expect(ExercisePrefs.fromJson(m['xprefs']).excluded, {'y'});
    });

    test('başka cihaza geri yükleme: tarama sonucu gelmez, yeniden sorulur (kısıt düşmez)', () async {
      final a = BodyProgress(persist: false);
      await a.startJourney(at: start);
      await a.setScreening('needsClearance');
      final fresh = BodyProgress(persist: false);
      await fresh.applyBackup(a.toBackup());
      expect(fresh.journeyIsV2, isTrue);
      expect(fresh.screening, isNull); // önizleme kontrolü yeniden ister, seans açılmaz
      await fresh.clearAll();
      expect(fresh.screening, isNull);
    });

    test('V1 ve V2 yedekleri birleşir: yeni ayar tarafı yolculuğu belirler, kayıt kaybolmaz', () {
      final v1Remote = {
        'history': [
          {'programId': 'journey', 'sessionIndex': 0, 'at': start.toIso8601String(), 'seconds': 900}
        ],
        'completed': {'journey': 1},
        'intensity': {},
        'active': 'journey',
        'journey': {'at': start.toIso8601String(), 'from': 0},
        'settingsAt': start.toIso8601String(),
      };
      final v2Local = {
        'history': [],
        'completed': {},
        'intensity': {},
        'active': 'journey',
        'journey': {'at': start.add(const Duration(days: 3)).toIso8601String(), 'from': 1, 'engine': 'v2'},
        'settingsAt': start.add(const Duration(days: 3)).toIso8601String(),
        'xlog': [log(ex.keys.first, 0).toJson(withSensitive: false)],
      };
      final m = mergeProgress(v2Local, v1Remote);
      expect((m['journey'] as Map)['engine'], 'v2');
      expect((m['history'] as List).length, 1);
      expect((m['completed'] as Map)['journey'], 1);
      expect((m['xlog'] as List).length, 1);
      // Ters yön: eski V1 cihazı yeni V2 yedeğini almaz (ayar zamanı eski).
      final back = mergeProgress(v1Remote, v2Local);
      expect((back['journey'] as Map)['engine'], 'v2');
    });

    test('devam eden V1 yolculuğu V1 kalır (göç yok)', () async {
      final p = BodyProgress(persist: false);
      await p.applyBackup({
        'history': [],
        'completed': {},
        'intensity': {},
        'active': BodyProgress.journeyId,
        'journey': {'at': start.toIso8601String(), 'from': 0},
      });
      expect(p.journeyIsV2, isFalse);
    });
  });

  group('hareket değiştirme', () {
    final s = eng.session(user, JourneyHistory.empty, 0, now: start);
    final main = s.built.block(BlockKind.main).first.exercise;
    final opts = eng.alternatives(user, JourneyHistory.empty, s, 0, main.id, now: start);

    test('seçenekler güvenli, sıralı ve seansta olmayan hareketlerden', () {
      expect(opts, isNotEmpty);
      final inSession = s.built.items.map((i) => i.exercise.id).toSet();
      for (final o in opts) {
        expect(inSession.contains(o.exercise.id), isFalse, reason: o.exercise.id);
        expect(o.dose.sets, greaterThan(0));
      }
      for (var i = 1; i < opts.length; i++) {
        expect(opts[i - 1].score, greaterThanOrEqualTo(opts[i].score));
      }
    });

    test('yalnız bugün: süre sınırı korunur ve asıl hareket kaydedilir', () {
      final limit = user.minutes * 60 + ClinicalRules.durationGraceSeconds;
      final swapped = applySwap(s, main.id, opts.first, limitSeconds: limit);
      final it = swapped.built.items.firstWhere((i) => i.exercise.id == opts.first.exercise.id);
      expect(it.adaptedFrom?.id, main.id);
      expect(swapped.built.totalSeconds, lessThanOrEqualTo(limit));
    });

    test('orijinal harekete geri dönünce "yerine" notu kalkar', () {
      final limit = user.minutes * 60 + ClinicalRules.durationGraceSeconds;
      final swapped = applySwap(s, main.id, opts.first, limitSeconds: limit);
      final o = opts.first;
      final back = SwapOption(main, o.score, o.dose, o.role, o.reasons);
      final again = applySwap(swapped, opts.first.exercise.id, back, limitSeconds: limit);
      expect(again.built.items.firstWhere((i) => i.exercise.id == main.id).adaptedFrom, isNull);
    });

    test('kapsamlar gelecek seanslara yansır; sıfırlama geri alır', () {
      final to = opts.first.exercise;
      final removed = prefsAfterSwap(const ExercisePrefs(), main, to, SwapScope.remove, start);
      final later = eng.session(user, JourneyHistory(prefs: removed), 0, now: start);
      expect(later.built.items.any((i) => i.exercise.id == main.id), isFalse);

      final preferred = prefsAfterSwap(const ExercisePrefs(), main, to, SwapScope.prefer, start);
      final next = eng.session(user, JourneyHistory(prefs: preferred), 0, now: start);
      expect(next.built.items.any((i) => i.exercise.id == to.id), isTrue);

      final reset = resetPrefs(start.add(const Duration(days: 1)));
      expect(reset.isEmpty, isTrue);
      expect(fmtIds(eng.session(user, JourneyHistory(prefs: reset), 0, now: start)), fmtIds(s));
    });

    test('ağrı sonrası alternatifler başka aileden ve daha zor değil', () {
      final after = eng.alternatives(user, JourneyHistory.empty, s, 0, main.id, now: start, afterDiscomfort: true);
      for (final o in after) {
        expect(o.exercise.family == main.family, isFalse, reason: o.exercise.id);
        expect(o.exercise.level, lessThanOrEqualTo(main.level), reason: o.exercise.id);
      }
    });

    test('kaldırma: güvenli seçenek yoksa zorla doldurulmaz', () {
      final r = removeFromSession(s, main.id);
      expect(r.built.items.any((i) => i.exercise.id == main.id), isFalse);
      expect(r.built.items.length, s.built.items.length - 1);
    });
  });
}

String fmtIds(JourneySession s) => s.built.items.map((i) => i.exercise.id).join(',');
