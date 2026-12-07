import 'dart:convert';
import 'dart:ui';

import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/evenly/widgets/ev_trend_chart.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// J3: kontrol noktası testleri, kayıt, yedek birleştirme, kilo geçmişi, grafik yerleşimi.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  DateTime d(int day) => DateTime(2026, 11, day, 9);
  CheckpointResult r(int day, int week, Map<CheckTest, int> v, {PushUpVariant? variant}) =>
      CheckpointResult(at: d(day), week: week, values: v, pushUpVariant: variant);

  group('testler', () {
    test('her hedefin 1–3 testi var, hepsinin tanımı var', () {
      for (final g in Goal.values) {
        final t = testsFor(g);
        expect(t.length, inInclusiveRange(1, 3), reason: '$g');
        for (final x in t) {
          expect(checkSpecs[x], isNotNull);
        }
      }
      expect(checkSpecs.length, CheckTest.values.length);
      expect(testsFor(Goal.buildMuscle), contains(CheckTest.pushUp));
      expect(testsFor(Goal.balance).first, CheckTest.singleLegStand);
    });

    test('şınav varyasyonu deneyime göre', () {
      expect(pushUpVariantFor(Experience.newcomer), PushUpVariant.wall);
      expect(pushUpVariantFor(Experience.returning), PushUpVariant.knee);
      expect(pushUpVariantFor(Experience.regular), PushUpVariant.full);
    });

    test('JSON gidiş-dönüş; bilinmeyen test atlanır, değerler sınırda tutulur', () {
      final a = r(1, 0, {CheckTest.sitToStand: 12, CheckTest.pushUp: 8}, variant: PushUpVariant.knee);
      final b = CheckpointResult.fromJson(jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>)!;
      expect(b.at, a.at);
      expect(b.week, 0);
      expect(b.values, a.values);
      expect(b.pushUpVariant, PushUpVariant.knee);
      final c = CheckpointResult.fromJson({
        'at': d(2).toIso8601String(),
        'week': 4,
        'values': {'plank': 9999, 'yeniTest': 3, 'march': 0},
      })!;
      expect(c.values, {CheckTest.plank: 120, CheckTest.march: 1});
      expect(CheckpointResult.fromJson({'week': 1}), isNull);
    });

    test('karşılaştırma: yüksek iyi / düşük iyi, yüzde, şınav varyasyonu farklıysa yok', () {
      final base = r(1, 0, {CheckTest.sitToStand: 9, CheckTest.march: 8, CheckTest.pushUp: 5, CheckTest.plank: 0}, variant: PushUpVariant.wall);
      final now = r(29, 4, {CheckTest.sitToStand: 13, CheckTest.march: 6, CheckTest.pushUp: 12, CheckTest.plank: 30}, variant: PushUpVariant.knee);
      final deltas = {for (final x in Checkpoints.compare(base, now)) x.test: x};
      expect(deltas.keys.toSet(), {CheckTest.sitToStand, CheckTest.march, CheckTest.plank});
      expect(deltas[CheckTest.sitToStand]!.percent, 44);
      expect(deltas[CheckTest.sitToStand]!.improved, isTrue);
      expect(deltas[CheckTest.march]!.improved, isTrue); // zorlanma 8 → 6
      expect(deltas[CheckTest.march]!.percent, 25);
      expect(deltas[CheckTest.plank]!.percent, isNull); // başlangıç 0
      expect(CheckDelta(CheckTest.sitToStand, 10, 8).improved, isFalse);
    });

    test('başlangıç, en son ve seri (eskiden yeniye, şınavda son varyasyon)', () {
      final list = [
        r(29, 4, {CheckTest.sitToStand: 13, CheckTest.pushUp: 4}, variant: PushUpVariant.knee),
        r(1, 0, {CheckTest.sitToStand: 9, CheckTest.pushUp: 15}, variant: PushUpVariant.wall),
        r(15, 2, {CheckTest.sitToStand: 11, CheckTest.pushUp: 6}, variant: PushUpVariant.knee),
      ];
      expect(Checkpoints.baseline(list)!.week, 0);
      expect(Checkpoints.latest(list)!.week, 4);
      expect(Checkpoints.series(list, CheckTest.sitToStand).map((e) => e.$2), [9, 11, 13]);
      expect(Checkpoints.series(list, CheckTest.pushUp).map((e) => e.$2), [6, 4]);
      expect(Checkpoints.series(list, CheckTest.plank), isEmpty);
    });
  });

  group('kayıt', () {
    test('aynı haftanın sonucu yenilenir; eski yolculuğun sonuçları ayrı tutulur', () async {
      final p = BodyProgress(persist: false);
      await p.recordCheckpoint(r(1, 0, {CheckTest.plank: 20}));
      await p.startJourney(at: d(10));
      expect(p.journeyCheckpoints, isEmpty);
      expect(p.checkpointFor(0), isNull);
      await p.recordCheckpoint(r(10, 0, {CheckTest.plank: 25}));
      await p.recordCheckpoint(r(11, 0, {CheckTest.plank: 30}));
      expect(p.checkpoints.length, 2); // eski yolculuğunki + yenisi
      expect(p.checkpointFor(0)!.values[CheckTest.plank], 30);
      expect(p.checkpoints.first.at, d(11));
    });

    test('yedek biçimi gidiş-dönüş; çıkışta silinir', () async {
      final p = BodyProgress(persist: false);
      await p.startJourney(at: d(1));
      await p.recordCheckpoint(r(1, 0, {CheckTest.sitToStand: 9}));
      final json = jsonDecode(jsonEncode(p.toBackup())) as Map<String, dynamic>;
      final q = BodyProgress(persist: false);
      await q.applyBackup(json);
      expect(q.checkpointFor(0)!.values, {CheckTest.sitToStand: 9});
      expect(jsonEncode(q.toBackup()), jsonEncode(p.toBackup()));
      await q.clearAll();
      expect(q.checkpoints, isEmpty);
      expect(q.onJourney, isFalse);
    });

    test('yedek birleştirme: iki cihazın sonuçları birleşir, değişiklik yoksa aynı kalır', () async {
      final a = BodyProgress(persist: false);
      await a.startJourney(at: d(1));
      await a.recordCheckpoint(r(1, 0, {CheckTest.sitToStand: 9}));
      final b = BodyProgress(persist: false);
      await b.startJourney(at: d(1));
      await b.recordCheckpoint(r(29, 4, {CheckTest.sitToStand: 13}));
      final local = jsonDecode(jsonEncode(a.toBackup())) as Map<String, dynamic>;
      final remote = jsonDecode(jsonEncode(b.toBackup())) as Map<String, dynamic>;
      final m = mergeProgress(local, remote);
      expect((m['checkpoints'] as List).length, 2);
      expect((m['checkpoints'] as List).first['week'], 4);
      // Kendisiyle birleşince değişmez (gereksiz yazma döngüsü olmaz).
      expect(jsonEncode(mergeProgress(local, local)), jsonEncode(local));
      expect(mergeProgress({'history': []}, {'history': []}).containsKey('checkpoints'), isFalse);
    });
  });

  group('kilo geçmişi (yalnızca cihazda)', () {
    test('aynı gün tek kayıt, sıralı, sınırlı', () {
      final log = <WeightEntry>[];
      BodyProfile.addWeightEntry(log, WeightEntry(DateTime(2026, 11, 2, 8), 80));
      BodyProfile.addWeightEntry(log, WeightEntry(DateTime(2026, 11, 1, 8), 81));
      BodyProfile.addWeightEntry(log, WeightEntry(DateTime(2026, 11, 2, 21), 79.5));
      expect(log.map((e) => e.kg), [81, 79.5]);
      for (var i = 0; i < BodyProfile.weightLogCap + 10; i++) {
        BodyProfile.addWeightEntry(log, WeightEntry(DateTime(2027, 1, 1).add(Duration(days: i)), 70));
      }
      expect(log.length, BodyProfile.weightLogCap);
      expect(log.first.at.year, 2027);
    });

    test('vücut bilgileri yalnızca açık rızayla hesaba gider; kilo geçmişi birleşir', () async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      await p.ready;
      await p.setMetrics(weightKg: 83, heightCm: 178, age: 30, sex: Sex.male, targetWeightKg: 75);
      expect(jsonEncode(p.toCloud()).contains('metrics'), isFalse, reason: 'rıza yok');
      await p.setMetricsConsent(true);
      final cloud = p.toCloud();
      final m = cloud['metrics'] as Map;
      expect((m['kg'], m['height'], m['sex'], m['target']), (83.0, 178, 'male', 75.0));
      expect((m['log'] as List).length, 1);

      // Başka cihaz: rıza verilmiş hesap yedeği gelir, kendi kilo kaydıyla birleşir.
      SharedPreferences.setMockInitialValues({});
      final other = BodyProfile();
      await other.ready;
      await other.setWeight(80, at: DateTime(2026, 1, 1));
      await other.applyCloud(jsonDecode(jsonEncode(cloud)) as Map<String, dynamic>);
      expect(other.metricsConsent, isTrue);
      expect((other.heightCm, other.sex, other.targetWeightKg), (178, Sex.male, 75.0));
      expect(other.weightLog.length, 2);

      // Rıza geri alınınca hesap kopyasında vücut bilgisi kalmaz.
      await other.setMetricsConsent(false);
      expect(other.toCloud().containsKey('metrics'), isFalse);
    });

    test('kilo girişi geçmişe eklenir ama hesap yedeğine girmez', () async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      await p.ready;
      await p.setWeight(82, at: DateTime(2026, 11, 1));
      await p.setWeight(81, at: DateTime(2026, 11, 8));
      expect(p.weightLog.map((e) => e.kg), [82, 81]);
      final backup = jsonEncode(p.toBackup());
      expect(backup.contains('82'), isFalse);
      expect(backup.contains('weight'), isFalse);
      // Yeniden açılınca geçmiş cihazdan yüklenir.
      final q = BodyProfile();
      await q.ready;
      expect(q.weightLog.map((e) => e.kg), [82, 81]);
      await q.setWeight(null);
      expect(q.weightLog.length, 2); // silme yalnızca güncel kiloyu kaldırır
      await q.clearWeightLog();
      expect(q.weightLog, isEmpty);
    });
  });

  group('grafik', () {
    test('noktalar alanın içinde, zamana göre sıralı; düz seri ortada', () {
      const area = Rect.fromLTRB(0, 0, 200, 100);
      final pts = [(d(1), 10.0), (d(15), 14.0), (d(29), 12.0)];
      final pos = TrendPainter.layout(pts, area);
      expect(pos.first.dx, 0);
      expect(pos.last.dx, 200);
      expect(pos[1].dx, closeTo(100, 0.01));
      expect(pos[1].dy, lessThan(pos[0].dy)); // büyük değer yukarıda
      for (final p in pos) {
        expect(area.inflate(0.01).contains(p), isTrue);
      }
      final flat = TrendPainter.layout([(d(1), 5.0), (d(2), 5.0)], area);
      expect(flat[0].dy, closeTo(50, 0.01));
      expect(TrendPainter.layout([(d(1), 5.0)], area).single.dx, 100);
    });
  });
}
